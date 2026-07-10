import 'package:trasport_dept/models/employee_details.dart';
import 'package:trasport_dept/models/incharge_resp.dart';

class LoginResp {
  bool? status;
  int? statuscode;
  String? message;
  EmployeeDetails? employeeDetails;
  List<Dashboard>? dashboard;
  List<LeaveType>? leavetypelist;
  List<BreakType>? breaktypelist;
  List<InchargeEmployee>? inchargeEmpList;

  LoginResp({
    this.status,
    this.statuscode,
    this.message,
    this.dashboard,
    this.employeeDetails,
    this.leavetypelist,
    this.breaktypelist,
    this.inchargeEmpList
  });


  LoginResp.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    statuscode = json['statuscode'];
    message = json['message'];
    employeeDetails = json['employeedetails'] != null
        ? EmployeeDetails.fromJson(json['employeedetails'])
        : null;
    if (json['dashboard'] != null) {
      dashboard = <Dashboard>[];
      json['dashboard'].forEach((v) {
        dashboard!.add(new Dashboard.fromJson(v));
      });
    }

    if (json['leavetypelist'] != null) {
      leavetypelist = <LeaveType>[];
      json['leavetypelist'].forEach((v) {
        leavetypelist!.add(LeaveType.fromJson(v));
      });
    }

    if (json['breaktypelist'] != null) {
      breaktypelist = <BreakType>[];
      json['breaktypelist'].forEach((v) {
        breaktypelist!.add(BreakType.fromJson(v));
      });
    }


    if (json['incharge_emp_list'] != null) {
      inchargeEmpList = <InchargeEmployee>[];
      json['incharge_emp_list'].forEach((v) {
        inchargeEmpList!.add(InchargeEmployee.fromJson(v));
      });
    }

  }

}








class Dashboard {
  String? menuId;
  String? menuName;

  Dashboard({this.menuId, this.menuName});

  Dashboard.fromJson(Map<String, dynamic> json) {
    menuId = json['menu_id'];
    menuName = json['menu_name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['menu_id'] = this.menuId;
    data['menu_name'] = this.menuName;
    return data;
  }
}

class LeaveType{
  String id;
  String leave_type;
  LeaveType(this.id, this.leave_type);
  factory LeaveType.fromJson(Map<String,dynamic> json){
    return LeaveType(json['id'], json['leave_type']);
  }
}

class BreakType {
  String? id;
  String? breakType;

  BreakType({this.id, this.breakType});

  BreakType.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    breakType = json['break_type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['id'] = id;
    data['break_type'] = breakType;
    return data;
  }
}




