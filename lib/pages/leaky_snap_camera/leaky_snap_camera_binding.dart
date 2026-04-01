import 'package:get/get.dart';
import 'leaky_snap_camera_logic.dart';
class LeakySnapCameraBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LeakySnapCameraLogic>(() => LeakySnapCameraLogic());
  }
}
