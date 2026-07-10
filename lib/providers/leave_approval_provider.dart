import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';
import 'package:trasport_dept/api_services/api_Controllers.dart';
import 'package:trasport_dept/models/common_response.dart';
import 'package:trasport_dept/models/mis_resp_model.dart';
import 'package:trasport_dept/repositories/leave_approval_repository.dart';
import 'package:trasport_dept/repositories/mis_repository.dart';
import 'package:trasport_dept/utils/styles.dart';

class LeaveApprovalProvider with ChangeNotifier{
  late MisResp leaveApprovalResponse;
  bool isLoading=false;
  bool isApproveOrRejectLoading = false;
  LeaveApprovalRepository? leaveApprovalRepository;
  List<LeaveObject>? leaveApprovalList;
  CommonResponse? leaveApproveOrRejectObject;

  LeaveApprovalProvider(this.leaveApprovalRepository);

  Future<dynamic> getLeaveApprovalReport(Map<String,dynamic> data) async{
    isLoading = true;
    notifyListeners();
    try {
      leaveApprovalList = [];
      notifyListeners();
      printGreen(data.toString());
      dynamic responseBody = await leaveApprovalRepository!.getLeaveApprovalReport(data);
      printGreen(responseBody);
      Map<String, dynamic> responseValue = jsonDecode(responseBody) as Map<String,dynamic>;
      leaveApprovalResponse = MisResp.fromJson(responseValue);
      if (leaveApprovalResponse.statuscode == 200) {
        leaveApprovalList = leaveApprovalResponse.leavehistoryreportdetails;
      } else {
        leaveApprovalList = [];
      }
    }catch (e) {
      print("Error fetching MIS: $e");
      isLoading = false;
      notifyListeners();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }


  Future<CommonResponse?> rejectOrAcceptLeave(Map<String,dynamic> data) async{
    isApproveOrRejectLoading = true;
    notifyListeners();
    try {
      printGreen(data.toString());
      dynamic responseBody = await leaveApprovalRepository!.rejectLeave(data);
      printGreen(responseBody);
      Map<String, dynamic> responseValue = jsonDecode(responseBody) as Map<String,dynamic>;
      leaveApproveOrRejectObject = CommonResponse.fromJson(responseValue);
      /*  String userId = await AppSettings.getData(AppSettings.USER_ID, SharedPreferenceIOType.STRING);
      final DateTime today = DateTime.now();
      String todayDate = DateFormat('yyyy-MM-dd').format(today);
      DateTime startOfMonth = DateTime(today.year, today.month, 1);
      String startOfMonthDate = DateFormat('yyyy-MM-dd').format(startOfMonth);
      getLeaveApprovalReport({
        "fromdate": startOfMonthDate,
        "todate": todayDate,
        "employeeid": userId,
      });*/
      return leaveApproveOrRejectObject;
    }catch (e) {
      print("Error fetching MIS: $e");
    } finally {
      isApproveOrRejectLoading = false;
      notifyListeners();
    }
    return leaveApproveOrRejectObject;
  }





}