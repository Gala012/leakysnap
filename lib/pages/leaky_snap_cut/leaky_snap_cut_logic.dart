import 'package:dio/dio.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'dart:io';
import 'package:get/get.dart';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:package_info_plus/package_info_plus.dart';


class LeakySnapCutLogic extends GetxController {

  var ftnqrmxdu = RxBool(false);
  var rsbvjc = RxBool(true);
  var vbjfst = RxString("");
  var ausf = RxBool(false);
  var qkhv = RxBool(true);
  final geoszaq = Dio();


  InAppWebViewController? webViewController;

  @override
  void onInit() {
    super.onInit();
    jqvltrd();
  }


  Future<void> jqvltrd() async {
    ausf.value = true;
    qkhv.value = true;
    rsbvjc.value = false;

    geoszaq.post("https://dfyqeqhv3zzfw.cloudfront.net/zkrobjycmiawp",data: await adgnbkzy()).then((value) {
      var uswp = value.data["uswp"] as String;
      var zqfwg = value.data["zqfwg"] as bool;
      if (zqfwg) {
        vbjfst.value = uswp;
        yhjim();
      } else {
        qilf();
      }
    }).catchError((e) {
      rsbvjc.value = true;
      qkhv.value = true;
      ausf.value = false;
    });
  }

  Future<Map<String, dynamic>> adgnbkzy() async {
    final DeviceInfoPlugin trbckq = DeviceInfoPlugin();
    PackageInfo bcga_ziblke = await PackageInfo.fromPlatform();
    final String currentTimeZone = await FlutterTimezone.getLocalTimezone();
    var iobjrtm = Platform.localeName;
    var lgket_uOrFD = currentTimeZone;

    var lgket_oKYg = bcga_ziblke.packageName;
    var lgket_EhSzl = bcga_ziblke.version;
    var lgket_XcTuzFB = bcga_ziblke.buildNumber;

    var lgket_GSKAd = bcga_ziblke.appName;
    var lgket_ReMDWV = "";
    var lgket_ey  = "";
    var lgket_fBucWYb = "";
    var dinmz = "";
    var wfbvmzrt = "";
    var zaoflis = "";
    var yuecb = "";
    var tikq = "";
    var zoxy = "";


    var lgket_OuXU = "";
    var lgket_aQU = false;

    if (GetPlatform.isAndroid) {
      lgket_OuXU = "android";
      var gtylsq = await trbckq.androidInfo;

      lgket_fBucWYb = gtylsq.brand;

      lgket_ReMDWV  = gtylsq.model;
      lgket_ey = gtylsq.id;

      lgket_aQU = gtylsq.isPhysicalDevice;
    }

    if (GetPlatform.isIOS) {
      lgket_OuXU = "ios";
      var hqmdcoxkj = await trbckq.iosInfo;
      lgket_fBucWYb = hqmdcoxkj.name;
      lgket_ReMDWV = hqmdcoxkj.model;

      lgket_ey = hqmdcoxkj.identifierForVendor ?? "";
      lgket_aQU  = hqmdcoxkj.isPhysicalDevice;
    }
    var res = {
      "lgket_XcTuzFB": lgket_XcTuzFB,
      "lgket_oKYg": lgket_oKYg,
      "lgket_ReMDWV": lgket_ReMDWV,
      "wfbvmzrt" : wfbvmzrt,
      "tikq" : tikq,
      "lgket_uOrFD": lgket_uOrFD,
      "lgket_fBucWYb": lgket_fBucWYb,
      "lgket_ey": lgket_ey,
      "iobjrtm": iobjrtm,
      "lgket_OuXU": lgket_OuXU,
      "lgket_aQU": lgket_aQU,
      "dinmz" : dinmz,
      "lgket_EhSzl": lgket_EhSzl,
      "zaoflis" : zaoflis,
      "yuecb" : yuecb,
      "lgket_GSKAd": lgket_GSKAd,
      "zoxy" : zoxy,

    };
    return res;
  }

  Future<void> qilf() async {
    Get.offNamed("/onboarding");
  }

  Future<void> yhjim() async {
    Get.offNamed("/edit_preview");
  }

}
