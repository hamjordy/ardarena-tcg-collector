import 'package:flutter_test/flutter_test.dart';
import 'package:cardarena_tcg_collector/collection_statistics.dart';

void main() {
  group('collector statistics', () {
    test('counts unique cards, copies, sets and languages', () {
      final stats = buildCollectorStatistics([
        {'id': 'sv1-25', 'language': 'en', 'quantity': 3},
        {'id': 'sv1-26', 'language': 'en', 'quantity': 1},
        {'id': 'sv2-10', 'language': 'ja', 'quantity': 2},
        {'id': 'sv1-25', 'language': 'en', 'quantity': 9},
      ]);

      expect(stats.uniqueCards, 3);
      expect(stats.totalCopies, 6);
      expect(stats.setCount, 2);
      expect(stats.languageCount, 2);
    });

    test('ignores malformed rows and handles missing quantities', () {
      final stats = buildCollectorStatistics([
        {'id': 'sv1-1', 'language': 'en'},
        {'id': '', 'language': 'en', 'quantity': 5},
        {'id': 'sv2-1', 'language': '', 'quantity': 2},
        {'id': 'bad'},
      ]);

      expect(stats.uniqueCards, 1);
      expect(stats.totalCopies, 1);
      expect(stats.setCount, 1);
      expect(stats.languageCount, 1);
    });
  });
}
