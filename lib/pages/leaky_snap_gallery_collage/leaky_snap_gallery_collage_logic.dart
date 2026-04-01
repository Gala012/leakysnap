import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../db_leaky_snap/index.dart';
import '../../utils/index.dart';
class LeakySnapGalleryCollageLogic extends GetxController {
  final selectedTemplateId = ''.obs;
  final templates = <CollageTemplateEntity>[].obs;
  final isLoading = false.obs;
  final selectedPhotos = <PhotoEntity>[].obs;
  final selectedSystemPhotoPaths = <String>[].obs;
  final showPhotoSelector = false.obs;
  @override
  void onInit() {
    super.onInit();
    _loadTemplates();
    _loadPhotos();
  }
  Future<void> _loadTemplates() async {
    isLoading.value = true;
    try {
      final db = Get.find<DatabaseService>();
      templates.value = await db.database.getCollageTemplates();
      print('📱 Loaded ${templates.length} templates:');
      for (final t in templates) {
        print('  - ${t.templateId}: ${t.name} (${t.layoutDescription})');
      }
      if (templates.isNotEmpty && selectedTemplateId.value.isEmpty) {
        selectedTemplateId.value = templates.first.templateId;
        print('📱 Default selected: ${selectedTemplateId.value}');
      }
    } catch (e) {
      print('❌ Error loading templates: $e');
      errorToast('Failed to load collage templates');
    } finally {
      isLoading.value = false;
    }
  }
  Future<void> _loadPhotos() async {
    try {
      final db = Get.find<DatabaseService>();
      final allPhotos = await db.database.getPhotos();
      selectedPhotos.value = allPhotos;
    } catch (e) {
      errorToast('Failed to load photos');
    }
  }
  void onTemplateTap(CollageTemplateEntity template) {
    print('📱 Template tapped: ${template.templateId} - ${template.name}');
    print('📱 Current selected: ${selectedTemplateId.value}');
    selectedTemplateId.value = template.templateId;
    print('📱 New selected: ${selectedTemplateId.value}');
    selectedSystemPhotoPaths.clear();
  }
  Future<void> onSelectFromGallery() async {
    final template = templates.firstWhereOrNull(
      (t) => t.templateId == selectedTemplateId.value,
    );
    if (template == null) return;
    final requiredCount = template.gridCount;
    final currentCount = selectedSystemPhotoPaths.length;
    if (currentCount >= requiredCount) {
      errorToast('You have already selected $requiredCount photos');
      return;
    }
    try {
      final picker = ImagePicker();
      final files = await picker.pickMultiImage(
        imageQuality: 85,
        limit: requiredCount - currentCount,
      );
      if (files.isEmpty) return;
      selectedSystemPhotoPaths.addAll(files.map((f) => f.path));
    } catch (e) {
      errorToast('Failed to select photos. Please check permissions.');
    }
  }
  void onRemovePhoto(int index) {
    if (index >= 0 && index < selectedSystemPhotoPaths.length) {
      selectedSystemPhotoPaths.removeAt(index);
    }
  }
  void onConfirmTap() {
    if (selectedTemplateId.value.isEmpty) {
      errorToast('Please select a template first');
      return;
    }
    final template = templates.firstWhereOrNull(
      (t) => t.templateId == selectedTemplateId.value,
    );
    if (template == null) return;
    if (selectedSystemPhotoPaths.isEmpty) {
      errorToast('Please select photos first');
      return;
    }
    if (selectedSystemPhotoPaths.length < template.gridCount) {
      errorToast(
        'Please select ${template.gridCount} photos (${selectedSystemPhotoPaths.length}/${template.gridCount} selected)',
      );
      return;
    }
    Get.toNamed('/gallery_collage_edit', arguments: {
      'templateId': template.templateId,
      'gridCount': template.gridCount,
      'layoutDescription': template.layoutDescription,
      'photoPaths': selectedSystemPhotoPaths.toList(),
    });
  }
}
