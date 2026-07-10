class CommonResponse{
  bool status;
  int statuscode;
  String message;

  CommonResponse(this.status, this.statuscode, this.message);

  factory CommonResponse.fromJson(Map<String,dynamic> json){
    CommonResponse commonResp = CommonResponse(
        json['status'],json['statuscode'],json['message']
    );
    return commonResp;
  }
}