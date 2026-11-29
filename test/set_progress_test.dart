import 'package:flutter_test/flutter_test.dart';
import 'package:cardarena_tcg_collector/set_progress.dart';

void main() {
  group('collector set progress', () {
    final sets = [
      {'id': 'sv1', 'name': 'Scarlet & Violet', 'cardCount': {'total': 198}},
      {'id': 'swsh1', 'name': 'Sword & Shield', 'cardCount': {'total': 202}},
      {'id': 'bad', 'name': 'Bad set', 'cardCount': {'total': 'unknown'}},
      {'id': 'sv1', 'name': 'Duplicate set', 'cardCount': {'total': 999}},
    ];

    test('counts owned unique cards and computes missing percentage', () {
      final progress = buildCollectorSetProgress(sets, [
        {'id': 'sv1-25', 'language': 'en'},
        {'id': 'sv1-25', 'language': 'en'},
        {'id': 'sv1-26', 'language': 'en'},
        {'id': 'sv1-27', 'language': 'ja'},
        {'id': 'swsh1-1', 'language': 'en'},
      ], language: 'en');

      expect(progress, hasLength(2));
      expect(progress.first.ownedCards, 2);
      expect(progress.first.missingCards, 196);
      expect(progress.first.completionPercent, 1);
      expect(progress.last.ownedCards, 1);
    });

    test('handles empty collection and malformed set rows', () {
      final progress = buildCollectorSetProgress([
        null,
        {'id': 'empty', 'name': 'Empty set', 'cardCount': {'total': 10}},
        {'id': '', 'name': 'Invalid', 'cardCount': {'total': 5}},
      ], [], language: 'en');

      expect(progress, hasLength(1));
      expect(progress.single.ownedCards, 0);
      expect(progress.single.missingCards, 10);
      expect(progress.single.progress, 0);
    });
  });
}
