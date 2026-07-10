import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:trasport_dept/api_services/api_Controllers.dart';
import 'package:trasport_dept/providers/AuthProvider.dart';
import 'package:trasport_dept/route_helper.dart';
import 'package:trasport_dept/ui_screens/apply_break.dart';
import 'package:trasport_dept/utils/deviceInfo.dart';
import 'package:trasport_dept/utils/progressIndicator.dart';

import '../utils/global_colors.dart';
import 'package:trasport_dept/utils/styles.dart' as AppTextStyle;

class VerifyUser extends StatefulWidget {
  static const String routeName = "/verify";
  const VerifyUser({super.key});

  @override
  State<VerifyUser> createState() => _VerifyUserState();
}

class _VerifyUserState extends State<VerifyUser> {
  double? _deviceWidth,_deviceHeight;

  final _userController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  late AuthProvider mProvider;


  @override
  Widget build(BuildContext context) {
    mProvider = Provider.of<AuthProvider>(context,listen: false);
    _deviceWidth = MediaQuery.of(context).size.width;
    _deviceHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      body: Stack(
        children:[
          Positioned.fill(
            child: Image.asset(
              'assets/images/bg_screen.jpg',
              fit: BoxFit.fill, // makes sure the image fills the entire background
            ),
          ),

          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                alignment: Alignment.center,
                child: Image.asset("assets/images/telangana.png",height: 100,width: 120,),
              ),
              _userCardWidget(),
            ],
          ),
        ]
      )
    );
  }

  Widget _userCardWidget(){
    return Card(
      elevation: 10,
      color: Colors.white,
      shadowColor: AppColors.primarySwatch.shade100,
      margin: const EdgeInsets.symmetric(vertical: 20,horizontal: 20),
      clipBehavior: Clip.antiAliasWithSaveLayer,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10)
      ),
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          children: [
             Text("Verify User",style: Theme.of(context).textTheme.titleMedium!.copyWith(
               color: AppColors.primarySwatch
             ),textAlign: TextAlign.center,
             ),
            const SizedBox(height: 20,),
            Form(
              key: _formKey,
                child: Column(
                  children: [
                    _userNameTextField(),
                    const SizedBox(height: 20,),
                    _verifyButton()
                  ],
                )
            )
          ],
        ),
      ),
    );
  }

  void _verifyUser() async{
    if(_formKey.currentState!.validate()){
      _formKey.currentState!.save();
     // Navigator.pushNamed(context, RouteHelper.dashboard);
      String? deviceId = FireBaseCore.deviceId;
      AppTextStyle.printGreen(deviceId!);

      Map<String,dynamic> data = {
        "employeeid":_userController.text.trim(),
        "device_id": deviceId,
        "version_number": AppSettings.APP_SERVER_VERSION
      };
      AppTextStyle.printGreen(data.toString());
      showCustomLoader(context);
      bool isCallComplete = await mProvider.verifyUser(data);
      if(isCallComplete)
       hideLoader(context);

      if(mProvider.loginResp!.statuscode == 400){
        AppSettings.displayLongErrorToast(mProvider.loginResp!.message.toString());
      }

      //MPIN is empty navigate to create mpin
        if(mProvider.loginResp!.statuscode == 300){
          manualVersionCheck(context);
        }

        if(mProvider.loginResp!.statuscode == 200){
            AppSettings.saveData(AppSettings.USER_ID,mProvider.loginResp!.employeeDetails!.loginid,SharedPreferenceIOType.STRING);
            AppSettings.saveData(AppSettings.USER_NAME,mProvider.loginResp!.employeeDetails!.employeename,SharedPreferenceIOType.STRING);
            AppSettings.saveData(AppSettings.USER_MOBILE_NUMBER,mProvider.loginResp!.employeeDetails!.mobileno,SharedPreferenceIOType.STRING);
            AppSettings.saveData(AppSettings.USER_MPIN,mProvider.loginResp!.employeeDetails!.mpin,SharedPreferenceIOType.STRING);
            AppSettings.saveData(AppSettings.USER_DESIGNATION,mProvider.loginResp!.employeeDetails!.designation,SharedPreferenceIOType.STRING);

          if(mProvider.loginResp!.employeeDetails!.mpin ==""){
            Navigator.pushNamed(context, RouteHelper.createMPIN);
          }
          if(mProvider.loginResp!.employeeDetails!.mpin !=""){
            Navigator.pushReplacementNamed(context, RouteHelper.loginWithMPIN);
          }

        }


    }
  }



  Widget _verifyButton(){
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primarySwatch,
        foregroundColor: Colors.white
      ),
        onPressed: _verifyUser,
        child: Text("Verify User")
    );
  }

  Widget _userNameTextField(){
    return TextFormField(
      controller: _userController,
      keyboardType: TextInputType.number,
      maxLines: 1,
      maxLength: 10,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(10),
      ],
      decoration: InputDecoration(
        counterText: "",
        hintText: "Enter Employee ID",
        prefixIcon: Icon(Icons.person),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10)
        ),
      ),
      validator: (value){
        if (value == null || value.isEmpty) {
          return "Enter Employee ID";
        }
        return null;
      },
    );
  }

  void hideLoader(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }
}
