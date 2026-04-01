import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../db_leaky_snap/index.dart';
import '../../main.dart';
import 'leaky_snap_gallery_logic.dart';
class LeakySnapGalleryView extends GetView<LeakySnapGalleryLogic> {
  const LeakySnapGalleryView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(child: _buildPhotoGrid()),
          _buildBottomBar(),
        ],
      ),
    );
  }
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: bgColor,
      title: const Text('Photos'),
      actions: [
        Obx(
          () => controller.isSelectMode.value
              ? TextButton(
                  onPressed: controller.onCancelSelectTap,
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      color: accentColor,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              : TextButton(
                  onPressed: controller.onSelectTap,
                  child: Text(
                    'Select',
                    style: TextStyle(
                      color: textColor.withOpacity(0.7),
                      fontSize: 14.sp,
                    ),
                  ),
                ),
        ),
      ],
    );
  }
  Widget _buildPhotoGrid() {
    return Obx(() {
      final photos = controller.photos;
      if (photos.isEmpty) {
        return _buildEmptyState();
      }
      final itemCount = photos.length + 2;
      return GridView.builder(
        padding: EdgeInsets.all(12.w),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 8.w,
          mainAxisSpacing: 8.w,
          childAspectRatio: 0.82,
        ),
        itemCount: itemCount,
        itemBuilder: (_, i) {
          if (i == 0) return _buildImportCell();
          if (i == 1) return _buildCollageCell();
          return _buildPhotoCell(photos[i - 2]);
        },
      );
    });
  }
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80.w,
            height: 80.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: textColor.withOpacity(0.05),
            ),
            child: Icon(
              Icons.photo_library_outlined,
              color: textColor.withOpacity(0.3),
              size: 36.w,
            ),
          ),
          SizedBox(height: 16.h),
          Text(
            'No Photos Yet',
            style: TextStyle(
              color: textColor.withOpacity(0.5),
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Take photos or import from gallery',
            style: TextStyle(
              color: textColor.withOpacity(0.35),
              fontSize: 13.sp,
            ),
          ),
          SizedBox(height: 24.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: controller.onImportTap,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 12.h,
                  ),
                  decoration: BoxDecoration(
                    color: primaryColor,
                    borderRadius: BorderRadius.circular(20.h),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.photo_library,
                        color: Colors.white,
                        size: 18.w,
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        'Import Photos',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  Widget _buildImportCell() {
    return GestureDetector(
      onTap: controller.onImportTap,
      child: Container(
        decoration: BoxDecoration(
          color: highlightColor,
          borderRadius: BorderRadius.circular(8.w),
          border: Border.all(color: textColor.withOpacity(0.15), width: 1.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 36.w,
              height: 36.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: primaryColor.withOpacity(0.15),
              ),
              child: Icon(Icons.add, color: primaryColor, size: 22.w),
            ),
            SizedBox(height: 6.h),
            Text(
              'Import',
              style: TextStyle(
                color: textColor.withOpacity(0.7),
                fontSize: 11.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildCollageCell() {
    return GestureDetector(
      onTap: controller.onCollageTap,
      child: Container(
        decoration: BoxDecoration(
          color: accentColor.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8.w),
          border: Border.all(color: accentColor.withOpacity(0.25), width: 1.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 36.w,
              height: 36.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accentColor.withOpacity(0.15),
              ),
              child: Icon(
                Icons.grid_view_rounded,
                color: accentColor,
                size: 20.w,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              'Collage',
              style: TextStyle(
                color: accentColor,
                fontSize: 11.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildPhotoCell(PhotoEntity photo) {
    return Obx(() {
      final isSelected = controller.selectedIds.contains(photo.photoId);
      return GestureDetector(
        onTap: () => controller.onPhotoTap(photo),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.25),
                borderRadius: BorderRadius.circular(4.w),
                border: Border.all(
                  color: isSelected ? accentColor : Colors.transparent,
                  width: 2.5,
                ),
              ),
              child: Column(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(2.w),
                      ),
                      child: _buildPhotoImage(
                        photo.imagePath,
                        previewPath: photo.previewImagePath,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (controller.isSelectMode.value)
              Positioned(
                top: 6.h,
                right: 6.w,
                child: Container(
                  width: 20.w,
                  height: 20.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected
                        ? accentColor
                        : Colors.white.withOpacity(0.7),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: isSelected
                      ? Icon(Icons.check, color: Colors.white, size: 12.w)
                      : null,
                ),
              ),
          ],
        ),
      );
    });
  }
  Widget _buildPhotoImage(String imagePath, {String? previewPath}) {
    final displayPath = (previewPath != null && previewPath.isNotEmpty)
        ? previewPath
        : imagePath;
    final file = File(displayPath);
    if (file.existsSync()) {
      return Image.file(
        file,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildPhotoPlaceholder(),
      );
    }
    return _buildPhotoPlaceholder();
  }
  Widget _buildPhotoPlaceholder() {
    return Container(
      color: textColor.withOpacity(0.1),
      child: Icon(
        Icons.broken_image_outlined,
        color: textColor.withOpacity(0.3),
        size: 24.w,
      ),
    );
  }
  Widget _buildBottomBar() {
    return Obx(() {
      final count = controller.photos.length;
      final isSelectMode = controller.isSelectMode.value;
      final selectedCount = controller.selectedIds.length;
      return Container(
        padding: EdgeInsets.only(
          top: 10.h,
          bottom: 10.h,
          left: 16.w,
          right: 16.w,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          border: Border(
            top: BorderSide(color: textColor.withOpacity(0.08), width: 1),
          ),
        ),
        child: isSelectMode
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$selectedCount selected',
                    style: TextStyle(
                      color: textColor.withOpacity(0.6),
                      fontSize: 13.sp,
                    ),
                  ),
                  SizedBox(width: 24.w),
                  if (selectedCount > 0)
                    GestureDetector(
                      onTap: controller.onDeleteSelectedTap,
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline,
                            color: accentColor,
                            size: 18.w,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            'Delete',
                            style: TextStyle(
                              color: accentColor,
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              )
            : Center(
                child: Text(
                  '$count photos',
                  style: TextStyle(
                    color: textColor.withOpacity(0.4),
                    fontSize: 12.sp,
                  ),
                ),
              ),
      );
    });
  }
}
