
import 'package:trasport_dept/models/user_model.dart';

class LoginResponse {
  int? statusCode;
  String? status;
  String? request;
  UserModel? udetails;
  String? message;

  LoginResponse(
      {required this.statusCode,
      required this.status,
      required this.request,
      required this.udetails,
      required this.message});

  LoginResponse.fromJson(Map<String, dynamic> json) {
    statusCode = json['statusCode'];
    status = json['status'];
    request = json['request'];
    udetails = json['udetails'] != null
        ? UserModel.fromJson(json['udetails'])
        : null;
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['statusCode'] = this.statusCode;
    data['status'] = this.status;
    data['request'] = this.request;
    if (this.udetails != null) {
      data['udetails'] = this.udetails!.toJson();
    }
    data['message'] = this.message;
    return data;
  }
}
