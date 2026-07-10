class SendNotificationResponse{
  int? statusCode;
  String? status;
  String? firebase_data;
  String? request;
  String? message;

  SendNotificationResponse({this.statusCode, this.status, this.firebase_data,
      this.request, this.message});

  SendNotificationResponse.fromJson(Map<String,dynamic> json){
      statusCode= json['statusCode'];
      status= json['status'];
      firebase_data= json['firebase_data'];
      request= json['request'];
      message= json['message'];
  }



}