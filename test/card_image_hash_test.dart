import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:cardarena_tcg_collector/card_image_hash.dart';

void main() {
  group('CardImageHash', () {
    test('creates hashes for all four supported orientations', () {
      final image = img.Image(width: 240, height: 336);
      for (var y = 0; y < image.height; y++) {
        for (var x = 0; x < image.width; x++) {
          final shade = (x * 3 + y * 5) % 256;
          image.setPixelRgb(x, y, shade, (shade * 2) % 256, 255 - shade);
        }
      }

      final hashes = CardImageHash.forOrientations(image);
      expect(hashes, hasLength(20));
      expect(hashes.every((hash) => hash >= 0 && hash < (1 << 56)), isTrue);
      final verticalHashes = CardImageHash.forVerticalOrientations(image);
      expect(verticalHashes, hasLength(20));
      expect(verticalHashes.every((hash) => hash >= 0 && hash < (1 << 56)), isTrue);
    });

    test('creates glare-tolerant hashes for both gradient directions', () {
      final image = img.Image(width: 240, height: 336);
      for (var y = 0; y < image.height; y++) {
        for (var x = 0; x < image.width; x++) {
          final shade = (x * 3 + y * 5) % 256;
          image.setPixelRgb(x, y, shade, shade, shade);
        }
      }
      final horizontal = CardImageHash.forGlareOrientations(image);
      final vertical = CardImageHash.forGlareOrientations(
        image,
        vertical: true,
      );
      expect(horizontal, hasLength(20));
      expect(vertical, hasLength(20));
      expect(horizontal.every((hash) => hash >= 0 && hash < (1 << 56)), isTrue);
      expect(vertical.every((hash) => hash >= 0 && hash < (1 << 56)), isTrue);
    });

    test('rejects invalid crop scales', () {
      final image = img.Image(width: 240, height: 336);
      expect(CardImageHash.differenceHash(image, cropScale: 0), isNull);
      expect(CardImageHash.differenceHash(image, cropScale: 1.1), isNull);
    });

    test('parses current and legacy catalog hash formats', () {
      expect(CardImageHash.parseHash(123), 123);
      expect(CardImageHash.parseHash('7b'), 123);
      expect(CardImageHash.parseHash('0'), 0);
      expect(CardImageHash.parseHash(-1), isNull);
      expect(CardImageHash.parseHash(1 << 56), isNull);
      expect(CardImageHash.parseHash('not-a-hash'), isNull);
      expect(CardImageHash.parseHash(null), isNull);
    });

    test('calculates bit differences correctly', () {
      expect(CardImageHash.hammingDistance(0, 0), 0);
      expect(CardImageHash.hammingDistance(0, 3), 2);
      expect(CardImageHash.hammingDistance(0xFF, 0x0F), 4);
    });

    test('hashes rotated images without errors', () {
      final image = img.Image(width: 240, height: 336);
      for (var y = 0; y < image.height; y++) {
        for (var x = 0; x < image.width; x++) {
          final shade = (x * 7 + y * 11) % 256;
          image.setPixelRgb(x, y, shade, shade, shade);
        }
      }

      final rotated = img.copyRotate(image, angle: 90);
      expect(CardImageHash.differenceHash(rotated), isA<int>());
      expect(CardImageHash.verticalDifferenceHash(rotated), isA<int>());
      expect(CardImageHash.forOrientations(rotated), hasLength(20));
      expect(CardImageHash.forVerticalOrientations(rotated), hasLength(20));
    });
  });
}
