import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:trasport_dept/models/leave_balance_resp.dart';
import 'package:trasport_dept/repositories/leave_balance_repository.dart';
import 'package:trasport_dept/utils/styles.dart';


class LeaveBalanceProvider with ChangeNotifier{
  LeaveBalanceResp? leaveBalanceResp;
    LeaveBalanceRepository leaveBalanceRepository;
    bool isLoading = false;

    LeaveBalanceProvider(this.leaveBalanceRepository);

    Future<LeaveBalanceResp?> getEmpCurrentLeaveBalance(Map<String,dynamic> data) async{
      isLoading = true;
      notifyListeners();
      try {
        printGreen(data.toString());
        dynamic responseBody = await leaveBalanceRepository
            .getEmployeeCurrentLeaveBalance(data);
        Map<String, dynamic> responseValue = jsonDecode(responseBody) as Map<
            String,
            dynamic>;
        printGreen(responseValue.toString());
        leaveBalanceResp = LeaveBalanceResp.fromJson(responseValue);
      }catch(e){
        isLoading = false;
        notifyListeners();
      }finally{
        isLoading = false;
        notifyListeners();
      }
    }

}