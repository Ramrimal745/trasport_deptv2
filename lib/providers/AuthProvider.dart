import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:trasport_dept/api_services/api_Controllers.dart';
import 'package:trasport_dept/models/create_mpin_model.dart';
import 'package:trasport_dept/models/incharge_resp.dart';
import 'package:trasport_dept/models/login_resp.dart';
import 'package:trasport_dept/repositories/auth_repository.dart';
import 'package:trasport_dept/utils/styles.dart' as AppTextStyle;

class AuthProvider with ChangeNotifier{
  AuthRepository authRepository;
  bool isLoading = false;
  CreateMpinModel? createMpinModel;
  LoginResp? loginResp;
  List<LeaveType>? leavetypelist=[];
  List<BreakType>? breaktypelist=[];
  List<Dashboard>? dashboardItems = [];
  List<InchargeEmployee>? inchargeEmpList;

  AuthProvider(this.authRepository);

  Future<CreateMpinModel?> createMPIN(Map<String,dynamic> data) async{
    isLoading = true;
    notifyListeners();
    dynamic responseBody = await authRepository.createMPIN(data);
    Map<String,dynamic> responseValue = jsonDecode(responseBody) as Map<String,dynamic>;
    createMpinModel = CreateMpinModel.fromJson(responseValue);
    isLoading = false;
    notifyListeners();
    return createMpinModel;
  }

  Future<dynamic> loginWithMPIN(Map<String,dynamic> data) async{
    isLoading = true;
    notifyListeners();
    dynamic responseBody = await authRepository.loginWithMPIN(data);
    AppTextStyle.printGreen(responseBody.toString());
    Map<String,dynamic> responseValue = jsonDecode(responseBody.toString()) as Map<String,dynamic>;
    loginResp = LoginResp.fromJson(responseValue);
    leavetypelist = loginResp!.leavetypelist != null?loginResp!.leavetypelist:[];
    breaktypelist = loginResp!.breaktypelist != null?loginResp!.breaktypelist:[];
    dashboardItems = loginResp!.dashboard != null?loginResp!.dashboard:[];
    //dashboardItems!.add(new Dashboard(menuId: "6", menuName: "Time Sheet"));
    inchargeEmpList = loginResp!.inchargeEmpList;
    isLoading = false;
    notifyListeners();
  }

  Future<bool> verifyUser(Map<String,dynamic> data) async{
    isLoading = true;
    notifyListeners();
    dynamic responseBody = await authRepository.verifyUser(data);
    Map<String,dynamic> responseValue = jsonDecode(responseBody) as Map<String,dynamic>;
    loginResp = LoginResp.fromJson(responseValue);
    isLoading = false;
    notifyListeners();
    return true;
  }

  Future<dynamic> updateFirebaseRegID(Map<String,dynamic> data) async{
    isLoading = true;
    notifyListeners();
    dynamic responseBody = await authRepository.updateFirebaseRegID(data);
    Map<String,dynamic> responseValue = jsonDecode(responseBody.toString()) as Map<String,dynamic>;
    AppTextStyle.printGreen(responseValue.toString());
    isLoading = false;
    notifyListeners();
  }




}