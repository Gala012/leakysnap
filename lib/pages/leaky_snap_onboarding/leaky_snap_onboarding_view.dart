import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../main.dart';
import 'leaky_snap_onboarding_logic.dart';

class LeakySnapOnboardingView extends GetView<LeakySnapOnboardingLogic> {
  const LeakySnapOnboardingView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        final page = controller.currentPage.value;
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          child: KeyedSubtree(
            key: ValueKey(page),
            child: page == 0
                ? _buildPage1()
                : page == 1
                ? _buildPage2()
                : _buildPage3(),
          ),
        );
      }),
    );
  }

  Widget _buildPage1() {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarBrightness: Brightness.dark,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2E221A), Color(0xFF4A3020), Color(0xFF2E221A)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              SizedBox(height: 60.h),
              _buildCameraIllustration(),
              SizedBox(height: 40.h),
              Text(
                'LEAKY SNAP',
                style: TextStyle(
                  color: primaryColor,
                  fontSize: 38.sp,
                  fontFamily: 'BebasNeue',
                  letterSpacing: 6,
                ),
              ),
              SizedBox(height: 12.h),
              Text(
                'Capture the moment,\nleak the light.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 15.sp,
                  height: 1.6,
                ),
              ),
              const Spacer(),
              _buildNextButton(),
              SizedBox(height: 48.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCameraIllustration() {
    return Container(
      width: 220.w,
      height: 200.h,
      decoration: BoxDecoration(
        color: const Color(0xFF1A1008),
        borderRadius: BorderRadius.circular(24.w),
        border: Border.all(color: primaryColor.withOpacity(0.3), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.15),
            blurRadius: 30,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 48.h,
              decoration: BoxDecoration(
                color: const Color(0xFF0F0A05),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24.w)),
              ),
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 22.w,
                    height: 22.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accentColor.withOpacity(0.8),
                      border: Border.all(
                        color: primaryColor.withOpacity(0.5),
                        width: 1,
                      ),
                    ),
                  ),
                  Text(
                    'LEAKY',
                    style: TextStyle(
                      color: primaryColor,
                      fontSize: 9.sp,
                      letterSpacing: 3,
                      fontFamily: 'SpecialElite',
                    ),
                  ),
                  Icon(
                    Icons.flash_on,
                    color: primaryColor.withOpacity(0.7),
                    size: 16.w,
                  ),
                ],
              ),
            ),
          ),
          Center(
            child: Container(
              width: 90.w,
              height: 90.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF0A0705),
                border: Border.all(color: const Color(0xFF3A2E1A), width: 3),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withOpacity(0.1),
                    blurRadius: 20,
                  ),
                ],
              ),
              child: Center(
                child: Container(
                  width: 52.w,
                  height: 52.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFF1A2840),
                        const Color(0xFF0A0F1A),
                      ],
                    ),
                    border: Border.all(
                      color: primaryColor.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Center(
                    child: Container(
                      width: 16.w,
                      height: 16.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.08),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 32.h,
              decoration: BoxDecoration(
                color: const Color(0xFF0F0A05),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(24.w),
                ),
              ),
              child: Center(
                child: Container(
                  width: 80.w,
                  height: 8.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFF050302),
                    borderRadius: BorderRadius.circular(4.w),
                    border: Border.all(
                      color: primaryColor.withOpacity(0.2),
                      width: 0.5,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24.w),
              child: Opacity(
                opacity: 0.15,
                child: Image.asset(
                  'assets/images/leaks/leak_04.png',
                  fit: BoxFit.fill,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage2() {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarBrightness: Brightness.light,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Container(
        color: bgColor,
        child: SafeArea(
          child: Column(
            children: [
              SizedBox(height: 60.h),
              _buildPolaroidStack(),
              SizedBox(height: 36.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 40.w),
                child: Column(
                  children: [
                    Text(
                      'Authentic Vintage',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 28.sp,
                        fontFamily: 'SpecialElite',
                        letterSpacing: 1,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      'The joy of instant photography\nand retro film aesthetics.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: textColor.withOpacity(0.6),
                        fontSize: 14.sp,
                        height: 1.7,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              _buildNextButton(isDark: false),
              SizedBox(height: 48.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPolaroidStack() {
    return SizedBox(
      width: 280.w,
      height: 230.h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: -0.22,
            child: _buildPolaroidCard(
              const Color(0xFFD4C5B0),
              'assets/images/leaks/leak_04.png',
            ),
          ),
          Transform.rotate(
            angle: 0.18,
            child: Padding(
              padding: EdgeInsets.only(right: 20.w),
              child: _buildPolaroidCard(
                const Color(0xFFE8D8C8),
                'assets/images/leaks/leak_02.png',
              ),
            ),
          ),
          Transform.rotate(
            angle: -0.06,
            child: Padding(
              padding: EdgeInsets.only(left: 10.w, top: 10.h),
              child: _buildPolaroidCard(
                highlightColor,
                'assets/images/leaks/leak_05.png',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPolaroidCard(Color bg, String leakAsset) {
    return Container(
      width: 160.w,
      height: 190.h,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4.w),
        boxShadow: [
          BoxShadow(
            color: darkColor.withOpacity(0.15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: 148.h,
            margin: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: const Color(0xFF2E221A),
              borderRadius: BorderRadius.circular(2.w),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2.w),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          const Color(0xFF3A2E25),
                          const Color(0xFF1A1008),
                        ],
                      ),
                    ),
                  ),
                  Opacity(
                    opacity: 0.5,
                    child: Image.asset(leakAsset, fit: BoxFit.cover),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage3() {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarBrightness: Brightness.light,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Container(
        color: bgColor,
        child: SafeArea(
          child: Column(
            children: [
              SizedBox(height: 50.h),
              Text(
                '✦  We Love You!  ✦',
                style: TextStyle(
                  color: textColor,
                  fontSize: 24.sp,
                  fontFamily: 'SpecialElite',
                  letterSpacing: 1,
                ),
              ),
              SizedBox(height: 12.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 40.w),
                child: Text(
                  'Please accept our free welcome gift\nto get started.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: textColor.withOpacity(0.6),
                    fontSize: 14.sp,
                    height: 1.7,
                  ),
                ),
              ),
              SizedBox(height: 36.h),
              _buildGiftCameras(),
              SizedBox(height: 32.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 14.h),
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(16.w),
                  border: Border.all(
                    color: accentColor.withOpacity(0.3),
                    width: 1.5,
                  ),
                ),
                child: Text(
                  '3 Cameras  +  14 Papers',
                  style: TextStyle(
                    color: accentColor,
                    fontSize: 16.sp,
                    fontFamily: 'SpecialElite',
                    letterSpacing: 1,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: controller.onAcceptGiftTap,
                child: Container(
                  width: 260.w,
                  height: 56.h,
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: BorderRadius.circular(28.h),
                    boxShadow: [
                      BoxShadow(
                        color: accentColor.withOpacity(0.4),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      'Accept the Gift  🎁',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17.sp,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 52.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGiftCameras() {
    final colors = [
      const Color(0xFF5C8FBF),
      const Color(0xFFBF5C5C),
      const Color(0xFF5CBF7A),
    ];
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (i) {
        return Container(
          margin: EdgeInsets.symmetric(horizontal: 10.w),
          child: Column(
            children: [
              Container(
                width: 72.w,
                height: 72.w,
                decoration: BoxDecoration(
                  color: colors[i].withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colors[i].withOpacity(0.5),
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  Icons.camera_alt_outlined,
                  color: colors[i],
                  size: 30.w,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'C${i + 1}',
                style: TextStyle(
                  color: textColor,
                  fontSize: 12.sp,
                  fontFamily: 'SpecialElite',
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildNextButton({bool isDark = true}) {
    return GestureDetector(
      onTap: controller.onNextTap,
      child: Container(
        width: 60.w,
        height: 60.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDark ? accentColor : accentColor,
          boxShadow: [
            BoxShadow(
              color: accentColor.withOpacity(0.4),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Icon(
          Icons.arrow_forward_rounded,
          color: Colors.white,
          size: 24.w,
        ),
      ),
    );
  }
}
