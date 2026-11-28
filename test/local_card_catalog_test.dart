import 'package:flutter_test/flutter_test.dart';
import 'package:cardarena_tcg_collector/local_card_catalog.dart';

LocalCardMatch _match(String id, int distance, {String language = 'en'}) =>
    LocalCardMatch(
      id: id,
      name: id,
      language: language,
      localId: '1',
      image: null,
      distance: distance,
    );

void main() {
  group('restoreVisualCatalogEntries', () {
    test('keeps valid entries and skips damaged or incomplete records', () {
      final restored = restoreVisualCatalogEntries([
        {
          'id': 'set-1',
          'name': 'Pikachu',
          'language': 'en',
          'localId': '1',
          'image': 'https://example.test/pikachu.webp',
          'hash': '0123456789abcd',
        },
        'not a map',
        {
          'id': '',
          'name': 'Empty',
          'language': 'en',
          'hash': '0123456789abcd',
        },
        {
          'id': 'bad-hash',
          'name': 'Bad Hash',
          'language': 'en',
          'hash': 'not-hex',
        },
        {
          'id': 'missing-name',
          'language': 'en',
          'hash': '0123456789abcd',
        },
      ]);

      expect(restored, hasLength(1));
      expect(restored.single['name'], 'Pikachu');
      expect(restored.single['hash'], '123456789abcd');
      expect(hasGlareTolerantHashes(restored.single), isFalse);
    });

    test('restores valid glare hashes and drops invalid optional hashes', () {
      final restored = restoreVisualCatalogEntries([
        {
          'id': 'glare-1',
          'name': 'Eevee',
          'language': 'en',
          'hash': '1',
          'glareHash': '2a',
          'glareVerticalHash': '2b',
        },
        {
          'id': 'glare-2',
          'name': 'Vaporeon',
          'language': 'en',
          'hash': '2',
          'glareHash': 'invalid',
          'glareVerticalHash': '3',
        },
      ]);

      expect(hasGlareTolerantHashes(restored[0]), isTrue);
      expect(restored[0]['glareHash'], '2a');
      expect(hasGlareTolerantHashes(restored[1]), isFalse);
      expect(restored[1].containsKey('glareHash'), isFalse);
      expect(restored[1]['glareVerticalHash'], '3');
    });

    test('deduplicates by language and card id but keeps translations separate', () {
      final restored = restoreVisualCatalogEntries([
        {
          'id': 'set-1',
          'name': 'Pikachu',
          'language': 'en',
          'hash': '1',
        },
        {
          'id': 'set-1',
          'name': 'Pikachu duplicate',
          'language': 'en',
          'hash': '2',
        },
        {
          'id': 'set-1',
          'name': 'ピカチュウ',
          'language': 'ja',
          'hash': '3',
        },
      ]);

      expect(restored, hasLength(2));
      expect(restored.map((entry) => entry['language']), ['en', 'ja']);
      expect(restored.first['name'], 'Pikachu');
    });

    test('accepts legacy integer hashes and fills optional fields', () {
      final restored = restoreVisualCatalogEntries([
        {
          'id': 'legacy-1',
          'name': 'Eevee',
          'language': 'en',
          'hash': 42,
        },
      ]);

      expect(restored, hasLength(1));
      expect(restored.single['hash'], '2a');
      expect(restored.single['localId'], '');
      expect(restored.single['image'], isNull);
    });
  });

  group('isConfidentVisualMatch', () {
    test('accepts a close match with a clear lead', () {
      expect(isConfidentVisualMatch([_match('card-a', 8), _match('card-b', 13)]), isTrue);
    });

    test('rejects close competing cards with nearly equal scores', () {
      expect(isConfidentVisualMatch([_match('card-a', 8), _match('card-b', 9)]), isFalse);
    });

    test('does not treat translated entries of the same card as competitors', () {
      expect(isConfidentVisualMatch([
        _match('card-a', 8),
        _match('card-a', 9, language: 'ja'),
      ]), isTrue);
    });

    test('rejects weak matches and empty results', () {
      expect(isConfidentVisualMatch([_match('card-a', 15)]), isFalse);
      expect(isConfidentVisualMatch([]), isFalse);
    });
  });
}
