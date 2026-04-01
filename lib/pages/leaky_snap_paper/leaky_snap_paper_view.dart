import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../db_leaky_snap/index.dart';
import '../../main.dart';
import '../../utils/index.dart';
import 'leaky_snap_paper_logic.dart';
class LeakySnapPaperView extends GetView<LeakySnapPaperLogic> {
  const LeakySnapPaperView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        title: const Text('Paper'),
        actions: [
          Obx(
            () => Padding(
              padding: EdgeInsets.only(right: 16.w),
              child: Row(
                children: [
                  Container(
                    width: 18.w,
                    height: 18.w,
                    decoration: BoxDecoration(
                      color: colorFromHex(
                        controller.currentPaperColorHex.value,
                      ),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: textColor.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    controller.currentPaperName.value,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Row(
        children: [
          _buildCategoryList(),
          Container(width: 1, color: textColor.withOpacity(0.08)),
          Expanded(child: _buildPaperList()),
        ],
      ),
    );
  }
  Widget _buildCategoryList() {
    return Container(
      width: 80.w,
      color: highlightColor,
      child: Obx(
        () => controller.categories.isEmpty
            ? Center(child: CircularProgressIndicator(color: primaryColor))
            : ListView.builder(
                padding: EdgeInsets.symmetric(vertical: 8.h),
                itemCount: controller.categories.length,
                itemBuilder: (_, i) {
                  return Obx(() {
                    final isSelected =
                        controller.selectedCategoryIndex.value == i;
                    return GestureDetector(
                      onTap: () => controller.onCategoryTap(i),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 12.h,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? primaryColor.withOpacity(0.15)
                              : Colors.transparent,
                          border: Border(
                            left: BorderSide(
                              color: isSelected
                                  ? accentColor
                                  : Colors.transparent,
                              width: 3,
                            ),
                          ),
                        ),
                        child: Text(
                          controller.categories[i],
                          style: TextStyle(
                            color: isSelected
                                ? textColor
                                : textColor.withOpacity(0.5),
                            fontSize: 12.sp,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    );
                  });
                },
              ),
      ),
    );
  }
  Widget _buildPaperList() {
    return Obx(() {
      if (controller.categories.isEmpty ||
          controller.selectedCategoryIndex.value >=
              controller.categories.length) {
        return Center(child: CircularProgressIndicator(color: primaryColor));
      }
      return ListView(
        padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 12.w),
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: 12.h, top: 4.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.categories[controller.selectedCategoryIndex.value],
                  style: TextStyle(
                    color: textColor,
                    fontSize: 16.sp,
                    fontFamily: 'SpecialElite',
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Classic paper frames for every moment',
                  style: TextStyle(
                    color: textColor.withOpacity(0.45),
                    fontSize: 11.sp,
                  ),
                ),
              ],
            ),
          ),
          ...controller.currentPapers.map((p) => _buildPaperCard(p)),
        ],
      );
    });
  }
  Widget _buildPaperCard(PaperEntity paper) {
    final color = colorFromHex(paper.colorHex);
    return Obx(() {
      final isInUse = controller.currentPaperId.value == paper.paperId;
      return Container(
        margin: EdgeInsets.only(bottom: 10.h),
        child: Stack(
          children: [
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: isInUse
                    ? primaryColor.withOpacity(0.07)
                    : highlightColor,
                borderRadius: BorderRadius.circular(12.w),
                border: Border.all(
                  color: isInUse
                      ? primaryColor.withOpacity(0.5)
                      : textColor.withOpacity(0.08),
                  width: isInUse ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        paper.name,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Row(
                        children: [
                          _buildPolaroidPreview(color, paper, 'mini'),
                          SizedBox(width: 4.w),
                          _buildPolaroidPreview(color, paper, 'circle'),
                          SizedBox(width: 4.w),
                          _buildPolaroidPreview(color, paper, 'wide'),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(width: 12.w),
                  Column(
                    children: [
                      Transform(
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.002)
                          ..rotateZ(-0.35),
                        alignment: Alignment.centerRight,
                        child: Container(
                          width: 70.w,
                          height: 78.h,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(3.w),
                            boxShadow: [
                              BoxShadow(
                                color: color.withOpacity(0.4),
                                blurRadius: 8,
                                offset: const Offset(3, 3),
                              ),
                            ],
                            image: paper.frameImagePath.isNotEmpty
                                ? DecorationImage(
                                    image: AssetImage(paper.frameImagePath),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: Column(
                            children: [
                              Expanded(
                                child: Container(
                                  margin: EdgeInsets.all(5.w),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade400,
                                    borderRadius: BorderRadius.circular(2.w),
                                    border: Border.all(
                                      color: Colors.grey.shade500,
                                      width: 1,
                                    ),
                                  ),
                                ),
                              ),
                              Container(
                                height: 10.h,
                                decoration: BoxDecoration(
                                  color: color,
                                  borderRadius: BorderRadius.only(
                                    bottomLeft: Radius.circular(3.w),
                                    bottomRight: Radius.circular(3.w),
                                  ),
                                  image: paper.frameImagePath.isNotEmpty
                                      ? DecorationImage(
                                          image: AssetImage(
                                            paper.frameImagePath,
                                          ),
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 18.h),
                    ],
                  ),
                  const Spacer(),
                ],
              ),
            ),
            Positioned(
              top: 8.h,
              right: 8.w,
              child: GestureDetector(
                onTap: () => controller.onUsePaper(paper),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 7.h,
                  ),
                  decoration: BoxDecoration(
                    color: isInUse ? primaryColor.withOpacity(0.2) : textColor,
                    borderRadius: BorderRadius.circular(20.h),
                    border: Border.all(
                      color: isInUse ? primaryColor : textColor,
                    ),
                  ),
                  child: Text(
                    isInUse ? 'In Use' : 'Use',
                    style: TextStyle(
                      color: isInUse ? textColor : highlightColor,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
  Widget _buildPolaroidPreview(Color color, PaperEntity paper, String type) {
    final totalHeight = 50.h;
    final bottomHeight = 8.h;
    final contentHeight = totalHeight - bottomHeight;
    double width;
    Widget contentArea;
    switch (type) {
      case 'mini':
        width = 32.w;
        contentArea = Container(
          width: width - 6.w,
          height: contentHeight - 6.h,
          decoration: BoxDecoration(
            color: Colors.grey.shade400,
            borderRadius: BorderRadius.circular(1.w),
            border: Border.all(color: Colors.grey.shade500, width: 0.5),
          ),
        );
        break;
      case 'circle':
        width = 44.w;
        final circleSize = (contentHeight - 8.h);
        contentArea = Container(
          width: circleSize,
          height: circleSize,
          decoration: BoxDecoration(
            color: Colors.grey.shade400,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.grey.shade500, width: 0.5),
          ),
        );
        break;
      case 'wide':
        width = 52.w;
        contentArea = Container(
          width: width - 6.w,
          height: (contentHeight - 4.h) * 0.9,
          decoration: BoxDecoration(
            color: Colors.grey.shade400,
            borderRadius: BorderRadius.circular(1.w),
            border: Border.all(color: Colors.grey.shade500, width: 0.5),
          ),
        );
        break;
      case 'square':
        width = 24.w;
        contentArea = Container(
          width: width - 6.w,
          height: width - 6.w,
          decoration: BoxDecoration(
            color: textColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(1.w),
          ),
        );
        break;
      default:
        width = 24.w;
        contentArea = Container();
    }
    return Container(
      width: width,
      height: totalHeight,
      decoration: BoxDecoration(
        color: color.withOpacity(0.8),
        borderRadius: BorderRadius.circular(2.w),
        border: Border.all(color: color, width: 2.5),
        image: paper.frameImagePath.isNotEmpty
            ? DecorationImage(
                image: AssetImage(paper.frameImagePath),
                fit: BoxFit.cover,
              )
            : null,
      ),
      child: Column(
        children: [
          Expanded(child: Center(child: contentArea)),
          Container(
            height: bottomHeight,
            decoration: BoxDecoration(
              color: color.withOpacity(0.8),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(2.w),
                bottomRight: Radius.circular(2.w),
              ),
              image: paper.frameImagePath.isNotEmpty
                  ? DecorationImage(
                      image: AssetImage(paper.frameImagePath),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
