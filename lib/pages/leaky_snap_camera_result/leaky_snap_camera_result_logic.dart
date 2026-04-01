import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import '../../db_leaky_snap/index.dart';
import '../../utils/index.dart';
class LeakySnapCameraResultLogic extends GetxController
    with WidgetsBindingObserver {
  final selectedPaperId = ''.obs;
  final showTip = true.obs;
  final papers = <PaperEntity>[].obs;
  final isLoading = false.obs;
  final cameraName = 'LeakySnap'.obs;
  final GlobalKey previewKey = GlobalKey();
  String _cameraId = '';
  String _lensRatio = 'mini';
  String? _imagePath;
  String? _savedPhotoId;
  String? get imagePath => _imagePath;
  String get lensRatio => _lensRatio;
  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null) {
      _cameraId = args['cameraId'] as String? ?? '';
      _lensRatio = args['lensRatio'] as String? ?? 'mini';
      _imagePath = args['imagePath'] as String?;
      final paperId = args['paperId'] as String?;
      if (paperId != null && paperId.isNotEmpty) {
        selectedPaperId.value = paperId;
      }
    }
    _loadData();
    _loadCameraName();
  }
  @override
  void onReady() {
    super.onReady();
    ever(selectedPaperId, (value) {
      print('📄 Paper ID changed: $value');
    });
  }
  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      print('▶️ App resumed, checking paper update');
      _checkPaperUpdate();
    }
  }
  void checkPaperUpdate() {
    _checkPaperUpdate();
  }
  Future<void> _checkPaperUpdate() async {
    try {
      final db = Get.find<DatabaseService>();
      final paperId = await db.database.getCurrentPaperId();
      if (paperId != null && paperId != selectedPaperId.value) {
        print('🔄 Paper changed: ${selectedPaperId.value} → $paperId');
        selectedPaperId.value = paperId;
        final exists = papers.any((p) => p.paperId == paperId);
        if (!exists) {
          papers.value = await db.database.getUnlockedPapers();
          print('📦 Reloaded papers list');
        }
      }
    } catch (e) {
      print('❌ Error checking paper update: $e');
    }
  }
  Future<void> _loadData() async {
    isLoading.value = true;
    try {
      final db = Get.find<DatabaseService>();
      if (selectedPaperId.value.isEmpty) {
        final paperId = await db.database.getCurrentPaperId();
        if (paperId != null && paperId.isNotEmpty) {
          selectedPaperId.value = paperId;
        }
      }
      papers.value = await db.database.getUnlockedPapers();
      showTip.value = await db.database.shouldShowPaperSwitchTip();
    } catch (e) {
    } finally {
      isLoading.value = false;
    }
  }
  Future<void> _loadCameraName() async {
    if (_cameraId.isEmpty) {
      cameraName.value = 'LeakySnap';
      return;
    }
    try {
      final db = Get.find<DatabaseService>();
      final camera = await db.database.getCameraById(_cameraId);
      cameraName.value = camera?.name ?? 'LeakySnap';
    } catch (e) {
      cameraName.value = 'LeakySnap';
    }
  }
  Future<void> onSelectPaper(String paperId) async {
    selectedPaperId.value = paperId;
    try {
      final db = Get.find<DatabaseService>();
      await db.database.setCurrentPaperId(paperId);
    } catch (e) {
    }
  }
  Future<void> onCloseTip() async {
    showTip.value = false;
    try {
      final db = Get.find<DatabaseService>();
      await db.database.setPaperSwitchTipShown();
    } catch (e) {
    }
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
  Future<void> onSaveTap() async {
    try {
      final db = Get.find<DatabaseService>();
      if (_savedPhotoId != null) {
        successToast('Photo saved!');
        Get.until((route) => route.settings.name == '/tab');
        return;
      }
      final previewPath = await _capturePreviewImage();
      final now = DateTime.now();
      final photoId = 'photo_${now.millisecondsSinceEpoch}';
      final photo = PhotoEntity(
        photoId: photoId,
        imagePath: _imagePath ?? 'placeholder_${photoId}',
        previewImagePath: previewPath,
        cameraId: _cameraId.isNotEmpty ? _cameraId : null,
        paperId: selectedPaperId.value.isNotEmpty
            ? selectedPaperId.value
            : null,
        lensRatio: _lensRatio,
        hasLightLeak: false,
        createdAt: now.toIso8601String(),
      );
      final result = await db.database.insertPhoto(photo);
      if (result > 0) {
        successToast('Photo saved!');
        Get.until((route) => route.settings.name == '/tab');
      } else {
        errorToast('Failed to save photo');
      }
    } catch (e) {
      errorToast('Save failed. Please try again.');
    }
  }
  Future<void> onPaperSectionTap() async {
    print('🎯 Paper section tapped');
    try {
      final db = Get.find<DatabaseService>();
      if (_savedPhotoId == null) {
        final previewPath = await _capturePreviewImage();
        final now = DateTime.now();
        final photoId = 'photo_${now.millisecondsSinceEpoch}';
        final photo = PhotoEntity(
          photoId: photoId,
          imagePath: _imagePath ?? 'placeholder_$photoId',
          previewImagePath: previewPath,
          cameraId: _cameraId.isNotEmpty ? _cameraId : null,
          paperId: selectedPaperId.value.isNotEmpty
              ? selectedPaperId.value
              : null,
          lensRatio: _lensRatio,
          hasLightLeak: false,
          createdAt: now.toIso8601String(),
        );
        final result = await db.database.insertPhoto(photo);
        if (result > 0) {
          _savedPhotoId = photoId;
          print('✅ Photo saved with ID: $photoId');
        } else {
          errorToast('Failed to save photo');
          return;
        }
      }
      await Get.toNamed(
        '/edit',
        arguments: {
          'photoId': _savedPhotoId,
        },
      );
      await _reloadPaperSelection();
    } catch (e) {
      print('❌ Error in onPaperSectionTap: $e');
      errorToast('Failed to open editor');
    }
  }
  Future<void> _reloadPaperSelection() async {
    print('🔄 _reloadPaperSelection called');
    try {
      final db = Get.find<DatabaseService>();
      final paperId = await db.database.getCurrentPaperId();
      print('📄 Paper ID from DB: $paperId');
      if (paperId != null && paperId.isNotEmpty) {
        print('📄 Old paper ID: ${selectedPaperId.value}');
        selectedPaperId.value = paperId;
        print('📄 New paper ID: ${selectedPaperId.value}');
        print('✅ Paper updated successfully');
      } else {
        print('⚠️ No paper ID returned from DB');
      }
      final oldCount = papers.length;
      papers.value = await db.database.getUnlockedPapers();
      print('📦 Papers: $oldCount → ${papers.length}');
      selectedPaperId.refresh();
      papers.refresh();
      print('🔄 Forced refresh');
    } catch (e) {
      print('❌ Error reloading paper selection: $e');
    }
  }
}
