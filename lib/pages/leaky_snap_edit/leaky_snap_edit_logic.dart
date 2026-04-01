import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import '../../db_leaky_snap/index.dart';
import '../../utils/index.dart';
enum BrushType { crayon, pen, pencil, star, eraser }
class DrawingPoint {
  final Offset offset;
  DrawingPoint({required this.offset});
}
class DrawingStroke {
  final String id;
  final List<DrawingPoint> points;
  final Color color;
  final double width;
  final BrushType brushType;
  DrawingStroke({
    required this.id,
    required this.points,
    required this.color,
    required this.width,
    required this.brushType,
  });
  bool containsPoint(Offset point, double radius) {
    for (final p in points) {
      if ((p.offset - point).distance <= radius + width / 2) return true;
    }
    return false;
  }
}
class LeakySnapEditLogic extends GetxController {
  final currentTab = 0.obs;
  final hasUnsavedChanges = false.obs;
  final GlobalKey previewKey = GlobalKey();
  PhotoEntity? currentPhoto;
  String get lensRatio => currentPhoto?.lensRatio ?? 'mini';
  String? get imagePath => currentPhoto?.imagePath;
  final selectedCameraId = 'original'.obs;
  final isLeakOn = true.obs;
  final selectedLeakIndex = 1.obs;
  final leakOpacity = 0.3.obs;
  final availableLeaks = [
    'assets/images/leaks/leak_01.png',
    'assets/images/leaks/leak_02.png',
    'assets/images/leaks/leak_03.png',
    'assets/images/leaks/leak_04.png',
    'assets/images/leaks/leak_05.png',
    'assets/images/leaks/leak_06.png',
  ];
  String get selectedLeakPath => availableLeaks[selectedLeakIndex.value - 1];
  final selectedPaperId = ''.obs;
  final papers = <PaperEntity>[].obs;
  final captionText = ''.obs;
  final captionController = TextEditingController();
  final captionColor = const Color(0xFF000000).obs;
  final captionFontSize = 10.0.obs;
  final captionFontFamily = 'SpecialElite'.obs;
  final captionColors = const [
    Color(0xFF000000),
    Color(0xFFFFFFFF),
    Color(0xFFE87A5A),
    Color(0xFFE91E63),
    Color(0xFF2196F3),
    Color(0xFF4CAF50),
    Color(0xFFFF9800),
    Color(0xFF9C27B0),
  ];
  final captionFonts = const [
    'SpecialElite',
    'CourierPrime',
    'VT323',
    'BebasNeue',
    'PermanentMarker',
    'Caveat',
    'DancingScript',
    'Satisfy',
    'Sacramento',
    'Pacifico',
    'Lobster',
  ];
  final drawingStrokes = <DrawingStroke>[].obs;
  DrawingStroke? currentStroke;
  final selectedTool = BrushType.pen.obs;
  final isEraserMode = false.obs;
  final brushSize = 5.0.obs;
  final brushColor = const Color(0xFFE87A5A).obs;
  final eraserRadius = 20.0.obs;
  Offset? eraserPosition;
  final drawingUpdateTrigger = 0.obs;
  final drawingColors = const [
    Color(0xFF000000),
    Color(0xFFFFFFFF),
    Color(0xFFE87A5A),
    Color(0xFFE91E63),
    Color(0xFF9C27B0),
    Color(0xFF3F51B5),
    Color(0xFF2196F3),
    Color(0xFF00BCD4),
    Color(0xFF4CAF50),
    Color(0xFFFFEB3B),
    Color(0xFFFF9800),
    Color(0xFF795548),
    Color(0xFF9E9E9E),
    Color(0xFFFF5722),
  ];
  @override
  void onInit() {
    super.onInit();
    _loadData();
  }
  Future<void> _loadData() async {
    try {
      final db = Get.find<DatabaseService>();
      final args = Get.arguments as Map<String, dynamic>?;
      final photoId = args?['photoId'] as String?;
      if (photoId != null && photoId.isNotEmpty) {
        currentPhoto = await db.database.getPhotoById(photoId);
        if (currentPhoto != null) {
          selectedCameraId.value = currentPhoto!.cameraId ?? 'original';
          selectedPaperId.value = currentPhoto!.paperId ?? '';
          isLeakOn.value = currentPhoto!.hasLightLeak;
        }
      }
      if (selectedPaperId.value.isEmpty) {
        final paperId = await db.database.getCurrentPaperId();
        if (paperId != null && paperId.isNotEmpty) {
          selectedPaperId.value = paperId;
        }
      }
      papers.value = await db.database.getUnlockedPapers();
    } catch (e) {
    }
  }
  void onTabTap(int i) => currentTab.value = i;
  void onPaperTap(String paperId) {
    selectedPaperId.value = paperId;
    hasUnsavedChanges.value = true;
  }
  void onLeakToggle() {
    isLeakOn.toggle();
    hasUnsavedChanges.value = true;
  }
  void onLeakSelect(int index) {
    selectedLeakIndex.value = index;
    if (!isLeakOn.value) {
      isLeakOn.value = true;
    }
    hasUnsavedChanges.value = true;
  }
  void onLeakOpacityChanged(double value) {
    leakOpacity.value = value;
    hasUnsavedChanges.value = true;
  }
  void onCaptionChanged(String text) {
    captionText.value = text;
    hasUnsavedChanges.value = true;
  }
  void onCaptionColorChanged(Color color) {
    captionColor.value = color;
    hasUnsavedChanges.value = true;
  }
  void onCaptionFontSizeChanged(double size) {
    captionFontSize.value = size;
    hasUnsavedChanges.value = true;
  }
  void onCaptionFontFamilyChanged(String fontFamily) {
    captionFontFamily.value = fontFamily;
    hasUnsavedChanges.value = true;
  }
  void onToolTap(BrushType tool) {
    if (tool == BrushType.eraser) {
      isEraserMode.value = true;
      selectedTool.value = tool;
    } else {
      isEraserMode.value = false;
      selectedTool.value = tool;
      switch (tool) {
        case BrushType.pencil:
          brushSize.value = 2.0;
          break;
        case BrushType.crayon:
          brushSize.value = 10.0;
          break;
        case BrushType.star:
          brushSize.value = 8.0;
          break;
        default:
          brushSize.value = 5.0;
      }
    }
  }
  void selectBrushColor(Color color) {
    brushColor.value = color;
    if (isEraserMode.value) {
      isEraserMode.value = false;
      selectedTool.value = BrushType.pen;
    }
  }
  void onBrushSizeChanged(double v) => brushSize.value = v;
  void startDrawing(Offset position) {
    if (isEraserMode.value) {
      eraserPosition = position;
      _eraseAtPoint(position);
      drawingUpdateTrigger.value++;
    } else {
      currentStroke = DrawingStroke(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        points: [DrawingPoint(offset: position)],
        color: brushColor.value,
        width: brushSize.value,
        brushType: selectedTool.value,
      );
      drawingUpdateTrigger.value++;
    }
  }
  void updateDrawing(Offset position) {
    if (isEraserMode.value) {
      eraserPosition = position;
      _eraseAtPoint(position);
      drawingUpdateTrigger.value++;
    } else if (currentStroke != null) {
      currentStroke!.points.add(DrawingPoint(offset: position));
      drawingUpdateTrigger.value++;
    }
  }
  void endDrawing() {
    if (currentStroke != null && currentStroke!.points.length > 1) {
      drawingStrokes.add(currentStroke!);
      currentStroke = null;
      hasUnsavedChanges.value = true;
    }
    eraserPosition = null;
    drawingUpdateTrigger.value++;
  }
  void _eraseAtPoint(Offset point) {
    final before = drawingStrokes.length;
    drawingStrokes.removeWhere(
      (stroke) => stroke.containsPoint(point, eraserRadius.value),
    );
    if (drawingStrokes.length != before) {
      drawingUpdateTrigger.value++;
    }
  }
  void undoLastStroke() {
    if (drawingStrokes.isNotEmpty) {
      drawingStrokes.removeLast();
      drawingUpdateTrigger.value++;
    }
  }
  void clearAllDrawings() {
    if (drawingStrokes.isEmpty) return;
    drawingStrokes.clear();
    currentStroke = null;
    drawingUpdateTrigger.value++;
  }
  Future<String?> _capturePreviewImage() async {
    try {
      final boundary = previewKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return null;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return null;
      final dir = await getApplicationDocumentsDirectory();
      final now = DateTime.now();
      final fileName = 'preview_${now.millisecondsSinceEpoch}.png';
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(byteData.buffer.asUint8List());
      return file.path;
    } catch (e) {
      print('Error capturing preview: $e');
      return null;
    }
  }
  Future<void> onSaveTap() async {
    try {
      final db = Get.find<DatabaseService>();
      if (currentPhoto != null) {
        final previewPath = await _capturePreviewImage();
        if (currentPhoto!.previewImagePath != null &&
            currentPhoto!.previewImagePath!.isNotEmpty) {
          try {
            final oldFile = File(currentPhoto!.previewImagePath!);
            if (await oldFile.exists()) {
              await oldFile.delete();
            }
          } catch (e) {
            print('Error deleting old preview: $e');
          }
        }
        final updated = PhotoEntity(
          id: currentPhoto!.id,
          photoId: currentPhoto!.photoId,
          imagePath: currentPhoto!.imagePath,
          previewImagePath: previewPath,
          cameraId: selectedCameraId.value == 'original'
              ? null
              : selectedCameraId.value,
          paperId: selectedPaperId.value.isNotEmpty
              ? selectedPaperId.value
              : null,
          lensRatio: currentPhoto!.lensRatio,
          hasLightLeak: isLeakOn.value,
          createdAt: currentPhoto!.createdAt,
        );
        await db.database.updatePhoto(updated);
        if (selectedPaperId.value.isNotEmpty) {
          await db.database.setCurrentPaperId(selectedPaperId.value);
        }
      }
      hasUnsavedChanges.value = false;
      successToast('Saved!');
      Get.back();
    } catch (e) {
      errorToast('Failed to save. Please try again.');
    }
  }
  Future<void> onSaveToGalleryTap() async {
    try {
      final previewPath = await _capturePreviewImage();
      if (previewPath == null) {
        errorToast('Failed to capture preview');
        return;
      }
      await Gal.putImage(previewPath);
      try {
        final tempFile = File(previewPath);
        if (await tempFile.exists()) {
          await tempFile.delete();
        }
      } catch (e) {
        print('Error deleting temp file: $e');
      }
      successToast('Saved to gallery!');
    } catch (e) {
      print('Error saving to gallery: $e');
      errorToast('Failed to save to gallery');
    }
  }
  void onCloseTap() {
    if (hasUnsavedChanges.value) {
      Get.dialog(
        AlertDialog(
          title: const Text('Discard Changes?'),
          content: const Text(
            'You have unsaved changes. Are you sure you want to discard them?',
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Get.back();
                Get.back();
              },
              child: const Text(
                'Discard',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      );
    } else {
      Get.back();
    }
  }
  @override
  void onClose() {
    captionController.dispose();
    super.onClose();
  }
}
