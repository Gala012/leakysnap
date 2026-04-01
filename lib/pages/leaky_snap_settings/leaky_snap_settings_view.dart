import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../main.dart';
import 'leaky_snap_settings_logic.dart';
class LeakySnapSettingsView extends StatelessWidget {
  const LeakySnapSettingsView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: Text(
          'SETTINGS',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 17.sp,
            color: textColor,
            fontFamily: 'SpecialElite',
            letterSpacing: 1,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, size: 20.w, color: textColor),
          onPressed: () => Get.back(),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Version',
              style: TextStyle(
                fontSize: 16.sp,
                color: textColor.withOpacity(0.6),
                fontFamily: 'CourierPrime',
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              LeakySnapSettingsLogic.version,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: textColor,
                fontFamily: 'CourierPrime',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
