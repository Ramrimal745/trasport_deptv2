import 'dart:convert';
import 'package:trasport_dept/api_services/api_Controllers.dart';
import 'package:trasport_dept/models/HolidayModel.dart';
import '../utils/styles.dart';

class MasterHolidayRepository {

  Future<dynamic> getMasterHolidayLists(Map<String, dynamic> data) async {

    final url = AppSettings.api['MasterHolidayList'];


    printGreen("FULL URL => $url");
    printGreen("PAYLOAD => ${jsonEncode(data)}");

    print("URL => ${AppSettings.api['MasterHolidayList']}");


    return await AppSettings.callRemotePostAPI(
      payload: data,
      url: url,
      urlRef: 'MasterHolidayList',
    );
  }

  Future<dynamic> getEmployeeworkingHoursReport(Map<String, dynamic> data) async {

    final url = AppSettings.api['GetEmployeeworkingHoursReport'];
    printGreen("FULL URL => $url");
    printGreen("PAYLOAD => ${jsonEncode(data)}");
    print("URL => ${AppSettings.api['GetEmployeeworkingHoursReport']}");

    return await AppSettings.callRemotePostAPI(
      payload: data,
      url: url,
      urlRef: 'GetEmployeeworkingHoursReport',
    );
  }
}












