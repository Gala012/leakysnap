import 'package:get/get.dart';
import 'leaky_snap_camera_select_logic.dart';
class LeakySnapCameraSelectBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LeakySnapCameraSelectLogic>(() => LeakySnapCameraSelectLogic());
  }
}
