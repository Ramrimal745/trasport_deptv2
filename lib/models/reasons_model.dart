class ReasonsModel{
  String? value;
  String? text;

  ReasonsModel({this.value,this.text});

  factory ReasonsModel.fromJson(Map<String,dynamic> json){
    return ReasonsModel(
      value: json['value'],
      text:  json['text']
    );
  }

}