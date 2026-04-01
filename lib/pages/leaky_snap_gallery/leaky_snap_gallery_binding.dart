import 'package:get/get.dart';
import 'leaky_snap_gallery_logic.dart';
class LeakySnapGalleryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LeakySnapGalleryLogic>(() => LeakySnapGalleryLogic());
  }
}
