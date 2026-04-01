import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../main.dart';
import '../../utils/index.dart';
import 'leaky_snap_edit_logic.dart';
class LeakySnapEditView extends GetView<LeakySnapEditLogic> {
  const LeakySnapEditView({super.key});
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
        actions: [
          IconButton(
            icon: Icon(Icons.download, size: 22.w, color: textColor),
            onPressed: controller.onSaveToGalleryTap,
            tooltip: 'Save to Gallery',
          ),
          TextButton(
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
        ],
      ),
      body: Column(
        children: [
          Expanded(child: _buildPhotoPreview()),
          _buildToolPanel(),
          _buildTabBar(),
        ],
      ),
    );
  }
  Widget _buildPhotoPreview() {
    return Center(
      child: SingleChildScrollView(
        child: Obx(() {
          final papers = controller.papers;
          final selectedId = controller.selectedPaperId.value;
          final selectedPaper = papers.firstWhereOrNull(
            (p) => p.paperId == selectedId,
          );
          final paperColor = selectedPaper != null
              ? colorFromHex(selectedPaper.colorHex)
              : const Color(0xFFF5F0E8);
          final hasFrameImage = selectedPaper?.frameImagePath.isNotEmpty ?? false;
          final isDoodleTab = controller.currentTab.value == 3;
          final lensRatio = controller.lensRatio;
          final photoSize = _getSizeByRatio(lensRatio);
          final paperPadding = 12.w;
          final bottomHeight = 44.h;
          final paperWidth = photoSize['width']! + (paperPadding * 2);
          final paperHeight =
              photoSize['height']! + paperPadding + 8.w + bottomHeight;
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
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
              image: hasFrameImage
                  ? DecorationImage(
                      image: AssetImage(selectedPaper!.frameImagePath),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: Column(
              children: [
                Container(
                  margin: EdgeInsets.fromLTRB(12.w, 12.w, 12.w, 8.w),
                  child: GestureDetector(
                    onPanStart: isDoodleTab
                        ? (d) => controller.startDrawing(d.localPosition)
                        : null,
                    onPanUpdate: isDoodleTab
                        ? (d) => controller.updateDrawing(d.localPosition)
                        : null,
                    onPanEnd: isDoodleTab
                        ? (_) => controller.endDrawing()
                        : null,
                    child: SizedBox(
                      width: photoSize['width'],
                      height: photoSize['height'],
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          _buildPhotoByRatio(lensRatio),
                          Obx(
                            () => controller.isLeakOn.value
                                ? Positioned.fill(
                                    child: Opacity(
                                      opacity: controller.leakOpacity.value,
                                      child: ClipRRect(
                                        borderRadius: lensRatio == 'circle'
                                            ? BorderRadius.circular(
                                                photoSize['width']! / 2,
                                              )
                                            : BorderRadius.circular(4.r),
                                        child: Image.asset(
                                          controller.selectedLeakPath,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  )
                                : const SizedBox(),
                          ),
                          Obx(() {
                            controller.drawingUpdateTrigger.value;
                            return CustomPaint(
                              painter: DrawingPainter(
                                strokes: controller.drawingStrokes,
                                currentStroke: controller.currentStroke,
                                isEraserMode: controller.isEraserMode.value,
                                eraserPosition: controller.eraserPosition,
                                eraserRadius: controller.eraserRadius.value,
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                ),
                Container(
                  height: bottomHeight,
                  decoration: BoxDecoration(
                    color: hasFrameImage ? Colors.transparent : paperColor,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(8.r),
                      bottomRight: Radius.circular(8.r),
                    ),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 6.h,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Obx(() {
                        if (controller.captionText.value.isEmpty) {
                          return const SizedBox.shrink();
                        }
                        return Text(
                          controller.captionText.value,
                          style: TextStyle(
                            color: controller.captionColor.value,
                            fontSize: controller.captionFontSize.value.sp,
                            fontFamily: controller.captionFontFamily.value,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        );
                      }),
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
  Widget _buildPhotoByRatio(String ratio) {
    final imagePath = controller.imagePath;
    if (imagePath == null || imagePath.isEmpty) {
      return Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF3A2E25), Color(0xFF1A1008)],
          ),
          borderRadius: ratio == 'circle'
              ? BorderRadius.circular(_getSizeByRatio(ratio)['width']! / 2)
              : BorderRadius.circular(4.r),
        ),
      );
    }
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
    );
    switch (ratio) {
      case 'circle':
        return ClipOval(child: imageWidget);
      case 'mini':
      case 'wide':
      case 'square':
        return ClipRRect(
          borderRadius: BorderRadius.circular(4.r),
          child: imageWidget,
        );
      default:
        return ClipRRect(
          borderRadius: BorderRadius.circular(4.r),
          child: imageWidget,
        );
    }
  }
  Widget _buildToolPanel() {
    return Container(
      decoration: BoxDecoration(
        color: highlightColor,
        border: Border(
          top: BorderSide(color: textColor.withOpacity(0.08), width: 1),
        ),
      ),
      child: Obx(() {
        switch (controller.currentTab.value) {
          case 0:
            return _buildPaperPanel();
          case 1:
            return _buildLeakPanel();
          case 2:
            return _buildTextPanel();
          case 3:
            return _buildDoodlePanel();
          default:
            return const SizedBox();
        }
      }),
    );
  }
  Widget _buildPaperPanel() {
    return Padding(
      padding: EdgeInsets.all(16.w),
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
          SizedBox(height: 12.h),
          Obx(
            () => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: controller.papers.map((paper) {
                  final isSelected =
                      controller.selectedPaperId.value == paper.paperId;
                  final color = colorFromHex(paper.colorHex);
                  final hasFrameImage = paper.frameImagePath.isNotEmpty;
                  return GestureDetector(
                    onTap: () => controller.onPaperTap(paper.paperId),
                    child: Container(
                      margin: EdgeInsets.only(right: 10.w),
                      child: Column(
                        children: [
                          Container(
                            width: 40.w,
                            height: 52.h,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(4.w),
                              border: Border.all(
                                color: isSelected
                                    ? accentColor
                                    : textColor.withOpacity(0.1),
                                width: isSelected ? 2 : 1,
                              ),
                              image: hasFrameImage
                                  ? DecorationImage(
                                      image: AssetImage(paper.frameImagePath),
                                      fit: BoxFit.cover,
                                    )
                                  : null,
                            ),
                            child: Center(
                              child: Container(
                                width: 28.w,
                                height: 32.h,
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(2.w),
                                ),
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
                              fontSize: 9.sp,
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
        ],
      ),
    );
  }
  Widget _buildLeakPanel() {
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Light Leak',
                style: TextStyle(
                  color: textColor.withOpacity(0.5),
                  fontSize: 11.sp,
                  letterSpacing: 0.5,
                ),
              ),
              Obx(
                () => GestureDetector(
                  onTap: controller.onLeakToggle,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: controller.isLeakOn.value
                          ? accentColor.withOpacity(0.1)
                          : textColor.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(16.h),
                      border: Border.all(
                        color: controller.isLeakOn.value
                            ? accentColor.withOpacity(0.5)
                            : textColor.withOpacity(0.15),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.flare_outlined,
                          color: controller.isLeakOn.value
                              ? accentColor
                              : textColor.withOpacity(0.4),
                          size: 14.w,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          controller.isLeakOn.value ? "ON" : "OFF",
                          style: TextStyle(
                            color: controller.isLeakOn.value
                                ? accentColor
                                : textColor.withOpacity(0.5),
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(controller.availableLeaks.length, (
                index,
              ) {
                final leakIndex = index + 1;
                return Obx(() {
                  final isSelected =
                      controller.selectedLeakIndex.value == leakIndex;
                  return GestureDetector(
                    onTap: () => controller.onLeakSelect(leakIndex),
                    child: Container(
                      margin: EdgeInsets.only(right: 10.w),
                      child: Column(
                        children: [
                          Container(
                            width: 52.w,
                            height: 52.h,
                            decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(8.w),
                              border: Border.all(
                                color: isSelected
                                    ? accentColor
                                    : textColor.withOpacity(0.15),
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(7.w),
                              child: Opacity(
                                opacity: 0.7,
                                child: Image.asset(
                                  controller.availableLeaks[index],
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Leak $leakIndex',
                            style: TextStyle(
                              color: isSelected
                                  ? accentColor
                                  : textColor.withOpacity(0.5),
                              fontSize: 9.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                });
              }),
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Icon(
                Icons.opacity,
                color: textColor.withOpacity(0.4),
                size: 16.w,
              ),
              SizedBox(width: 6.w),
              Text(
                'Opacity',
                style: TextStyle(
                  color: textColor.withOpacity(0.5),
                  fontSize: 11.sp,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Obx(
                  () => SliderTheme(
                    data: SliderThemeData(
                      activeTrackColor: accentColor,
                      inactiveTrackColor: textColor.withOpacity(0.12),
                      thumbColor: accentColor,
                      overlayColor: accentColor.withOpacity(0.1),
                      trackHeight: 3,
                      thumbShape: RoundSliderThumbShape(
                        enabledThumbRadius: 7.w,
                      ),
                    ),
                    child: Slider(
                      value: controller.leakOpacity.value,
                      min: 0.0,
                      max: 1.0,
                      onChanged: controller.onLeakOpacityChanged,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Obx(
                () => Text(
                  '${(controller.leakOpacity.value * 100).toInt()}%',
                  style: TextStyle(
                    color: textColor.withOpacity(0.6),
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  Widget _buildTextPanel() {
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Add Caption',
            style: TextStyle(
              color: textColor.withOpacity(0.5),
              fontSize: 11.sp,
              letterSpacing: 0.5,
            ),
          ),
          SizedBox(height: 12.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: textColor.withOpacity(0.06),
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: textColor.withOpacity(0.1)),
            ),
            child: TextField(
              controller: controller.captionController,
              onChanged: controller.onCaptionChanged,
              style: TextStyle(color: textColor, fontSize: 14.sp),
              decoration: InputDecoration(
                hintText: 'Type your caption here...',
                hintStyle: TextStyle(
                  color: textColor.withOpacity(0.3),
                  fontSize: 14.sp,
                ),
                border: InputBorder.none,
                isDense: true,
              ),
              maxLines: 2,
              maxLength: 50,
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Icon(Icons.palette_outlined, color: textColor.withOpacity(0.4), size: 16.w),
              SizedBox(width: 6.w),
              Text('Color', style: TextStyle(
                color: textColor.withOpacity(0.5), fontSize: 11.sp,
              )),
              SizedBox(width: 8.w),
              Expanded(
                child: SizedBox(
                  height: 28.w,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: controller.captionColors.length,
                    itemBuilder: (_, i) {
                      final color = controller.captionColors[i];
                      return Obx(() {
                        final isSelected = controller.captionColor.value == color;
                        return GestureDetector(
                          onTap: () => controller.onCaptionColorChanged(color),
                          child: Container(
                            margin: EdgeInsets.only(right: 6.w),
                            width: 24.w,
                            height: 24.w,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected ? accentColor : textColor.withOpacity(0.2),
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                          ),
                        );
                      });
                    },
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Icon(Icons.format_size, color: textColor.withOpacity(0.4), size: 16.w),
              SizedBox(width: 6.w),
              Text('Size', style: TextStyle(
                color: textColor.withOpacity(0.5), fontSize: 11.sp,
              )),
              SizedBox(width: 8.w),
              Expanded(
                child: Obx(() => SliderTheme(
                  data: SliderThemeData(
                    activeTrackColor: accentColor,
                    inactiveTrackColor: textColor.withOpacity(0.12),
                    thumbColor: accentColor,
                    overlayColor: accentColor.withOpacity(0.1),
                    trackHeight: 3,
                    thumbShape: RoundSliderThumbShape(enabledThumbRadius: 7.w),
                  ),
                  child: Slider(
                    value: controller.captionFontSize.value,
                    min: 8.0,
                    max: 16.0,
                    onChanged: controller.onCaptionFontSizeChanged,
                  ),
                )),
              ),
              SizedBox(width: 8.w),
              Obx(() => Text(
                '${controller.captionFontSize.value.toInt()}',
                style: TextStyle(
                  color: textColor.withOpacity(0.6),
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                ),
              )),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Icon(Icons.font_download_outlined, color: textColor.withOpacity(0.4), size: 16.w),
              SizedBox(width: 6.w),
              Text('Font', style: TextStyle(
                color: textColor.withOpacity(0.5), fontSize: 11.sp,
              )),
              SizedBox(width: 8.w),
              Expanded(
                child: SizedBox(
                  height: 32.h,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: controller.captionFonts.length,
                    itemBuilder: (_, i) {
                      final font = controller.captionFonts[i];
                      return Obx(() {
                        final isSelected = controller.captionFontFamily.value == font;
                        return GestureDetector(
                          onTap: () => controller.onCaptionFontFamilyChanged(font),
                          child: Container(
                            margin: EdgeInsets.only(right: 6.w),
                            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                            decoration: BoxDecoration(
                              color: isSelected ? accentColor.withOpacity(0.1) : textColor.withOpacity(0.06),
                              borderRadius: BorderRadius.circular(6.r),
                              border: Border.all(
                                color: isSelected ? accentColor : textColor.withOpacity(0.15),
                                width: isSelected ? 1.5 : 1,
                              ),
                            ),
                            child: Text(
                              'Aa',
                              style: TextStyle(
                                fontFamily: font,
                                color: isSelected ? accentColor : textColor.withOpacity(0.6),
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      });
                    },
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            'The caption will appear at the bottom of your photo',
            style: TextStyle(
              color: textColor.withOpacity(0.4),
              fontSize: 10.sp,
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildDoodlePanel() {
    final toolList = [
      {'type': BrushType.crayon, 'label': 'Crayon', 'icon': Icons.brush},
      {'type': BrushType.pen, 'label': 'Pen', 'icon': Icons.edit_outlined},
      {
        'type': BrushType.pencil,
        'label': 'Pencil',
        'icon': Icons.create_outlined,
      },
      {'type': BrushType.star, 'label': 'Star', 'icon': Icons.stars_outlined},
      {
        'type': BrushType.eraser,
        'label': 'Eraser',
        'icon': Icons.auto_fix_high_outlined,
      },
    ];
    return Padding(
      padding: EdgeInsets.all(14.w),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: toolList.map((t) {
                      final type = t['type'] as BrushType;
                      final label = t['label'] as String;
                      final icon = t['icon'] as IconData;
                      return Obx(() {
                        final isSelected =
                            controller.selectedTool.value == type;
                        return GestureDetector(
                          onTap: () => controller.onToolTap(type),
                          child: Container(
                            margin: EdgeInsets.only(right: 8.w),
                            child: Column(
                              children: [
                                Container(
                                  width: 42.w,
                                  height: 42.w,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? primaryColor.withOpacity(0.15)
                                        : textColor.withOpacity(0.06),
                                    borderRadius: BorderRadius.circular(10.w),
                                    border: Border.all(
                                      color: isSelected
                                          ? primaryColor
                                          : textColor.withOpacity(0.12),
                                      width: isSelected ? 1.5 : 1,
                                    ),
                                  ),
                                  child: Icon(
                                    icon,
                                    color: isSelected
                                        ? primaryColor
                                        : textColor.withOpacity(0.4),
                                    size: 20.w,
                                  ),
                                ),
                                SizedBox(height: 3.h),
                                Text(
                                  label,
                                  style: TextStyle(
                                    color: isSelected
                                        ? primaryColor
                                        : textColor.withOpacity(0.4),
                                    fontSize: 9.sp,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      });
                    }).toList(),
                  ),
                ),
              ),
              GestureDetector(
                onTap: controller.undoLastStroke,
                child: Column(
                  children: [
                    Container(
                      width: 42.w,
                      height: 42.w,
                      decoration: BoxDecoration(
                        color: textColor.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(10.w),
                        border: Border.all(color: textColor.withOpacity(0.12)),
                      ),
                      child: Icon(
                        Icons.undo,
                        color: textColor.withOpacity(0.4),
                        size: 20.w,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      'Undo',
                      style: TextStyle(
                        color: textColor.withOpacity(0.4),
                        fontSize: 9.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Obx(
                () => GestureDetector(
                  onTap: () => _showColorPicker(),
                  child: Container(
                    width: 28.w,
                    height: 28.w,
                    decoration: BoxDecoration(
                      color: controller.brushColor.value,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: textColor.withOpacity(0.2),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: SizedBox(
                  height: 28.w,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: controller.drawingColors.length,
                    itemBuilder: (_, i) {
                      final color = controller.drawingColors[i];
                      return Obx(() {
                        final isSelected = controller.brushColor.value == color;
                        return GestureDetector(
                          onTap: () => controller.selectBrushColor(color),
                          child: Container(
                            margin: EdgeInsets.only(right: 6.w),
                            width: 24.w,
                            height: 24.w,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? textColor
                                    : Colors.transparent,
                                width: isSelected ? 2 : 0,
                              ),
                            ),
                          ),
                        );
                      });
                    },
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Icon(
                Icons.line_weight,
                color: textColor.withOpacity(0.4),
                size: 16.w,
              ),
              SizedBox(width: 4.w),
              SizedBox(
                width: 70.w,
                child: Obx(
                  () => SliderTheme(
                    data: SliderThemeData(
                      activeTrackColor: primaryColor,
                      inactiveTrackColor: textColor.withOpacity(0.12),
                      thumbColor: primaryColor,
                      overlayColor: primaryColor.withOpacity(0.1),
                      trackHeight: 3,
                      thumbShape: RoundSliderThumbShape(
                        enabledThumbRadius: 7.w,
                      ),
                    ),
                    child: Slider(
                      value: controller.brushSize.value,
                      min: 1.0,
                      max: 20.0,
                      onChanged: controller.onBrushSizeChanged,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  void _showColorPicker() {
    Get.dialog(
      AlertDialog(
        title: Text('Pick Color', style: TextStyle(fontSize: 15.sp)),
        content: SizedBox(
          width: 260.w,
          child: Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: controller.drawingColors
                .map(
                  (c) => GestureDetector(
                    onTap: () {
                      controller.selectBrushColor(c);
                      Get.back();
                    },
                    child: Container(
                      width: 36.w,
                      height: 36.w,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.grey.withOpacity(0.3)),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
  Widget _buildTabBar() {
    final tabs = [
      {'label': 'Paper', 'icon': Icons.layers_outlined},
      {'label': 'Leak', 'icon': Icons.flare_outlined},
      {'label': 'Text', 'icon': Icons.text_fields_outlined},
      {'label': 'Doodle', 'icon': Icons.brush_outlined},
    ];
    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(
          top: BorderSide(color: textColor.withOpacity(0.1), width: 1),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 60.h,
          child: Obx(
            () => Row(
              children: tabs.asMap().entries.map((e) {
                final isSelected = controller.currentTab.value == e.key;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => controller.onTabTap(e.key),
                    behavior: HitTestBehavior.opaque,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          e.value['icon'] as IconData,
                          color: isSelected
                              ? accentColor
                              : textColor.withOpacity(0.4),
                          size: 22.w,
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          e.value['label'] as String,
                          style: TextStyle(
                            color: isSelected
                                ? accentColor
                                : textColor.withOpacity(0.4),
                            fontSize: 9.sp,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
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
      ),
    );
  }
}
class DrawingPainter extends CustomPainter {
  final List<DrawingStroke> strokes;
  final DrawingStroke? currentStroke;
  final bool isEraserMode;
  final Offset? eraserPosition;
  final double eraserRadius;
  DrawingPainter({
    required this.strokes,
    this.currentStroke,
    required this.isEraserMode,
    this.eraserPosition,
    required this.eraserRadius,
  });
  @override
  void paint(Canvas canvas, Size size) {
    for (final stroke in strokes) {
      _drawStroke(canvas, stroke);
    }
    if (currentStroke != null) {
      _drawStroke(canvas, currentStroke!);
    }
    if (isEraserMode && eraserPosition != null) {
      _drawEraserIndicator(canvas, eraserPosition!);
    }
  }
  void _drawStroke(Canvas canvas, DrawingStroke stroke) {
    if (stroke.points.length < 2) return;
    final paint = Paint()
      ..strokeWidth = stroke.width
      ..strokeCap = _getStrokeCap(stroke.brushType)
      ..style = PaintingStyle.stroke;
    switch (stroke.brushType) {
      case BrushType.crayon:
        paint.color = stroke.color.withOpacity(0.7);
        paint.strokeWidth = stroke.width * 1.5;
        paint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5);
        break;
      case BrushType.pencil:
        paint.color = stroke.color.withOpacity(0.85);
        paint.strokeCap = StrokeCap.round;
        break;
      case BrushType.star:
        paint.color = stroke.color;
        paint.strokeWidth = stroke.width * 0.8;
        break;
      default:
        paint.color = stroke.color;
    }
    final path = Path();
    path.moveTo(stroke.points.first.offset.dx, stroke.points.first.offset.dy);
    for (int i = 1; i < stroke.points.length; i++) {
      final point = stroke.points[i].offset;
      if (stroke.brushType == BrushType.star && i > 0) {
        final prev = stroke.points[i - 1].offset;
        final dist = (point - prev).distance;
        if (i % 4 == 0 && dist > 8) {
          _drawStar(canvas, point, stroke.width, stroke.color);
          continue;
        }
      }
      path.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(path, paint);
  }
  void _drawStar(Canvas canvas, Offset center, double size, Color color) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final path = Path();
    const n = 5;
    final outerRadius = size * 1.2;
    final innerRadius = outerRadius * 0.4;
    for (int i = 0; i < n * 2; i++) {
      final angle = (i * 3.14159265 / n) - 3.14159265 / 2;
      final r = i.isEven ? outerRadius : innerRadius;
      final x = center.dx + r * cos(angle);
      final y = center.dy + r * sin(angle);
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    path.close();
    canvas.drawPath(path, paint);
  }
  static double cos(double angle) => _cos(angle);
  static double sin(double angle) => _sin(angle);
  static double _cos(double r) {
    return _mathCos(r);
  }
  static double _sin(double r) {
    return _mathSin(r);
  }
  static double _mathCos(double r) {
    double x = r % (2 * 3.14159265358979);
    return _taylorCos(x);
  }
  static double _mathSin(double r) {
    return _mathCos(r - 3.14159265358979 / 2);
  }
  static double _taylorCos(double x) {
    double result = 1;
    double term = 1;
    double xSq = x * x;
    for (int i = 1; i <= 6; i++) {
      term *= -xSq / (2 * i * (2 * i - 1));
      result += term;
    }
    return result;
  }
  StrokeCap _getStrokeCap(BrushType type) {
    switch (type) {
      case BrushType.pencil:
      case BrushType.pen:
        return StrokeCap.round;
      case BrushType.crayon:
        return StrokeCap.round;
      default:
        return StrokeCap.round;
    }
  }
  void _drawEraserIndicator(Canvas canvas, Offset position) {
    canvas.drawCircle(
      position,
      eraserRadius,
      Paint()
        ..color = Colors.black.withOpacity(0.08)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      position,
      eraserRadius,
      Paint()
        ..color = Colors.white.withOpacity(0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }
  @override
  bool shouldRepaint(DrawingPainter oldDelegate) => true;
}
