import 'dart:math';
import 'package:image/image.dart' as img;
class ImageProcessor {
  static img.Image applyCameraFilter(img.Image image, String cameraId) {
    final filterParams = _getFilterParams(cameraId);
    image = img.adjustColor(
      image,
      saturation: filterParams['saturation']!,
      contrast: filterParams['contrast']!,
      brightness: filterParams['brightness']!,
    );
    return image;
  }
  static img.Image applyLightLeak(img.Image image) {
    final random = Random();
    final leakType = random.nextInt(5) + 1;
    final intensity = random.nextDouble() * 0.3 + 0.15;
    final leak = img.Image(width: image.width, height: image.height);
    switch (leakType) {
      case 1:
        _applyCornerLeak(leak, 0, 0, img.ColorRgb8(255, 150, 100), intensity);
        break;
      case 2:
        _applyCornerLeak(leak, leak.width, leak.height, img.ColorRgb8(180, 100, 200), intensity);
        break;
      case 3:
        _applyCenterGlow(leak, img.ColorRgb8(255, 200, 150), intensity);
        break;
      case 4:
        _applyEdgeLeak(leak, img.ColorRgb8(255, 180, 120), intensity);
        break;
      case 5:
        _applyRandomSpots(leak, intensity);
        break;
    }
    return _blendImages(image, leak, intensity);
  }
  static img.Image cropToRatio(img.Image image, String ratio) {
    int targetWidth, targetHeight;
    switch (ratio) {
      case 'mini':
        targetWidth = image.width;
        targetHeight = (image.width * 1.5).toInt();
        break;
      case 'wide':
        targetWidth = image.width;
        targetHeight = (image.width * 9 / 16).toInt();
        break;
      case 'square':
        final size = min(image.width, image.height);
        targetWidth = size;
        targetHeight = size;
        break;
      case 'circle':
        final size = min(image.width, image.height);
        targetWidth = size;
        targetHeight = size;
        break;
      default:
        return image;
    }
    final x = (image.width - targetWidth) ~/ 2;
    final y = (image.height - targetHeight) ~/ 2;
    return img.copyCrop(
      image,
      x: x,
      y: y,
      width: targetWidth,
      height: targetHeight,
    );
  }
  static Future<img.Image> addPaperFrame(img.Image photo, String framePath) async {
    const borderSize = 20;
    final bottomBorderSize = 60;
    final framed = img.Image(
      width: photo.width + borderSize * 2,
      height: photo.height + borderSize + bottomBorderSize,
    );
    img.fill(framed, color: img.ColorRgb8(255, 255, 255));
    img.compositeImage(framed, photo, dstX: borderSize, dstY: borderSize);
    return framed;
  }
  static Map<String, double> _getFilterParams(String cameraId) {
    final params = {
      'c1': {
        'saturation': 0.75,
        'contrast': 1.05,
        'brightness': 0.95
      },
      'c2': {
        'saturation': 1.0,
        'contrast': 1.0,
        'brightness': 1.0
      },
      'c3': {
        'saturation': 1.15,
        'contrast': 0.95,
        'brightness': 1.08
      },
      'c4': {
        'saturation': 1.25,
        'contrast': 1.1,
        'brightness': 1.12
      },
      'lc1': {
        'saturation': 1.0,
        'contrast': 1.3,
        'brightness': 1.0
      },
      'lc2': {
        'saturation': 0.85,
        'contrast': 0.85,
        'brightness': 1.05
      },
      'se1': {
        'saturation': 1.1,
        'contrast': 0.95,
        'brightness': 0.92
      },
      'se2': {
        'saturation': 0.8,
        'contrast': 0.9,
        'brightness': 0.88
      },
      'fp1': {
        'saturation': 1.4,
        'contrast': 1.15,
        'brightness': 1.05
      },
      'fp2': {
        'saturation': 1.2,
        'contrast': 1.2,
        'brightness': 0.95
      },
      'bw1': {
        'saturation': 0.0,
        'contrast': 1.1,
        'brightness': 1.0
      },
      'bw2': {
        'saturation': 0.0,
        'contrast': 1.4,
        'brightness': 1.0
      },
    };
    return params[cameraId] ??
        {'saturation': 1.0, 'contrast': 1.0, 'brightness': 1.0};
  }
  static void _applyCornerLeak(img.Image leak, int centerX, int centerY, img.Color color, double intensity) {
    final maxDist = sqrt(leak.width * leak.width + leak.height * leak.height);
    for (var y = 0; y < leak.height; y++) {
      for (var x = 0; x < leak.width; x++) {
        final dist = sqrt(pow(x - centerX, 2) + pow(y - centerY, 2));
        final alpha = (1 - dist / maxDist) * intensity;
        if (alpha > 0) {
          leak.setPixel(x, y, _colorWithAlpha(color, alpha));
        }
      }
    }
  }
  static void _applyCenterGlow(img.Image leak, img.Color color, double intensity) {
    final centerX = leak.width ~/ 2;
    final centerY = leak.height ~/ 2;
    final maxDist = min(leak.width, leak.height) / 2;
    for (var y = 0; y < leak.height; y++) {
      for (var x = 0; x < leak.width; x++) {
        final dist = sqrt(pow(x - centerX, 2) + pow(y - centerY, 2));
        final alpha = max(0, (1 - dist / maxDist)) * intensity * 0.5;
        if (alpha > 0) {
          leak.setPixel(x, y, _colorWithAlpha(color, alpha));
        }
      }
    }
  }
  static void _applyEdgeLeak(img.Image leak, img.Color color, double intensity) {
    for (var y = 0; y < leak.height; y++) {
      for (var x = 0; x < leak.width; x++) {
        final distToEdge = min(
          min(x, leak.width - x),
          min(y, leak.height - y),
        );
        final alpha = (1 - distToEdge / (leak.width * 0.2)) * intensity;
        if (alpha > 0) {
          leak.setPixel(x, y, _colorWithAlpha(color, alpha));
        }
      }
    }
  }
  static void _applyRandomSpots(img.Image leak, double intensity) {
    final random = Random();
    final spotCount = random.nextInt(3) + 2;
    for (var i = 0; i < spotCount; i++) {
      final x = random.nextInt(leak.width);
      final y = random.nextInt(leak.height);
      final radius = random.nextInt(leak.width ~/ 4) + leak.width ~/ 8;
      final color = _randomLeakColor(random);
      for (var dy = -radius; dy < radius; dy++) {
        for (var dx = -radius; dx < radius; dx++) {
          final px = x + dx;
          final py = y + dy;
          if (px >= 0 && px < leak.width && py >= 0 && py < leak.height) {
            final dist = sqrt(dx * dx + dy * dy);
            if (dist < radius) {
              final alpha = (1 - dist / radius) * intensity * 0.6;
              leak.setPixel(px, py, _colorWithAlpha(color, alpha));
            }
          }
        }
      }
    }
  }
  static img.Color _randomLeakColor(Random random) {
    final colors = [
      img.ColorRgb8(255, 150, 100),
      img.ColorRgb8(255, 200, 150),
      img.ColorRgb8(180, 100, 200),
      img.ColorRgb8(255, 180, 120),
      img.ColorRgb8(200, 150, 255),
    ];
    return colors[random.nextInt(colors.length)];
  }
  static img.Color _colorWithAlpha(img.Color color, double alpha) {
    final a = (alpha * 255).clamp(0, 255).toInt();
    return img.ColorRgba8(color.r.toInt(), color.g.toInt(), color.b.toInt(), a);
  }
  static img.Image _blendImages(img.Image base, img.Image overlay, double opacity) {
    final result = img.Image.from(base);
    for (var y = 0; y < result.height; y++) {
      for (var x = 0; x < result.width; x++) {
        final basePixel = base.getPixel(x, y);
        final overlayPixel = overlay.getPixel(x, y);
        final r = (basePixel.r * (1 - overlayPixel.a / 255) + overlayPixel.r * overlayPixel.a / 255).toInt();
        final g = (basePixel.g * (1 - overlayPixel.a / 255) + overlayPixel.g * overlayPixel.a / 255).toInt();
        final b = (basePixel.b * (1 - overlayPixel.a / 255) + overlayPixel.b * overlayPixel.a / 255).toInt();
        result.setPixel(x, y, img.ColorRgb8(r, g, b));
      }
    }
    return result;
  }
}
