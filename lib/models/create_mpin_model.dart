class CreateMpinModel{
  bool status;
  int statuscode;
  String message;

  CreateMpinModel(this.status,this.statuscode,this.message);

  factory CreateMpinModel.fromJson(Map<String,dynamic> json){
    CreateMpinModel createMpinModel = CreateMpinModel(
        json['status'],json['statuscode'],json['message']
    );
    return createMpinModel;
  }

}