import 'package:get/get.dart';
import 'leaky_snap_onboarding_logic.dart';
class LeakySnapOnboardingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LeakySnapOnboardingLogic>(() => LeakySnapOnboardingLogic());
  }
}
