import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../db_leaky_snap/index.dart';
import '../../utils/index.dart';
class LeakySnapGalleryLogic extends GetxController {
  final isSelectMode = false.obs;
  final selectedIds = <String>{}.obs;
  final photos = <PhotoEntity>[].obs;
  final isLoading = false.obs;
  @override
  void onInit() {
    super.onInit();
    loadPhotos();
  }
  Future<void> loadPhotos() async {
    isLoading.value = true;
    try {
      final db = Get.find<DatabaseService>();
      photos.value = await db.database.getPhotos();
    } catch (e) {
      errorToast('Failed to load photos');
    } finally {
      isLoading.value = false;
    }
  }
  void onSelectTap() => isSelectMode.value = true;
  void onCancelSelectTap() {
    isSelectMode.value = false;
    selectedIds.clear();
  }
  void onPhotoTap(PhotoEntity photo) async {
    if (isSelectMode.value) {
      if (selectedIds.contains(photo.photoId)) {
        selectedIds.remove(photo.photoId);
      } else {
        selectedIds.add(photo.photoId);
      }
    } else {
      final isCollage = photo.photoId.startsWith('collage_') ||
                        photo.backgroundType == 'collage';
      if (isCollage) {
        return;
      }
      await Get.toNamed('/edit', arguments: {'photoId': photo.photoId});
      await loadPhotos();
    }
  }
  Future<void> onImportTap() async {
    try {
      final picker = ImagePicker();
      final XFile? file =
          await picker.pickImage(source: ImageSource.gallery, imageQuality: 90);
      if (file == null) return;
      final db = Get.find<DatabaseService>();
      final now = DateTime.now();
      final photoId = 'import_${now.millisecondsSinceEpoch}';
      final paperId = await db.database.getCurrentPaperId();
      final photo = PhotoEntity(
        photoId: photoId,
        imagePath: file.path,
        paperId: paperId,
        lensRatio: 'mini',
        hasLightLeak: false,
        createdAt: now.toIso8601String(),
      );
      final result = await db.database.insertPhoto(photo);
      if (result > 0) {
        await loadPhotos();
        Get.toNamed('/edit', arguments: {'photoId': photoId});
      } else {
        errorToast('Failed to import photo');
      }
    } catch (e) {
      errorToast('Failed to import photo. Please check permissions.');
    }
  }
  Future<void> onCollageTap() async {
    await Get.toNamed('/gallery_collage');
    await loadPhotos();
  }
  void onDeleteSelectedTap() {
    if (selectedIds.isEmpty) return;
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Photos'),
        content: Text(
          'Delete ${selectedIds.length} selected photo(s)? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              _doDeletePhotos(selectedIds.toList());
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
  Future<void> _doDeletePhotos(List<String> photoIds) async {
    try {
      final db = Get.find<DatabaseService>();
      await db.database.deletePhotos(photoIds);
      selectedIds.clear();
      isSelectMode.value = false;
      await loadPhotos();
      successToast('${photoIds.length} photo(s) deleted');
    } catch (e) {
      errorToast('Failed to delete photos');
    }
  }
}
