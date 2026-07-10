class NotifData {
  String? id;
  String? reason;
  String? timeBetween;
  String? superwiserId;
  String? employeeId;
  String? currentDateTime;

  NotifData(
      {this.id,
        this.reason,
        this.timeBetween,
        this.superwiserId,
        this.employeeId,
        this.currentDateTime});

  NotifData.fromJson(Map<String, dynamic> json) {
    id = json['id']??"";
    reason = json['reason']??"";
    timeBetween = json['time_between']??"";
    superwiserId = json['superwiser_id']??"";
    employeeId = json['employee_id']??"";
    currentDateTime = json['current_date_time']??"";
  }

}

class NotifResp{
  List<NotifData>? notif_data;
  String? request;
  String? message;
  int? statusCode;
  String? status;

  NotifResp({
    this.notif_data,
    this.request,
    this.message,
    this.statusCode,
    this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'notif_data': this.notif_data,
      'request': this.request,
      'message': this.message,
      'statusCode': this.statusCode,
      'status': this.status,
    };
  }

  factory NotifResp.fromMap(Map<String, dynamic> json) {
    return NotifResp(
      notif_data: json['notif_data'] != null?
          json['notif_data'].map<NotifData>((e) => NotifData.fromJson(e)).toList()
          :[],
      request: json['request'] as String,
      message: json['message'] as String,
      statusCode: json['statusCode'] as int,
      status: json['status'] as String,
    );
  }


}