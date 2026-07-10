import 'package:trasport_dept/models/reasons_model.dart';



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
