import 'package:get/get.dart';
import '../../db_leaky_snap/index.dart';
import '../../utils/index.dart';
class LeakySnapOnboardingLogic extends GetxController {
  final currentPage = 0.obs;
  @override
  void onInit() {
    super.onInit();
    _checkOnboardingStatus();
  }
  Future<void> _checkOnboardingStatus() async {
    try {
      final db = Get.find<DatabaseService>();
      final completed = await db.checkOnboardingStatus();
      if (completed) {
        Get.offAllNamed('/tab');
      }
    } catch (e) {
    }
  }
  void onNextTap() {
    if (currentPage.value < 2) {
      currentPage.value++;
    }
  }
  Future<void> onAcceptGiftTap() async {
    try {
      final db = Get.find<DatabaseService>();
      await db.unlockInitialAssets();
      Get.offAllNamed('/tab');
    } catch (e) {
      errorToast('Failed to unlock gifts. Please try again.');
    }
  }
}
