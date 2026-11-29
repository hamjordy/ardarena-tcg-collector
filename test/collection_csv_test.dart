import 'package:flutter_test/flutter_test.dart';
import 'package:cardarena_tcg_collector/collection_csv.dart';

void main() {
  group('collector CSV export', () {
    test('exports collection and wishlist with stable columns', () {
      final csv = encodeCollectorCsv(
        cards: [
          {'id': 'set-1', 'name': 'Eevee', 'localId': '12', 'language': 'en', 'quantity': 3},
        ],
        wishlist: [
          {'id': 'set-2', 'name': 'Mew', 'localId': '7', 'language': 'ja'},
        ],
      );
      expect(csv.startsWith('\uFEFF'), isTrue);
      final rows = csv.substring(1).split('\r\n');
      expect(rows, hasLength(3));
      expect(rows.first, '"Type","Kaartnaam","Kaart-ID","Kaartnummer","Taal","Aantal","Cardmarket prijs","Cardmarket totaal"');
      expect(rows[1], '"Collectie","Eevee","set-1","12","en","3","",""');
      expect(rows[2], '"Verlanglijst","Mew","set-2","7","ja","1","",""');
    });

    test('exports Cardmarket unit and quantity values for collection cards', () {
      final csv = encodeCollectorCsv(
        cards: [
          {'id': 'set-1', 'name': 'Eevee', 'localId': '12', 'language': 'en', 'quantity': 3},
        ],
        cardmarketPrices: {'en:set-1': 2.5},
      );
      expect(csv.substring(1).split('\\r\\n')[1],
        '"Collectie","Eevee","set-1","12","en","3","2.5","7.5"');
    });

    test('escapes quotes and commas in card names', () {
      final csv = encodeCollectorCsv(cards: [
        {'id': 'id', 'name': 'A, "Rare" Card', 'language': 'en'},
      ]);
      expect(csv, contains('"A, ""Rare"" Card"'));
    });

    test('neutralizes spreadsheet formulas in text fields', () {
      final csv = encodeCollectorCsv(cards: [
        {'id': 'id', 'name': '=IMPORTDATA("example")', 'language': 'en'},
      ]);
      expect(csv, contains("'=IMPORTDATA("));
    });

    test('exports a valid header when both lists are empty', () {
      expect(encodeCollectorCsv(cards: []),
        '\uFEFF"Type","Kaartnaam","Kaart-ID","Kaartnummer","Taal","Aantal","Cardmarket prijs","Cardmarket totaal"');
    });
  });
}
