import 'dart:async';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:image/image.dart' as img;
import '../../db_leaky_snap/index.dart';
import '../../utils/image_processor.dart';
import '../../utils/index.dart';
class LeakySnapCameraLogic extends GetxController {
  final isFlashOn = false.obs;
  final isTimerOn = false.obs;
  final selectedAspectRatio = 0.obs;
  final aspectRatios = ['Mini', 'Circle', 'Wide', 'Square'];
  final cameraName = 'C1'.obs;
  final currentCameraId = 'c1'.obs;
  final currentPaperId = 'basic_red'.obs;
  CameraController? cameraController;
  List<CameraDescription> cameras = [];
  final isCameraInitialized = false.obs;
  final isFrontCamera = false.obs;
  final currentZoom = 1.0.obs;
  final minZoom = 1.0.obs;
  final maxZoom = 5.0.obs;
  bool _isInitializing = false;
  final timerCount = 0.obs;
  final isCountingDown = false.obs;
  Timer? _countdownTimer;
  final showFirstPhotoTip = false.obs;
  List<double> getCameraColorMatrix() {
    return _getColorMatrixForCamera(currentCameraId.value);
  }
  List<double> _getColorMatrixForCamera(String cameraId) {
    switch (cameraId) {
      case 'c1':
        return [
          0.75, 0.0, 0.0, 0.0, -10.0,
          0.0, 0.75, 0.0, 0.0, -10.0,
          0.0, 0.0, 0.85, 0.0, 0.0,
          0.0, 0.0, 0.0, 1.0, 0.0,
        ];
      case 'c2':
        return [
          1.0, 0.0, 0.0, 0.0, 0.0,
          0.0, 1.0, 0.0, 0.0, 0.0,
          0.0, 0.0, 1.0, 0.0, 0.0,
          0.0, 0.0, 0.0, 1.0, 0.0,
        ];
      case 'c3':
        return [
          1.15, 0.0, 0.0, 0.0, 15.0,
          0.0, 1.05, 0.0, 0.0, 10.0,
          0.0, 0.0, 0.90, 0.0, -10.0,
          0.0, 0.0, 0.0, 1.0, 0.0,
        ];
      case 'c4':
        return [
          1.25, 0.0, 0.0, 0.0, 20.0,
          0.0, 1.25, 0.0, 0.0, 20.0,
          0.0, 0.0, 1.25, 0.0, 20.0,
          0.0, 0.0, 0.0, 1.0, 0.0,
        ];
      case 'lc1':
        return [
          1.3, 0.0, 0.0, 0.0, -30.0,
          0.0, 1.3, 0.0, 0.0, -30.0,
          0.0, 0.0, 1.3, 0.0, -30.0,
          0.0, 0.0, 0.0, 1.0, 0.0,
        ];
      case 'lc2':
        return [
          0.85, 0.0, 0.0, 0.0, 15.0,
          0.0, 0.85, 0.0, 0.0, 15.0,
          0.0, 0.0, 0.85, 0.0, 15.0,
          0.0, 0.0, 0.0, 1.0, 0.0,
        ];
      case 'se1':
        return [
          1.1, 0.0, 0.0, 0.0, 5.0,
          0.0, 1.0, 0.0, 0.0, -5.0,
          0.0, 0.0, 0.85, 0.0, -15.0,
          0.0, 0.0, 0.0, 1.0, 0.0,
        ];
      case 'se2':
        return [
          0.80, 0.0, 0.0, 0.0, -10.0,
          0.0, 0.80, 0.0, 0.0, -10.0,
          0.0, 0.0, 0.75, 0.0, -15.0,
          0.0, 0.0, 0.0, 1.0, 0.0,
        ];
      case 'fp1':
        return [
          1.4, 0.0, 0.0, 0.0, 10.0,
          0.0, 1.4, 0.0, 0.0, 10.0,
          0.0, 0.0, 1.4, 0.0, 10.0,
          0.0, 0.0, 0.0, 1.0, 0.0,
        ];
      case 'fp2':
        return [
          1.2, 0.0, 0.0, 0.0, -10.0,
          0.0, 1.2, 0.0, 0.0, -10.0,
          0.0, 0.0, 1.2, 0.0, -10.0,
          0.0, 0.0, 0.0, 1.0, 0.0,
        ];
      case 'bw1':
        return [
          0.33, 0.59, 0.11, 0.0, 0.0,
          0.33, 0.59, 0.11, 0.0, 0.0,
          0.33, 0.59, 0.11, 0.0, 0.0,
          0.0, 0.0, 0.0, 1.0, 0.0,
        ];
      case 'bw2':
        return [
          0.40, 0.70, 0.13, 0.0, -40.0,
          0.40, 0.70, 0.13, 0.0, -40.0,
          0.40, 0.70, 0.13, 0.0, -40.0,
          0.0, 0.0, 0.0, 1.0, 0.0,
        ];
      default:
        return [
          1.0, 0.0, 0.0, 0.0, 0.0,
          0.0, 1.0, 0.0, 0.0, 0.0,
          0.0, 0.0, 1.0, 0.0, 0.0,
          0.0, 0.0, 0.0, 1.0, 0.0,
        ];
    }
  }
  @override
  void onInit() {
    super.onInit();
    _loadSettings();
    _checkFirstTime();
    ever(cameraName, (_) => _updateStatusBar());
  }
  @override
  void onReady() {
    super.onReady();
    _updateStatusBar();
    _initCamera();
  }
  @override
  void onClose() {
    _setStatusBarBlack();
    _countdownTimer?.cancel();
    _disposeCamera();
    super.onClose();
  }
  Future<void> onPageResumed() async {
    print('📸 Page resumed, re-initializing camera...');
    if (!isCameraInitialized.value && !_isInitializing) {
      await _initCamera();
    }
  }
  Future<void> onPagePausing() async {
    print('📸 Page pausing, disposing camera...');
    await _disposeCamera();
  }
  Future<void> _initCamera() async {
    if (_isInitializing) {
      print('⚠️ Camera is already initializing, skipping...');
      return;
    }
    _isInitializing = true;
    try {
      print('🎬 Starting camera initialization...');
      final status = await Permission.camera.request();
      if (!status.isGranted) {
        errorToast('Camera permission is required');
        isCameraInitialized.value = false;
        return;
      }
      cameras = await availableCameras();
      if (cameras.isEmpty) {
        errorToast('No camera available\nPlease use a physical device');
        isCameraInitialized.value = false;
        return;
      }
      for (var i = 0; i < cameras.length; i++) {
        print('📸 Camera $i: ${cameras[i].name}, ${cameras[i].lensDirection}');
      }
      await _setupCamera(cameras.first);
    } catch (e) {
      print('❌ Camera initialization error: $e');
      errorToast('Failed to initialize camera: $e');
      isCameraInitialized.value = false;
    } finally {
      _isInitializing = false;
    }
  }
  Future<void> _setupCamera(CameraDescription camera) async {
    try {
      print('🔧 Setting up camera: ${camera.name}');
      if (cameraController != null) {
        print('🗑️ Disposing old controller...');
        await cameraController!.dispose();
      }
      print('🎬 Creating camera controller...');
      cameraController = CameraController(
        camera,
        ResolutionPreset.high,
        enableAudio: false,
      );
      print('⚙️ Initializing camera controller...');
      await cameraController!.initialize();
      print('✅ Camera controller initialized');
      if (cameraController!.value.isInitialized) {
        print('💡 Setting flash mode...');
        await cameraController!.setFlashMode(
          isFlashOn.value ? FlashMode.always : FlashMode.off,
        );
        print('🔍 Getting zoom levels...');
        minZoom.value = await cameraController!.getMinZoomLevel();
        maxZoom.value = await cameraController!.getMaxZoomLevel();
        currentZoom.value = minZoom.value;
        print('🔍 Zoom range: ${minZoom.value} - ${maxZoom.value}');
      }
      isCameraInitialized.value = true;
      print('✅ Camera setup complete');
    } catch (e, stackTrace) {
      print('❌ Camera setup error: $e');
      print('Stack trace: $stackTrace');
      isCameraInitialized.value = false;
      errorToast('Camera initialization failed: $e');
    }
  }
  void _updateStatusBar() {
    final isLeakySnap = cameraName.value == 'LeakySnap';
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarBrightness: isLeakySnap ? Brightness.dark : Brightness.light,
        statusBarIconBrightness: isLeakySnap
            ? Brightness.light
            : Brightness.dark,
      ),
    );
  }
  Future<void> _checkFirstTime() async {
    try {
      final db = Get.find<DatabaseService>();
      showFirstPhotoTip.value = await db.database.shouldShowFirstPhotoTip();
    } catch (e) {
    }
  }
  Future<void> _disposeCamera() async {
    if (cameraController != null) {
      print('🗑️ Disposing camera controller...');
      isCameraInitialized.value = false;
      _isInitializing = false;
      try {
        await cameraController!.dispose();
      } catch (e) {
        print('⚠️ Error disposing camera: $e');
      }
      cameraController = null;
      print('✅ Camera disposed');
    }
  }
  Future<void> _loadSettings() async {
    try {
      final db = Get.find<DatabaseService>();
      isFlashOn.value = await db.database.isFlashEnabled();
      isTimerOn.value = await db.database.isTimerEnabled();
      final ratio = await db.database.getCurrentLensRatio();
      const ratioKeys = ['mini', 'circle', 'wide', 'square'];
      final idx = ratioKeys.indexOf(ratio);
      if (idx >= 0) selectedAspectRatio.value = idx;
      final cameraId = await db.database.getCurrentCameraId();
      if (cameraId != null && cameraId.isNotEmpty) {
        currentCameraId.value = cameraId;
        final camera = await db.database.getCameraById(cameraId);
        if (camera != null) cameraName.value = camera.name;
      }
      final paperId = await db.database.getCurrentPaperId();
      if (paperId != null && paperId.isNotEmpty) {
        currentPaperId.value = paperId;
      }
    } catch (e) {
    }
  }
  Future<void> onFlashTap() async {
    isFlashOn.toggle();
    try {
      if (cameraController?.value.isInitialized == true) {
        await cameraController!.setFlashMode(
          isFlashOn.value ? FlashMode.always : FlashMode.off,
        );
      }
      final db = Get.find<DatabaseService>();
      await db.database.setFlashEnabled(isFlashOn.value);
    } catch (e) {
      errorToast('Failed to toggle flash');
    }
  }
  Future<void> onTimerTap() async {
    if (isCountingDown.value) {
      _cancelCountdown();
      return;
    }
    isTimerOn.toggle();
    try {
      final db = Get.find<DatabaseService>();
      await db.database.setTimerEnabled(isTimerOn.value);
    } catch (e) {
    }
  }
  Future<void> onAspectRatioTap(int i) async {
    selectedAspectRatio.value = i;
    try {
      final db = Get.find<DatabaseService>();
      const ratioKeys = ['mini', 'circle', 'wide', 'square'];
      await db.database.setCurrentLensRatio(ratioKeys[i]);
    } catch (e) {
    }
  }
  Future<void> onFlipTap() async {
    if (cameras.length < 2 || !isCameraInitialized.value) return;
    try {
      isFrontCamera.toggle();
      final camera = cameras.firstWhere(
        (c) => isFrontCamera.value
            ? c.lensDirection == CameraLensDirection.front
            : c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      isCameraInitialized.value = false;
      await _setupCamera(camera);
    } catch (e) {
      errorToast('Failed to switch camera');
    }
  }
  Future<void> onZoomChange(double zoom) async {
    if (!isCameraInitialized.value) return;
    try {
      final clampedZoom = zoom.clamp(minZoom.value, maxZoom.value);
      await cameraController!.setZoomLevel(clampedZoom);
      currentZoom.value = clampedZoom;
    } catch (e) {
    }
  }
  void onShutterTap() {
    if (isCountingDown.value) return;
    if (showFirstPhotoTip.value) {
      showFirstPhotoTip.value = false;
      try {
        Get.find<DatabaseService>().database.setFirstPhotoTipShown();
      } catch (e) {
      }
    }
    if (isTimerOn.value) {
      _startCountdown();
    } else {
      _navigateToCameraResult();
    }
  }
  void _startCountdown() {
    timerCount.value = 3;
    isCountingDown.value = true;
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      timerCount.value--;
      if (timerCount.value <= 0) {
        timer.cancel();
        isCountingDown.value = false;
        _navigateToCameraResult();
      }
    });
  }
  void _cancelCountdown() {
    _countdownTimer?.cancel();
    isCountingDown.value = false;
    timerCount.value = 0;
  }
  Future<void> _navigateToCameraResult() async {
    if (!isCameraInitialized.value) {
      errorToast('Camera not ready');
      return;
    }
    try {
      final xFile = await cameraController!.takePicture();
      final processedImagePath = await _processPhoto(xFile.path);
      if (processedImagePath == null) {
        errorToast('Failed to process photo');
        return;
      }
      const ratioKeys = ['mini', 'circle', 'wide', 'square'];
      Get.toNamed(
        '/camera_result',
        arguments: {
          'imagePath': processedImagePath,
          'cameraId': currentCameraId.value,
          'paperId': currentPaperId.value,
          'lensRatio': ratioKeys[selectedAspectRatio.value],
        },
      );
    } catch (e) {
      errorToast('Failed to take photo');
    }
  }
  Future<String?> _processPhoto(String imagePath) async {
    try {
      final bytes = await File(imagePath).readAsBytes();
      var image = img.decodeImage(bytes);
      if (image == null) return null;
      const ratioKeys = ['mini', 'circle', 'wide', 'square'];
      image = ImageProcessor.cropToRatio(
        image,
        ratioKeys[selectedAspectRatio.value],
      );
      image = ImageProcessor.applyCameraFilter(image, currentCameraId.value);
      print('📸 Image processed - size: ${image.width}x${image.height}');
      final tempDir = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final processedPath = '${tempDir.path}/photo_$timestamp.jpg';
      await File(processedPath).writeAsBytes(img.encodeJpg(image, quality: 95));
      return processedPath;
    } catch (e) {
      return null;
    }
  }
  void onFilmBarTap() {
    Get.toNamed('/camera_select');
  }
  Future<void> refreshCameraInfo() async {
    await _loadSettings();
  }
  void _setStatusBarBlack() {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarBrightness: Brightness.light,
        statusBarIconBrightness: Brightness.dark,
      ),
    );
  }
}
