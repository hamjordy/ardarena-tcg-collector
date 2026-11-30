import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

import 'card_image_hash.dart';

/// Restores valid visual-catalog records without discarding healthy entries
/// when one saved record is damaged or incomplete.
List<Map<String, dynamic>> restoreVisualCatalogEntries(List<dynamic> savedEntries) {
  final restored = <Map<String, dynamic>>[];
  final seen = <String>{};
  for (final raw in savedEntries) {
    try {
      if (raw is! Map) continue;
      final entry = Map<String, dynamic>.from(raw);
      final id = entry['id'];
      final name = entry['name'];
      final language = entry['language'];
      final hash = CardImageHash.parseHash(entry['hash']);
      final verticalHash = entry.containsKey('verticalHash')
          ? CardImageHash.parseHash(entry['verticalHash'])
          : null;
      final localId = entry['localId'];
      final image = entry['image'];
      if (id is! String || id.isEmpty ||
          name is! String || name.isEmpty ||
          language is! String || language.isEmpty ||
          hash == null ||
          (localId != null && localId is! String) ||
          (image != null && image is! String)) {
        continue;
      }
      final key = '$language:$id';
      if (!seen.add(key)) continue;
      entry['hash'] = hash.toRadixString(16);
      if (verticalHash != null) {
        entry['verticalHash'] = verticalHash.toRadixString(16);
      } else {
        entry.remove('verticalHash');
      }
      final glareHash = entry.containsKey('glareHash')
          ? CardImageHash.parseHash(entry['glareHash'])
          : null;
      final glareVerticalHash = entry.containsKey('glareVerticalHash')
          ? CardImageHash.parseHash(entry['glareVerticalHash'])
          : null;
      if (glareHash != null) {
        entry['glareHash'] = glareHash.toRadixString(16);
      } else {
        entry.remove('glareHash');
      }
      if (glareVerticalHash != null) {
        entry['glareVerticalHash'] = glareVerticalHash.toRadixString(16);
      } else {
        entry.remove('glareVerticalHash');
      }
      entry['localId'] = localId ?? '';
      restored.add(entry);
    } catch (_) {
      // Skip this record only; retain all other valid visual references.
    }
  }
  return restored;
}

/// True when a saved card reference contains both glare-resistant hash directions.
bool hasGlareTolerantHashes(Map<String, dynamic> entry) =>
    CardImageHash.parseHash(entry['glareHash']) != null &&
    CardImageHash.parseHash(entry['glareVerticalHash']) != null;

class LocalCardMatch {
  const LocalCardMatch({
    required this.id,
    required this.name,
    required this.language,
    required this.localId,
    required this.image,
    required this.distance,
  });

  final String id;
  final String name;
  final String language;
  final String localId;
  final String? image;
  final int distance;
}

/// Returns true only when the best visual match is both close and
/// clearly ahead of the next different card. Multiple language entries for
/// the same card do not count as competing matches.
bool isConfidentVisualMatch(
  List<LocalCardMatch> matches, {
  int maxDistance = 14,
  int minimumMargin = 3,
}) {
  if (matches.isEmpty) return false;
  final ordered = List<LocalCardMatch>.of(matches)
    ..sort((a, b) => a.distance.compareTo(b.distance));
  final best = ordered.first;
  if (best.distance > maxDistance) return false;
  for (final candidate in ordered.skip(1)) {
    if (candidate.id == best.id) continue;
    return candidate.distance - best.distance >= minimumMargin;
  }
  return true;
}

class LocalCardCatalog {
  LocalCardCatalog._();
  static final LocalCardCatalog instance = LocalCardCatalog._();

  static const _languages = ['en', 'ja', 'ko', 'zh-cn', 'es', 'de', 'it', 'fr'];
  static const _catalogFileName = 'cardarena_visual_catalog_v1.json';
  final http.Client _client = http.Client();
  List<Map<String, dynamic>> _entries = [];
  bool _loaded = false;

  bool get isLoaded => _loaded && _entries.isNotEmpty;
  int get cardCount => _entries.length;

  Future<File> _catalogFile() async {
    final directory = await getApplicationSupportDirectory();
    return File('${directory.path}/$_catalogFileName');
  }

  Future<void> load() async {
    if (_loaded) return;
    try {
      final file = await _catalogFile();
      if (await file.exists()) {
        final decoded = jsonDecode(await file.readAsString()) as List<dynamic>;
        _entries = restoreVisualCatalogEntries(decoded);
      }
    } catch (_) {
      _entries = [];
    }
    _loaded = true;
  }

  Future<bool> isOnWifi() async {
    final connections = await Connectivity().checkConnectivity();
    return connections.contains(ConnectivityResult.wifi);
  }

