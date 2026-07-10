class EmployeeDetails{
    String? loginid;
    String? employeename;
    String? mobileno;
    String? mpin;
    String? role_id;
    String? designation;
    String? otp;
    String? casualLeaves;
    String? optionalHolidays;

    EmployeeDetails(this.loginid, this.employeename, this.mobileno, this.mpin,
      this.role_id, this.designation, this.otp,this.casualLeaves,this.optionalHolidays);

    factory EmployeeDetails.fromJson(Map<String, dynamic> json) {
        return EmployeeDetails(
            json['loginid'],
            json['employeename'],
            json['mobileno'],
            json['mpin'],
            json['role_id'],
            json['designation'],
            json['otp'],
            json['cL_Balance'],
            json['oH_Balance']
        );

    }


}