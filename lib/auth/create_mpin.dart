import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:trasport_dept/api_services/api_Controllers.dart';
import 'package:trasport_dept/components/CustomTextField.dart';
import 'package:trasport_dept/models/create_mpin_model.dart';
import 'package:trasport_dept/providers/AuthProvider.dart';
import 'package:trasport_dept/route_helper.dart';
import 'package:trasport_dept/utils/DateInputFormatter.dart';
import 'package:trasport_dept/utils/deviceInfo.dart';
import 'package:trasport_dept/utils/global_colors.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:trasport_dept/utils/progressIndicator.dart';
import '../utils/styles.dart' as AppTextStyle;

class CreateMpin extends StatefulWidget {
  const CreateMpin({super.key});

  @override
  State<CreateMpin> createState() => _CreateMpinState();
}

class _CreateMpinState extends State<CreateMpin> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _mpinController = TextEditingController();
  final TextEditingController _confirmMpinController = TextEditingController();
  Map<String, String> errors = {};
  final _formKey = GlobalKey<FormState>();
  late AuthProvider authProvider;
  String? userId,employeeName,mobileNumber;


  final TextEditingController dayController = TextEditingController();
  final TextEditingController monthController = TextEditingController();
  final TextEditingController yearController = TextEditingController();

  final FocusNode dayFocus = FocusNode();
  final FocusNode monthFocus = FocusNode();
  final FocusNode yearFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    initializeData();
  }

  void initializeData() async{
    userId = await AppSettings.getData(AppSettings.USER_ID, SharedPreferenceIOType.STRING);
    employeeName = await AppSettings.getData(AppSettings.USER_NAME, SharedPreferenceIOType.STRING);
    mobileNumber = await AppSettings.getData(AppSettings.USER_MOBILE_NUMBER, SharedPreferenceIOType.STRING);
    setState(() {
    });
  }

  @override
  Widget build(BuildContext context) {
    authProvider = Provider.of<AuthProvider>(context, listen: false);
    //load date in to varialbles
    return SafeArea(
      top: true,
      bottom: true,
      child: Scaffold(
        body: Stack(
            children: [
          Positioned.fill(
              child: Image.asset(
            "assets/images/bg_screen.jpg",
            fit: BoxFit.cover,
          )),
          SafeArea(
              child: SingleChildScrollView(
            // 5. Makes the scroll view take up the full available height
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height,
              ),
              child: Column(
                children: [
                  const SizedBox(height: 10,),
                  Image.asset(
                    "assets/images/telangana.png",
                    width: 120,
                    height: 100,
                  ),

                  Container(
                    padding: const EdgeInsets.only(left: 5, right: 5),
                    child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            const SizedBox(height: 10,),
                            _dobCard(),
                            const SizedBox(height: 24.0),
                            _createMpinCard(),
                            const SizedBox(height: 24.0),
                            _createMPINButton()
                          ],
                        )),
                  )
                ],
              ),
            ),
          )),
        ]),
      ),
    );
  }

  @override
  void dispose() {
    _passwordController.dispose();
    dayController.dispose();
    monthController.dispose();
    yearController.dispose();
    super.dispose();
  }

  Widget dobBox({
    required TextEditingController controller,
    required FocusNode focusNode,
    required int maxLength,
    required String hint,
    double width = 70,
    FocusNode? nextFocus,
  }) {
    return SizedBox(
      width: width,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: maxLength,
        decoration: InputDecoration(
          counterText: "",
          hintText: hint,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        onChanged: (value) {
          if (value.length == maxLength && nextFocus != null) {
            FocusScope.of(context).requestFocus(nextFocus);
          }
        },
      ),
    );
  }

  Widget _dobWidget() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        dobBox(
          controller: dayController,
          focusNode: dayFocus,
          maxLength: 2,
          hint: "DD",
          width: 70,
          nextFocus: monthFocus,
        ),

        const SizedBox(width: 8),
        const Text("-"),
        const SizedBox(width: 8),

        dobBox(
          controller: monthController,
          focusNode: monthFocus,
          maxLength: 2,
          hint: "MM",
          width: 70,
          nextFocus: yearFocus,
        ),

        const SizedBox(width: 8),
        const Text("-"),
        const SizedBox(width: 8),

        dobBox(
          controller: yearController,
          focusNode: yearFocus,
          maxLength: 4,
          hint: "YYYY",
          width: 90, // bigger width
        ),
      ],
    );
  }


  Widget _dobCard() {
    return Card(
      elevation: 10,
      color: Colors.white,
      shadowColor: Colors.grey.shade100,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(
            height: 10,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              InkWell(
                onTap: (){Navigator.pop(context);},
                child: Icon(
                  Icons.arrow_back_ios_new_outlined,
                  color: AppColors.primarySwatch,
                ),
              ),
              const SizedBox(
                width: 15,
              ),

              Expanded(
                child: Column(
                  children: [
                    Text(
                      employeeName??"",
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium!
                          .copyWith(color: AppColors.primarySwatch),
                      textAlign: TextAlign.center,
                    ),
                Text("Employee ID: $userId",style: Theme.of(context).textTheme.titleMedium!.copyWith(
                  color: AppColors.primarySwatch,
                ), textAlign: TextAlign.center,
                ),
                  ],
                ),
              ),
            ],
          ),

          const Divider(),
          const SizedBox(height: 5,),
          SizedBox(
            width: double.infinity,
            child: Text("Enter Date of Birth",style: Theme.of(context).textTheme.titleMedium!.copyWith(
              color: Colors.blueAccent,
            ),
            textAlign: TextAlign.center,),
          ),
          const SizedBox(height: 10,),
          Container(
            padding: EdgeInsets.only(bottom: 15),
            child: _dobWidget(),
          ),

        ],
      ),
    );
  }

  Widget _passwordCard() {
    return Card(
      elevation: 10,
      color: Colors.white,
      shadowColor: Colors.grey.shade100,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(
            height: 10,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              InkWell(
                onTap: (){Navigator.pop(context);},
                child: Icon(
                  Icons.arrow_back_ios_new_outlined,
                  color: AppColors.primarySwatch,
                ),
              ),
              const SizedBox(
                width: 15,
              ),
              Expanded(
                child: Text(
                  employeeName??"",
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium!
                      .copyWith(color: AppColors.primarySwatch),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10,),
          Container(
            padding: EdgeInsets.all(10),
           child: TextFormField(
             keyboardType: TextInputType.number,
             textAlign: TextAlign.center,
             controller: _passwordController,
             inputFormatters: [
               FilteringTextInputFormatter.digitsOnly,
               DateInputFormatter(),
             ],
             decoration: const InputDecoration(
               hintText: 'DD-MM-YYYY',
               counterText: "",
               contentPadding: const EdgeInsets.all(8),
               hintStyle: const TextStyle(
                 color: Colors.grey,
                 fontSize: 14,
               ),
               border: const OutlineInputBorder(),
               focusedBorder: const OutlineInputBorder(
                 borderSide: BorderSide(color: Colors.blue),
               ),
             ),
             validator: (_dobTxt){
               if(_dobTxt != null && _dobTxt.isEmpty){
                 return "Enter Date of birth";
               }else{
                 return null;
               }
             },
           ),
           /* child: CustomTextField(
              isRequired: false,
              controller: _passwordController,
              keyboardType: TextInputType.text,
              error: errors['Password'],
              label: 'Enter Password',
            ),*/
          ),
          /*Padding(
            padding: const EdgeInsets.all(8.0),
            child: SizedBox(
              width: double.infinity,
              child: Text(
                "Forgot Password?",
                style: Theme.of(context)
                    .textTheme
                    .titleMedium!
                    .copyWith(color: AppColors.primarySwatch),
                textAlign: TextAlign.right,
              ),
            ),
          ),*/
        ],
      ),
    );
  }

  Widget _createMPINButton() {
    return ElevatedButton(
        style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primarySwatch,
            foregroundColor: Colors.white),
        onPressed: _createMPIN,
        child: Text("Submit"));
  }

  void _createMPIN() async {
   // String? loginId = authProvider.loginResp!.employeeDetails!.loginid;
   // String? loginId = await AppSettings.getData("UserID", SharedPreferenceIOType.STRING);;
    if (_formKey.currentState!.validate()) {
      print(_mpinController.text);
      print(_passwordController.text);
      print(_confirmMpinController.text);
      String? deviceId = FireBaseCore.deviceId;
      //convet dd-MM-yyyy to yyyy-MM-dd
      String dobValue =
          "${dayController.text}-${monthController.text}-${yearController.text}";
      String dob = convertDateFormat(dobValue);
      Map<String, String> data = {
        "employeeid": userId??"",
        "dob": dob,
        "deviceid":deviceId!,
        "mpin": _confirmMpinController.text,
      };
      AppTextStyle.printGreen(data.toString());
      showCustomLoader(context);
      CreateMpinModel? mPinModel = await authProvider.createMPIN(data);
      if(mPinModel != null){
        hideLoader(context);
      }

      if (authProvider.createMpinModel!.status) {
        AppTextStyle.printGreen(authProvider.createMpinModel!.message);
        //save user data here
        AppSettings. saveData(AppSettings.IS_USER_LOGGED_IN, true, SharedPreferenceIOType.BOOL);
        AppSettings.saveData(AppSettings.USER_MPIN,_confirmMpinController.text.toString(), SharedPreferenceIOType.STRING);

       /* AppSettings.saveData(AppSettings.USER_ID,authProvider.loginResp!.employeeDetails!.loginid,SharedPreferenceIOType.STRING);
        AppSettings.saveData(AppSettings.USER_NAME,authProvider.loginResp!.employeeDetails!.employeename,SharedPreferenceIOType.STRING);
        AppSettings.saveData(AppSettings.USER_MOBILE_NUMBER,authProvider.loginResp!.employeeDetails!.mobileno,SharedPreferenceIOType.STRING);
        AppSettings.saveData(AppSettings.USER_ROLE_ID,authProvider.loginResp!.employeeDetails!.role_id,SharedPreferenceIOType.STRING);
        AppSettings.saveData(AppSettings.USER_DESIGNATION,authProvider.loginResp!.employeeDetails!.designation,SharedPreferenceIOType.STRING);*/

        AppSettings.displayLongSuccessToast(authProvider.createMpinModel!.message);
        Navigator.pushReplacementNamed(context, RouteHelper.loginWithMPIN);
      }else{
        AppTextStyle.printGreen(authProvider.createMpinModel!.message);
        AppSettings.displayLongErrorToast(authProvider.createMpinModel!.message);
      }

    }
  }

  String convertDateFormat(String inputDateString) {
    // 1. Define the input format
    final inputFormat = DateFormat('dd-MM-yyyy');
    // 2. Parse the input string into a DateTime object
    DateTime dateTime = inputFormat.parse(inputDateString);
    // 3. Define the output format
    final outputFormat = DateFormat('yyyy-MM-dd');
    // 4. Format the DateTime object into the desired output string
    String outputDateString = outputFormat.format(dateTime);

    return outputDateString;
  }

  Widget _createMpinCard() {
    return Container(
      width: double.infinity,
      child: Card(
        elevation: 10,
        color: Colors.white,
        shadowColor: Colors.grey.shade100,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Column(
            children: [
              const SizedBox(
                height: 5,
              ),
          Text(
            "Generate M-Pin",
            style: TextStyle(
              color: Colors.blueAccent,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24.0),
          Text('Enter M Pin'),
            const  SizedBox(height: 8),
          SizedBox(
            width: 200,
            child: PinCodeTextField(
              obscureText: true,
              controller: _mpinController,
              autoDisposeControllers: true,
              keyboardType: TextInputType.number,
              length: 4,
              appContext: context,
              pinTheme: PinTheme(
                fieldHeight: 42,
                shape: PinCodeFieldShape.box,
                activeColor: Colors.blue,
                inactiveColor: Colors.grey,
              ),
              validator: (_mpinValue){
                if(_mpinValue != null && _mpinValue.isEmpty){
                  return "Enter M Pin";
                }else{
                  return null;
                }
              },
            ),
          ),
          const SizedBox(height: 24.0),
          Text('Re Enter M Pin'),
          SizedBox(height: 8),
          SizedBox(
            width: 200,
            child: PinCodeTextField(
              obscureText: true,
              controller: _confirmMpinController,
              autoDisposeControllers: true,
              keyboardType: TextInputType.number,
              length: 4,
              appContext: context,
              pinTheme: PinTheme(
                fieldHeight: 42,
                shape: PinCodeFieldShape.box,
                activeColor: Colors.blue,
                inactiveColor: Colors.grey,
              ),
              validator: (_confirmMPINValue){
                if(_confirmMPINValue != null && _confirmMPINValue.isEmpty){
                  return "Enter Confirm MPIN";
                }else{
                  return null;
                }
              },
            ),
          ),
          const SizedBox(height: 24.0),
        ]),
      ),
    );
  }

  void hideLoader(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }
}