  Future<int> downloadCatalog({
    required ValueChanged<double> onProgress,
    required ValueChanged<String> onStatus,
  }) async {
    final existing = await _catalogFile();
    if (await existing.exists()) {
      await load();
      if (_entries.isNotEmpty) {
        final needsReindex = _entries.any(
          (entry) => !hasGlareTolerantHashes(entry),
        );
        if (!needsReindex) return _entries.length;
        if (!await isOnWifi()) {
          onStatus('Bestaande catalogus behouden. Verbind met wifi om de scannerreferenties bij te werken.');
          return _entries.length;
        }

        final partial = File('${existing.path}.reindex');
        var updated = 0;
        for (var index = 0; index < _entries.length; index++) {
          final entry = _entries[index];
          if (hasGlareTolerantHashes(entry)) continue;
          final imageUrl = entry['image'];
          if (imageUrl is! String || imageUrl.isEmpty) continue;
          onStatus('Scannerreferenties verbeteren: ${index + 1}/${_entries.length}…');
          try {
            final response = await _client.get(Uri.parse(imageUrl))
                .timeout(const Duration(seconds: 20));
            if (response.statusCode != 200) continue;
            final decoded = img.decodeImage(Uint8List.fromList(response.bodyBytes));
            if (decoded == null) continue;
            final glareHash = CardImageHash.glareTolerantHash(decoded);
            final glareVerticalHash = CardImageHash.glareTolerantHash(
              decoded,
              vertical: true,
            );
            if (glareHash == null || glareVerticalHash == null) continue;
            entry['glareHash'] = glareHash.toRadixString(16);
            entry['glareVerticalHash'] = glareVerticalHash.toRadixString(16);
            updated++;
          } catch (_) {
            // Keep the existing record and retry it during a later catalog update.
          }
          if ((index + 1) % 4 == 0 || index == _entries.length - 1) {
            await partial.writeAsString(jsonEncode(_entries), flush: true);
            onProgress((index + 1) / _entries.length);
          }
        }
        if (updated > 0) {
          await partial.writeAsString(jsonEncode(_entries), flush: true);
          if (await existing.exists()) await existing.delete();
          await partial.rename(existing.path);
          onStatus('Klaar: ${updated} bestaande scannerreferenties verbeterd.');
        } else {
          if (await partial.exists()) await partial.delete();
          onStatus('Bestaande catalogus behouden; bijwerken is niet gelukt.');
        }
        _loaded = true;
        return _entries.length;
      }
    }

    if (!await isOnWifi()) {
      throw StateError('Verbind je telefoon eerst met wifi om de catalogus te downloaden.');
    }
    final partialFile = File('${existing.path}.partial');

    // Keep successfully indexed cards between attempts. A large multilingual
    // catalog can take a while to download, so an interrupted Wi-Fi session
    // must not force the user to start from zero.
    final collected = <Map<String, dynamic>>[];
    final seen = <String>{};
    if (await partialFile.exists()) {
      try {
        final saved = jsonDecode(await partialFile.readAsString());
        if (saved is List) {
          final restored = restoreVisualCatalogEntries(saved);
          collected.addAll(restored);
          seen.addAll(restored.map((entry) => '${entry['language']}:${entry['id']}'));
        }
      } catch (_) {
        // Discard a damaged checkpoint and rebuild it safely.
        await partialFile.delete();
        collected.clear();
        seen.clear();
      }
    }
    var completed = seen.length;
    var total = 0;

    // First fetch metadata for each requested language. Some TCGdex language
    // catalogs may be incomplete or temporarily empty; those are skipped safely.
    final languageCards = <String, List<Map<String, dynamic>>>{};
    for (final language in _languages) {
      onStatus('Kaartcatalogus ophalen: ${language.toUpperCase()}…');
      final uri = Uri.https('api.tcgdex.net', '/v2/$language/cards');
      http.Response response;
      try {
        response = await _client.get(uri).timeout(const Duration(seconds: 45));
      } catch (_) {
        continue;
      }
      if (response.statusCode != 200) continue;
      final decoded = jsonDecode(response.body);
      if (decoded is! List) continue;
      final cards = decoded.whereType<Map<String, dynamic>>()
          .where((card) => card['id'] is String && card['image'] is String)
          .toList();
      languageCards[language] = cards;
      total += cards.length;
    }

    if (total == 0) {
      throw StateError('De kaartcatalogus is niet bereikbaar of bevat geen kaartafbeeldingen.');
    }

    for (final language in _languages) {
      final cards = languageCards[language] ?? <Map<String, dynamic>>[];
      onStatus('Referentieafbeeldingen verwerken: ${language.toUpperCase()}…');
      for (var start = 0; start < cards.length; start += 4) {
        final batch = cards.skip(start).take(4)
            .where((card) => !seen.contains('$language:${card['id']}'))
            .toList();
        if (batch.isEmpty) continue;
        final results = await Future.wait(batch.map((card) async {
          final id = card['id'] as String;
          final imageBase = card['image'] as String;
          final key = '$language:$id';
          if (seen.contains(key)) return null;
          try {
            final imageUri = Uri.parse('${imageBase.replaceAll(RegExp(r'/+$'), '')}/low.webp');
            final response = await _client.get(imageUri).timeout(const Duration(seconds: 20));
            if (response.statusCode != 200) return null;
            final decoded = img.decodeImage(Uint8List.fromList(response.bodyBytes));
            if (decoded == null) return null;
            final hash = CardImageHash.differenceHash(decoded);
            final verticalHash = CardImageHash.verticalDifferenceHash(decoded);
            final glareHash = CardImageHash.glareTolerantHash(decoded);
            final glareVerticalHash = CardImageHash.glareTolerantHash(
              decoded,
              vertical: true,
            );
            if (hash == null || verticalHash == null ||
                glareHash == null || glareVerticalHash == null) return null;
            return <String, dynamic>{
              'id': id,
              'name': card['name'] as String? ?? 'Unknown',
              'language': language,
              'localId': card['localId']?.toString() ?? '',
              'image': imageBase + '/low.webp',
              'hash': hash.toRadixString(16),
              'verticalHash': verticalHash.toRadixString(16),
              'glareHash': glareHash.toRadixString(16),
              'glareVerticalHash': glareVerticalHash.toRadixString(16),
            };
          } catch (_) {
            return null;
          }
        }));
        for (final entry in results) {
          if (entry == null) continue;
          final key = '${entry['language']}:${entry['id']}';
          if (seen.add(key)) collected.add(entry);
        }
        completed += batch.length;
        onProgress((completed / total).clamp(0.0, 1.0));
        // Persist after every small batch so force-closes and network drops
        // lose at most a few cards instead of the entire download.
        if (collected.isNotEmpty) {
          await partialFile.writeAsString(jsonEncode(collected), flush: true);
        }
      }
    }

    if (collected.isEmpty) {
      throw StateError('Er konden geen referentieafbeeldingen worden verwerkt. Probeer het later opnieuw.');
    }
    await partialFile.writeAsString(jsonEncode(collected), flush: true);
    // On some platforms rename does not replace an existing destination.
    // The destination may be an empty/corrupt catalog from an earlier attempt.
    if (await existing.exists()) await existing.delete();
    await partialFile.rename(existing.path);
    _entries = collected;
    _loaded = true;
    onProgress(1);
    onStatus('Klaar: ${collected.length} lokale visuele kaartkenmerken geïndexeerd.');
    return collected.length;
  }

