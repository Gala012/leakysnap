import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../main.dart';
import '../../utils/index.dart';
import 'leaky_snap_gallery_collage_edit_logic.dart';
class LeakySnapGalleryCollageEditView
    extends GetView<LeakySnapGalleryCollageEditLogic> {
  const LeakySnapGalleryCollageEditView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        leading: IconButton(
          icon: Icon(Icons.close, size: 22.w, color: textColor),
          onPressed: controller.onCloseTap,
        ),
        title: Text(controller.isEditMode ? 'Edit Collage' : 'Collage Edit'),
        actions: [
          Obx(
            () => controller.isSaving.value
                ? Padding(
                    padding: EdgeInsets.only(right: 16.w),
                    child: SizedBox(
                      width: 20.w,
                      height: 20.w,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: accentColor,
                      ),
                    ),
                  )
                : TextButton(
                    onPressed: controller.onSaveTap,
                    child: Text(
                      'Save',
                      style: TextStyle(
                        color: accentColor,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (controller.isEditMode) _buildEditModeNotice(),
          Expanded(child: _buildCollagePreview()),
          _buildBottomTools(),
        ],
      ),
    );
  }
  Widget _buildEditModeNotice() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: accentColor.withOpacity(0.1),
        border: Border(
          bottom: BorderSide(color: accentColor.withOpacity(0.2), width: 1),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 16.w, color: accentColor),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              'Editing saved collage - Only paper color can be changed',
              style: TextStyle(
                color: accentColor,
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildCollagePreview() {
    return Center(
      child: Obx(() {
        final papers = controller.papers;
        final selectedId = controller.selectedPaperId.value;
        final selectedPaper = papers.firstWhereOrNull(
          (p) => p.paperId == selectedId,
        );
        final paperColor = selectedPaper != null
            ? colorFromHex(selectedPaper.colorHex)
            : const Color(0xFFF5F0E8);
        final spacing = controller.spacingValue.value * 8;
        return Container(
          margin: EdgeInsets.all(24.w),
          decoration: BoxDecoration(
            color: paperColor,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(spacing.w),
            child: _buildDynamicGrid(spacing),
          ),
        );
      }),
    );
  }
  Widget _buildDynamicGrid(double spacing) {
    final cols = controller.cols;
    final rows = controller.rows;
    return Column(
      children: List.generate(rows, (rowIndex) {
        return Expanded(
          child: Row(
            children: List.generate(cols, (colIndex) {
              final cellIndex = rowIndex * cols + colIndex;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: colIndex > 0 ? spacing.w : 0,
                    top: rowIndex > 0 ? spacing.h : 0,
                  ),
                  child: _buildCollageCell(cellIndex),
                ),
              );
            }),
          ),
        );
      }),
    );
  }
  Widget _buildCollageCell(int index) {
    return Obx(() {
      final photoPaths = controller.selectedPhotoPaths;
      final hasPhoto =
          index < photoPaths.length && photoPaths[index].isNotEmpty;
      final isEditMode = controller.isEditMode;
      return GestureDetector(
        onTap: isEditMode ? null : () => controller.onCellTap(index),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (hasPhoto)
              ClipRRect(
                borderRadius: BorderRadius.circular(2.w),
                child: Image.file(
                  File(photoPaths[index]),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _buildPlaceholder(index),
                ),
              )
            else
              _buildPlaceholder(index),
            if (!hasPhoto && !isEditMode)
              Center(
                child: Container(
                  width: 40.w,
                  height: 40.w,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.add_photo_alternate,
                    color: Colors.white.withOpacity(0.8),
                    size: 20.w,
                  ),
                ),
              ),
            if (hasPhoto && !isEditMode)
              Positioned(
                top: 4.h,
                right: 4.w,
                child: Container(
                  width: 24.w,
                  height: 24.w,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.edit, color: Colors.white, size: 14.w),
                ),
              ),
          ],
        ),
      );
    });
  }
  Widget _buildPlaceholder(int index) {
    final colors = [
      const Color(0xFF3A2A1E),
      const Color(0xFF2A3A2E),
      const Color(0xFF2A2E3A),
      const Color(0xFF3A2E2A),
      const Color(0xFF2E3A1E),
      const Color(0xFF3A1E2E),
    ];
    return Container(
      decoration: BoxDecoration(
        color: colors[index % colors.length],
        borderRadius: BorderRadius.circular(2.w),
      ),
    );
  }
  Widget _buildBottomTools() {
    return Container(
      padding: EdgeInsets.only(
        top: 16.h,
        bottom: 12.h + ScreenUtil().bottomBarHeight,
        left: 16.w,
        right: 16.w,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(
          top: BorderSide(color: textColor.withOpacity(0.1), width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Paper Frame',
            style: TextStyle(
              color: textColor.withOpacity(0.5),
              fontSize: 11.sp,
              letterSpacing: 0.5,
            ),
          ),
          SizedBox(height: 10.h),
          Obx(
            () => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: controller.papers.map((paper) {
                  final isSelected =
                      controller.selectedPaperId.value == paper.paperId;
                  return GestureDetector(
                    onTap: () => controller.onSelectPaper(paper.paperId),
                    child: Container(
                      margin: EdgeInsets.only(right: 10.w),
                      child: Column(
                        children: [
                          Container(
                            width: 36.w,
                            height: 36.w,
                            decoration: BoxDecoration(
                              color: colorFromHex(paper.colorHex),
                              borderRadius: BorderRadius.circular(6.w),
                              border: Border.all(
                                color: isSelected
                                    ? accentColor
                                    : textColor.withOpacity(0.15),
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            paper.name,
                            style: TextStyle(
                              color: isSelected
                                  ? accentColor
                                  : textColor.withOpacity(0.5),
                              fontSize: 10.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          if (!controller.isEditMode) ...[
            SizedBox(height: 14.h),
            Row(
              children: [
                Text(
                  'Spacing',
                  style: TextStyle(
                    color: textColor.withOpacity(0.5),
                    fontSize: 11.sp,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Obx(
                    () => SliderTheme(
                      data: SliderThemeData(
                        activeTrackColor: primaryColor,
                        inactiveTrackColor: textColor.withOpacity(0.15),
                        thumbColor: primaryColor,
                        overlayColor: primaryColor.withOpacity(0.1),
                        trackHeight: 3,
                        thumbShape: RoundSliderThumbShape(
                          enabledThumbRadius: 8.w,
                        ),
                      ),
                      child: Slider(
                        value: controller.spacingValue.value,
                        onChanged: controller.onSpacingChanged,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
