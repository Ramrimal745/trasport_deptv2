import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:ui';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mime/mime.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trasport_dept/auth/login_page.dart';
import 'package:url_launcher/url_launcher.dart';

import '../utils/global_colors.dart';
import '../utils/navigationHelper.dart';
import '../utils/progressIndicator.dart';
import '../utils/styles.dart';
import 'package:package_info_plus/package_info_plus.dart';

enum AuthResponse { FAILED,SUCCESS,EXCEPTION,OTHER_REASON }
enum RestResponse { failed,noDataFound,authFail,NODATARETRIEVEDFROMAPI,SERVERNOTRESPONDING }
enum SharedPreferenceIOType { STRING, INTEGER, BOOL, DOUBLE, LIST }
SharedPreferences? _sharedPreferences;


final ValueNotifier<bool> switchNotifier = ValueNotifier(false);

final ValueNotifier<bool> dotNotifier = ValueNotifier(true);

Future<bool> timeDifferenceInMinutes(String apiName) async {
  if(AppSettings.api['${apiName}_TIME']!= null){
    int lastExecutedTime = await AppSettings.getData('${apiName}_TIME', SharedPreferenceIOType.INTEGER)??DateTime.now().millisecondsSinceEpoch;
    if(DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(lastExecutedTime)).inMinutes>=AppSettings.api['${apiName}_TIME']){
      return true;
    }
    else {
      return false;
    }
  }
  return true;
}

// Future<bool> internetConnectivityCheck() async {
//   try {
//     final ConnectivityResult result =
//     (await Connectivity().checkConnectivity()) as ConnectivityResult;
//
//     return result != ConnectivityResult.none;
//   } on PlatformException catch (e) {
//     printRed(e.toString());
//     return false;
//   }
// }


Future<bool> internetConnectivityCheck() async {
  try {
    final List<ConnectivityResult> results =
    await Connectivity().checkConnectivity();

    return results.isNotEmpty &&
        !results.contains(ConnectivityResult.none);

  } on PlatformException catch (e) {
    printRed(e.toString());
    return false;

  } catch (e) {
    printRed(e.toString());
    return false;
  }
}



const defaultPadding = 16.0;

class AppSettings{
  static final int REJECT_LEAVE = 2;
  static final int ACCEPT_LEAVE = 1;

  static ApplicationCoreInfo? appInfo;// = new ApplicationCoreInfo();
  static String headerAndroidVersion = '';
  static String headerIosVersion = '';
  static bool versionCheck = true;
  static String headerCurrentDateTime = '';
  static Map<String,dynamic> api = {};
 //static String host = 'https://uat-tgtd.aptonline.in:9443/api/MobileAPI';//test
 static String host = 'https://tgtd.aptonline.in/api/MobileAPI';//live
  static String loginUrl = 'https://shine9softwaresolutions.online/shine9/verify_user.php';
 static String testHost = 'https://shine9softwaresolutions.online/shine9/TG_TRANSPORT_FIREBASE/send_notification.php';//live
  static String auth = '/MTS_API';
  static String API = '/api';
  static String Reports = '/Reports';
  static String Login = '/Login';
  static String Service = '/Service';
  static String loginPathUri = host+auth+API+Login;
  static String reportPathUri = host+auth+API+Reports;
  static String ServicePathUri = host+auth+API+Service;
  static String deviceId = "";

  static String APP_SERVER_VERSION = "3";
  static final String IS_USER_LOGGED_IN = "IS_USER_LOGGED_IN";
  static final String USER_ID = "USER_ID";
  static final String USER_NAME = "USER_NAME";
  static final String USER_DESIGNATION = "USER_DESIGNATION";
  static final String USER_MOBILE_NUMBER = "USER_MOBILE_NUMBER";
  static final String USER_MPIN = "USER_MPIN";
  static final String USER_ROLE_ID = "USER_ROLE_ID";

  static final String FIREBASE_REG_ID  = "FIREBASE_REG_ID";
  static final String BOIMETRIC_ENABLED  = "BOIMETRIC_ENABLED";

