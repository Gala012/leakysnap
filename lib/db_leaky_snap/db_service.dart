import 'package:get/get.dart';
import 'data.dart';
import 'constants.dart';
class DatabaseService extends GetxService {
  late final LeakySnapDatabase database;
  Future<DatabaseService> init() async {
    database = LeakySnapDatabase();
    await database.database;
    await database.initializeDefaultData();
    return this;
  }
  Future<void> unlockInitialAssets() async {
    await database.unlockCameras(InitialAssets.cameras);
    await database.unlockPapers(InitialAssets.papers);
    await database.setCurrentCameraId(InitialAssets.cameras.first);
    await database.setCurrentPaperId(InitialAssets.papers.first);
    await database.setOnboardingCompleted(true);
  }
  Future<bool> checkOnboardingStatus() async {
    return await database.isOnboardingCompleted();
  }
  Future<void> unlockProUser() async {
    await database.setProUser(true);
    final cameras = await database.getCameras();
    final proCameraIds = cameras
        .where((camera) => camera.isPro)
        .map((camera) => camera.cameraId)
        .toList();
    await database.unlockCameras(proCameraIds);
    final papers = await database.getPapers();
    final proPaperIds = papers
        .where((paper) => paper.isPro)
        .map((paper) => paper.paperId)
        .toList();
    await database.unlockPapers(proPaperIds);
  }
}
