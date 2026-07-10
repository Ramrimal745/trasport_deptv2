import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:trasport_dept/models/apply_leave_break.dart';
import 'package:trasport_dept/models/send_notification_response.dart';
import 'package:trasport_dept/repositories/apply_leave_break_repository.dart';

import '../api_services/api_Controllers.dart';
import '../repositories/notifications_repository.dart';

class ApplyLeaveBreakProvider with ChangeNotifier{

  ApplyLeaveBreakResp? applyLeaveBreakResp;
  ApplyLeaveBreakRepository applyLeaveRepository;
    bool isLoading = false;

    ApplyLeaveBreakProvider(this.applyLeaveRepository);

    Future<ApplyLeaveBreakResp?> applyLeave(Map<String,dynamic> data) async{
      isLoading = true;
      notifyListeners();
      dynamic responseBody = await applyLeaveRepository.applyLeave(data);
      print(responseBody.toString());
      if(responseBody != null && responseBody != RestResponse.failed) {
        Map<String, dynamic> responseValue = jsonDecode(responseBody) as Map<String,dynamic>;
        applyLeaveBreakResp = ApplyLeaveBreakResp.fromJson(responseValue);
      }
      if(responseBody == RestResponse.failed){
        applyLeaveBreakResp = ApplyLeaveBreakResp(false, 400, "Failed to Apply Leave");
      }
      isLoading = false;
      notifyListeners();
      return applyLeaveBreakResp;
    }

  Future<ApplyLeaveBreakResp?> applyBreak(Map<String,dynamic> data) async{
    isLoading = true;
    notifyListeners();
    dynamic responseBody = await applyLeaveRepository.applyBreak(data);
    if(responseBody != null && responseBody != RestResponse.failed) {
      Map<String, dynamic> responseValue = jsonDecode(responseBody) as Map<String,dynamic>;
      applyLeaveBreakResp = ApplyLeaveBreakResp.fromJson(responseValue);
    }
    if(responseBody == RestResponse.failed){
      applyLeaveBreakResp = ApplyLeaveBreakResp(false, 400, "Failed to Apply Break");
    }
    isLoading = false;
    notifyListeners();
    return applyLeaveBreakResp;
  }









}