  static void updateURL(){
    api =  {
      /// USER
      'VERIFY_USER':'$host/VerifyUserWithEmployeeid',
      'VERIFY_USER_TIME':0,

      'UserLoginWithMPIN':'$host/UserLoginWithMPIN',
      'UserLoginWithMPIN_TIME':0,

      'CreateMPIN':'$host/CreateMPIN',
      'CreateMPIN_TIME':0,

      'VERIFY_USERID' : '$host/GetValidateUser',
      'VERIFY_USERID_TIME':0,

      'APPLY_LEAVE':'$host/EmployeeLeaveApplyInsert',
      'APPLY_LEAVE_TIME':0,

      'APPLY_BREAK':'$host/EmployeeBreakEntryInsert',
      'APPLY_BREAK_TIME':0,

      'LeaveHistory':'$host/EmployeeLeaveHistoryReport',
      'LeaveHistory_TIME':0,

      'FetchEmployeeCurrentLeaveBalance':'$host/FetchEmployeeCurrentLeaveBalance',
      'FetchEmployeeCurrentLeaveBalance_TIME':0,

      'EmployeeLeaveHistoryReport':'$host/EmployeeLeaveHistoryReport',
      'EmployeeLeaveHistoryReport_TIME':0,

      'EmployeeLeaveApprovalInsert':'$host/EmployeeLeaveApprovalInsert',
      'EmployeeLeaveApprovalInsert_TIME':0,


      'MasterHolidayList':'$host/MasterHolidayList',
      'MasterHolidayList_TIME':0,


      'DailyAttendanceReport':'$host/DailyAttendanceReport',
      'DailyAttendanceReport_TIME':0,

      'GetEmployeeworkingHoursReport':'$host/GetEmployeeworkingHoursReport',
      'GetEmployeeworkingHoursReport_TIME':0,



    };

  }
  static void initializeAppInfoInstance(){
    appInfo = ApplicationCoreInfo();
    print(appInfo);
  }
  static ApiConstants apiConstants = ApiConstants();
  //static UserLoginDetails userLoginDetails = UserLoginDetails();
  static Color GREY = Colors.grey;
  static Color WHITE = Colors.white;
  static var sliderupdateCount;
  static bool isDashboard = false;
  static String getBaseURL(){
    return "";
  }
  static Map theme = {};
  static Color toastFailed = Colors.red;

  static getData(String key, SharedPreferenceIOType type) async {
    _sharedPreferences = await SharedPreferences.getInstance();
    if (type == SharedPreferenceIOType.STRING) {
      try {
        if (_sharedPreferences!.getString(key) != null &&
            _sharedPreferences!.getString(key)!.isNotEmpty) {
          return _sharedPreferences!.getString(key) ?? '';
          // return await MyEncryptionDecryption.decryptAES(_sharedPreferences!.getString(_key));
        } else {
          return _sharedPreferences!.getString(key) ?? '';
        }
      } on Exception {
        return _sharedPreferences!.getString(key) ?? '';
      }
    } else if (type == SharedPreferenceIOType.INTEGER) {
      return _sharedPreferences!.getInt(key) ?? -1;
    } else if (type == SharedPreferenceIOType.BOOL) {
      return _sharedPreferences!.getBool(key) ?? false;
    } else if (type == SharedPreferenceIOType.DOUBLE) {
      return _sharedPreferences!.getDouble(key) ?? 0.0;
    }
  }

  static saveData(String key, value, type) async {
    _sharedPreferences = await SharedPreferences.getInstance();
    if (type == SharedPreferenceIOType.STRING) {
      try {
        await _sharedPreferences!.setString(key, value);
        // await _sharedPreferences!.setString(_key, MyEncryptionDecryption.encryptAES(_value));
      } catch (e) {
        print('INVALID DATA TYPE :: $key');
        await _sharedPreferences!.setString(key, value);
      }
    }
    else if (type == SharedPreferenceIOType.INTEGER) {
      try{
        await _sharedPreferences!.setInt(key, value);
      }
      catch(e){
        print('INVALID DATA TYPE :: $key');
      }
    }
    else if (type == SharedPreferenceIOType.BOOL) {
      try{
        await _sharedPreferences!.setBool(key, value);
      }
      catch(e){
        print('INVALID DATA TYPE :: $key');
      }

    }
    else if (type == SharedPreferenceIOType.DOUBLE) {
      try{
        await _sharedPreferences!.setDouble(key, value);
      }
      catch(e){
        print('INVALID DATA TYPE :: $key');
      }
    }
    try{
      await appInfo!.updateLocalVariablesWithSharedPreference();
    }
    catch(e){}
  }


  static clearEntireStorage() async {
    await _sharedPreferences!.clear();
   // DefaultCacheManager().emptyCache();
  }

  static clearSpecificStorage() async {
    try{
      for (var EachKey in _sharedPreferences!.getKeys()) {
        if (!EachKey.startsWith('ORG_')) {
          _sharedPreferences!.remove(EachKey);
        }
      }

    }
    catch(e){}
  }
  static Future<void> loadFCMAndDeviceID() async{
    try{

      deviceId =await getData('DEVICE_ID', SharedPreferenceIOType.STRING);
    }catch(e){
      print('Exception while retrieving device information => $e');
    }
  }
  static Future<void> loadAppDataToRunTimeVariables() async {
    print("CALL OK");

    try {
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      printGreen("DIRECT VERSION: ${packageInfo.version}");

      if (appInfo == null) {
        printGreen("appInfo is NULL! Initializing...");
        appInfo = ApplicationCoreInfo();
      }

      appInfo!.appVersion = packageInfo.version;
      printGreen("FINAL VERSION: ${appInfo!.appVersion}+${packageInfo.buildNumber}");
      updateURL();
    } catch (e) {
      print("ERROR: $e");
    }
  }

