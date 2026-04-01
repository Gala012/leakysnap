import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../main.dart';
import 'leaky_snap_gallery_collage_logic.dart';
class LeakySnapGalleryCollageView
    extends GetView<LeakySnapGalleryCollageLogic> {
  const LeakySnapGalleryCollageView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        title: const Text('Create Collage'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, size: 18.w, color: textColor),
          onPressed: () => Get.back(),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Text(
              'Choose a Layout',
              style: TextStyle(
                color: textColor.withOpacity(0.5),
                fontSize: 12.sp,
                letterSpacing: 0.5,
              ),
            ),
          ),
          SizedBox(height: 180.h, child: _buildTemplateGrid()),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Select Photos',
                  style: TextStyle(
                    color: textColor.withOpacity(0.5),
                    fontSize: 12.sp,
                    letterSpacing: 0.5,
                  ),
                ),
                Obx(() {
                  final template = controller.templates.firstWhereOrNull(
                    (t) => t.templateId == controller.selectedTemplateId.value,
                  );
                  final required = template?.gridCount ?? 0;
                  final selected = controller.selectedSystemPhotoPaths.length;
                  return Text(
                    '$selected/$required',
                    style: TextStyle(
                      color: selected >= required
                          ? accentColor
                          : textColor.withOpacity(0.4),
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  );
                }),
              ],
            ),
          ),
          Expanded(child: _buildPhotoSelector()),
          _buildConfirmButton(),
        ],
      ),
    );
  }
  Widget _buildTemplateGrid() {
    return Obx(() {
      final selectedId = controller.selectedTemplateId.value;
      return ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        scrollDirection: Axis.horizontal,
        itemCount: controller.templates.length,
        itemBuilder: (_, i) {
          final t = controller.templates[i];
          final isSelected = selectedId == t.templateId;
          int rows = 2, cols = 2;
          final parts = t.layoutDescription.split('x');
          if (parts.length == 2) {
            rows = int.tryParse(parts[0]) ?? 2;
            cols = int.tryParse(parts[1]) ?? 2;
          }
          return GestureDetector(
            onTap: () {
              print('🎯 Tapping template: ${t.templateId}');
              controller.onTemplateTap(t);
            },
            child: Container(
              width: 140.w,
              margin: EdgeInsets.only(right: 12.w),
              decoration: BoxDecoration(
                color: isSelected
                    ? primaryColor.withOpacity(0.1)
                    : highlightColor,
                borderRadius: BorderRadius.circular(10.w),
                border: Border.all(
                  color: isSelected ? primaryColor : textColor.withOpacity(0.1),
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Stack(
                children: [
                  Center(child: _buildLayoutPreview(rows, cols)),
                  Positioned(
                    bottom: 8.h,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Text(
                        t.name,
                        style: TextStyle(
                          color: textColor.withOpacity(0.5),
                          fontSize: 11.sp,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }
  Widget _buildLayoutPreview(int rows, int cols) {
    final cellSize = 18.w;
    final spacing = 2.w;
    final width = cols * cellSize + (cols - 1) * spacing;
    final height = rows * cellSize + (rows - 1) * spacing;
    return Container(
      width: width,
      height: height,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          crossAxisSpacing: spacing,
          mainAxisSpacing: spacing,
        ),
        itemCount: rows * cols,
        itemBuilder: (_, __) => Container(
          decoration: BoxDecoration(
            color: textColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(2.w),
          ),
        ),
      ),
    );
  }
  Widget _buildPhotoSelector() {
    return Obx(() {
      final template = controller.templates.firstWhereOrNull(
        (t) => t.templateId == controller.selectedTemplateId.value,
      );
      if (template == null) {
        return Center(
          child: Text(
            'Select a template first',
            style: TextStyle(
              color: textColor.withOpacity(0.4),
              fontSize: 13.sp,
            ),
          ),
        );
      }
      final selectedPaths = controller.selectedSystemPhotoPaths;
      final requiredCount = template.gridCount;
      return Column(
        children: [
          if (selectedPaths.isNotEmpty) ...[
            SizedBox(
              height: 100.h,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                itemCount: selectedPaths.length,
                itemBuilder: (_, i) {
                  return Container(
                    width: 80.w,
                    margin: EdgeInsets.only(right: 8.w),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8.w),
                          child: Image.file(
                            File(selectedPaths[i]),
                            fit: BoxFit.cover,
                            width: 80.w,
                            height: 100.h,
                          ),
                        ),
                        Positioned(
                          top: 4.h,
                          right: 4.w,
                          child: GestureDetector(
                            onTap: () => controller.onRemovePhoto(i),
                            child: Container(
                              width: 20.w,
                              height: 20.w,
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.6),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 14.w,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 12.h),
          ],
          if (selectedPaths.length < requiredCount)
            GestureDetector(
              onTap: controller.onSelectFromGallery,
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 16.w),
                padding: EdgeInsets.symmetric(vertical: 16.h),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12.w),
                  border: Border.all(
                    color: primaryColor.withOpacity(0.3),
                    width: 1.5,
                    style: BorderStyle.solid,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_photo_alternate,
                      color: primaryColor,
                      size: 22.w,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      'Select from Gallery',
                      style: TextStyle(
                        color: primaryColor,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
    });
  }
  Widget _buildConfirmButton() {
    return Container(
      padding: EdgeInsets.only(
        left: 24.w,
        right: 24.w,
        top: 14.h,
        bottom: 14.h + ScreenUtil().bottomBarHeight,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(
          top: BorderSide(color: textColor.withOpacity(0.08), width: 1),
        ),
      ),
      child: Obx(() {
        final template = controller.templates.firstWhereOrNull(
          (t) => t.templateId == controller.selectedTemplateId.value,
        );
        final requiredCount = template?.gridCount ?? 0;
        final selectedCount = controller.selectedSystemPhotoPaths.length;
        final isReady =
            controller.selectedTemplateId.value.isNotEmpty &&
            selectedCount >= requiredCount;
        return GestureDetector(
          onTap: controller.onConfirmTap,
          child: Container(
            width: double.infinity,
            height: 52.h,
            decoration: BoxDecoration(
              color: isReady ? textColor : textColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(26.h),
            ),
            child: Center(
              child: Text(
                isReady ? 'Create Collage' : 'Select Template & Photos',
                style: TextStyle(
                  color: isReady ? highlightColor : textColor.withOpacity(0.4),
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
