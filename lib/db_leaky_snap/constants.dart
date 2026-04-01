class PreferenceKeys {
  static const String onboardingCompleted = 'onboarding_completed';
  static const String currentCameraId = 'current_camera_id';
  static const String currentPaperId = 'current_paper_id';
  static const String flashEnabled = 'flash_enabled';
  static const String timerEnabled = 'timer_enabled';
  static const String currentLensRatio = 'current_lens_ratio';
  static const String isProUser = 'is_pro_user';
  static const String showPaperSwitchTip = 'show_paper_switch_tip';
}
class LensRatio {
  static const String mini = 'mini';
  static const String wide = 'wide';
  static const String square = 'square';
  static const String circle = 'circle';
}
class BackgroundType {
  static const String black = 'black';
  static const String white = 'white';
  static const String transparent = 'transparent';
  static const String photo = 'photo';
  static const String blur = 'blur';
  static const String color = 'color';
}
class BackgroundRatio {
  static const String defaultRatio = 'default';
  static const String ratio1x1 = '1:1';
  static const String ratio2x3 = '2:3';
  static const String ratio3x4 = '3:4';
  static const String ratio9x16 = '9:16';
  static const String ratio4x3 = '4:3';
}
class CameraSeries {
  static const String cSeries = 'C Series';
  static const String lcSeries = 'LC Series';
  static const String seSeries = 'SE Series';
  static const String fpSeries = 'FP Series';
  static const String bwSeries = 'BW Series';
}
class PaperCategory {
  static const String basic = 'Basic';
  static const String festival = 'Festival';
  static const String material = 'Material';
  static const String single = 'Single';
  static const String art = 'Art';
  static const String tearOff = 'Tear-Off';
  static const String rainbow = 'Rainbow';
  static const String starDust = 'Star Dust';
  static const String loveWave = 'Love Wave';
  static const String gradient = 'Gradient';
  static const String macaron = 'Macaron';
  static const String bear = 'Bear';
  static const String plush = 'Plush';
}
class InitialAssets {
  static const List<String> cameras = ['c1', 'c2', 'c3'];
  static const List<String> papers = [
    'basic_red',
    'basic_rose',
    'basic_pink',
    'basic_purple',
    'basic_blue',
    'basic_cyan',
    'basic_green',
    'basic_yellow',
    'basic_orange',
    'basic_brown',
    'basic_white',
    'basic_gray',
    'basic_black',
    'basic_beige',
  ];
}
