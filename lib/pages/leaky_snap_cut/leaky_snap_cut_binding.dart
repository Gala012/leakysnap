import 'package:get/get.dart';

import 'leaky_snap_cut_logic.dart';

class LeakySnapCutBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(
      LeakySnapCutLogic(),
      permanent: true,
    );
  }
}
