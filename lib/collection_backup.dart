import 'dart:convert';

const collectionBackupFormat = 'cardarena-collector-backup';
const collectionBackupVersion = 1;

/// Encodes a portable, versioned JSON backup of a card collection.
String encodeCollectionBackup(List<Map<String, dynamic>> cards) {
  return const JsonEncoder.withIndent('  ').convert({
    'format': collectionBackupFormat,
    'version': collectionBackupVersion,
    'exportedAt': DateTime.now().toUtc().toIso8601String(),
    'cards': cards,
  });
}

/// Validates a backup and merges duplicate language/card-id entries.
/// Unknown formats and versions are rejected instead of silently importing data.
List<Map<String, dynamic>> decodeCollectionBackup(String source) {
  final decoded = jsonDecode(source);
  if (decoded is! Map<String, dynamic> ||
      decoded['format'] != collectionBackupFormat ||
      decoded['version'] != collectionBackupVersion ||
      decoded['cards'] is! List) {
    throw const FormatException('Dit is geen geldige CardArena-back-up.');
  }

  final restored = <Map<String, dynamic>>[];
  final positions = <String, int>{};
  for (final raw in decoded['cards'] as List) {
    if (raw is! Map) continue;
    final card = Map<String, dynamic>.from(raw);
    final id = card['id'];
    final name = card['name'];
    final language = card['language'];
    final quantity = card['quantity'] ?? 1;
    if (id is! String || id.trim().isEmpty ||
        name is! String || name.trim().isEmpty ||
        language is! String || language.trim().isEmpty ||
        quantity is! int || quantity < 1) {
      continue;
    }
    card['localId'] = card['localId'] is String ? card['localId'] : '';
    card['image'] = card['image'] is String ? card['image'] : null;
    card['quantity'] = quantity;
    final key = '$language:$id';
    final existingIndex = positions[key];
    if (existingIndex == null) {
      positions[key] = restored.length;
      restored.add(card);
    } else {
      final existing = restored[existingIndex];
      existing['quantity'] = (existing['quantity'] as int) + quantity;
    }
  }
  if (restored.isEmpty) {
    throw const FormatException('De back-up bevat geen geldige kaarten.');
  }
  return restored;
}
