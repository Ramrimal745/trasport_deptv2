class AttendanceReportResponse {

  bool? status;
  int? statuscode;
  String? message;

  dynamic employeedetails;
  dynamic leavetypelist;
  dynamic breaktypelist;
  dynamic leavehistoryreportdetails;
  dynamic dashboard;
  dynamic usercurrentleavebalance;
  dynamic inchargeEmpList;
  dynamic masterHolidaysList;

  List<AttendanceEmployee>? attendanceemployeeslist;

  AttendanceReportResponse({
    this.status,
    this.statuscode,
    this.message,
    this.employeedetails,
    this.leavetypelist,
    this.breaktypelist,
    this.leavehistoryreportdetails,
    this.dashboard,
    this.usercurrentleavebalance,
    this.inchargeEmpList,
    this.masterHolidaysList,
    this.attendanceemployeeslist,
  });

  AttendanceReportResponse.fromJson(
      Map<String, dynamic> json,
      ) {

    status = json['status'];
    statuscode = json['statuscode'];
    message = json['message'];

    employeedetails = json['employeedetails'];
    leavetypelist = json['leavetypelist'];
    breaktypelist = json['breaktypelist'];

    leavehistoryreportdetails =
    json['leavehistoryreportdetails'];

    dashboard = json['dashboard'];

    usercurrentleavebalance =
    json['usercurrentleavebalance'];

    inchargeEmpList =
    json['incharge_emp_list'];

    masterHolidaysList =
    json['master_holidays_list'];


    if (json['attendanceemployeeslist'] != null) {

      attendanceemployeeslist = [];

      json['attendanceemployeeslist']
          .forEach((v) {

        attendanceemployeeslist!.add(
          AttendanceEmployee.fromJson(v),
        );
      });
    }
  }

  Map<String, dynamic> toJson() {

    final Map<String, dynamic> data = {};

    data['status'] = status;
    data['statuscode'] = statuscode;
    data['message'] = message;

    data['employeedetails'] =
        employeedetails;

    data['leavetypelist'] =
        leavetypelist;

    data['breaktypelist'] =
        breaktypelist;

    data['leavehistoryreportdetails'] =
        leavehistoryreportdetails;

    data['dashboard'] =
        dashboard;

    data['usercurrentleavebalance'] =
        usercurrentleavebalance;

    data['incharge_emp_list'] =
        inchargeEmpList;

    data['master_holidays_list'] =
        masterHolidaysList;

    if (attendanceemployeeslist != null) {

      data['attendanceemployeeslist'] =
          attendanceemployeeslist!
              .map((v) => v.toJson())
              .toList();
    }

    return data;
  }
}

class AttendanceEmployee {

  String? employeeId;
  String? employeeName;
  String? intimedate;
  String? outtimedate;
  String? atoffice;
  String? atbreak;
  String? indicator;

  AttendanceEmployee({
    this.employeeId,
    this.employeeName,
    this.intimedate,
    this.outtimedate,
    this.atoffice,
    this.atbreak,
    this.indicator,
  });

  AttendanceEmployee.fromJson(
      Map<String, dynamic> json,
      ) {

    employeeId =
        json['employeeId']?.toString();

    employeeName =
        json['employeeName']?.toString();

    intimedate =
        json['intimedate']?.toString();

    outtimedate =
        json['outtimedate']?.toString();

    atoffice =
        json['atoffice']?.toString();

    atbreak =
        json['atbreak']?.toString();

    indicator =
        json['indicator']?.toString();
  }

  Map<String, dynamic> toJson() {

    final Map<String, dynamic> data = {};

    data['employeeId'] = employeeId;
    data['employeeName'] = employeeName;
    data['intimedate'] = intimedate;
    data['outtimedate'] = outtimedate;
    data['atoffice'] = atoffice;
    data['atbreak'] = atbreak;
    data['indicator'] = indicator;

    return data;
  }
}