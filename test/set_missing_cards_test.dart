import 'package:flutter_test/flutter_test.dart';
import 'package:cardarena_tcg_collector/set_missing_cards.dart';

void main() {
  group('missing cards in a set', () {
    test('returns only cards not owned in the selected language', () {
      final missing = buildMissingCollectorCards({
        'cards': [
          {'id': 'sv1-1', 'localId': '1', 'name': 'Card One'},
          {'id': 'sv1-2', 'localId': '2', 'name': 'Card Two', 'image': 'https://assets.example/sv1/2'},
          {'id': 'sv1-3', 'localId': '3', 'name': 'Card Three'},
          {'id': 'sv1-3', 'localId': '3', 'name': 'Duplicate'},
        ],
      }, [
        {'id': 'sv1-1', 'language': 'en', 'quantity': 4},
        {'id': 'sv1-2', 'language': 'ja', 'quantity': 1},
      ], language: 'en');

      expect(missing, hasLength(2));
      expect(missing.first.id, 'sv1-2');
      expect(missing.first.image, 'https://assets.example/sv1/2');
      expect(missing.last.name, 'Card Three');
    });

    test('handles invalid set data and malformed card rows', () {
      expect(buildMissingCollectorCards(null, [], language: 'en'), isEmpty);
      final missing = buildMissingCollectorCards({
        'cards': [
          null,
          {'id': '', 'localId': '1', 'name': 'Invalid'},
          {'id': 'sv1-2', 'localId': '2', 'name': 'Missing'},
          {'id': 'sv1-3', 'name': 'No local ID'},
        ],
      }, [], language: 'en');
      expect(missing.map((card) => card.id), ['sv1-2']);
    });
  });
}
