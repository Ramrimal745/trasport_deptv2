
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../api_services/api_Controllers.dart';
import '../models/HolidayModel.dart';
import '../repositories/holiday_list_repositiry.dart';
import '../utils/styles.dart';

class MasterHolidayProvider with ChangeNotifier {

  AttendanceResponse? mAttendanceResp;
  List<Attendance>? mAttendanceList;

  MasterHolidayResp? masterHolidayResp;
  MasterHolidayRepository masterHolidayRepository;
  bool isLoading = false;

  MasterHolidayProvider(this.masterHolidayRepository);

  List<MasterHolidaysList> holidayList = [];


  String? errorMessage;


  Future<MasterHolidayResp?> getMasterHolidayList(Map<String, dynamic> data) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      printGreen("📦 REQUEST DATA => $data");

      final url = AppSettings.api['MasterHolidayList'];
      printGreen("🌐 MASTER HOLIDAY API URL => $url");

      final responseBody =
      await masterHolidayRepository.getMasterHolidayLists(data);

      final Map<String, dynamic> responseValue =
      jsonDecode(responseBody);

      printGreen("📥 RESPONSE => $responseValue");

      final resp = MasterHolidayResp.fromJson(responseValue);

      // ✅ IMPORTANT: check API status
      if (resp.status == true && resp.statuscode == 200) {
        masterHolidayResp = resp;
       // holidayList = resp.masterHolidaysList ?? [];
        holidayList = resp.masterHolidaysList;
      } else {
        masterHolidayResp = null;
        holidayList = [];
        errorMessage = resp.message ?? "No Data Found";
        printRed("❌ API FAILED: ${resp.message}");
      }

      return masterHolidayResp;
    } catch (e) {
      errorMessage = e.toString();
      printRed("🔥 ERROR: $e");
      return null;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }


  /*Future<MasterHolidayResp?> getLoginPunchDetails(Map<String, dynamic> data) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
     // printGreen("📦 REQUEST DATA => $data");

      //final url = AppSettings.api['MasterHolidayList'];
     // printGreen("🌐 MASTER HOLIDAY API URL => $url");

      *//*final responseBody =
      await masterHolidayRepository.getMasterHolidayLists(data);*//*

      *//*final Map<String, dynamic> responseValue =
      jsonDecode(responseBody);*//*

     // printGreen("📥 RESPONSE => $responseValue");

      //final resp = MasterHolidayResp.fromJson(responseValue);


      final String response =
      await rootBundle.loadString('assets/data/sample.json');
      // Convert JSON string to Map
      final data = json.decode(response);


      final resp = AttendanceResponse.fromJson(data);
      printRed("Static Attendance :: "+resp.toString());

      // ✅ IMPORTANT: check API status
      if (resp.status == true && resp.statuscode == 200) {
      //  masterHolidayResp = resp;
        // holidayList = resp.masterHolidaysList ?? [];
        //holidayList = resp.masterHolidaysList;
        //read data from assrets
        final String response =
        await rootBundle.loadString('assets/data/sample.json');
        // Convert JSON string to Map
        final data = json.decode(response);

        final resp = AttendanceResponse.fromJson(data);
        mAttendanceList = resp.attendance;


      } else {
        masterHolidayResp = null;
        holidayList = [];
        errorMessage = resp.message ?? "No Data Found";
        printRed("❌ API FAILED: ${resp.message}");
      }

      return masterHolidayResp;
    } catch (e) {
      errorMessage = e.toString();
      printRed("🔥 ERROR: $e");
      return null;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
*/

  Future<AttendanceResponse?> getEmployeeworkingHoursReport(Map<String, dynamic> data) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
       printGreen("📦 REQUEST DATA => $data");

      final url = AppSettings.api['GetEmployeeworkingHoursReport'];
       printGreen("🌐 GETEmployeeWorkingHours API URL => $url");

      final responseBody =
      await masterHolidayRepository.getEmployeeworkingHoursReport(data);

      final Map<String, dynamic> responseValue =jsonDecode(responseBody);

       printGreen("📥 RESPONSE => $responseValue");

      final resp = AttendanceResponse.fromJson(responseValue);
      printRed("Static Attendance :: "+resp.toString());

      // ✅ IMPORTANT: check API status
      if (resp.status == true && resp.statuscode == 200) {
        mAttendanceList=[];
        mAttendanceList = resp.attendance;

      } else {
        mAttendanceResp = null;
        mAttendanceList = [];
        errorMessage = resp.message ?? "No Data Found";
        printRed("❌ API FAILED: ${resp.message}");
      }

      return mAttendanceResp;
    } catch (e) {
      errorMessage = e.toString();
      printRed("🔥 ERROR: $e");
      return null;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }



}







































