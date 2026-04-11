import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:leaky_snap/pages/leaky_snap_cut/leaky_snap_cut_binding.dart';
import 'package:leaky_snap/pages/leaky_snap_cut/leaky_snap_cut_view.dart';
import 'package:leaky_snap/pages/leaky_snap_edit/leaky_snap_edit_preview.dart';
import '../pages/leaky_snap_onboarding/leaky_snap_onboarding_binding.dart';
import '../pages/leaky_snap_onboarding/leaky_snap_onboarding_view.dart';
import '../pages/leaky_snap_tab/leaky_snap_tab_binding.dart';
import '../pages/leaky_snap_tab/leaky_snap_tab_view.dart';
import '../pages/leaky_snap_gallery/leaky_snap_gallery_binding.dart';
import '../pages/leaky_snap_gallery/leaky_snap_gallery_view.dart';
import '../pages/leaky_snap_camera/leaky_snap_camera_binding.dart';
import '../pages/leaky_snap_camera/leaky_snap_camera_view.dart';
import '../pages/leaky_snap_paper/leaky_snap_paper_binding.dart';
import '../pages/leaky_snap_paper/leaky_snap_paper_view.dart';
import '../pages/leaky_snap_camera_select/leaky_snap_camera_select_binding.dart';
import '../pages/leaky_snap_camera_select/leaky_snap_camera_select_view.dart';
import '../pages/leaky_snap_camera_result/leaky_snap_camera_result_binding.dart';
import '../pages/leaky_snap_camera_result/leaky_snap_camera_result_view.dart';
import '../pages/leaky_snap_gallery_collage/leaky_snap_gallery_collage_binding.dart';
import '../pages/leaky_snap_gallery_collage/leaky_snap_gallery_collage_view.dart';
import '../pages/leaky_snap_gallery_collage_edit/leaky_snap_gallery_collage_edit_binding.dart';
import '../pages/leaky_snap_gallery_collage_edit/leaky_snap_gallery_collage_edit_view.dart';
import '../pages/leaky_snap_edit/leaky_snap_edit_binding.dart';
import '../pages/leaky_snap_edit/leaky_snap_edit_view.dart';
import '../pages/leaky_snap_settings/leaky_snap_settings_binding.dart';
import '../pages/leaky_snap_settings/leaky_snap_settings_view.dart';
import 'db_leaky_snap/index.dart';
const Color primaryColor = Color(0xFFF4C07B);
const Color accentColor = Color(0xFFE87A5A);
const Color bgColor = Color(0xFFF5F0E8);
const Color textColor = Color(0xFF4A3F35);
const Color darkColor = Color(0xFF2E221A);
const Color highlightColor = Color(0xFFFFF8F0);
final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  await Get.putAsync(() => DatabaseService().init());
  runApp(const MyApp());
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp(
          debugShowCheckedModeBanner: false,
          getPages: Snap,
          initialRoute: '/',
          navigatorObservers: [routeObserver],
          theme: ThemeData(
            useMaterial3: true,
            primaryColor: primaryColor,
            scaffoldBackgroundColor: bgColor,
            colorScheme: ColorScheme.light(
              primary: primaryColor,
              surface: highlightColor,
            ),
            appBarTheme: AppBarTheme(
              elevation: 0,
              scrolledUnderElevation: 0,
              centerTitle: true,
              backgroundColor: bgColor,
              titleTextStyle: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17.sp,
                color: textColor,
                fontFamily: 'SpecialElite',
                letterSpacing: 1,
              ),
              iconTheme: IconThemeData(size: 22.w, color: textColor),
            ),
          ),
          builder: (context, child) {
            return GestureDetector(
              onTap: () {
                FocusManager.instance.primaryFocus?.unfocus();
              },
              child: child,
            );
          },
        );
      },
    );
  }
}
List<GetPage<dynamic>> Snap = [
  GetPage(
    name: '/',
    page: () => const LeakySnapCutView(),
    binding: LeakySnapCutBinding(),
    transition: Transition.fade,
    popGesture: false,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/onboarding',
    page: () => const LeakySnapOnboardingView(),
    binding: LeakySnapOnboardingBinding(),
    transition: Transition.fade,
    popGesture: false,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/tab',
    page: () => const LeakySnapTabView(),
    binding: LeakySnapTabBinding(),
    transition: Transition.fade,
    popGesture: false,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/gallery',
    page: () => const LeakySnapGalleryView(),
    binding: LeakySnapGalleryBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/camera',
    page: () => const LeakySnapCameraView(),
    binding: LeakySnapCameraBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/paper',
    page: () => const LeakySnapPaperView(),
    binding: LeakySnapPaperBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/camera_select',
    page: () => const LeakySnapCameraSelectView(),
    binding: LeakySnapCameraSelectBinding(),
    transition: Transition.downToUp,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/camera_result',
    page: () => const LeakySnapCameraResultView(),
    binding: LeakySnapCameraResultBinding(),
    transition: Transition.downToUp,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/gallery_collage',
    page: () => const LeakySnapGalleryCollageView(),
    binding: LeakySnapGalleryCollageBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/gallery_collage_edit',
    page: () => const LeakySnapGalleryCollageEditView(),
    binding: LeakySnapGalleryCollageEditBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/edit',
    page: () => const LeakySnapEditView(),
    binding: LeakySnapEditBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/edit_preview',
    page: () => const LeakySnapEditPreview(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/settings',
    page: () => const LeakySnapSettingsView(),
    binding: LeakySnapSettingsBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
];