  static Future updateStoredPreferenceValues() async {
    //AppSettings.userLoginDetails.emp_id = await AppSettings. getData('userLogin_EmpId', SharedPreferenceIOType.STRING);
    //AppSettings.userLoginDetails.user_id = await AppSettings.getData('userLogin_UserId', SharedPreferenceIOType.STRING);
   // AppSettings.userLoginDetails.last_session_id = await AppSettings.getData('userLogin_lastSessionId', SharedPreferenceIOType.STRING);
    //AppSettings.userLoginDetails.login_user_name = await AppSettings.getData('LoginUserName', SharedPreferenceIOType.STRING);
    //AppSettings.userLoginDetails.display_name = await AppSettings.getData('userLoginDisplayName', SharedPreferenceIOType.STRING);
    //AppSettings.userLoginDetails.UserProfilePic = await AppSettings.getData('imageUrl', SharedPreferenceIOType.STRING);
   // AppSettings.userLoginDetails.designationName = await AppSettings.getData('designationName', SharedPreferenceIOType.STRING);
   // AppSettings.userLoginDetails.designationName = await AppSettings.getData('designationName', SharedPreferenceIOType.STRING);
    //print(AppSettings.userLoginDetails.designationName);

    try {
      /// try something
    } on Exception {
      printRed("Image Exception Occured");
    }
  }
  static clearSPExceptORG() async {
    try {
      for (var EachKey in _sharedPreferences!.getKeys()) {
        if (EachKey.startsWith('user_login_organization') || EachKey.startsWith('user_login_user_name')) {
          //   _sharedPreferences.remove(EachKey);
        }
        else {
          _sharedPreferences?.remove(EachKey);
        }
      }
    } catch (e) {
      printRed(e.toString());
    }
  }

  static clearSharedPrefValue() async {
    try {
      saveData(AppSettings.IS_USER_LOGGED_IN, false, SharedPreferenceIOType.BOOL);
      saveData(AppSettings.USER_ID, '', SharedPreferenceIOType.STRING);
      saveData(AppSettings.USER_NAME, '', SharedPreferenceIOType.STRING);
      saveData(AppSettings.USER_MOBILE_NUMBER, '', SharedPreferenceIOType.STRING);
      saveData(AppSettings.USER_ROLE_ID, '', SharedPreferenceIOType.STRING);
      saveData(AppSettings.USER_DESIGNATION, '', SharedPreferenceIOType.STRING);
      saveData(AppSettings.USER_MPIN, '', SharedPreferenceIOType.STRING);
      saveData(AppSettings.BOIMETRIC_ENABLED, false, SharedPreferenceIOType.BOOL);

    } catch (e) {
      printRed(e.toString());
    }
  }

