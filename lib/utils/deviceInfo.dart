import 'dart:async';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:trasport_dept/utils/styles.dart';

import '../api_services/api_Controllers.dart';

class FireBaseCore {
  static final DeviceInfoPlugin deviceInfoPlugin = DeviceInfoPlugin();


  static String? deviceId = "";
  static String? deviceModel = "";
  static String? deviceBrand = "";
  static String? deviceManufacturer = "";
  static String? deviceOSVersion = "";
  static String? deviceOS = "";
  static bool _initialized = false;

  /// initialize once
  static Future<void> init() async {
    if (_initialized) return;
    await readDeviceInfo();
    _initialized = true;
  }

  /// Reads and saves device info locally
  static Future<void> checkFcmTokenInFireStoreDbWithdeviceId() async {
    await readDeviceInfo();
    await AppSettings.saveData("USER_DEVICE_ID", deviceId, SharedPreferenceIOType.STRING);
    await AppSettings.saveData("DEVICE_MODEL", deviceModel, SharedPreferenceIOType.STRING);
    await AppSettings.saveData("DEVICE_BRAND", deviceBrand, SharedPreferenceIOType.STRING);
    await AppSettings.saveData("DEVICE_OS_VERSION", deviceOSVersion, SharedPreferenceIOType.STRING);
    await AppSettings.saveData(AppSettings.FIREBASE_REG_ID, "iosdevice", SharedPreferenceIOType.STRING);
  }

  /// Fetch Device Information
  static Future<void> readDeviceInfo() async {
    try {
      if (Platform.isAndroid) {
        await _readAndroidBuildData(await deviceInfoPlugin.androidInfo);
      } else if (Platform.isIOS) {
        await _readIosDeviceInfo(await deviceInfoPlugin.iosInfo);
      }
    } on PlatformException {
      printRed("Device Info Error: Failed to get platform information.");
    }
  }

  /// Android
  static Future<void> _readAndroidBuildData(AndroidDeviceInfo build) async {
    deviceId = build.id;
    deviceModel = build.model;
    deviceBrand = build.brand;
    deviceManufacturer = build.manufacturer;
    deviceOSVersion = build.version.release;
    deviceOS = "ANDROID";

    AppSettings.deviceId = deviceId.toString();

    printGreen("🔹 ANDROID DEVICE ID: $deviceId");
  }

  /// iOS
  static Future<void> _readIosDeviceInfo(IosDeviceInfo data) async {
    deviceId = data.identifierForVendor;
    deviceModel = data.model;
    deviceBrand = data.name;
    deviceManufacturer = data.name;
    deviceOSVersion = data.systemVersion;
    deviceOS = "IOS";

    AppSettings.deviceId = deviceId.toString();

    printBlue("🍏 IOS DEVICE ID: $deviceId");
  }
}
