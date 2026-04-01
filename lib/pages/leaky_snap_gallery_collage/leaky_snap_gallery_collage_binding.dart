import 'package:get/get.dart';
import 'leaky_snap_gallery_collage_logic.dart';
class LeakySnapGalleryCollageBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LeakySnapGalleryCollageLogic>(() => LeakySnapGalleryCollageLogic());
  }
}