  ///headers
  static Future<Map<String, String>> headers() async{
    Map<String, String> headers = <String, String>{};
    headers[HttpHeaders.contentTypeHeader] = 'application/json';
    return headers;
  }
  ///file upload post
  static Future<dynamic> callRemoteMultipartAPI({
    required String urlRef,
    required String url,
    required Map<String, String> fields,
    required List<Map<String, dynamic>> files,
    Map<String, String>? requestHeaders,
  }) async {
    bool internet = await internetConnectivityCheck();
    if (!internet) {
      displayLongErrorToast("No Internet Connection");
      return RestResponse.failed;
    }

    try {
      Map<String, String> customHeaders = requestHeaders ?? await headers();
      customHeaders.remove('Content-Type'); // Must remove for multipart

      var request = http.MultipartRequest("POST", Uri.parse(url));

      request.headers.addAll(customHeaders);

      /// Add Form Fields
      request.fields.addAll(fields);

      /// Add Files
      for (var f in files) {
        File file = f["file"];
        String field = f["field"];
        // detect MIME type dynamically
        final mimeType = lookupMimeType(file.path) ?? 'application/octet-stream';
        final mimeParts = mimeType.split('/');

        request.files.add(
          await http.MultipartFile.fromPath(
            field,
            file.path,
            contentType: MediaType(mimeParts[0], mimeParts[1]),
          ),
        );
      }
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        await saveData('${urlRef}_TIME', DateTime.now().millisecondsSinceEpoch, SharedPreferenceIOType.INTEGER);
        await saveData('${urlRef}_STATE', 1, SharedPreferenceIOType.INTEGER);
        await saveData('${urlRef}_DATA', response.body.toString(), SharedPreferenceIOType.STRING);
        return response.body;
      }else if(response.statusCode == 400||response.statusCode == 401){
        await saveData('${urlRef}_TIME', DateTime.now().millisecondsSinceEpoch, SharedPreferenceIOType.INTEGER);
        await saveData('${urlRef}_STATE', 1, SharedPreferenceIOType.INTEGER);
        await saveData('${urlRef}_DATA', response.body.toString(), SharedPreferenceIOType.STRING);
        return response.body;
      }
      else {
        await saveData('${urlRef}_STATE', 2, SharedPreferenceIOType.INTEGER);
        await saveData('${urlRef}_DATA', 'FAILED', SharedPreferenceIOType.STRING);
        return RestResponse.failed;
      }
    } catch (e) {
      print("❌ Upload API Error: $e");
      await saveData('${urlRef}_STATE', 2, SharedPreferenceIOType.INTEGER);
      await saveData('${urlRef}_DATA', 'FAILED', SharedPreferenceIOType.STRING);
      return RestResponse.failed;
    }
  }

  ///post form data call
  static Future<dynamic> callFormURLEncodePostAPI(
      {
        Map<String, dynamic>? payload,
        String? url,
        Map<String, String>? requestHeaders,
        String? urlRef='',
        BuildContext? buildContext}) async {
    bool internet = await internetConnectivityCheck();
    if(internet){
      try {
        //show progress bar
        Map<String,String> customHeaders = requestHeaders ?? await headers();
        var response = await http.post(Uri.parse(url!), body: payload);
        //headers: customHeaders);
        if (response.statusCode == 200) {
          await saveData(urlRef!+'_TIME', DateTime.now().millisecondsSinceEpoch, SharedPreferenceIOType.INTEGER);
          await saveData(urlRef+'_STATE', 1, SharedPreferenceIOType.INTEGER);
          await saveData(urlRef+'_DATA', response.body.toString(), SharedPreferenceIOType.STRING);
          //  Map<String,dynamic> respmap = jsonDecode(response.body) as Map<String,dynamic>;
          //  printGreen(respmap["firebase_data"]);
          // printGreen(respmap["message"]);
          return response.body;

        }
        else if (response.statusCode == 400) {
          await saveData(urlRef!+'_STATE', 2, SharedPreferenceIOType.INTEGER);
          await saveData(urlRef+'_DATA', response.body.toString(), SharedPreferenceIOType.STRING);
          // return RestResponse.authFail;
          return response.body;
        }
        else if (response.statusCode == 401) {
          await saveData(urlRef!+'_STATE', 2, SharedPreferenceIOType.INTEGER);
          await saveData(urlRef+'_DATA', response.body.toString(), SharedPreferenceIOType.STRING);
          // return RestResponse.authFail;
          return response.body;
        }
        else {
          await saveData(urlRef!+'_STATE', 2, SharedPreferenceIOType.INTEGER);
          await saveData(urlRef+'_DATA', 'FAILED', SharedPreferenceIOType.STRING);
          return RestResponse.failed;
        }
      }
      catch (e) {
        await saveData(urlRef! +'_STATE', 2, SharedPreferenceIOType.INTEGER);
        await saveData(urlRef+'_DATA', 'FAILED', SharedPreferenceIOType.STRING);
        return RestResponse.failed;
      }
    }
    else{
      displayLongErrorToast( "No Internet Connection");
      return RestResponse.failed;
    }
  }


  ///post call

  static Future<dynamic> callRemotePostAPI(
      {
        Map<String, dynamic>? payload,
        String? url,
        Map<String, String>? requestHeaders,
        String? urlRef='',
        BuildContext? buildContext}) async {
    bool internet = await internetConnectivityCheck();
    if(internet){
      try {
        Map<String,String> customHeaders = requestHeaders ?? await headers();
        var response = await http.post(Uri.parse(url!), body: json.encode(payload), headers: customHeaders);
        if (response.statusCode == 200) {
          await saveData('${urlRef!}_TIME', DateTime.now().millisecondsSinceEpoch, SharedPreferenceIOType.INTEGER);
          await saveData('${urlRef}_STATE', 1, SharedPreferenceIOType.INTEGER);
          await saveData('${urlRef}_DATA', response.body.toString(), SharedPreferenceIOType.STRING);
          return response.body;
        }
        else if (response.statusCode == 400) {
          await saveData('${urlRef!}_STATE', 2, SharedPreferenceIOType.INTEGER);
          await saveData('${urlRef}_DATA', response.body.toString(), SharedPreferenceIOType.STRING);
          // return RestResponse.authFail;
          return response.body;
        }
        else if (response.statusCode == 401) {
          await saveData('${urlRef!}_STATE', 2, SharedPreferenceIOType.INTEGER);
          await saveData('${urlRef}_DATA', response.body.toString(), SharedPreferenceIOType.STRING);
          // return RestResponse.authFail;
          return response.body;
        }
        else {
          await saveData('${urlRef!}_STATE', 2, SharedPreferenceIOType.INTEGER);
          await saveData('${urlRef}_DATA', 'FAILED', SharedPreferenceIOType.STRING);
          return RestResponse.failed;
        }
      }
      catch (e) {
        await saveData('${urlRef!}_STATE', 2, SharedPreferenceIOType.INTEGER);
        await saveData('${urlRef}_DATA', 'FAILED', SharedPreferenceIOType.STRING);
        return RestResponse.failed;
      }
    }
    else{
      displayLongErrorToast( "No Internet Connection");
      return RestResponse.failed;
    }
  }




  // static Future<String?> callRemotePostAPI({
  //   Map<String, dynamic>? payload,
  //   String? url,
  //   Map<String, String>? requestHeaders,
  //   String? urlRef = '',
  //   BuildContext? buildContext,
  // }) async {
  //
  //   bool internet = await internetConnectivityCheck();
  //
  //   if (!internet) {
  //     displayLongErrorToast("No Internet Connection");
  //     return null;
  //   }
  //
  //   try {
  //     Map<String, String> customHeaders =
  //         requestHeaders ?? await headers();
  //
  //     var response = await http.post(
  //       Uri.parse(url!),
  //       body: json.encode(payload),
  //       headers: customHeaders,
  //     );
  //
  //     print("🔵 API URL => $url");
  //     print("🔵 STATUS CODE => ${response.statusCode}");
  //     print("🔵 RESPONSE BODY => ${response.body}");
  //
  //     // Save logs always
  //     await saveData('${urlRef}_TIME',
  //         DateTime.now().millisecondsSinceEpoch,
  //         SharedPreferenceIOType.INTEGER);
  //
  //     await saveData('${urlRef}_STATE',
  //         response.statusCode,
  //         SharedPreferenceIOType.INTEGER);
  //
  //     await saveData('${urlRef}_DATA',
  //         response.body,
  //         SharedPreferenceIOType.STRING);
  //
  //     // ✅ Always return raw response body for ALL cases
  //     if (response.body.isNotEmpty) {
  //       return response.body;
  //     }
  //
  //     return jsonEncode({
  //       "status": false,
  //       "statuscode": response.statusCode,
  //       "message": "Empty response from server"
  //     });
  //
  //   } catch (e) {
  //     print("🔥 API EXCEPTION => $e");
  //
  //     return jsonEncode({
  //       "status": false,
  //       "statuscode": 500,
  //       "message": "Exception: $e"
  //     });
  //   }
  // }





  ///GET CALL
  static Future<dynamic> callRemoteGetAPI({String? url, Map<String, String>? requestHeaders, String? urlRef = '', BuildContext? buildContext,
  }) async {
    bool internet = await internetConnectivityCheck();
    if (!internet) {
      displayLongErrorToast("No Internet Connection");
      return RestResponse.failed;
    }

    try {
      Map<String, String> customHeaders = requestHeaders ?? await headers();

      final uri = Uri.parse(url!);
      final response = await http.get(uri, headers: customHeaders);

      // Handle responses
      if (response.statusCode == 200) {
        await saveData('${urlRef!}_TIME', DateTime.now().millisecondsSinceEpoch, SharedPreferenceIOType.INTEGER);
        await saveData('${urlRef}_STATE', 1, SharedPreferenceIOType.INTEGER);
        await saveData('${urlRef}_DATA', response.body.toString(), SharedPreferenceIOType.STRING);
        return response.body;
      }
      else if (response.statusCode == 400) {

        await saveData('${urlRef!}_STATE', 2, SharedPreferenceIOType.INTEGER);
        await saveData('${urlRef}_DATA', response.body.toString(), SharedPreferenceIOType.STRING);

        return RestResponse.authFail;
      } else if (response.statusCode == 401) {

        await saveData('${urlRef!}_STATE', 2, SharedPreferenceIOType.INTEGER);
        await saveData('${urlRef}_DATA', response.body.toString(), SharedPreferenceIOType.STRING);

        return RestResponse.authFail;
      }
      else {
        await saveData('${urlRef!}_STATE', 2, SharedPreferenceIOType.INTEGER);
        await saveData('${urlRef}_DATA', 'FAILED', SharedPreferenceIOType.STRING);
        return RestResponse.authFail;
      }
    } catch (e) {
      await saveData('${urlRef!}_STATE', 2, SharedPreferenceIOType.INTEGER);
      await saveData('${urlRef}_DATA', 'FAILED', SharedPreferenceIOType.STRING);
      return RestResponse.failed;
    }
  }