  Future<List<LocalCardMatch>> findMatches(String imagePath, {int limit = 30}) async {
    await load();
    if (_entries.isEmpty) return [];
    final bytes = await File(imagePath).readAsBytes();
    // Try all four card orientations. Reference artwork is upright, but
    // users may photograph or upload a card in landscape or upside down.
    final decoded = img.decodeImage(Uint8List.fromList(bytes));
    if (decoded == null) return [];
    final queryHashes = CardImageHash.forOrientations(decoded);
    final verticalQueryHashes = CardImageHash.forVerticalOrientations(decoded);
    final glareQueryHashes = CardImageHash.forGlareOrientations(decoded);
    final glareVerticalQueryHashes = CardImageHash.forGlareOrientations(
      decoded,
      vertical: true,
    );
    if (queryHashes.isEmpty || verticalQueryHashes.isEmpty ||
        glareQueryHashes.isEmpty || glareVerticalQueryHashes.isEmpty) return [];
    final ranked = <({Map<String, dynamic> entry, int distance})>[];
    for (final entry in _entries) {
      final referenceHash = CardImageHash.parseHash(entry['hash']);
      if (referenceHash == null) continue;
      final distances = queryHashes.map((queryHash) =>
          CardImageHash.hammingDistance(queryHash, referenceHash)).toList();
      final referenceVerticalHash =
          CardImageHash.parseHash(entry['verticalHash']);
      if (referenceVerticalHash != null) {
        distances.addAll(verticalQueryHashes.map((queryHash) =>
            CardImageHash.hammingDistance(queryHash, referenceVerticalHash)));
      }
      final glareHash = CardImageHash.parseHash(entry['glareHash']);
      final glareVerticalHash =
          CardImageHash.parseHash(entry['glareVerticalHash']);
      if (glareHash != null) {
        distances.addAll(glareQueryHashes.map((queryHash) =>
            CardImageHash.hammingDistance(queryHash, glareHash)));
      }
      if (glareVerticalHash != null) {
        distances.addAll(glareVerticalQueryHashes.map((queryHash) =>
            CardImageHash.hammingDistance(queryHash, glareVerticalHash)));
      }
      final distance = distances.reduce((a, b) => a < b ? a : b);
      ranked.add((entry: entry, distance: distance));
    }
    ranked.sort((a, b) => a.distance.compareTo(b.distance));
    return ranked.take(limit).map((candidate) {
      final entry = candidate.entry;
      return LocalCardMatch(
        id: entry['id'] as String,
        name: entry['name'] as String,
        language: entry['language'] as String,
        localId: entry['localId'] as String? ?? '',
        image: entry['image'] as String?,
        distance: candidate.distance,
      );
    }).toList();
  }

  void dispose() => _client.close();
}
