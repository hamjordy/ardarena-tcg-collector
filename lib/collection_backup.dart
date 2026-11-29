import 'dart:convert';

const collectionBackupFormat = 'cardarena-collector-backup';
const collectionBackupVersion = 2;

class CollectorBackupData {
  const CollectorBackupData({required this.cards, required this.wishlist});
  final List<Map<String, dynamic>> cards;
  final List<Map<String, dynamic>> wishlist;
}

String encodeCollectionBackup(
  List<Map<String, dynamic>> cards, {
  List<Map<String, dynamic>> wishlist = const [],
}) {
  return const JsonEncoder.withIndent('  ').convert({
    'format': collectionBackupFormat,
    'version': collectionBackupVersion,
    'exportedAt': DateTime.now().toUtc().toIso8601String(),
    'cards': cards,
    'wishlist': wishlist,
  });
}

/// Validates and restores a backup. Version 1 remains supported for older backups.
CollectorBackupData decodeCollectionBackupData(String source) {
  final decoded = jsonDecode(source);
  if (decoded is! Map<String, dynamic> ||
      decoded['format'] != collectionBackupFormat ||
      (decoded['version'] != 1 && decoded['version'] != collectionBackupVersion) ||
      decoded['cards'] is! List ||
      (decoded['version'] == collectionBackupVersion && decoded['wishlist'] is! List)) {
    throw const FormatException('Dit is geen geldige CardArena-back-up.');
  }

  List<Map<String, dynamic>> restoreRows(Object? rawRows) {
    final restored = <Map<String, dynamic>>[];
    final positions = <String, int>{};
    if (rawRows is! List) return restored;
    for (final raw in rawRows) {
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
    return restored;
  }

  final cards = restoreRows(decoded['cards']);
  final wishlist = restoreRows(decoded['version'] == 1 ? const [] : decoded['wishlist']);
  if (cards.isEmpty && wishlist.isEmpty) {
    throw const FormatException('De back-up bevat geen geldige collectie- of verlanglijstkaarten.');
  }
  for (final card in wishlist) {
    card['quantity'] = 1;
  }
  final collectionKeys = cards.map((card) => '${card['language']}:${card['id']}').toSet();
  wishlist.removeWhere((card) => collectionKeys.contains('${card['language']}:${card['id']}'));
  return CollectorBackupData(cards: cards, wishlist: wishlist);
}

List<Map<String, dynamic>> decodeCollectionBackup(String source) =>
    decodeCollectionBackupData(source).cards;


/// Keeps a card out of the wishlist once it is already in the collection.
/// Card identity includes language because localized editions are distinct.
List<Map<String, dynamic>> filterWishlistAgainstCollection(
  List<Map<String, dynamic>> collection,
  List<Map<String, dynamic>> wishlist,
) {
  final ownedKeys = collection
      .map((card) => '${card['language']}:${card['id']}')
      .toSet();
  final seen = <String>{};
  return wishlist.where((card) {
    final key = '${card['language']}:${card['id']}';
    if (ownedKeys.contains(key) || !seen.add(key)) return false;
    card['quantity'] = 1;
    return true;
  }).toList();
}