/// error message
  static displayLongErrorToast(String message) {
    Fluttertoast.showToast(
        msg: message,
        textColor:Colors.white,
        toastLength: Toast.LENGTH_LONG,
        timeInSecForIosWeb: 1,
        gravity: ToastGravity.CENTER,
        backgroundColor: toastFailed,
        fontSize: 12);
  }
///success message
  static displayLongSuccessToast(String message) {
    Fluttertoast.showToast(
        msg: message,
        textColor:Colors.white,
        toastLength: Toast.LENGTH_LONG,
        timeInSecForIosWeb: 1,
        gravity: ToastGravity.CENTER,
        backgroundColor: Colors.green,
        fontSize: 12);
  }


  static displayCustomColorToast(String message,Color bcColor) {
    Fluttertoast.showToast(
        msg: message,
        textColor:Colors.white,
        toastLength: Toast.LENGTH_LONG,
        timeInSecForIosWeb: 1,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: bcColor,
        fontSize: 12);
  }


}
class ApiConstants {

}


/// get user for global
class ApplicationCoreInfo{

  int USER_MOBILE_NUMBER = 0;
  bool IS_USER_LOGGED_IN = false;
  //String USER_TOKEN = "";
  String appVersion = '';
  String USER_MPIN = '';
  String USER_ID = '';
  ApplicationCoreInfo();
  Future<void> updateLocalVariablesWithSharedPreference() async {
    USER_MPIN =  await AppSettings.getData(AppSettings.USER_MPIN, SharedPreferenceIOType.STRING);
    USER_MOBILE_NUMBER = await AppSettings.getData(AppSettings.USER_MOBILE_NUMBER, SharedPreferenceIOType.INTEGER);
    IS_USER_LOGGED_IN = await AppSettings.getData(AppSettings.IS_USER_LOGGED_IN, SharedPreferenceIOType.BOOL);
  //  USER_TOKEN = await AppSettings.getData("USER_TOKEN", SharedPreferenceIOType.STRING);
   // print(USER_TOKEN);
    USER_ID =  await AppSettings.getData(AppSettings.USER_ID, SharedPreferenceIOType.STRING);
  }
}


