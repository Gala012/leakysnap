import 'package:get/get.dart';
import 'leaky_snap_edit_logic.dart';
class LeakySnapEditBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LeakySnapEditLogic>(() => LeakySnapEditLogic());
  }
}
