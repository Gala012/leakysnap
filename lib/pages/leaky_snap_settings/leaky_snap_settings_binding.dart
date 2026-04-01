import 'package:get/get.dart';
import 'leaky_snap_settings_logic.dart';
class LeakySnapSettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => LeakySnapSettingsLogic());
  }
}
