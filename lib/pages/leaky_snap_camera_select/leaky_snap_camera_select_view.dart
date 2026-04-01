import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../db_leaky_snap/index.dart';
import '../../main.dart';
import 'leaky_snap_camera_select_logic.dart';
class LeakySnapCameraSelectView extends GetView<LeakySnapCameraSelectLogic> {
  const LeakySnapCameraSelectView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        title: const Text('Camera'),
        leading: IconButton(
          icon: Icon(Icons.keyboard_arrow_down, size: 28.w, color: textColor),
          onPressed: () => Get.back(),
        ),
      ),
      body: Column(
        children: [
          _buildSeriesFilter(),
          Expanded(child: _buildCameraList()),
          _buildGoShootButton(),
        ],
      ),
    );
  }
  Widget _buildSeriesFilter() {
    return Container(
      height: 34.h,
      margin: EdgeInsets.symmetric(vertical: 8.h),
      child: Obx(() {
        final series = controller.seriesList;
        final selected = controller.selectedSeries.value;
        return ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          itemCount: series.length,
          itemBuilder: (_, i) {
            final s = series[i];
            final isSelected = selected == s;
            return GestureDetector(
              onTap: () => controller.onSeriesTap(s),
              child: Container(
                margin: EdgeInsets.only(right: 8.w),
                padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: isSelected ? textColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(20.h),
                  border: Border.all(
                    color: isSelected ? textColor : textColor.withOpacity(0.25),
                    width: 1,
                  ),
                ),
                child: Text(
                  s,
                  style: TextStyle(
                    color: isSelected
                        ? highlightColor
                        : textColor.withOpacity(0.6),
                    fontSize: 13.sp,
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
  Widget _buildCameraList() {
    return Obx(
      () => ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        itemCount: controller.currentCameras.length,
        itemBuilder: (_, i) {
          final cam = controller.currentCameras[i];
          return _buildCameraCard(cam);
        },
      ),
    );
  }
  Widget _buildCameraCard(CameraEntity cam) {
    final id = cam.cameraId;
    final name = cam.name;
    final tag = cam.colorTone;
    return Obx(() {
      final isSelected = controller.selectedCameraId.value == id;
      return GestureDetector(
        onTap: () => controller.onCameraTap(cam),
        child: Container(
          margin: EdgeInsets.only(bottom: 12.h),
          height: 120.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.w),
            border: Border.all(
              color: isSelected
                  ? primaryColor.withOpacity(0.8)
                  : textColor.withOpacity(0.08),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14.w),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.asset(
                    cam.bodyImagePath,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) {
                      return Container(
                        color: darkColor,
                        child: Center(
                          child: Icon(
                            Icons.camera_alt,
                            size: 32.w,
                            color: textColor.withOpacity(0.3),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.3),
                          Colors.black.withOpacity(0.7),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(14.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            name,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'SpecialElite',
                              shadows: [
                                Shadow(
                                  color: Colors.black.withOpacity(0.5),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 6.h,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? primaryColor.withOpacity(0.9)
                                  : Colors.white.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(20.h),
                            ),
                            child: Text(
                              isSelected ? 'In Use' : 'Use',
                              style: TextStyle(
                                color: isSelected ? Colors.white : darkColor,
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tag,
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.9),
                                    fontSize: 12.sp,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black.withOpacity(0.5),
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
  Widget _buildGoShootButton() {
    return Container(
      padding: EdgeInsets.only(
        left: 24.w,
        right: 24.w,
        top: 16.h,
        bottom: 16.h + ScreenUtil().bottomBarHeight,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(
          top: BorderSide(color: textColor.withOpacity(0.08), width: 1),
        ),
      ),
      child: GestureDetector(
        onTap: controller.onGoShootTap,
        child: Container(
          width: double.infinity,
          height: 52.h,
          decoration: BoxDecoration(
            color: textColor,
            borderRadius: BorderRadius.circular(26.h),
          ),
          child: Center(
            child: Text(
              'Go Shoot  📷',
              style: TextStyle(
                color: highlightColor,
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
