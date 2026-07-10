
class MasterHolidayResp {
  MasterHolidayResp({
    required this.status,
    required this.statuscode,
    required this.message,
    required this.employeedetails,
    required this.leavetypelist,
    required this.breaktypelist,
    required this.leavehistoryreportdetails,
    required this.dashboard,
    required this.usercurrentleavebalance,
    required this.inchargeEmpList,
    required this.masterHolidaysList,
  });

  final bool? status;
  final int? statuscode;
  final String? message;

  final dynamic employeedetails;
  final dynamic leavetypelist;
  final dynamic breaktypelist;
  final dynamic leavehistoryreportdetails;
  final dynamic dashboard;
  final dynamic usercurrentleavebalance;
  final dynamic inchargeEmpList;

  final List<MasterHolidaysList> masterHolidaysList;

  factory MasterHolidayResp.fromJson(Map<String, dynamic> json) {
    return MasterHolidayResp(
      status: json["status"],
      statuscode: json["statuscode"],
      message: json["message"],
      employeedetails: json["employeedetails"],
      leavetypelist: json["leavetypelist"],
      breaktypelist: json["breaktypelist"],
      leavehistoryreportdetails: json["leavehistoryreportdetails"],
      dashboard: json["dashboard"],
      usercurrentleavebalance: json["usercurrentleavebalance"],
      inchargeEmpList: json["incharge_emp_list"],


      masterHolidaysList: (json["master_holidays_list"] is List)
          ? List<MasterHolidaysList>.from(
        json["master_holidays_list"].map(
              (x) => MasterHolidaysList.fromJson(x),
        ),
      )
          : [],
    );
  }

  Map<String, dynamic> toJson() => {
    "status": status,
    "statuscode": statuscode,
    "message": message,
    "employeedetails": employeedetails,
    "leavetypelist": leavetypelist,
    "breaktypelist": breaktypelist,
    "leavehistoryreportdetails": leavehistoryreportdetails,
    "dashboard": dashboard,
    "usercurrentleavebalance": usercurrentleavebalance,
    "incharge_emp_list": inchargeEmpList,
    "master_holidays_list":
    masterHolidaysList.map((x) => x.toJson()).toList(),
  };
}

class MasterHolidaysList {
  MasterHolidaysList({
    required this.dateOfOccasion,
    required this.occasionName,
    required this.holidayType,
  });

  final String? dateOfOccasion;
  final String? occasionName;
  final String? holidayType;

  factory MasterHolidaysList.fromJson(Map<String, dynamic> json) {
    return MasterHolidaysList(
      dateOfOccasion: json["dateOfOccasion"],
      occasionName: json["occasionName"],
      holidayType: json["holidayType"],
    );
  }

  Map<String, dynamic> toJson() => {
    "dateOfOccasion": dateOfOccasion,
    "occasionName": occasionName,
    "holidayType": holidayType,
  };
}


class AttendanceResponse {
  final bool status;
  final int statuscode;
  final String message;
  final List<Attendance> attendance;

  AttendanceResponse({
    required this.status,
    required this.statuscode,
    required this.message,
    required this.attendance,
  });

  factory AttendanceResponse.fromJson(Map<String, dynamic> json) {
    return AttendanceResponse(
      status: json['status'],
      statuscode: json['statuscode'],
      message: json['message'],
      attendance: (json['getEmployeeWorkingHoursReport'] as List)
          .map((e) => Attendance.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'getEmployeeWorkingHoursReport': attendance.map((e) => e.toJson()).toList(),
    };
  }
}

class Attendance {
  final String? dates;
  final String? inTime;
  final String? outTime;
  final String? timeDiff;

  Attendance({
    this.dates,
    this.inTime,
    this.outTime,
    this.timeDiff,
  });

  factory Attendance.fromJson(Map<String, dynamic> json) {
    return Attendance(
      dates: json['dates'],
      inTime: json['inTime'],
      outTime: json['outTime'],
      timeDiff: json['timeDiff'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dates': dates,
      'inTime': inTime,
      'outTime': outTime,
      'timeDiff': timeDiff,
    };
  }
}

