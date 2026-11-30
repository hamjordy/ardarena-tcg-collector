import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:cardarena_tcg_collector/collector_screen.dart';

void main() {
  group('cropCardImageForOcr', () {
    test('centers a card-shaped crop and enlarges it for OCR', () {
      final source = img.Image(width: 800, height: 1200);
      final cropped = cropCardImageForOcr(source);

      expect(cropped.width, 1200);
      expect(cropped.height, closeTo(1200 / 0.714, 2));
      expect(cropped.width / cropped.height, closeTo(0.714, 0.001));
    });

    test('keeps OCR output dimensions within safe limits', () {
      final source = img.Image(width: 400, height: 800);
      final cropped = cropCardImageForOcr(source, targetWidth: 100);

      expect(cropped.width, 320);
      expect(cropped.height, greaterThan(cropped.width));
    });
  });

  group('cropCardTitleForOcr', () {
    test('isolates and enlarges the card title area for OCR', () {
      final source = img.Image(width: 800, height: 1200);
      final cropped = cropCardTitleForOcr(source);

      expect(cropped.width, 1600);
      expect(cropped.height, greaterThan(400));
      expect(cropped.height, lessThan(900));
    });

    test('keeps title OCR image dimensions within safe limits', () {
      final source = img.Image(width: 400, height: 800);
      final cropped = cropCardTitleForOcr(source, targetWidth: 100);

      expect(cropped.width, 320);
      expect(cropped.height, greaterThan(100));
      expect(cropped.height, lessThan(300));
    });
  });

  group('extractCardSearchCandidates', () {
    test('keeps likely card titles and filters card metadata and rules text', () {
      final candidates = extractCardSearchCandidates('''
Pikachu
HP 70
Basic
Thunder Shock!
Mew ex
Illustrator
''');

      expect(candidates, contains('Pikachu'));
      expect(candidates, contains('Mew ex'));
      expect(candidates, isNot(contains('HP 70')));
      expect(candidates, isNot(contains('Basic')));
      expect(candidates, isNot(contains('Thunder Shock!')));
      expect(candidates, isNot(contains('Illustrator')));
    });

    test('supports Japanese, Korean, and Chinese card names', () {
      final candidates = extractCardSearchCandidates(
        'ピカチュウ\n피카츄\n皮卡丘',
      );

      expect(candidates, containsAll(['ピカチュウ', '피카츄', '皮卡丘']));
    });

    test('removes duplicate candidates without changing their order', () {
      expect(
        extractCardSearchCandidates('Pikachu\nPikachu\nCharizard'),
        ['Pikachu', 'Charizard'],
      );
    });
  });

  group('isConfidentScannerMatch', () {
    test('does not stop live scanning for a partial OCR match', () {
      expect(isConfidentScannerMatch(70), isFalse);
      expect(isConfidentScannerMatch(80), isFalse);
    });

    test('stops live scanning for a highly confident title match', () {
      expect(isConfidentScannerMatch(90), isTrue);
      expect(isConfidentScannerMatch(100), isTrue);
    });
  });

  group('scoreCardNameMatch', () {
    test('ranks exact OCR title matches highest', () {
      expect(scoreCardNameMatch('Charizard ex', ['Charizard ex']), 100);
    });

    test('does not give tiny OCR fragments a strong match', () {
      expect(scoreCardNameMatch('Charizard ex', ['Ch']), 0);
    });

    test('gives a useful partial score to a substantial title fragment', () {
      expect(scoreCardNameMatch('Charizard ex', ['Charizard']), greaterThan(0));
    });

    test('accepts a near-exact card title with one OCR character missing', () {
      final score = scoreCardNameMatch('Charizard ex', ['Charizrd ex']);
      expect(score, greaterThanOrEqualTo(90));
      expect(isConfidentScannerMatch(score), isTrue);
    });

    test('does not match a two-letter suffix inside an unrelated word', () {
      expect(scoreCardNameMatch('Charizard ex', ['Next']), 0);
    });
  });

  group('filterCollectorCards', () {
    final cards = [
      CollectorCard(id: 'sv1-25', name: 'Pikachu', language: 'en', localId: '25', image: null, quantity: 2),
      CollectorCard(id: 'sv2-10', name: 'Charizard ex', language: 'en', localId: '10', image: null),
      CollectorCard(id: 'sv1-25', name: 'ピカチュウ', language: 'ja', localId: '25', image: null),
    ];

    test('matches card names, ids, local numbers, and languages', () {
      expect(filterCollectorCards(cards, 'charizard').single.name, 'Charizard ex');
      expect(filterCollectorCards(cards, 'sv1-25'), hasLength(2));
      expect(filterCollectorCards(cards, '10').single.name, 'Charizard ex');
      expect(filterCollectorCards(cards, 'ja').single.name, 'ピカチュウ');
    });

    test('returns all cards for an empty query and none for no match', () {
      expect(filterCollectorCards(cards, ' '), hasLength(3));
      expect(filterCollectorCards(cards, 'missing'), isEmpty);
    });
  });

  group('sortCollectorCards', () {
    final cards = [
      CollectorCard(id: '1', name: 'Pikachu', language: 'en', localId: '1', image: null, quantity: 2),
      CollectorCard(id: '2', name: 'Charizard', language: 'en', localId: '2', image: null, quantity: 5),
      CollectorCard(id: '3', name: 'Bulbasaur', language: 'en', localId: '3', image: null, quantity: 1),
    ];

    test('keeps newest-first order by default', () {
      expect(sortCollectorCards(cards, 'recent').map((card) => card.name),
          ['Pikachu', 'Charizard', 'Bulbasaur']);
    });

    test('sorts names alphabetically without mutating the source list', () {
      final sorted = sortCollectorCards(cards, 'name');
      expect(sorted.map((card) => card.name),
          ['Bulbasaur', 'Charizard', 'Pikachu']);
      expect(cards.first.name, 'Pikachu');
    });

    test('sorts by quantity descending', () {
      expect(sortCollectorCards(cards, 'quantity').map((card) => card.quantity),
          [5, 2, 1]);
    });
  });

  group('restoreCollectorCards', () {
    test('merges duplicate saved card entries and keeps first-seen order', () {
      final restored = restoreCollectorCards([
        '{"id":"swsh1-1","name":"Pikachu","language":"en","localId":"1","image":null,"quantity":2}',
        '{"id":"swsh1-2","name":"Eevee","language":"en","localId":"2","image":null,"quantity":1}',
        '{"id":"swsh1-1","name":"Pikachu","language":"en","localId":"1","image":null,"quantity":3}',
      ]);

      expect(restored, hasLength(2));
      expect(restored.map((card) => card.name), ['Pikachu', 'Eevee']);
      expect(restored.first.quantity, 5);
    });

    test('skips damaged and invalid entries without losing valid cards', () {
      final restored = restoreCollectorCards([
        'not valid json',
        '{"id":"","name":"Empty","language":"en","quantity":1}',
        '{"id":"bad-quantity","name":"Bad","language":"en","quantity":0}',
        '{"id":"good-1","name":"Bulbasaur","language":"en","quantity":1}',
      ]);

      expect(restored, hasLength(1));
      expect(restored.single.name, 'Bulbasaur');
    });

    test('keeps the same card id separate across languages', () {
      final restored = restoreCollectorCards([
        '{"id":"set-1","name":"Pikachu","language":"en","quantity":1}',
        '{"id":"set-1","name":"ピカチュウ","language":"ja","quantity":2}',
      ]);

      expect(restored, hasLength(2));
      expect(restored.map((card) => card.quantity), [1, 2]);
    });
  });

}
