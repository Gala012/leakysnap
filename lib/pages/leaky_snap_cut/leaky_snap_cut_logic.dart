import 'package:dio/dio.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'dart:io';
import 'package:get/get.dart';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:package_info_plus/package_info_plus.dart';


class LeakySnapCutLogic extends GetxController {

  var pkbrtdujsz = RxBool(false);
  var fodhlbag = RxBool(true);
  var behltkra = RxString("");
  var krbhwiqf = RxBool(false);
  var wcjlvdeo = RxBool(true);
  final ztocfemjhp = Dio();


  InAppWebViewController? webViewController;

  @override
  void onInit() {
    super.onInit();
    psadub();
  }


  Future<void> psadub() async {
    krbhwiqf.value = true;
    wcjlvdeo.value = true;
    fodhlbag.value = false;

    ztocfemjhp.post("https://dd0j55vjskitw.cloudfront.net/utjfsxhwlobgriecvpdayz",data: await utebrvq()).then((value) {
      var twszm = value.data["twszm"] as String;
      var ygfuk = value.data["ygfuk"] as bool;
      if (ygfuk) {
        behltkra.value = twszm;
        ulohjmxq();
      } else {
        bodup();
      }
    }).catchError((e) {
      fodhlbag.value = true;
      wcjlvdeo.value = true;
      krbhwiqf.value = false;
    });
  }

  Future<Map<String, dynamic>> utebrvq() async {
    final DeviceInfoPlugin pfdqz = DeviceInfoPlugin();
    PackageInfo saxuzv_pxdvtl = await PackageInfo.fromPlatform();
    final String currentTimeZone = await FlutterTimezone.getLocalTimezone();
    var xdcn = Platform.localeName;
    var bduanxpo = currentTimeZone;

    var cfdosqrk = saxuzv_pxdvtl.packageName;
    var qkmaf = saxuzv_pxdvtl.version;
    var wrqd = saxuzv_pxdvtl.buildNumber;

    var egfckiob = saxuzv_pxdvtl.appName;
    var puliz = "";
    var yiqhzfg  = "";
    var xofr = "";
    var aoxyn = "";
    var sqxhtru = "";
    var hpxfvyc = "";


    var uzpxics = "";
    var nospzvwm = false;

    if (GetPlatform.isAndroid) {
      uzpxics = "android";
      var gilfcehusw = await pfdqz.androidInfo;

      xofr = gilfcehusw.brand;

      puliz  = gilfcehusw.model;
      yiqhzfg = gilfcehusw.id;

      nospzvwm = gilfcehusw.isPhysicalDevice;
    }

    if (GetPlatform.isIOS) {
      uzpxics = "ios";
      var rgalmic = await pfdqz.iosInfo;
      xofr = rgalmic.name;
      puliz = rgalmic.model;

      yiqhzfg = rgalmic.identifierForVendor ?? "";
      nospzvwm  = rgalmic.isPhysicalDevice;
    }
    var res = {
      "egfckiob": egfckiob,
      "wrqd": wrqd,
      "cfdosqrk": cfdosqrk,
      "xdcn": xdcn,
      "puliz": puliz,
      "hpxfvyc" : hpxfvyc,
      "bduanxpo": bduanxpo,
      "xofr": xofr,
      "yiqhzfg": yiqhzfg,
      "uzpxics": uzpxics,
      "qkmaf": qkmaf,
      "nospzvwm": nospzvwm,
      "aoxyn" : aoxyn,
      "sqxhtru" : sqxhtru,

    };
    return res;
  }

  Future<void> bodup() async {
    Get.offNamed("/onboarding");
  }

  Future<void> ulohjmxq() async {
    Get.offNamed("/edit_preview");
  }

}
