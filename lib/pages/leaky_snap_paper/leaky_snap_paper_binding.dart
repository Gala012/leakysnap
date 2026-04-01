import 'package:get/get.dart';
import 'leaky_snap_paper_logic.dart';
class LeakySnapPaperBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LeakySnapPaperLogic>(() => LeakySnapPaperLogic());
  }
}
