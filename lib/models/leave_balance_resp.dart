class Usercurrentleavebalance {
  String? cLBalance;
  String? oHBalance;

  Usercurrentleavebalance({this.cLBalance, this.oHBalance});

  Usercurrentleavebalance.fromJson(Map<String, dynamic> json) {
    cLBalance = json['cL_Balance'];
    oHBalance = json['oH_Balance'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['cL_Balance'] = this.cLBalance;
    data['oH_Balance'] = this.oHBalance;
    return data;
  }
}


class LeaveBalanceResp {
  bool? status;
  int? statuscode;
  String? message;
  Usercurrentleavebalance? usercurrentleavebalance;

  LeaveBalanceResp(
      {this.status,
        this.statuscode,
        this.message,
        this.usercurrentleavebalance});

  LeaveBalanceResp.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    statuscode = json['statuscode'];
    message = json['message'];
    usercurrentleavebalance = json['usercurrentleavebalance'] != null
        ? new Usercurrentleavebalance.fromJson(json['usercurrentleavebalance'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['statuscode'] = this.statuscode;
    data['message'] = this.message;
    if (this.usercurrentleavebalance != null) {
      data['usercurrentleavebalance'] = this.usercurrentleavebalance!.toJson();
    }
    return data;
  }
}