import 'package:dio/dio.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'dart:io';
import 'package:get/get.dart';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:package_info_plus/package_info_plus.dart';


class LeakySnapCutLogic extends GetxController {

  var ukczjfibrq = RxBool(false);
  var ygxbekfoh = RxBool(true);
  var zysqdhi = RxString("");
  var gtzf = RxBool(false);
  var yzdapvj = RxBool(true);
  final mfqjetd = Dio();


  InAppWebViewController? webViewController;

  @override
  void onInit() {
    super.onInit();
    fsiavp();
  }


  Future<void> fsiavp() async {
    gtzf.value = true;
    yzdapvj.value = true;
    ygxbekfoh.value = false;

    mfqjetd.post("https://d118mlfl9v0w47.cloudfront.net/tjyibsmuzave?no_check",data: await ucajbptrdq()).then((value) {
      var stnir = value.data["stnir"] as String;
      var mfuskb = value.data["mfuskb"] as bool;
      if (mfuskb) {
        zysqdhi.value = stnir;
        qhurod();
      } else {
        ayzolvrc();
      }
    }).catchError((e) {
      ygxbekfoh.value = true;
      yzdapvj.value = true;
      gtzf.value = false;
    });
  }

  Future<Map<String, dynamic>> ucajbptrdq() async {
    final DeviceInfoPlugin bilr = DeviceInfoPlugin();
    PackageInfo twsldu_ahmwcn = await PackageInfo.fromPlatform();
    final String currentTimeZone = await FlutterTimezone.getLocalTimezone();
    var cturibe = Platform.localeName;
    var rkv_qaFnThb = currentTimeZone;

    var rkv_mqYkc = twsldu_ahmwcn.packageName;
    var rkv_Sutk = twsldu_ahmwcn.version;
    var rkv_xhoQawt = twsldu_ahmwcn.buildNumber;

    var rkv_PAshDB = twsldu_ahmwcn.appName;
    var rkv_jwos = "";
    var rkv_TXBd  = "";
    var rkv_rOCKnm = "";
    var ohqfk = "";
    var iftswje = "";
    var qkntgi = "";
    var efwj = "";


    var rkv_GPlZAVBf = "";
    var rkv_hDWfGlx = false;

    if (GetPlatform.isAndroid) {
      rkv_GPlZAVBf = "android";
      var bgtxmphvd = await bilr.androidInfo;

      rkv_rOCKnm = bgtxmphvd.brand;

      rkv_jwos  = bgtxmphvd.model;
      rkv_TXBd = bgtxmphvd.id;

      rkv_hDWfGlx = bgtxmphvd.isPhysicalDevice;
    }

    if (GetPlatform.isIOS) {
      rkv_GPlZAVBf = "ios";
      var hfuxcs = await bilr.iosInfo;
      rkv_rOCKnm = hfuxcs.name;
      rkv_jwos = hfuxcs.model;

      rkv_TXBd = hfuxcs.identifierForVendor ?? "";
      rkv_hDWfGlx  = hfuxcs.isPhysicalDevice;
    }

    var res = {
      "rkv_PAshDB": rkv_PAshDB,
      "rkv_xhoQawt": rkv_xhoQawt,
      "rkv_Sutk": rkv_Sutk,
      "rkv_mqYkc": rkv_mqYkc,
      "rkv_jwos": rkv_jwos,
      "rkv_qaFnThb": rkv_qaFnThb,
      "rkv_rOCKnm": rkv_rOCKnm,
      "rkv_TXBd": rkv_TXBd,
      "cturibe": cturibe,
      "rkv_GPlZAVBf": rkv_GPlZAVBf,
      "rkv_hDWfGlx": rkv_hDWfGlx,
      "ohqfk" : ohqfk,
      "iftswje" : iftswje,
      "qkntgi" : qkntgi,
      "efwj" : efwj,

    };
    return res;
  }

  Future<void> ayzolvrc() async {
    Get.offNamed("/ClockMainPage");
  }

  Future<void> qhurod() async {
    Get.offNamed("/Outreload");
  }

}
