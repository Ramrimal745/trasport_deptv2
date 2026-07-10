class MisResp {
  MisResp({
    required this.status,
    required this.statuscode,
    required this.message,
    required this.leavehistoryreportdetails,
  });

  final bool? status;
  final int? statuscode;
  final String? message;
  final List<LeaveObject> leavehistoryreportdetails;

  factory MisResp.fromJson(Map<String, dynamic> json) {
    return MisResp(
      status: json["status"],
      statuscode: json["statuscode"],
      message: json["message"],
      leavehistoryreportdetails: json["leavehistoryreportdetails"] == null
          ? []
          : List<LeaveObject>.from(
              json["leavehistoryreportdetails"]!
                  .map((x) => LeaveObject.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
        "status": status,
        "statuscode": statuscode,
        "message": message,
        "leavehistoryreportdetails":
            leavehistoryreportdetails.map((x) => x?.toJson()).toList(),
      };

  @override
  String toString() {
    return "$status, $statuscode, $message, $leavehistoryreportdetails, ";
  }
}

class LeaveObject {
  final String? employeeID;
  final String? employeeName;
  final String? leaveType;
  final String? fromDate;
  final String? toDate;
  final String? noOfDays;
  final String? reason;
  final String? leaveAppliedDate;
  final String? leaveRequestID;
  final String? leaveStatus;
  final String? leaveStatusFlag;
  final String? inchargeLeave;

  // Private fields
  String _selectedInchargeEmployee = "Select In Charge Employee";
  String _selectedInchargeEmployeeID = "0";

  LeaveObject({
    required this.employeeID,
    required this.employeeName,
    required this.leaveType,
    required this.fromDate,
    required this.toDate,
    required this.noOfDays,
    required this.reason,
    required this.leaveAppliedDate,
    required this.leaveRequestID,
    required this.leaveStatus,
    required this.leaveStatusFlag,
    required this.inchargeLeave,

    String selectedInchargeEmployee = "Select In Charge Employee",
    String selectedInchargeEmployeeID = "0",
  }) {
    _selectedInchargeEmployee = selectedInchargeEmployee;
    _selectedInchargeEmployeeID = selectedInchargeEmployeeID;
  }

  // Getter
  String get selectedInchargeEmployee => _selectedInchargeEmployee;

  // Setter
  set selectedInchargeEmployee(String value) {
    _selectedInchargeEmployee = value;
  }

  // Getter
  String get selectedInchargeEmployeeID => _selectedInchargeEmployeeID;

  // Setter
  set selectedInchargeEmployeeID(String value) {
    _selectedInchargeEmployeeID = value;
  }

  factory LeaveObject.fromJson(Map<String, dynamic> json) {
    return LeaveObject(
      employeeID: json["employeeID"],
      employeeName: json["employeeName"],
      leaveType: json["leaveType"],
      fromDate: json["fromDate"],
      toDate: json["toDate"],
      noOfDays: json["noOfDays"],
      reason: json["reason"],
      leaveAppliedDate: json["leaveAppliedDate"],
      leaveRequestID: json["leaveRequestID"],
      leaveStatus: json["leaveStatus"],
      leaveStatusFlag: json["leaveStatusFlag"],
      inchargeLeave: json["leaveincharge"]?.toString(),

      selectedInchargeEmployee:
      json["selectedInchargeEmployee"] ?? "Select In Charge Employee",
      selectedInchargeEmployeeID:
      json["selectedInchargeEmployeeID"] ?? "0",


    );
  }

  Map<String, dynamic> toJson() => {
    "employeeID": employeeID,
    "employeeName": employeeName,
    "leaveType": leaveType,
    "fromDate": fromDate,
    "toDate": toDate,
    "noOfDays": noOfDays,
    "reason": reason,
    "leaveAppliedDate": leaveAppliedDate,
    "leaveRequestID": leaveRequestID,
    "leaveStatus": leaveStatus,
    "leaveStatusFlag": leaveStatusFlag,
    "selectedInchargeEmployee": _selectedInchargeEmployee,
    "selectedInchargeEmployeeID": _selectedInchargeEmployeeID,
  };

  @override
  String toString() {
    return "$employeeID, $leaveType, $fromDate, $toDate, $noOfDays, $reason, "
        "$leaveAppliedDate, $_selectedInchargeEmployee, "
        "$_selectedInchargeEmployeeID";
  }
}




class InfinetResp {
  List<MIS> notif_data;
  String request;
  String message;
  int statusCode;
  String status;
  int page;
  int limit;
  String total_records;
  int total_pages;


  InfinetResp(this.notif_data, this.request, this.message, this.statusCode,
      this.status,this.page,this.limit,this.total_records,this.total_pages);

  factory InfinetResp.fromJson(Map<String, dynamic> json) {
    List<MIS> misList = [];
    if(json['notif_data'] != null) {
      for (var item in json['notif_data']) {
        misList.add(MIS.fromJson(item));
      }
    }
    return InfinetResp(misList,
        json['request'], json['message'],
        json['statusCode'], json['status'],
        json['page'],json['limit'],json['total_records'],json['total_pages']
    );
  }
}

class MIS {
  String id;
  String reason;
  String time_between;
  String employee_id;
  String current_date_time;
  String from_date;
  String to_date;
  String no_of_days;

  MIS(this.id, this.reason, this.time_between,
      this.employee_id,this.current_date_time,
      this.from_date,this.to_date,this.no_of_days
      );

  factory MIS.fromJson(Map<String, dynamic> json) {
    return MIS(
        json['id'],
        json['reason'],
        json['time_between'],
        json['employee_id'],
        json['current_date_time'],
        json['from_date'],
        json['to_date'],
        json['no_of_days']
    );
  }
}




