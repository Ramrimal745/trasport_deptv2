import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trasport_dept/api_services/api_Controllers.dart';
import 'package:trasport_dept/utils/LocalAuthApi.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:local_auth_darwin/local_auth_darwin.dart';
import 'package:trasport_dept/utils/deviceInfo.dart';
import 'package:trasport_dept/utils/global_colors.dart';
import 'package:trasport_dept/utils/progressIndicator.dart';
import 'package:trasport_dept/utils/styles.dart' as AppTextStyle;

import '../main.dart';
import '../providers/AuthProvider.dart';

class BiometricScreen extends StatefulWidget {
  const BiometricScreen({super.key});

  @override
  State<BiometricScreen> createState() => _BiometricScreenState();
}

class _BiometricScreenState extends State<BiometricScreen> {
  bool shouldEnableBiometric = false;
  ValueNotifier<bool> didBiometricAuthSuccess = ValueNotifier(false);
  bool isSwitched = false;
  String? userId,userName,designation,firebaseRegId;
  TextEditingController _mpinController = TextEditingController();
  late AuthProvider mAuthProvider;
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
        showSnack("Biometric Authentication not available");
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
        /// SUCCESS (Equivalent to onAuthenticationSucceeded)
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setBool(AppSettings.BOIMETRIC_ENABLED, shouldEnableBiometric);
        didBiometricAuthSuccess.value = !didBiometricAuthSuccess.value;

        /*ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Success")),
        );*/

      } else {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setBool(AppSettings.BOIMETRIC_ENABLED, false);
        didBiometricAuthSuccess.value = !didBiometricAuthSuccess.value;
        /// FAILED (Equivalent to onAuthenticationFailed)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Authentication failed")),
        );
      }
    } catch (e) {
      didBiometricAuthSuccess.value = false;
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


  @override
  void initState() {
    super.initState();
    initializeData();

  }

  void initializeData() async{
    userId = await AppSettings.getData(AppSettings.USER_ID, SharedPreferenceIOType.STRING);
    userName = await AppSettings.getData(AppSettings.USER_NAME, SharedPreferenceIOType.STRING);
    designation = await AppSettings.getData(AppSettings.USER_DESIGNATION, SharedPreferenceIOType.STRING);
    shouldEnableBiometric = await AppSettings.getData(AppSettings.BOIMETRIC_ENABLED, SharedPreferenceIOType.BOOL);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    mAuthProvider = Provider.of<AuthProvider>(context,listen: false);
    return Scaffold(
      appBar: AppBar(
        title: Text("Biometric Authentication"),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        leading: InkWell(
          onTap: ()=>Navigator.pop(context),
            child: Icon(Icons.arrow_back,
              color: Colors.black,)
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/bg_screen.jpg',
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                SizedBox(height: 5,),
                _profileWidget(),
                SizedBox(height: 10,),
                _biometricSwitch()
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _biometricSwitch(){
    return  Container(
      padding: const EdgeInsets.only(left: 10,right: 10),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade300,width: 1)
      ),
      child: ValueListenableBuilder(
        valueListenable: didBiometricAuthSuccess,
        builder: (context, isAuthenticated, child) {
          AppTextStyle.printGreen("isAuthenticated : "+isAuthenticated.toString());
          return SwitchListTile(
                value: shouldEnableBiometric,
                activeTrackColor: Colors.green,
                inactiveThumbColor: Colors.red,
                title: Text('Enable Biometric Authentication'),
                secondary: Icon(Icons.fingerprint),
                onChanged: (value) async {
                  AppTextStyle.printGreen(value.toString());
                  shouldEnableBiometric = value;
                  showMPINDialog(context);
                }
              );
        }
      ),
      );
  }


  void showSnack(String msg, {bool error = true}) {
    scaffoldMessengerKey.currentState!.showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: error ? Colors.red.shade800 : Colors.green.shade800,
      ),
    );
  }

  Future<void> showMpinDialogue(BuildContext context){
    return showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext context) {
        return _mpinCard();
      },
    );
  }

  @override
  void dispose() {
    _mpinController.dispose();
    super.dispose();
  }

  Widget _mpinCard(){
    TextEditingController _mpinTextController = TextEditingController();
    return Container(
    width: double.infinity,
    margin: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(10),
        topRight: Radius.circular(10)
      )
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: 10,),
        Text(
          "Enter M-Pin",
          style: TextStyle(
            color: Colors.blueAccent,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10.0),
        SizedBox(
          width: 200,
          child: PinCodeTextField(
            obscureText: true,
            autoDisposeControllers: true,
            controller: _mpinTextController,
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
        const SizedBox(height: 24.0),
        ElevatedButton(
          onPressed: (){
            if(_mpinTextController.text.isNotEmpty
             && _mpinTextController.text.length == 4) {
              _checkMPIN(_mpinTextController.text);
            }else{
              showSnack("Please enter valid M-Pin");
            }
          },
          style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primarySwatch,
              foregroundColor: Colors.white
          ),
          child: Padding(
            padding: const EdgeInsets.only(right: 20,left: 20),
            child: Text("Submit"),
          ),
        ),


      ],
    ),
          );

  }

  void _checkMPIN(String mpin) async{
    userId = await AppSettings.getData(AppSettings.USER_ID, SharedPreferenceIOType.STRING);
    String? deviceId = FireBaseCore.deviceId;
    String firebaseRegId = await AppSettings.getData(AppSettings.FIREBASE_REG_ID, SharedPreferenceIOType.STRING);
    if(mpin.isNotEmpty){
      Map<String,dynamic> data = {
        "employeeid":userId,
        "mpin": mpin,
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
          //here you go success
          Navigator.pop(context);
          await authenticateBiometric(context);
        }else{
          AppSettings.displayLongErrorToast(mAuthProvider.loginResp!.message!);
        }
      }
    }else{
      AppSettings.displayLongErrorToast("Please Enter M-Pin");
    }

  }

  void hideLoader(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  Future<void> showMPINDialog(
      BuildContext context,
      ) async {
    showDialog(
        context: context,
        barrierColor: Colors.black12,
        builder: (context) {
          return Dialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(15.0),
                    child: Text(
                      "TGTD",
                      style: Theme.of(context).textTheme.titleMedium!.copyWith(
                          color: Colors.white, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                _mpinCard(),
                const SizedBox(height: 24),
              ],
            ),
          );
        });
  }

  Widget _profileWidget() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const CircleAvatar(
                radius: 35,
                backgroundImage: AssetImage("assets/images/user.png")
            ),
            const SizedBox(width: 15),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children:  [
                Text(
                  userName??"",
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium!
                      .copyWith(color: Colors.black, letterSpacing: 1),
                ),
                Text(
                  designation??"",
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(
                      color: AppColors.primaryColor, letterSpacing: 1),
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}
