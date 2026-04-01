import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../main.dart';
import 'leaky_snap_tab_logic.dart';
class LeakySnapTabView extends GetView<LeakySnapTabLogic> {
  const LeakySnapTabView({super.key});
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final index = controller.currentIndex.value;
      return Scaffold(
        backgroundColor: index == 1 ? darkColor : bgColor,
        body: IndexedStack(index: index, children: controller.pages),
        bottomNavigationBar: _buildBottomNav(index),
      );
    });
  }
  Widget _buildBottomNav(int index) {
    return Container(
      decoration: BoxDecoration(
        color: index == 1 ? const Color(0xFF150E06) : bgColor,
        border: Border(
          top: BorderSide(
            color: index == 1
                ? primaryColor.withOpacity(0.15)
                : textColor.withOpacity(0.1),
            width: 0.5,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60.h,
          child: Row(
            children: [
              _buildTabItem(
                0,
                Icons.photo_library_outlined,
                Icons.photo_library,
                'Photos',
                index,
              ),
              _buildCameraTabItem(index),
              _buildTabItem(
                2,
                Icons.layers_outlined,
                Icons.layers,
                'Paper',
                index,
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildTabItem(
    int tabIndex,
    IconData icon,
    IconData activeIcon,
    String label,
    int currentIndex,
  ) {
    final isSelected = currentIndex == tabIndex;
    final isDarkBg = currentIndex == 1;
    final selectedColor = primaryColor;
    final unselectedColor = isDarkBg
        ? Colors.white.withOpacity(0.4)
        : textColor.withOpacity(0.4);
    return Expanded(
      child: GestureDetector(
        onTap: () => controller.onTabTap(tabIndex),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              color: isSelected ? selectedColor : unselectedColor,
              size: 24.w,
            ),
            SizedBox(height: 3.h),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? selectedColor : unselectedColor,
                fontSize: 10.sp,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildCameraTabItem(int currentIndex) {
    final isSelected = currentIndex == 1;
    return Expanded(
      child: GestureDetector(
        onTap: () => controller.onTabTap(1),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? accentColor : accentColor.withOpacity(0.15),
                border: Border.all(
                  color: isSelected
                      ? accentColor
                      : accentColor.withOpacity(0.4),
                  width: 1.5,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: accentColor.withOpacity(0.35),
                          blurRadius: 12,
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                Icons.camera_alt_rounded,
                color: isSelected ? Colors.white : accentColor,
                size: 22.w,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
