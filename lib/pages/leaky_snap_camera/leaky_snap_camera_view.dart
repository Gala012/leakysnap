import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:camera/camera.dart';
import '../../main.dart';
import 'leaky_snap_camera_logic.dart';
class LeakySnapCameraView extends StatefulWidget {
  const LeakySnapCameraView({super.key});
  @override
  State<LeakySnapCameraView> createState() => _LeakySnapCameraViewState();
}
class _LeakySnapCameraViewState extends State<LeakySnapCameraView>
    with RouteAware {
  LeakySnapCameraLogic get controller => Get.find<LeakySnapCameraLogic>();
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) {
      routeObserver.subscribe(this, route);
    }
  }
  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }
  @override
  void didPopNext() {
    controller.onPageResumed();
  }
  @override
  void didPushNext() {
    controller.onPagePausing();
  }
  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarBrightness: Brightness.dark,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(
          0xFF222222,
        ),
        body: Column(
          children: [
            _buildCameraTop(),
            Expanded(child: _buildViewfinderFrame()),
            _buildBottomBody(),
          ],
        ),
      ),
    );
  }
  Widget _buildCameraTop() {
    return Container(
      color: const Color(0xFF222222),
      padding: EdgeInsets.only(
        top: ScreenUtil().statusBarHeight + 10.h,
        bottom: 10.h,
        left: 20.w,
        right: 20.w,
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              Get.toNamed('/settings');
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: const Color(0xFF292929),
                borderRadius: BorderRadius.circular(12.r),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(Icons.settings, color: Colors.white, size: 18.w),
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Center(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: Colors.black38,
                  borderRadius: BorderRadius.circular(6.r),
                  border: Border.all(color: Colors.white12),
                ),
                child: Text(
                  'LeakySnap',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14.sp,
                    fontFamily: 'SpecialElite',
                    letterSpacing: 3,
                  ),
                ),
              ),
            ),
          ),
          Obx(
            () => GestureDetector(
              onTap: controller.onFlashTap,
              child: Padding(
                padding: EdgeInsets.only(right: 18.w),
                child: Icon(
                  controller.isFlashOn.value ? Icons.flash_on : Icons.flash_off,
                  color: controller.isFlashOn.value
                      ? const Color(0xFFFFC107)
                      : Colors.white70,
                  size: 26.w,
                ),
              ),
            ),
          ),
          Obx(
            () => GestureDetector(
              onTap: controller.onTimerTap,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    Icons.timer_outlined,
                    color: controller.isTimerOn.value
                        ? const Color(0xFF4CAF50)
                        : Colors.white70,
                    size: 26.w,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildViewfinderFrame() {
    return Obx(() {
      final dimensions = _getViewfinderDimensions(
        controller.selectedAspectRatio.value,
      );
      return Container(
        width: double.infinity,
        color: const Color(0xFF222222),
        child: Center(
          child: Container(
            width: dimensions['width'],
            height: dimensions['height'],
            margin: EdgeInsets.only(bottom: 20.h),
            decoration: BoxDecoration(
              color: const Color(0xFF111111),
              borderRadius: dimensions['borderRadius'],
              border: Border.all(color: const Color(0xFF444444), width: 4),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black87,
                  blurRadius: 20,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: dimensions['clipRadius'],
              child: _buildViewfinder(),
            ),
          ),
        ),
      );
    });
  }
  Map<String, dynamic> _getViewfinderDimensions(int ratioIndex) {
    double width;
    double height;
    BorderRadius borderRadius;
    BorderRadius clipRadius;
    switch (ratioIndex) {
      case 0:
        width = 240.w;
        height = 340.h;
        borderRadius = BorderRadius.circular(16.r);
        clipRadius = BorderRadius.circular(12.r);
        break;
      case 1:
        final diameter = 320.w;
        width = diameter;
        height = diameter;
        borderRadius = BorderRadius.circular(diameter / 2 + 4);
        clipRadius = BorderRadius.circular(diameter / 2);
        break;
      case 2:
        width = 360.w;
        height = 260.h;
        borderRadius = BorderRadius.circular(16.r);
        clipRadius = BorderRadius.circular(12.r);
        break;
      case 3:
        width = 320.w;
        height = 320.h;
        borderRadius = BorderRadius.circular(16.r);
        clipRadius = BorderRadius.circular(12.r);
        break;
      default:
        width = 320.w;
        height = 380.h;
        borderRadius = BorderRadius.circular(16.r);
        clipRadius = BorderRadius.circular(12.r);
    }
    return {
      'width': width,
      'height': height,
      'borderRadius': borderRadius,
      'clipRadius': clipRadius,
    };
  }
  Widget _buildViewfinder() {
    return Obx(() {
      if (!controller.isCameraInitialized.value ||
          controller.cameraController == null ||
          !controller.cameraController!.value.isInitialized) {
        return Container(
          color: Colors.black,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: Colors.white70),
                SizedBox(height: 16.h),
                Text(
                  'Loading camera...',
                  style: TextStyle(color: Colors.white70, fontSize: 14.sp),
                ),
              ],
            ),
          ),
        );
      }
      return GestureDetector(
        onScaleUpdate: (details) {
          final newZoom = controller.currentZoom.value * details.scale;
          controller.onZoomChange(newZoom);
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            Obx(() {
              if (!controller.isCameraInitialized.value ||
                  controller.cameraController == null ||
                  !controller.cameraController!.value.isInitialized) {
                return Container(color: Colors.black);
              }
              return ColorFiltered(
                colorFilter: ColorFilter.matrix(
                  controller.getCameraColorMatrix(),
                ),
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width:
                        controller.cameraController!.value.previewSize!.height,
                    height:
                        controller.cameraController!.value.previewSize!.width,
                    child: CameraPreview(controller.cameraController!),
                  ),
                ),
              );
            }),
            Positioned(
              bottom: 12.h,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Obx(
                    () => Text(
                      '${controller.currentZoom.value.toStringAsFixed(1)}x',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Obx(() {
              if (controller.isCountingDown.value) {
                return Container(
                  color: Colors.black38,
                  child: Center(
                    child: Text(
                      '${controller.timerCount.value}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 100.sp,
                        fontWeight: FontWeight.w200,
                        shadows: const [
                          Shadow(color: Colors.black54, blurRadius: 15),
                        ],
                      ),
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            }),
          ],
        ),
      );
    });
  }
  Widget _buildBottomBody() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFEDE8E0), Color(0xFFF5F1EA)],
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(26.r),
          topRight: Radius.circular(26.r),
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black45,
            blurRadius: 18,
            offset: Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildRainbowBand(),
          SizedBox(height: 22.h),
          _buildControlRow(),
          SizedBox(height: 22.h),
          _buildFilmSlot(),
        ],
      ),
    );
  }
  Widget _buildRainbowBand() {
    return ClipRRect(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(26.r),
        topRight: Radius.circular(26.r),
      ),
      child: SizedBox(
        height: 9.h,
        child: Row(
          children: [
            _bandSegment(const Color(0xFFE53935)),
            _bandSegment(const Color(0xFFFF9800)),
            _bandSegment(const Color(0xFFFFEB3B)),
            _bandSegment(const Color(0xFF43A047)),
            _bandSegment(const Color(0xFF1E88E5)),
          ],
        ),
      ),
    );
  }
  Widget _bandSegment(Color color) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color, Color.lerp(color, Colors.black, 0.18)!],
          ),
        ),
      ),
    );
  }
  Widget _buildControlRow() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 28.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildFlipButton(),
          _buildScrollableAspectRatioBar(),
          _buildShutterButtonWithTip(),
        ],
      ),
    );
  }
  Widget _buildFlipButton() {
    return GestureDetector(
      onTap: controller.onFlipTap,
      child: Container(
        width: 50.w,
        height: 50.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFDDD7CE), Color(0xFFC5BEB4)],
          ),
          border: Border.all(color: Colors.white60, width: 1.5),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
            BoxShadow(
              color: Colors.white70,
              blurRadius: 2,
              offset: Offset(-1, -1),
            ),
          ],
        ),
        child: Icon(
          Icons.flip_camera_ios_outlined,
          color: const Color(0xFF3A3A3A),
          size: 22.w,
        ),
      ),
    );
  }
  Widget _buildScrollableAspectRatioBar() {
    return Container(
      width: 168.w,
      height: 50.h,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.6),
        borderRadius: BorderRadius.circular(25.h),
        border: Border.all(color: Colors.black.withOpacity(0.07)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
          const BoxShadow(
            color: Colors.white,
            blurRadius: 2,
            offset: Offset(0, -1),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 6.w),
          child: Obx(
            () => Row(
              children: controller.aspectRatios.asMap().entries.map((e) {
                final isSelected =
                    controller.selectedAspectRatio.value == e.key;
                return GestureDetector(
                  onTap: () => controller.onAspectRatioTap(e.key),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: EdgeInsets.symmetric(
                      horizontal: 3.w,
                      vertical: 7.h,
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF2A2A2A)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(18.r),
                    ),
                    child: Center(
                      child: Text(
                        e.value,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF888888),
                          fontSize: 12.sp,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildShutterButtonWithTip() {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        _buildShutterIcon(),
        Obx(() {
          if (controller.showFirstPhotoTip.value) {
            return Positioned(
              bottom: 78.h,
              right: -10.w,
              child: _buildHintBubble(),
            );
          }
          return const SizedBox.shrink();
        }),
      ],
    );
  }
  Widget _buildShutterIcon() {
    return GestureDetector(
      onTap: controller.onShutterTap,
      child: SizedBox(
        width: 62.w,
        height: 68.h,
        child: CustomPaint(painter: _ShutterButtonPainter()),
      ),
    );
  }
  Widget _buildHintBubble() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: const Color(0xFFE53935),
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 4)),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Text(
            'Tap the shutter\nTake your first photo',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
          Positioned(
            bottom: -16.h,
            child: CustomPaint(
              size: Size(14.w, 8.h),
              painter: _TrianglePainter(color: const Color(0xFFE53935)),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildFilmSlot() {
    return GestureDetector(
      onTap: controller.onFilmBarTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2A2A2A), Color(0xFF141414)],
          ),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(12.r),
            topRight: Radius.circular(12.r),
          ),
          boxShadow: const [
            BoxShadow(
              color: Colors.black54,
              blurRadius: 10,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.only(top: 12.h, left: 24.w, right: 24.w),
              child: Row(
                children: List.generate(
                  14,
                  (i) => Expanded(
                    child: Container(
                      height: 2.5.h,
                      margin: EdgeInsets.symmetric(horizontal: 1.5.w),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.07),
                        borderRadius: BorderRadius.circular(1.r),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 10.h),
              child: Obx(
                () => Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 8.w,
                      height: 8.w,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFFE53935),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xFFE53935),
                            blurRadius: 6,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Text(
                      controller.cameraName.value,
                      style: TextStyle(
                        color: const Color(0xFFDDD8CF),
                        fontSize: 13.sp,
                        fontFamily: 'SpecialElite',
                        letterSpacing: 2.5,
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Icon(
                      Icons.expand_less_rounded,
                      color: const Color(0xFFDDD8CF).withOpacity(0.6),
                      size: 18.w,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
class _TrianglePainter extends CustomPainter {
  final Color color;
  _TrianglePainter({required this.color});
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, paint);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
class _ShutterButtonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = Radius.circular(w * 0.18);
    final platePaint = Paint()
      ..color = const Color(0xFF2C2C2C)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(2, 4, w - 4, h - 4), r),
      platePaint,
    );
    final basePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF484848), Color(0xFF1A1A1A)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(0, 2, w, h - 2), r),
      basePaint,
    );
    final ringPaint = Paint()
      ..color = Colors.black54
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(5, 7, w - 10, h - 12),
        Radius.circular(w * 0.12),
      ),
      ringPaint,
    );
    final faceRect = Rect.fromLTWH(6, 8, w - 12, h - 14);
    final faceRR = RRect.fromRectAndRadius(faceRect, Radius.circular(w * 0.10));
    final facePaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.35, -0.4),
        radius: 0.9,
        colors: [Color(0xFFEF5350), Color(0xFFC62828)],
      ).createShader(faceRect);
    canvas.drawRRect(faceRR, facePaint);
    final ribCount = 7;
    final ribSpacing = faceRect.width / (ribCount + 1);
    final ribPaintLight = Paint()
      ..color = Colors.white.withOpacity(0.06)
      ..strokeWidth = 1.5;
    final ribPaintShadow = Paint()
      ..color = Colors.black.withOpacity(0.18)
      ..strokeWidth = 1.0;
    for (int i = 1; i <= ribCount; i++) {
      final x = faceRect.left + ribSpacing * i;
      canvas.drawLine(
        Offset(x, faceRect.top + 2),
        Offset(x, faceRect.bottom - 2),
        ribPaintShadow,
      );
      canvas.drawLine(
        Offset(x + 1, faceRect.top + 2),
        Offset(x + 1, faceRect.bottom - 2),
        ribPaintLight,
      );
    }
    final highlightPaint = Paint()
      ..shader =
          LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white.withOpacity(0.28),
              Colors.white.withOpacity(0.0),
            ],
          ).createShader(
            Rect.fromLTWH(
              faceRect.left,
              faceRect.top,
              faceRect.width,
              faceRect.height * 0.4,
            ),
          );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          faceRect.left,
          faceRect.top,
          faceRect.width,
          faceRect.height * 0.38,
        ),
        Radius.circular(w * 0.10),
      ),
      highlightPaint,
    );
    final bottomPaint = Paint()
      ..shader =
          LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.transparent, Colors.black.withOpacity(0.3)],
          ).createShader(
            Rect.fromLTWH(
              faceRect.left,
              faceRect.bottom - faceRect.height * 0.3,
              faceRect.width,
              faceRect.height * 0.3,
            ),
          );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          faceRect.left,
          faceRect.bottom - faceRect.height * 0.3,
          faceRect.width,
          faceRect.height * 0.3,
        ),
        Radius.circular(w * 0.1),
      ),
      bottomPaint,
    );
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
