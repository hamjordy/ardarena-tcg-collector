import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:cardarena_tcg_collector/collection_backup.dart';

void main() {
  group('collection backup', () {

    test('removes owned and duplicate cards from the wishlist', () {
      final collection = [
        {'id': 'same', 'name': 'Eevee', 'language': 'en', 'quantity': 2},
        {'id': 'same', 'name': 'Eevee', 'language': 'ja', 'quantity': 1},
      ];
      final wishlist = [
        {'id': 'same', 'name': 'Eevee', 'language': 'en', 'quantity': 1},
        {'id': 'wish', 'name': 'Mew', 'language': 'en', 'quantity': 3},
        {'id': 'wish', 'name': 'Mew', 'language': 'en', 'quantity': 1},
        {'id': 'same', 'name': 'Eevee', 'language': 'ja', 'quantity': 1},
      ];

      final filtered = filterWishlistAgainstCollection(collection, wishlist);
      expect(filtered, hasLength(1));
      expect(filtered.single['id'], 'wish');
      expect(filtered.single['quantity'], 1);
    });

    test('exports and restores wishlist alongside collection', () {
      final json = encodeCollectionBackup(
        [{'id': 'set-1', 'name': 'Eevee', 'language': 'en', 'quantity': 2}],
        wishlist: [
          {'id': 'set-2', 'name': 'Mew', 'language': 'en', 'quantity': 1},
          {'id': 'set-1', 'name': 'Eevee', 'language': 'en', 'quantity': 1},
        ],
      );
      final backup = decodeCollectionBackupData(json);
      expect(backup.cards.single['name'], 'Eevee');
      expect(backup.wishlist.single['name'], 'Mew');
      expect(backup.wishlist.single['quantity'], 1);
    });

    test('imports a wishlist-only version 2 backup', () {
      final json = encodeCollectionBackup(
        const [],
        wishlist: [
          {'id': 'wish-1', 'name': 'Mew', 'language': 'en', 'quantity': 1},
        ],
      );
      final backup = decodeCollectionBackupData(json);
      expect(backup.cards, isEmpty);
      expect(backup.wishlist.single['name'], 'Mew');
    });

    test('continues to import legacy version 1 backups without a wishlist', () {
      final legacy = jsonEncode({
        'format': collectionBackupFormat,
        'version': 1,
        'cards': [
          {'id': 'old-1', 'name': 'Pikachu', 'language': 'en', 'quantity': 1},
        ],
      });
      final backup = decodeCollectionBackupData(legacy);
      expect(backup.cards.single['name'], 'Pikachu');
      expect(backup.wishlist, isEmpty);
    });

    test('exports a versioned JSON file payload and restores cards', () {
      final json = encodeCollectionBackup([
        {'id': 'sv1-25', 'name': 'Pikachu', 'language': 'en', 'localId': '25', 'quantity': 2},
      ]);
      final decoded = decodeCollectionBackup(json);
      expect(decoded.single['name'], 'Pikachu');
      expect(decoded.single['quantity'], 2);
      expect(jsonDecode(json)['version'], collectionBackupVersion);
    });

    test('merges duplicate cards but keeps language editions separate', () {
      final json = jsonEncode({
        'format': collectionBackupFormat,
        'version': collectionBackupVersion,
        'wishlist': [],
        'cards': [
          {'id': 'set-1', 'name': 'Pikachu', 'language': 'en', 'quantity': 2},
          {'id': 'set-1', 'name': 'Pikachu', 'language': 'en', 'quantity': 3},
          {'id': 'set-1', 'name': 'ピカチュウ', 'language': 'ja', 'quantity': 1},
        ],
      });
      final cards = decodeCollectionBackup(json);
      expect(cards, hasLength(2));
      expect(cards.first['quantity'], 5);
      expect(cards.last['language'], 'ja');
    });

    test('skips damaged rows when valid cards remain', () {
      final json = jsonEncode({
        'format': collectionBackupFormat,
        'version': collectionBackupVersion,
        'wishlist': [],
        'cards': [
          {'id': '', 'name': 'Broken', 'language': 'en', 'quantity': 1},
          {'id': 'ok', 'name': 'Eevee', 'language': 'en', 'quantity': 1},
        ],
      });
      expect(decodeCollectionBackup(json).single['name'], 'Eevee');
    });

    test('rejects unknown formats, versions, and backups with no valid rows', () {
      expect(() => decodeCollectionBackup('{}'), throwsFormatException);
      expect(() => decodeCollectionBackup(jsonEncode({
        'format': collectionBackupFormat,
        'version': 99,
        'cards': [],
      })), throwsFormatException);
      expect(() => decodeCollectionBackup(jsonEncode({
        'format': collectionBackupFormat,
        'version': collectionBackupVersion,
        'wishlist': [],
        'cards': [],
      })), throwsFormatException);
    });
  });
}