void navigateWithLoader(BuildContext context,Widget screen) {
  showCustomLoader(context);

  Future.delayed(const Duration(milliseconds: 500), () {
    Navigator.of(context, rootNavigator: true).pop();
    KeyboardHelper.dismissKeyboard(context);

    NavigationHelper.pushTo(context, screen);
  });
}
/// user logout
Future<void> globalLogout(BuildContext context, String message) async {
  if (!context.mounted) return;
  AppSettings.displayLongSuccessToast(message);
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset("assets/images/appLogo.png", width: 60), // Mee logo
          const SizedBox(height: 12),
          const LoaderScreen(),
        ],
      ),
    ),
  );
  // little delay for smooth UI
  await Future.delayed(const Duration(seconds: 2));
  if (!context.mounted) return;
  Navigator.pop(context);
  await AppSettings.clearEntireStorage();
  Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginPage()), (route) => false,
  );
}
///date format for ui
String formatDate(String? dateStr) {
  if (dateStr == null || dateStr.isEmpty) return "";

  try {
    final parts = dateStr.split("/");
    final month = parts[0].padLeft(2, '0');
    final day = parts[1].padLeft(2, '0');
    final year = parts[2];

    return "$day-$month-$year";
  } catch (_) {
    return dateStr; // fallback original if format unexpected
  }
}
/// date format for ui
String normalizeToDdMMYYYY(String input) {
  input = input.trim();

  DateTime parsedDate;

  try {
    // Case 1: 22/12/2025
    if (input.contains('/') && input.split('/').length == 3) {
      parsedDate = DateFormat('dd/MM/yyyy').parseStrict(input);
    }
    // Case 2: 22-Dec-2025
    else if (input.contains('-') &&
        input.split('-').length == 3 &&
        input.split('-')[1].length == 3) {
      parsedDate = DateFormat('dd-MMM-yyyy').parseStrict(input);
    }
    // Case 3: 2025-12-22
    else if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(input)) {
      parsedDate = DateTime.parse(input);
    }
    else {
      throw const FormatException("Unsupported date format");
    }

    // ✅ FINAL REQUIRED FORMAT
    return DateFormat('dd/MM/yyyy').format(parsedDate);

  } catch (e) {
    AppSettings.displayLongErrorToast("Invalid date format");
    rethrow;
  }
}
/// time format for ui
String normalizeTime(String input) {
  if (input.isEmpty) return "00:00";

  // remove all spaces
  input = input.replaceAll(RegExp(r'\s+'), '');

  // split by colon
  final parts = input.split(':');

  if (parts.length != 2) return "00:00";

  final hour = parts[0].padLeft(2, '0');
  final minute = parts[1].padLeft(2, '0');

  return "$hour:$minute";
}
///don't delete this code
/*
Future<void> manualVersionCheck(BuildContext context) async {
  try {
    final appVersion = AppSettings.appInfo?.appVersion ?? "1.0.0";
    printBlue("appVersion:$appVersion");
    const latestVersion = "1.1.2";
    if (!context.mounted) return;
    if (latestVersion != appVersion) {
      showDialog(
        context: context,
        /// for live false,test for true
        barrierDismissible: false,
        barrierColor: Colors.black.withOpacity(0.4),
        builder: (context) {
          return Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(horizontal: 30),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    color: Colors.white.withOpacity(0.15),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.35),
                      width: 1.2,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.system_update_alt_rounded,
                        size: 60,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        "New Update Available",
                        style: TextStyle(
                          fontSize: 22,
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Update to version ($latestVersion) for the best performance and latest features.",
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.white.withOpacity(0.9),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 25),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          if (Platform.isAndroid)
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                  side: BorderSide(
                                    color: Colors.white.withOpacity(0.8),
                                  ),
                                  foregroundColor: Colors.white),
                              onPressed: () => Navigator.pop(context),
                              child: const Text("Later"),
                            ),

                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 25, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              backgroundColor: AppColors.primaryColor,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () async {
                              if (Platform.isIOS) {
                                final url = Uri.parse(
                                    "https://apps.apple.com/us/app/itmdts/id6754914302");

                                if (await canLaunchUrl(url)) {
                                  await launchUrl(url,
                                      mode: LaunchMode.externalApplication);
                                }

                                Navigator.pop(context);
                              } else if (Platform.isAndroid) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("Play Store update coming soon"),
                                    duration: Duration(seconds: 3),
                                  ),
                                );
                                Navigator.pop(context);
                              }
                            },
                            child:   Text("Update",style: TextStyle(color:Colors.white,fontSize: 14,fontWeight: FontWeight.bold),),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    }
  } catch (e) {
    print("Version Check Error: $e");
  }
}
*/



