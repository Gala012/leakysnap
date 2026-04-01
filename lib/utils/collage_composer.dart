import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
class CollageComposer {
  static Future<String> composeCollage({
    required List<String> photoPaths,
    required String layoutDescription,
    required double spacing,
    required Color backgroundColor,
  }) async {
    final parts = layoutDescription.split('x');
    final rows = int.tryParse(parts[0]) ?? 2;
    final cols = int.tryParse(parts[1]) ?? 2;
    final totalCells = cols * rows;
    if (photoPaths.length < totalCells) {
      throw Exception('Not enough photos for this layout');
    }
    final images = <img.Image>[];
    for (int i = 0; i < totalCells; i++) {
      final file = File(photoPaths[i]);
      final bytes = await file.readAsBytes();
      final image = img.decodeImage(bytes);
      if (image != null) {
        images.add(image);
      }
    }
    if (images.length != totalCells) {
      throw Exception('Failed to load all images');
    }
    const outputSize = 2000;
    final cellWidth = (outputSize - spacing * (cols + 1)) ~/ cols;
    final cellHeight = (outputSize - spacing * (rows + 1)) ~/ rows;
    final canvas = img.Image(
      width: outputSize,
      height: outputSize,
    );
    final bgColor = img.ColorRgb8(
      backgroundColor.red,
      backgroundColor.green,
      backgroundColor.blue,
    );
    img.fill(canvas, color: bgColor);
    int photoIndex = 0;
    for (int row = 0; row < rows; row++) {
      for (int col = 0; col < cols; col++) {
        if (photoIndex >= images.length) break;
        final photo = images[photoIndex];
        final croppedPhoto = _cropToSquare(photo);
        final resizedPhoto = img.copyResize(
          croppedPhoto,
          width: cellWidth,
          height: cellHeight,
        );
        final x = (spacing * (col + 1) + cellWidth * col).toInt();
        final y = (spacing * (row + 1) + cellHeight * row).toInt();
        img.compositeImage(canvas, resizedPhoto, dstX: x, dstY: y);
        photoIndex++;
      }
    }
    final directory = await getApplicationDocumentsDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final outputPath = '${directory.path}/collage_$timestamp.jpg';
    final outputFile = File(outputPath);
    await outputFile.writeAsBytes(img.encodeJpg(canvas, quality: 90));
    return outputPath;
  }
  static img.Image _cropToSquare(img.Image image) {
    final size = image.width < image.height ? image.width : image.height;
    final offsetX = (image.width - size) ~/ 2;
    final offsetY = (image.height - size) ~/ 2;
    return img.copyCrop(
      image,
      x: offsetX,
      y: offsetY,
      width: size,
      height: size,
    );
  }
  static Future<String> addPaperFrame({
    required String collagePath,
    required Color frameColor,
    int framePadding = 40,
  }) async {
    final file = File(collagePath);
    final bytes = await file.readAsBytes();
    final image = img.decodeImage(bytes);
    if (image == null) {
      throw Exception('Failed to load collage image');
    }
    final frameWidth = image.width + framePadding * 2;
    final frameHeight = image.height + framePadding * 2 + framePadding;
    final canvas = img.Image(
      width: frameWidth,
      height: frameHeight,
    );
    final bgColor = img.ColorRgb8(
      frameColor.red,
      frameColor.green,
      frameColor.blue,
    );
    img.fill(canvas, color: bgColor);
    img.compositeImage(
      canvas,
      image,
      dstX: framePadding,
      dstY: framePadding,
    );
    final directory = await getApplicationDocumentsDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final outputPath = '${directory.path}/collage_framed_$timestamp.jpg';
    final outputFile = File(outputPath);
    await outputFile.writeAsBytes(img.encodeJpg(canvas, quality: 90));
    return outputPath;
  }
}
