import 'package:get/get.dart';
import 'leaky_snap_tab_logic.dart';
class LeakySnapTabBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LeakySnapTabLogic>(() => LeakySnapTabLogic());
  }
}
