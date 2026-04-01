import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../db_leaky_snap/index.dart';
import '../../main.dart';
import '../../utils/index.dart';
import 'leaky_snap_camera_result_logic.dart';
class LeakySnapCameraResultView extends GetView<LeakySnapCameraResultLogic> {
  const LeakySnapCameraResultView({super.key});
  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.checkPaperUpdate();
    });
    return Scaffold(
      backgroundColor: Color(0xFF222222),
      appBar: AppBar(
        backgroundColor: Color(0xFF222222),
        title: const Text('Result', style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: Icon(
            Icons.keyboard_arrow_down,
            size: 28.w,
            color: Colors.white,
          ),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.download, size: 22.w, color: Colors.white),
            onPressed: controller.onSaveToGalleryTap,
            tooltip: 'Save to Gallery',
          ),
        ],
      ),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Expanded(child: _buildPhotoPreview()),
                _buildPaperSelector(),
                _buildSaveButton(),
              ],
            ),
            Obx(
              () => controller.showTip.value
                  ? _buildTipOverlay()
                  : const SizedBox(),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildPhotoPreview() {
    return Center(
      child: SingleChildScrollView(
        child: Obx(() {
          if (controller.isLoading.value) {
            return Container(
              margin: EdgeInsets.symmetric(vertical: 20.h),
              width: 280.w,
              height: 360.h,
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Center(
                child: CircularProgressIndicator(color: primaryColor),
              ),
            );
          }
          final papers = controller.papers;
          final selectedId = controller.selectedPaperId.value;
          PaperEntity? selectedPaper;
          try {
            selectedPaper = papers.firstWhereOrNull(
              (p) => p.paperId == selectedId,
            );
          } catch (_) {}
          final paperColor = selectedPaper != null
              ? colorFromHex(selectedPaper.colorHex)
              : const Color(0xFFE87A5A);
          final hasFrameImage =
              selectedPaper?.frameImagePath.isNotEmpty ?? false;
          final photoSize = _getSizeByRatio(controller.lensRatio);
          final paperPadding = 12.w;
          final bottomHeight = 50.h;
          final paperWidth = photoSize['width']! + (paperPadding * 2.4);
          final paperHeight =
              photoSize['height']! + paperPadding + 6.w + bottomHeight;
          return RepaintBoundary(
            key: controller.previewKey,
            child: Container(
            margin: EdgeInsets.symmetric(vertical: 20.h),
            width: paperWidth,
            height: paperHeight,
            decoration: BoxDecoration(
              color: paperColor,
              borderRadius: BorderRadius.circular(8.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.5),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
              image: hasFrameImage
                  ? DecorationImage(
                      image: AssetImage(selectedPaper?.frameImagePath ?? ''),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  margin: EdgeInsets.fromLTRB(12.w, 12.w, 12.w, 6.w),
                  child: _buildPhotoWithShape(),
                ),
                Container(
                  height: 50.h,
                  decoration: BoxDecoration(
                    color: hasFrameImage ? Colors.transparent : paperColor,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(8.r),
                      bottomRight: Radius.circular(8.r),
                    ),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'LeakySnap',
                        style: TextStyle(
                          color: darkColor.withOpacity(0.3),
                          fontSize: 9.sp,
                          fontFamily: 'SpecialElite',
                        ),
                      ),
                      Obx(
                        () => Text(
                          controller.cameraName.value,
                          style: TextStyle(
                            color: darkColor.withOpacity(0.3),
                            fontSize: 9.sp,
                            fontFamily: 'SpecialElite',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            ),
          );
        }),
      ),
    );
  }
  Widget _buildPhotoWithShape() {
    final imagePath = controller.imagePath;
    final lensRatio = controller.lensRatio;
    if (imagePath == null || imagePath.isEmpty) {
      return _buildPlaceholder(lensRatio);
    }
    final file = File(imagePath);
    if (!file.existsSync()) {
      return _buildPlaceholder(lensRatio);
    }
    return _buildPhotoByRatio(imagePath, lensRatio);
  }
  Widget _buildPlaceholder(String ratio) {
    final size = _getSizeByRatio(ratio);
    return Container(
      width: size['width'],
      height: size['height'],
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: ratio == 'circle'
            ? BorderRadius.circular(size['width']! / 2)
            : BorderRadius.circular(4.r),
      ),
      child: Center(
        child: Icon(
          Icons.image_not_supported,
          size: 48.w,
          color: Colors.white.withOpacity(0.3),
        ),
      ),
    );
  }
  Map<String, double> _getSizeByRatio(String ratio) {
    switch (ratio) {
      case 'circle':
        return {'width': 220.w, 'height': 220.w};
      case 'square':
        return {'width': 220.w, 'height': 220.w};
      case 'mini':
        return {'width': 220.w, 'height': 290.w};
      case 'wide':
        return {'width': 260.w, 'height': 160.w};
      default:
        return {'width': 220.w, 'height': 220.w};
    }
  }
  Widget _buildPhotoByRatio(String imagePath, String ratio) {
    final size = _getSizeByRatio(ratio);
    final imageFile = File(imagePath);
    Widget imageWidget = Image.file(
      imageFile,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: Colors.red.withOpacity(0.3),
          child: Center(
            child: Icon(Icons.broken_image, size: 48.w, color: Colors.white),
          ),
        );
      },
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        return child;
      },
    );
    Widget photoWidget;
    switch (ratio) {
      case 'circle':
        photoWidget = SizedBox(
          width: size['width'],
          height: size['height'],
          child: ClipOval(child: imageWidget),
        );
        break;
      case 'mini':
      case 'wide':
      case 'square':
        photoWidget = SizedBox(
          width: size['width'],
          height: size['height'],
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4.r),
            child: imageWidget,
          ),
        );
        break;
      default:
        photoWidget = SizedBox(
          width: size['width'],
          height: size['height'],
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4.r),
            child: imageWidget,
          ),
        );
    }
    return photoWidget;
  }
  Widget _buildPaperSelector() {
    return GestureDetector(
      onTap: controller.onPaperSectionTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 28.w, vertical: 14.h),
        padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 12.w),
        decoration: BoxDecoration(
          color: const Color(0xFF363636),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Colors.white.withOpacity(0.10)),
        ),
        child: Row(
          children: [
            Obx(() {
              final papers = controller.papers;
              final selectedId = controller.selectedPaperId.value;
              PaperEntity? selectedPaper;
              try {
                selectedPaper = papers.firstWhereOrNull(
                  (p) => p.paperId == selectedId,
                );
              } catch (_) {}
              if (selectedPaper != null) {
                return Row(
                  children: [
                    Container(
                      width: 24.w,
                      height: 24.w,
                      decoration: BoxDecoration(
                        color: colorFromHex(selectedPaper.colorHex),
                        borderRadius: BorderRadius.circular(4.w),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Paper',
                          style: TextStyle(
                            color: primaryColor.withOpacity(0.7),
                            fontSize: 12.sp,
                            fontFamily: 'SpecialElite',
                          ),
                        ),
                        Text(
                          selectedPaper.name,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              }
              return Text(
                'Select Paper',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 12.sp,
                ),
              );
            }),
            const Spacer(),
            Text(
              'Tap to edit',
              style: TextStyle(
                color: Colors.white.withOpacity(0.4),
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(width: 4.w),
            Icon(
              Icons.chevron_right,
              color: Colors.white.withOpacity(0.5),
              size: 20.w,
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildSaveButton() {
    return Container(
      padding: EdgeInsets.only(left: 24.w, right: 24.w, top: 12.h),
      child: GestureDetector(
        onTap: controller.onSaveTap,
        child: IntrinsicWidth(
          child: Container(
            height: 60.h,
            padding: EdgeInsets.symmetric(horizontal: 48.w),
            decoration: BoxDecoration(
              color: accentColor,
              borderRadius: BorderRadius.circular(32.h),
              boxShadow: [
                BoxShadow(
                  color: accentColor.withOpacity(0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Text(
                'Save to Library',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildTipOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(0.6),
        child: Center(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 32.w),
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(16.w),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Quick Paper Switch',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'SpecialElite',
                      ),
                    ),
                    GestureDetector(
                      onTap: controller.onCloseTip,
                      child: Icon(
                        Icons.close,
                        color: textColor.withOpacity(0.5),
                        size: 20.w,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                Text(
                  'Swipe the paper strip below to quickly switch paper frames before saving.',
                  style: TextStyle(
                    color: textColor.withOpacity(0.6),
                    fontSize: 13.sp,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: 16.h),
                Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: textColor.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(10.w),
                    border: Border.all(color: textColor.withOpacity(0.1)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Auto-save after shoot',
                        style: TextStyle(
                          color: textColor.withOpacity(0.7),
                          fontSize: 13.sp,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),
                GestureDetector(
                  onTap: controller.onCloseTip,
                  child: Container(
                    width: double.infinity,
                    height: 44.h,
                    decoration: BoxDecoration(
                      color: textColor,
                      borderRadius: BorderRadius.circular(22.h),
                    ),
                    child: Center(
                      child: Text(
                        'Got it',
                        style: TextStyle(
                          color: highlightColor,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
