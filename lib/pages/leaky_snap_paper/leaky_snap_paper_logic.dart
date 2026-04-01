import 'package:get/get.dart';
import '../../db_leaky_snap/index.dart';
import '../../utils/index.dart';
class LeakySnapPaperLogic extends GetxController {
  final selectedCategoryIndex = 0.obs;
  final currentPaperId = ''.obs;
  final currentPaperName = 'Red'.obs;
  final currentPaperColorHex = '#E87A5A'.obs;
  final categories = <String>[].obs;
  final currentPapers = <PaperEntity>[].obs;
  final isLoading = false.obs;
  @override
  void onInit() {
    super.onInit();
    _loadData();
  }
  Future<void> _loadData() async {
    isLoading.value = true;
    try {
      final db = Get.find<DatabaseService>();
      final paperId = await db.database.getCurrentPaperId();
      if (paperId != null && paperId.isNotEmpty) {
        currentPaperId.value = paperId;
        final paper = await db.database.getPaperById(paperId);
        if (paper != null) {
          currentPaperName.value = paper.name;
          currentPaperColorHex.value = paper.colorHex;
        }
      }
      final cats = await db.database.getPaperCategories();
      categories.value =
          cats.isNotEmpty ? cats : [PaperCategory.basic];
      await _loadPapersForIndex(0);
    } catch (e) {
      errorToast('Failed to load papers');
    } finally {
      isLoading.value = false;
    }
  }
  Future<void> _loadPapersForIndex(int index) async {
    if (index >= categories.length) return;
    try {
      final db = Get.find<DatabaseService>();
      currentPapers.value =
          await db.database.getPapersByCategory(categories[index]);
    } catch (e) {
    }
  }
  Future<void> onCategoryTap(int index) async {
    selectedCategoryIndex.value = index;
    await _loadPapersForIndex(index);
  }
  Future<void> onUsePaper(PaperEntity paper) async {
    if (!paper.isUnlocked) return;
    try {
      final db = Get.find<DatabaseService>();
      await db.database.setCurrentPaperId(paper.paperId);
      currentPaperId.value = paper.paperId;
      currentPaperName.value = paper.name;
      currentPaperColorHex.value = paper.colorHex;
    } catch (e) {
      errorToast('Failed to update paper selection');
    }
  }
}
