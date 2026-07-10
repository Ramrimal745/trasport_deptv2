import 'dart:convert';
import 'package:trasport_dept/api_services/api_Controllers.dart';
import 'package:trasport_dept/models/HolidayModel.dart';
import '../utils/styles.dart';

class AttendanceReportRepository {

  Future<dynamic> getAttendanceReportLists(Map<String, dynamic> data) async {

    final url = AppSettings.api['DailyAttendanceReport'];

    //

    printGreen("FULL URL => $url");
    printGreen("PAYLOAD => ${jsonEncode(data)}");

    print("URL => ${AppSettings.api['DailyAttendanceReport']}");


    return await AppSettings.callRemotePostAPI(
      payload: data,
      url: url,
      urlRef: 'DailyAttendanceReport',
    );
  }
}