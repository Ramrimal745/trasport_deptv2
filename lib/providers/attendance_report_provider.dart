
import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/attendance_report_model.dart';
import '../repositories/attendance_report_repository.dart';

class AttendanceReportProvider with ChangeNotifier {
  AttendanceReportRepository
  attendanceReportRepository;

  AttendanceReportProvider(
      this.attendanceReportRepository);
  bool isLoading = false;
  AttendanceReportResponse?attendanceReportResponse;
  List<AttendanceEmployee>attendanceList = [];

  Future<void> getAttendanceReport(Map<String, dynamic> data,) async {

    try {
      isLoading = true;
      notifyListeners();

      final response = await attendanceReportRepository
          .getAttendanceReportLists(data);
      debugPrint("ATTENDANCE RESPONSE :: $response",);
      final decodedResponse = jsonDecode(response);
      attendanceReportResponse = AttendanceReportResponse.fromJson(decodedResponse);
      attendanceList = attendanceReportResponse?.attendanceemployeeslist ?? [];

    } catch (e) {
      debugPrint("ATTENDANCE REPORT ERROR :: $e",);
    }
    isLoading = false;
    notifyListeners();
  }
}