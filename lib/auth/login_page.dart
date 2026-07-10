import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:provider/provider.dart';
import 'package:trasport_dept/api_services/api_Controllers.dart';
import 'package:trasport_dept/providers/AuthProvider.dart';
import 'package:trasport_dept/route_helper.dart';
import 'package:trasport_dept/utils/LocalAuthApi.dart';
import 'package:trasport_dept/utils/deviceInfo.dart';
import 'package:trasport_dept/utils/global_colors.dart';
import 'package:trasport_dept/utils/progressIndicator.dart';
import 'package:trasport_dept/utils/styles.dart' as AppTextStyle;

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _mpinController = TextEditingController();
  late AuthProvider mAuthProvider;
  String? userId;
  String? userName;
  String? firebaseRegId;
  bool isBiometricEnabled = false;
  final LocalAuthentication auth = LocalAuthentication();

  Future<void> authenticateBiometric(BuildContext context) async {
    try {
      final isAvailable = await LocalAuthApi.hasBiometrics();
      bool isDeviceSupported = await auth.isDeviceSupported();

      print("canCheckBiometrics: $isAvailable");
      print("isDeviceSupported: $isDeviceSupported");
      print(await auth.getAvailableBiometrics());

      //final biometrics = await LocalAuthApi.getBiometrics();
      if(!isAvailable){
        AppSettings.displayLongErrorToast("Biometric Authentication not available");
        return;
      }
      //showSnack("Biometric available");
      bool authenticated = await auth.authenticate(
        localizedReason: 'Use your fingerprint to login',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );

      if (authenticated) {
        _bioMetricLogin();
      } else {
        /// FAILED (Equivalent to onAuthenticationFailed)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Authentication failed")),
        );
      }
    } catch (e) {
      /// ERROR (Equivalent to onAuthenticationError)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Biometric authentication failed multiple times. Please try again later.",
          ),
        ),
      );
    }
  }


  void _loginWithMpin() async{
    userId = await AppSettings.getData(AppSettings.USER_ID, SharedPreferenceIOType.STRING);
    String? deviceId = FireBaseCore.deviceId;
    String firebaseRegId = await AppSettings.getData(AppSettings.FIREBASE_REG_ID, SharedPreferenceIOType.STRING);
     firebaseRegId = "ios_firebase_reg_id";
    if(_mpinController.text.isNotEmpty){
      Map<String,dynamic> data = {
        "employeeid":userId,
        "mpin": _mpinController.text,
        "deviceid":deviceId!,
        "firebaseid":firebaseRegId,
        "version_number": AppSettings.APP_SERVER_VERSION
      };
      AppTextStyle.printGreen(data.toString());
      showCustomLoader(context);
      await mAuthProvider.loginWithMPIN(data);
      hideLoader(context);
      if(mAuthProvider.loginResp != null){
        if(mAuthProvider.loginResp!.statuscode == 200){
          AppTextStyle.printGreen(mAuthProvider.loginResp!.employeeDetails!.employeename.toString());
          Navigator.pushReplacementNamed(context, RouteHelper.dashboard);
          //save data in shared prefs
          AppSettings. saveData(AppSettings.IS_USER_LOGGED_IN, true, SharedPreferenceIOType.BOOL);

          AppSettings.saveData(AppSettings.USER_ID,mAuthProvider.loginResp!.employeeDetails!.loginid,SharedPreferenceIOType.STRING);
          AppSettings.saveData(AppSettings.USER_NAME,mAuthProvider.loginResp!.employeeDetails!.employeename,SharedPreferenceIOType.STRING);
          AppSettings.saveData(AppSettings.USER_MOBILE_NUMBER,mAuthProvider.loginResp!.employeeDetails!.mobileno,SharedPreferenceIOType.STRING);
          AppSettings.saveData(AppSettings.USER_ROLE_ID,mAuthProvider.loginResp!.employeeDetails!.role_id,SharedPreferenceIOType.STRING);
          AppSettings.saveData(AppSettings.USER_DESIGNATION,mAuthProvider.loginResp!.employeeDetails!.designation,SharedPreferenceIOType.STRING);
          AppSettings.saveData(AppSettings.USER_MPIN,mAuthProvider.loginResp!.employeeDetails!.mpin,SharedPreferenceIOType.STRING);

        }else{
          AppSettings.displayLongErrorToast(mAuthProvider.loginResp!.message!);
        }
      }

    }else{
      AppSettings.displayLongErrorToast("Please Enter M-Pin");
    }

  }


  @override
  void initState() {
    super.initState();
    initializeValue();
   /* WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateFirebaseRegId();
    });*/

  }

  void initializeValue() async{
    userId = await AppSettings.getData(AppSettings.USER_ID, SharedPreferenceIOType.STRING);
    userName = await AppSettings.getData(AppSettings.USER_NAME, SharedPreferenceIOType.STRING);
    firebaseRegId  = await AppSettings.getData(AppSettings.FIREBASE_REG_ID, SharedPreferenceIOType.STRING);
    isBiometricEnabled  = await AppSettings.getData(AppSettings.BOIMETRIC_ENABLED, SharedPreferenceIOType.BOOL);
    setState(() {

    });
  }



  @override
  Widget build(BuildContext context) {
    mAuthProvider = Provider.of<AuthProvider>(context,listen: false);
    return SafeArea(
      top: true,
      bottom: true,
      child: Scaffold(
        /*bottomNavigationBar: Container(
          color: Colors.transparent,
          padding: const EdgeInsets.all(5),
          child: _versionWidget(),
        ),*/
        body: Stack(
          children: [
            Positioned.fill(
                child: Image.asset(
                  "assets/images/bg_screen.jpg",
                  fit: BoxFit.fill,
                )
            ),
            Container(
                alignment: Alignment.topCenter,
                child: Column(
                  children: [
                    SizedBox(height: MediaQuery.of(context).padding.top +kToolbarHeight +10,),
                    Image.asset(
                      "assets/images/telangana.png",
                      width: 120,
                      height: 120,
                    )
                  ],
                )),
            _loginCard(),
            Positioned(
              bottom: 10,
              left: 0,
              right: 0,
              child: _versionWidget(),
            ),

          ],
        ),

      ),
    );
  }

  Widget _versionWidget(){
    return RichText(
      text: TextSpan(
        text: "Version ",
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
        children: [
            TextSpan(
             // text: AppSettings.APP_SERVER_VERSION,
              text: "2.0",
              style: const TextStyle(color: AppColors.primaryColor),
            ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }






  Widget _loginCard(){
    return Center(
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.all(20),
        child: Card(
          elevation: 10,
          color: Colors.white,
          shadowColor: Colors.grey.shade100,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10.0),
              Text(userName??""
                ,style: Theme.of(context).textTheme.titleMedium!.copyWith(
                    color: AppColors.primarySwatch,
                    letterSpacing: 1
                ),),
              SizedBox(height: 10,),
              Text(
                "Enter M-Pin",
                style: TextStyle(
                  color: Colors.blueAccent,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24.0),
              SizedBox(
                width: 200,
                child: PinCodeTextField(
                  obscureText: true,
                  autoDisposeControllers: true,
                  controller: _mpinController,
                  keyboardType: TextInputType.number,
                  length: 4,
                  appContext: context,
                  pinTheme: PinTheme(
                    fieldHeight: 42,
                    shape: PinCodeFieldShape.box,
                    activeColor: Colors.blue,
                    inactiveColor: Colors.grey,
                  ),
                ),
              ),
              const SizedBox(height: 10.0),
              ElevatedButton(
                onPressed: _loginWithMpin,
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primarySwatch,
                    foregroundColor: Colors.white
                ),
                child: Padding(
                  padding: const EdgeInsets.only(right: 20,left: 20),
                  child: Text("Submit"),
                ),
              ),
              const SizedBox(height: 15.0),
              Padding(
                padding: const EdgeInsets.only(right: 10,left: 10,top: 5),
                child: Row(
                  children: [
                    InkWell(
                      onTap: (){
                        //clear user data here
                        AppSettings.clearSharedPrefValue();
                        Navigator.pushNamedAndRemoveUntil(context, RouteHelper.verifyUser, (route) => false);
                      },
                      child: Text("Change User",style: Theme.of(context).textTheme.titleSmall!.copyWith(
                          color: Colors.blue.shade400
                      ),),
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: (){
                        Navigator.pushNamed(context, RouteHelper.forgotMPIN);
                      },
                      child: Text("Forgot MPIN ?",style: Theme.of(context).textTheme.titleSmall!.copyWith(
                          color: Colors.blue.shade400
                      ),),
                    )
                  ],
                ),
              ),
              const SizedBox(height: 5,),
              Visibility(
                visible: isBiometricEnabled,
                child: Column(
                  children: [
                    Divider(
                      color: Colors.grey.shade300,
                      thickness: 1,
                    ),
                    const SizedBox(height: 10.0),
                    ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.withOpacity(0.3),
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(0)
                            )
                        ),
                        onPressed: () async{
                          await authenticateBiometric(context);
                        },
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.fingerprint,color: AppColors.whiteTextColor,),
                            SizedBox(width: 10,),
                            Text("Use Finger Print",style: Theme.of(context).textTheme.titleMedium!.copyWith(
                                color: Colors.white
                            ),)
                          ],
                        )
                    ),
                    const SizedBox(height: 10.0),
                  ],
                ),
              ),

            ],
          ),
        ),
      ),
    );

  }

  void hideLoader(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  void _bioMetricLogin() async{
    userId = await AppSettings.getData(AppSettings.USER_ID, SharedPreferenceIOType.STRING);
    String? deviceId = FireBaseCore.deviceId;
    String firebaseRegId = await AppSettings.getData(AppSettings.FIREBASE_REG_ID, SharedPreferenceIOType.STRING);
    String savedMPIN = await AppSettings.getData(AppSettings.USER_MPIN, SharedPreferenceIOType.STRING);
    if(savedMPIN.isNotEmpty){
      Map<String,dynamic> data = {
        "employeeid":userId,
        "mpin": savedMPIN,
        "deviceid":deviceId!,
        "firebaseid":firebaseRegId,
        "version_number":AppSettings.APP_SERVER_VERSION
      };
      AppTextStyle.printGreen(data.toString());
      showCustomLoader(context);
      await mAuthProvider.loginWithMPIN(data);
      hideLoader(context);
      if(mAuthProvider.loginResp != null){
        if(mAuthProvider.loginResp!.statuscode == 200){
          AppTextStyle.printGreen(mAuthProvider.loginResp!.employeeDetails!.employeename.toString());
          Navigator.pushReplacementNamed(context, RouteHelper.dashboard);
          //save data in shared prefs
          AppSettings. saveData(AppSettings.IS_USER_LOGGED_IN, true, SharedPreferenceIOType.BOOL);

          AppSettings.saveData(AppSettings.USER_ID,mAuthProvider.loginResp!.employeeDetails!.loginid,SharedPreferenceIOType.STRING);
          AppSettings.saveData(AppSettings.USER_NAME,mAuthProvider.loginResp!.employeeDetails!.employeename,SharedPreferenceIOType.STRING);
          AppSettings.saveData(AppSettings.USER_MOBILE_NUMBER,mAuthProvider.loginResp!.employeeDetails!.mobileno,SharedPreferenceIOType.STRING);
          AppSettings.saveData(AppSettings.USER_ROLE_ID,mAuthProvider.loginResp!.employeeDetails!.role_id,SharedPreferenceIOType.STRING);
          AppSettings.saveData(AppSettings.USER_DESIGNATION,mAuthProvider.loginResp!.employeeDetails!.designation,SharedPreferenceIOType.STRING);
          AppSettings.saveData(AppSettings.USER_MPIN,mAuthProvider.loginResp!.employeeDetails!.mpin,SharedPreferenceIOType.STRING);

        }else{
          AppSettings.displayLongErrorToast(mAuthProvider.loginResp!.message!);
        }
      }
    }else{
      AppSettings.displayLongErrorToast("M-Pin not available");
    }

  }
}
