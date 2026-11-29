import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:cardarena_tcg_collector/collection_backup.dart';

void main() {
  group('collection backup', () {
    test('exports a versioned JSON file payload and restores cards', () {
      final json = encodeCollectionBackup([
        {'id': 'sv1-25', 'name': 'Pikachu', 'language': 'en', 'localId': '25', 'quantity': 2},
      ]);
      final decoded = decodeCollectionBackup(json);
      expect(decoded.single['name'], 'Pikachu');
      expect(decoded.single['quantity'], 2);
      expect(jsonDecode(json)['version'], 1);
    });

    test('merges duplicate cards but keeps language editions separate', () {
      final json = jsonEncode({
        'format': collectionBackupFormat,
        'version': collectionBackupVersion,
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
        'cards': [
          {'id': '', 'name': 'Broken', 'language': 'en', 'quantity': 1},
          {'id': 'ok', 'name': 'Eevee', 'language': 'en', 'quantity': 1},
        ],
      });
      expect(decodeCollectionBackup(json).single['name'], 'Eevee');
    });

    test('rejects unknown formats, versions, and empty valid collections', () {
      expect(() => decodeCollectionBackup('{}'), throwsFormatException);
      expect(() => decodeCollectionBackup(jsonEncode({
        'format': collectionBackupFormat,
        'version': 99,
        'cards': [],
      })), throwsFormatException);
      expect(() => decodeCollectionBackup(jsonEncode({
        'format': collectionBackupFormat,
        'version': collectionBackupVersion,
        'cards': [],
      })), throwsFormatException);
    });
  });
}
