import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:gal/gal.dart';
import '../../db_leaky_snap/index.dart';
import '../../utils/index.dart';
import '../../utils/collage_composer.dart';
class LeakySnapGalleryCollageEditLogic extends GetxController {
  final selectedPaperId = ''.obs;
  final spacingValue = 0.5.obs;
  final papers = <PaperEntity>[].obs;
  final selectedPhotoPaths = <String>[].obs;
  final isSaving = false.obs;
  int gridCount = 4;
  String templateId = '';
  String layoutDescription = '';
  int cols = 2;
  int rows = 2;
  String? existingPhotoId;
  bool isEditMode = false;
  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null) {
      existingPhotoId = args['photoId'] as String?;
      if (existingPhotoId != null) {
        isEditMode = true;
        _loadExistingCollage(existingPhotoId!);
      } else {
        gridCount = args['gridCount'] as int? ?? 4;
        templateId = args['templateId'] as String? ?? '';
        layoutDescription = args['layoutDescription'] as String? ?? '';
        final parts = layoutDescription.split('x');
        if (parts.length == 2) {
          rows = int.tryParse(parts[0]) ?? 2;
          cols = int.tryParse(parts[1]) ?? 2;
        }
        final photoPaths = args['photoPaths'] as List<dynamic>?;
        if (photoPaths != null && photoPaths.isNotEmpty) {
          selectedPhotoPaths.value = photoPaths.cast<String>();
        }
      }
    }
    _loadData();
  }
  Future<void> _loadExistingCollage(String photoId) async {
    try {
      final db = Get.find<DatabaseService>();
      final photo = await db.database.getPhotoById(photoId);
      if (photo != null) {
        if (photo.backgroundRatio != null && photo.backgroundRatio!.isNotEmpty) {
          layoutDescription = photo.backgroundRatio!;
          final parts = layoutDescription.split('x');
          if (parts.length == 2) {
            rows = int.tryParse(parts[0]) ?? 2;
            cols = int.tryParse(parts[1]) ?? 2;
            gridCount = rows * cols;
          }
        } else {
          layoutDescription = '2x2';
          rows = 2;
          cols = 2;
          gridCount = 4;
        }
        selectedPhotoPaths.value = [photo.imagePath];
      }
    } catch (e) {
      errorToast('Failed to load collage');
    }
  }
  Future<void> _loadData() async {
    try {
      final db = Get.find<DatabaseService>();
      final paperId = await db.database.getCurrentPaperId();
      if (paperId != null && paperId.isNotEmpty) {
        selectedPaperId.value = paperId;
      }
      papers.value = await db.database.getUnlockedPapers();
      if (selectedPaperId.value.isEmpty && papers.isNotEmpty) {
        selectedPaperId.value = papers.first.paperId;
      }
    } catch (e) {
      errorToast('Failed to load data');
    }
  }
  Future<void> onCellTap(int slotIndex) async {
    try {
      final picker = ImagePicker();
      final XFile? file =
          await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (file == null) return;
      if (slotIndex < selectedPhotoPaths.length) {
        selectedPhotoPaths[slotIndex] = file.path;
      } else {
        while (selectedPhotoPaths.length < slotIndex) {
          selectedPhotoPaths.add('');
        }
        selectedPhotoPaths.add(file.path);
      }
      selectedPhotoPaths.refresh();
    } catch (e) {
      errorToast('Failed to pick photo. Please check permissions.');
    }
  }
  void onSelectPaper(String paperId) => selectedPaperId.value = paperId;
  void onSpacingChanged(double v) => spacingValue.value = v;
  Future<void> onSaveTap() async {
    if (isEditMode) {
      await _updateExistingCollage();
    } else {
      await _createNewCollage();
    }
  }
  Future<void> _updateExistingCollage() async {
    if (existingPhotoId == null) return;
    isSaving.value = true;
    try {
      final db = Get.find<DatabaseService>();
      final existingPhoto = await db.database.getPhotoById(existingPhotoId!);
      if (existingPhoto == null) {
        errorToast('Collage not found');
        return;
      }
      final updatedPhoto = PhotoEntity(
        id: existingPhoto.id,
        photoId: existingPhoto.photoId,
        imagePath: existingPhoto.imagePath,
        previewImagePath: existingPhoto.previewImagePath,
        cameraId: existingPhoto.cameraId,
        paperId: selectedPaperId.value.isNotEmpty ? selectedPaperId.value : existingPhoto.paperId,
        lensRatio: existingPhoto.lensRatio,
        hasLightLeak: existingPhoto.hasLightLeak,
        backgroundType: existingPhoto.backgroundType,
        backgroundRatio: existingPhoto.backgroundRatio,
        createdAt: existingPhoto.createdAt,
      );
      final result = await db.database.updatePhoto(updatedPhoto);
      if (result > 0) {
        successToast('Collage updated successfully!');
        Get.back();
      } else {
        errorToast('Failed to update collage');
      }
    } catch (e) {
      errorToast('Failed to update collage: ${e.toString()}');
    } finally {
      isSaving.value = false;
    }
  }
  Future<void> _createNewCollage() async {
    if (selectedPhotoPaths.length < gridCount) {
      errorToast('Please select all $gridCount photos first');
      return;
    }
    if (selectedPhotoPaths.any((p) => p.isEmpty)) {
      errorToast('Some photos are missing. Please fill all cells.');
      return;
    }
    isSaving.value = true;
    try {
      final selectedPaper = papers.firstWhereOrNull(
        (p) => p.paperId == selectedPaperId.value,
      );
      final paperColor = selectedPaper != null
          ? colorFromHex(selectedPaper.colorHex)
          : const Color(0xFFF5F0E8);
      final spacing = spacingValue.value * 80;
      final collagePath = await CollageComposer.composeCollage(
        photoPaths: selectedPhotoPaths.toList(),
        layoutDescription: layoutDescription,
        spacing: spacing,
        backgroundColor: paperColor,
      );
      final db = Get.find<DatabaseService>();
      final now = DateTime.now();
      final photoId = 'collage_${now.millisecondsSinceEpoch}';
      final photo = PhotoEntity(
        photoId: photoId,
        imagePath: collagePath,
        paperId: selectedPaperId.value.isNotEmpty ? selectedPaperId.value : null,
        lensRatio: 'square',
        hasLightLeak: false,
        backgroundType: 'collage',
        backgroundRatio: layoutDescription,
        createdAt: now.toIso8601String(),
      );
      final result = await db.database.insertPhoto(photo);
      if (result > 0) {
        try {
          await Gal.putImage(collagePath);
          successToast('Collage saved successfully!');
        } catch (e) {
          print('Error saving to gallery: $e');
          successToast('Collage saved to app, but failed to save to gallery');
        }
        Get.back();
        Get.back();
      } else {
        errorToast('Failed to save collage');
      }
    } catch (e) {
      errorToast('Failed to create collage: ${e.toString()}');
    } finally {
      isSaving.value = false;
    }
  }
  void onCloseTap() {
    Get.dialog(
      AlertDialog(
        title: const Text('Discard Changes?'),
        content: const Text('Are you sure you want to discard this collage?'),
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
  }
}
