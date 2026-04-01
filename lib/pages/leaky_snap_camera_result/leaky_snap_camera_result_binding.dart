import 'package:get/get.dart';
import 'leaky_snap_camera_result_logic.dart';
class LeakySnapCameraResultBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LeakySnapCameraResultLogic>(() => LeakySnapCameraResultLogic());
  }
}