/// it is working for static server based version
// Future<void> manualVersionCheck(BuildContext context) async {
//   showDialog(
//     context: context,
//     barrierDismissible: false,
//     barrierColor: Colors.black.withOpacity(0.4),
//     builder: (context) {
//       return Dialog(
//         backgroundColor: Colors.transparent,
//         insetPadding: const EdgeInsets.symmetric(horizontal: 30),
//         child: ClipRRect(
//           borderRadius: BorderRadius.circular(24),
//           child: BackdropFilter(
//             filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
//             child: Container(
//               padding:
//               const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(24),
//                 color: Colors.white.withOpacity(0.15),
//                 border: Border.all(
//                   color: Colors.white.withOpacity(0.35),
//                   width: 1.2,
//                 ),
//               ),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   const Icon(
//                     Icons.system_update_alt_rounded,
//                     size: 60,
//                     color: Colors.white,
//                   ),
//                   const SizedBox(height: 12),
//                   const Text(
//                     "New Update Available",
//                     style: TextStyle(
//                       fontSize: 22,
//                       color: Colors.white,
//                       fontWeight: FontWeight.w700,
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                   const SizedBox(height: 10),
//                   Text(
//                     "Update to version (${AppSettings.APP_SERVER_VERSION}) for the best performance and latest features.",
//                     style: TextStyle(
//                       fontSize: 15,
//                       color: Colors.white.withOpacity(0.9),
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                   const SizedBox(height: 25),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                     children: [
//                       if (Platform.isAndroid)
//                       ElevatedButton(
//                         style: ElevatedButton.styleFrom(
//                           padding: const EdgeInsets.symmetric(
//                               horizontal: 25, vertical: 12),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                           backgroundColor: AppColors.primaryColor,
//                           foregroundColor: Colors.white,
//                         ),
//                         onPressed: () async {
//                           final url = Platform.isIOS
//                               ? Uri.parse(
//                               "https://apps.apple.com/us/app/tgtd/id6761536089")
//                               : Uri.parse(
//                               "https://play.google.com/store/apps/details?id=com.aptonline.tgtd_attendance");
//
//                           if (await canLaunchUrl(url)) {
//                             await launchUrl(
//                               url,
//                               mode: LaunchMode.externalApplication,
//                             );
//                           }
//
//                           Navigator.pop(context);
//                         },
//                         child: const Text(
//                           "Update",
//                           style: TextStyle(
//                               color: Colors.white,
//                               fontSize: 14,
//                               fontWeight: FontWeight.bold),
//                         ),
//                       ),
//                     ],
//                   )
//                 ],
//               ),
//             ),
//           ),
//         ),
//       );
//     },
//   );
// }


//
// Future<void> manualVersionCheck(BuildContext context) async {
//   showDialog(
//     context: context,
//     barrierDismissible: false,
//     barrierColor: Colors.black.withOpacity(0.4),
//     builder: (context) {
//       return Dialog(
//         backgroundColor: Colors.transparent,
//         insetPadding: const EdgeInsets.symmetric(horizontal: 30),
//         child: ClipRRect(
//           borderRadius: BorderRadius.circular(24),
//           child: BackdropFilter(
//             filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
//             child: Container(
//               padding: const EdgeInsets.symmetric(
//                 horizontal: 20,
//                 vertical: 25,
//               ),
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(24),
//                 color: Colors.white.withOpacity(0.15),
//                 border: Border.all(
//                   color: Colors.white.withOpacity(0.35),
//                   width: 1.2,
//                 ),
//               ),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   const Icon(
//                     Icons.system_update_alt_rounded,
//                     size: 60,
//                     color: Colors.white,
//                   ),
//
//                   const SizedBox(height: 12),
//
//                   const Text(
//                     "New Update Available",
//                     style: TextStyle(
//                       fontSize: 22,
//                       color: Colors.white,
//                       fontWeight: FontWeight.w700,
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//
//                   const SizedBox(height: 10),
//
//                   Text(
//                     "Update to version (${AppSettings.APP_SERVER_VERSION}) for the best performance and latest features.",
//                     style: TextStyle(
//                       fontSize: 15,
//                       color: Colors.white.withOpacity(0.9),
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//
//                   const SizedBox(height: 25),
//
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                     children: [
//
//                       /// Optional Later button
//                       OutlinedButton(
//                         style: OutlinedButton.styleFrom(
//                           side: BorderSide(
//                             color: Colors.white.withOpacity(0.8),
//                           ),
//                           foregroundColor: Colors.white,
//                         ),
//                         onPressed: () {
//                           Navigator.pop(context);
//                         },
//                         child: const Text("Later"),
//                       ),
//
//                       /// Update button
//                       ElevatedButton(
//                         style: ElevatedButton.styleFrom(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 25,
//                             vertical: 12,
//                           ),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                           backgroundColor: AppColors.primaryColor,
//                           foregroundColor: Colors.white,
//                         ),
//                         onPressed: () async {
//
//                           final Uri url = Platform.isIOS
//                               ? Uri.parse(
//                             "https://apps.apple.com/us/app/tgtd/id6761536089",
//                           )
//                               : Uri.parse(
//                             "https://play.google.com/store/apps/details?id=com.aptonline.tgtd_attendance",
//                           );
//
//                           try {
//                             if (await canLaunchUrl(url)) {
//                               await launchUrl(
//                                 url,
//                                 mode: LaunchMode.externalApplication,
//                               );
//                             } else {
//                               AppSettings.displayLongErrorToast(
//                                 "Unable to open store link",
//                               );
//                             }
//                           } catch (e) {
//                             AppSettings.displayLongErrorToast(
//                               "Failed to open update link",
//                             );
//                           }
//
//                           if (context.mounted) {
//                             Navigator.pop(context);
//                           }
//                         },
//                         child: const Text(
//                           "Update",
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontSize: 14,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       );
//     },
//   );
// }




///
// it is working for static server based version
Future<void> manualVersionCheck(BuildContext context) async {
  showDialog(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withOpacity(0.4),
    builder: (context) {
      return Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 30),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: Colors.white.withOpacity(0.15),
                border: Border.all(
                  color: Colors.white.withOpacity(0.35),
                  width: 1.2,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.system_update_alt_rounded,
                    size: 60,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "New Update Available",
                    style: TextStyle(
                      fontSize: 22,
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Update to version (${AppSettings.APP_SERVER_VERSION}) for the best performance and latest features.",
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.white.withOpacity(0.9),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 25),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      if (Platform.isIOS)
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 25, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            backgroundColor: AppColors.primaryColor,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () async {
                            final url = Platform.isIOS
                                ? Uri.parse(
                                "https://apps.apple.com/us/app/tgtd/id6761536089")
                                : Uri.parse(
                                "https://play.google.com/store/apps/details?id=com.aptonline.tgtd_attendance");

                            if (await canLaunchUrl(url)) {
                              await launchUrl(
                                url,
                                mode: LaunchMode.externalApplication,
                              );
                            }

                            Navigator.pop(context);
                          },
                          child: const Text(
                            "Update",
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                    ],
                  )
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}


/// un listed apps for api call with link
Future<String?> getLiveAppStoreVersion() async {
  try {
    final url = Uri.parse(
      "https://itunes.apple.com/lookup?id=6754914302&country=in",
    );

    final response = await http.get(url);
    print("API RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data["resultCount"] > 0) {
        return data["results"][0]["version"];
      }
    }
  } catch (e) {
    print("Live version fetch error: $e");
  }
  return null;
}

