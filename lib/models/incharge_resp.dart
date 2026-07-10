import 'package:trasport_dept/models/reasons_model.dart';

class InchargeResp {
  int? statusCode;
  String? status;
  String? message;
  List<InchargeEmployee>? inchargeList;

  InchargeResp(
      {required this.statusCode,
      required this.status,
      required this.message,
      required this.inchargeList});

  factory InchargeResp.fromJson(Map<String, dynamic> json) {
    return InchargeResp(
      statusCode: json['statusCode'],
      status: json['status'],
      message: json['message'],
      inchargeList: json['inchargeList'] != null
          ? List<InchargeEmployee>.from(
              json['inchargeList'].map((x) => InchargeEmployee.fromJson(x)))
          : null,
    );
  }
}

class InchargeEmployee{
  String? employeeId;
  String? employeeName;

  InchargeEmployee({this.employeeId,this.employeeName});

  factory InchargeEmployee.fromJson(Map<String,dynamic> json){
    return InchargeEmployee(
      employeeId: json['employeeid'],
      employeeName: json['employee_name']
    );
  }


}
