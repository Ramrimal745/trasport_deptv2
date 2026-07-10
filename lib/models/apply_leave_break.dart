class ApplyLeaveBreakResp{
  bool status;
  int statuscode;
  String message;

  ApplyLeaveBreakResp(this.status, this.statuscode, this.message);

  factory ApplyLeaveBreakResp.fromJson(Map<String, dynamic> json) {
    return ApplyLeaveBreakResp(
      json['status'],
      json['statuscode'],
      json['message'],
    );
  }

}

