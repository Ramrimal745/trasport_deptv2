class UserModel{
    String? id;
    String? username;
    String? gender;
    String? password;
    String? emailId;
    String? mobileNumber;
    String? profileUrl;
    String? activeStatus;
    String? versionCode;
    String? timeStamp;

    UserModel({
     required this.id,
     required this.username,
     required this.gender,
     required this.password,
     required this.emailId,
     required this.mobileNumber,
     required this.profileUrl,
     required this.activeStatus,
     required this.versionCode,
     required this.timeStamp
    });

    UserModel.fromJson(Map<String, dynamic> json) {
      id = json['id'];
      username = json['username'];
      gender = json['gender'];
      password = json['password'];
      emailId = json['emailId'];
      mobileNumber = json['mobileNumber'];
      profileUrl = json['profileUrl'];
      activeStatus = json['activeStatus'];
      versionCode = json['versionCode'];
      timeStamp = json['timeStamp'];
    }

    Map<String, dynamic> toJson() {
      final Map<String, dynamic> data = new Map<String, dynamic>();
      data['id'] = this.id;
      data['username'] = this.username;
      data['gender'] = this.gender;
      data['password'] = this.password;
      data['emailId'] = this.emailId;
      data['mobileNumber'] = this.mobileNumber;
      data['profileUrl'] = this.profileUrl;
      data['activeStatus'] = this.activeStatus;
      data['versionCode'] = this.versionCode;
      data['timeStamp'] = this.timeStamp;
      return data;
    }


}