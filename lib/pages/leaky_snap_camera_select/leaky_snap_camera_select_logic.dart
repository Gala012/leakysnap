import 'package:get/get.dart';
import '../../db_leaky_snap/index.dart';
import '../../utils/index.dart';
import '../leaky_snap_camera/leaky_snap_camera_logic.dart';
class LeakySnapCameraSelectLogic extends GetxController {
  final selectedSeries = 'C Series'.obs;
  final selectedCameraId = ''.obs;
  final seriesList = <String>[].obs;
  final camerasMap = <String, List<CameraEntity>>{}.obs;
  final isLoading = false.obs;
  @override
  void onInit() {
    super.onInit();
    _loadData();
  }
  Future<void> _loadData() async {
    isLoading.value = true;
    try {
      final db = Get.find<DatabaseService>();
      await db.database.initializeDefaultData();
      final currentId = await db.database.getCurrentCameraId();
      if (currentId != null && currentId.isNotEmpty) {
        selectedCameraId.value = currentId;
      }
      final series = await db.database.getCameraSeries();
      seriesList.value = series.isNotEmpty
          ? series
          : ['C Series', 'LC Series', 'SE Series', 'FP Series', 'BW Series'];
      final Map<String, List<CameraEntity>> allCameras = {};
      for (final s in seriesList) {
        final cameras = await db.database.getCamerasBySeries(s);
        allCameras[s] = cameras;
      }
      camerasMap.value = allCameras;
      if (seriesList.isNotEmpty) {
        if (currentId != null && currentId.isNotEmpty) {
          for (final entry in allCameras.entries) {
            if (entry.value.any((c) => c.cameraId == currentId)) {
              selectedSeries.value = entry.key;
              break;
            }
          }
        } else {
          selectedSeries.value = seriesList.first;
        }
      }
    } catch (e) {
      errorToast('Failed to load cameras');
    } finally {
      isLoading.value = false;
    }
  }
  List<CameraEntity> get currentCameras =>
      camerasMap[selectedSeries.value] ?? [];
  void onSeriesTap(String series) => selectedSeries.value = series;
  Future<void> onCameraTap(CameraEntity camera) async {
    selectedCameraId.value = camera.cameraId;
    try {
      final db = Get.find<DatabaseService>();
      await db.database.setCurrentCameraId(camera.cameraId);
    } catch (e) {
      errorToast('Failed to save camera selection');
    }
  }
  void onGoShootTap() {
    Get.back();
    try {
      final cameraLogic = Get.find<LeakySnapCameraLogic>();
      cameraLogic.refreshCameraInfo();
    } catch (e) {
    }
  }
}
