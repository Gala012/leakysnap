import 'package:get/get.dart';
import '../leaky_snap_gallery/leaky_snap_gallery_view.dart';
import '../leaky_snap_camera/leaky_snap_camera_view.dart';
import '../leaky_snap_paper/leaky_snap_paper_view.dart';
import '../leaky_snap_gallery/leaky_snap_gallery_binding.dart';
import '../leaky_snap_camera/leaky_snap_camera_binding.dart';
import '../leaky_snap_paper/leaky_snap_paper_binding.dart';
import '../leaky_snap_gallery/leaky_snap_gallery_logic.dart';
class LeakySnapTabLogic extends GetxController {
  final currentIndex = 1.obs;
  final pages = const [
    LeakySnapGalleryView(),
    LeakySnapCameraView(),
    LeakySnapPaperView(),
  ];
  @override
  void onInit() {
    super.onInit();
    LeakySnapGalleryBinding().dependencies();
    LeakySnapCameraBinding().dependencies();
    LeakySnapPaperBinding().dependencies();
    ever(currentIndex, (index) {
      if (index == 0) {
        _refreshPhotosTab();
      }
    });
  }
  void onTabTap(int index) => currentIndex.value = index;
  void _refreshPhotosTab() {
    try {
      final galleryLogic = Get.find<LeakySnapGalleryLogic>();
      galleryLogic.loadPhotos();
    } catch (e) {
    }
  }
}
