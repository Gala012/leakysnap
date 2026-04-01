import 'package:get/get.dart';
import 'leaky_snap_gallery_collage_edit_logic.dart';
class LeakySnapGalleryCollageEditBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LeakySnapGalleryCollageEditLogic>(
      () => LeakySnapGalleryCollageEditLogic(),
    );
  }
}
