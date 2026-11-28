import 'package:image/image.dart' as img;

/// Perceptual hashes used by CardArena's offline card-image matcher.
class CardImageHash {
  CardImageHash._();

  /// Creates hashes for all four orientations at several center-crop scales.
  /// This helps when a camera photo includes space around the physical card.
  static List<int> forOrientations(img.Image decoded) {
    final hashes = <int>[];
    for (final angle in [0, 90, 180, 270]) {
      for (final cropScale in [1.0, 0.94, 0.88, 0.76, 0.64]) {
        final hash = differenceHash(
          decoded,
          angle: angle,
          cropScale: cropScale,
        );
        if (hash != null) hashes.add(hash);
      }
    }
    return hashes;
  }

  static int? differenceHash(
    img.Image decoded, {
    int angle = 0,
    double cropScale = 1.0,
    bool vertical = false,
    bool medianFilter = false,
  }) {
    final oriented =
        angle == 0 ? decoded : img.copyRotate(decoded, angle: angle);

    if (cropScale <= 0 || cropScale > 1) return null;

    // Center-crop to the approximate trading-card aspect ratio.
    const targetRatio = 0.714;
    final ratio = oriented.width / oriented.height;
    late img.Image crop;
    if (ratio > targetRatio) {
      final width =
          (oriented.height * targetRatio).round().clamp(1, oriented.width);
      crop = img.copyCrop(
        oriented,
        x: (oriented.width - width) ~/ 2,
        y: 0,
        width: width,
        height: oriented.height,
      );
    } else {
      final height =
          (oriented.width / targetRatio).round().clamp(1, oriented.height);
      crop = img.copyCrop(
        oriented,
        x: 0,
        y: (oriented.height - height) ~/ 2,
        width: oriented.width,
        height: height,
      );
    }

    // Compare a few centered zoom levels so the card can still match when
    // the camera frame contains a border, tabletop, or extra background.
    if (cropScale < 1) {
      final width = (crop.width * cropScale).round().clamp(1, crop.width);
      final height = (crop.height * cropScale).round().clamp(1, crop.height);
      crop = img.copyCrop(
        crop,
        x: (crop.width - width) ~/ 2,
        y: (crop.height - height) ~/ 2,
        width: width,
        height: height,
      );
    }

    final small = img.copyResize(
      crop,
      width: 8,
      height: 8,
      interpolation: img.Interpolation.average,
    );
    final gray = List<double>.generate(64, (index) {
      final pixel = small.getPixel(index % 8, index ~/ 8);
      return 0.299 * pixel.r + 0.587 * pixel.g + 0.114 * pixel.b;
    });

    if (medianFilter) {
      final filtered = List<double>.of(gray);
      for (var y = 1; y < 7; y++) {
        for (var x = 1; x < 7; x++) {
          final neighbors = <double>[];
          for (var dy = -1; dy <= 1; dy++) {
            for (var dx = -1; dx <= 1; dx++) {
              neighbors.add(gray[(y + dy) * 8 + x + dx]);
            }
          }
          neighbors.sort();
          filtered[y * 8 + x] = neighbors[4];
        }
      }
      gray.setAll(0, filtered);
    }

    var hash = 0;
    var bit = 0;
    if (vertical) {
      for (var y = 0; y < 7; y++) {
        for (var x = 0; x < 8; x++) {
          if (gray[y * 8 + x] > gray[(y + 1) * 8 + x]) {
            hash |= 1 << bit;
          }
          bit++;
        }
      }
    } else {
      for (var y = 0; y < 8; y++) {
        for (var x = 0; x < 7; x++) {
          if (gray[y * 8 + x] > gray[y * 8 + x + 1]) {
            hash |= 1 << bit;
          }
          bit++;
        }
      }
    }
    return hash;
  }

  /// Creates a complementary vertical-gradient hash for the same crop.
  /// Comparing both axes reduces dependence on one direction of image detail.
  static int? verticalDifferenceHash(
    img.Image decoded, {
    int angle = 0,
    double cropScale = 1.0,
  }) => differenceHash(
        decoded,
        angle: angle,
        cropScale: cropScale,
        vertical: true,
      );

  static List<int> forVerticalOrientations(img.Image decoded) {
    final hashes = <int>[];
    for (final angle in [0, 90, 180, 270]) {
      for (final cropScale in [1.0, 0.94, 0.88, 0.76, 0.64]) {
        final hash = verticalDifferenceHash(
          decoded,
          angle: angle,
          cropScale: cropScale,
        );
        if (hash != null) hashes.add(hash);
      }
    }
    return hashes;
  }

  /// Hashes after a small median filter, which suppresses isolated bright
  /// reflections while retaining the original unfiltered hash as a fallback.
  static int? glareTolerantHash(
    img.Image decoded, {
    int angle = 0,
    double cropScale = 1.0,
    bool vertical = false,
  }) => differenceHash(
        decoded,
        angle: angle,
        cropScale: cropScale,
        vertical: vertical,
        medianFilter: true,
      );

  static List<int> forGlareOrientations(
    img.Image decoded, {
    bool vertical = false,
  }) {
    final hashes = <int>[];
    for (final angle in [0, 90, 180, 270]) {
      for (final cropScale in [1.0, 0.94, 0.88, 0.76, 0.64]) {
        final hash = glareTolerantHash(
          decoded,
          angle: angle,
          cropScale: cropScale,
          vertical: vertical,
        );
        if (hash != null) hashes.add(hash);
      }
    }
    return hashes;
  }

  /// Reads hashes from both the current hexadecimal format and older
  /// catalogs that stored the value as a JSON integer.
  static int? parseHash(Object? value) {
    final parsed = switch (value) {
      int number => number,
      String text => int.tryParse(text, radix: 16),
      _ => null,
    };
    if (parsed == null || parsed < 0 || parsed >= (1 << 56)) return null;
    return parsed;
  }

  static int hammingDistance(int a, int b) {
    var value = a ^ b;
    var count = 0;
    while (value != 0) {
      value &= value - 1;
      count++;
    }
    return count;
  }
}
