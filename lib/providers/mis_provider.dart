import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:trasport_dept/models/mis_resp_model.dart';
import 'package:trasport_dept/repositories/mis_repository.dart';
import 'package:trasport_dept/utils/styles.dart';

class MISProvider with ChangeNotifier{
  late MisResp misResponse;
  bool isLoading=false;
  MISRepository? misRepository;
  List<LeaveObject>? misList;


  MISProvider(this.misRepository);


  Future<dynamic> getMISReport(Map<String,dynamic> data) async{
    isLoading = true;
    notifyListeners();
    try {
      misList = [];
      notifyListeners();
      dynamic responseBody = await misRepository!.getMISReport(data);
      printGreen(responseBody);
      Map<String, dynamic> responseValue = jsonDecode(responseBody) as Map<String,dynamic>;
      misResponse = MisResp.fromJson(responseValue);
      if (misResponse.statuscode == 200) {
        misList = misResponse.leavehistoryreportdetails;
      } else {
        misList = [];
      }
    }catch (e) {
      print("Error fetching MIS: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }




}