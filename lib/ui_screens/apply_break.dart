import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:trasport_dept/api_services/api_Controllers.dart';
import 'package:trasport_dept/components/ConfirmationDialog.dart';
import 'package:trasport_dept/components/ConfirmationDialogOkButton.dart';
import 'package:trasport_dept/components/CustomDateField.dart';
import 'package:trasport_dept/components/CustomMISDateField.dart';
import 'package:trasport_dept/models/apply_leave_break.dart';
import 'package:trasport_dept/models/login_resp.dart';
import 'package:trasport_dept/models/reasons_model.dart';
import 'package:trasport_dept/providers/AuthProvider.dart';
import 'package:trasport_dept/providers/apply_leave_provider.dart';
import 'package:trasport_dept/providers/firebase_notification_provider.dart';
import 'package:trasport_dept/utils/progressIndicator.dart';

import '../components/CustomDropdown.dart';
import '../components/CustomTimeField.dart';
import '../main.dart';
import '../route_helper.dart';
import '../utils/global_colors.dart';
import '../utils/styles.dart' as AppTextStyle;

class ApplyBreak extends StatefulWidget {
  const ApplyBreak({super.key});

  @override
  State<ApplyBreak> createState() => _ApplyBreakState();
}

class _ApplyBreakState extends State<ApplyBreak> {
  final _formKey = GlobalKey<FormState>();
  Map<String, String> errors = {};
  String? enteredReasonValue;
  late ApplyLeaveBreakProvider mApplyBreakProvider;
  late AuthProvider authProvider;
  late String userId;
  late BuildContext mContext;

  String selectedReason = "Select Break Reason", selectedReasonValueID = "0";

  List<BreakType>? breakReasonsList = [];

  TextEditingController _fromHourController = TextEditingController();
  TextEditingController _toHourController = TextEditingController();
  TextEditingController _mEnterReasonController = TextEditingController();
  late TextEditingController dateController;
  final fieldSpace = const SizedBox(height: 10,);
  String currentDate = "";
  String serverDateFormatToday ="";

  Future<void> _pickDate(BuildContext context) async {
    final DateTime today = DateTime.now();
    String formattedDate = DateFormat('dd-MMM-yyyy').format(today);
    dateController.text = formattedDate;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: today,
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: DateTime.now().add(Duration(days: 365)),
    );

    if (picked != null) {
      formattedDate = DateFormat('dd-MMM-yyyy').format(picked);
      dateController.text = formattedDate;
      //dateController.text = "${picked.day}/${picked.month}/${picked.year}";
    }
  }

  @override
  void initState() {
    super.initState();

    final DateTime today = DateTime.now();
    String formattedDate = DateFormat('dd-MMM-yyyy').format(today);
    dateController = TextEditingController(text: formattedDate);
    currentDate = formattedDate;
    serverDateFormatToday = DateFormat("yyyy-MM-dd").format(today);

    /*final dt = DateTime(today.year, today.month, today.day, today.hour, today.minute);
    String formattedTime = TimeOfDay.fromDateTime(dt).format(context);
    _fromHourController.text = formattedTime;
    _toHourController.text = formattedTime;*/

    String currentTime = DateFormat('HH:mm').format(DateTime.now());
    currentTime = DateFormat('hh:mm a').format(DateTime.now());
    _fromHourController.text = currentTime;

    DateTime oneHourLaterDateTime = today.add(const Duration(hours: 1));
    String oneHourLaterString = DateFormat('HH:mm').format(oneHourLaterDateTime);
    // _toHourController.text = oneHourLaterString;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (authProvider.breaktypelist != null &&
          authProvider.breaktypelist != null) {
        breakReasonsList = List.from(authProvider.breaktypelist!);
        if (breakReasonsList!.isEmpty || breakReasonsList?.first.id != "0") {
          breakReasonsList!.insert(0, BreakType(id: "0", breakType: "Select Break Reason"));
        }
        setState(() {}
        );
      }
    });



  }


  @override
  Widget build(BuildContext context) {
    mContext = context;
    mApplyBreakProvider = Provider.of<ApplyLeaveBreakProvider>(context,listen: false);
    authProvider = Provider.of<AuthProvider>(context,listen: false);
    userId = authProvider.loginResp!.employeeDetails!.loginid!;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primarySwatch,
        title: Text(
          "Apply Break",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        leading: GestureDetector(
            onTap: (){
              Navigator.pop(context);
            },
            child: Icon(Icons.arrow_back,color: Colors.white,)
        ),
        /* actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: GestureDetector(
                onTap: (){
                  Navigator.pushNamed(context, RouteHelper.dashboard);
                  },
                child: Icon(Icons.dashboard,color: Colors.white,)
            ),
          )
        ],*/

      ),
      body: SizedBox.expand(
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                  'assets/images/bg_screen.jpg',
                  fit: BoxFit.cover
              ),
            ),
            SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _profileWidget(),
                    _formFieldWidget(),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _formFieldWidget() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Card(
        color: Colors.white,
        child: Form(
            key: _formKey,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  Consumer<ApplyLeaveBreakProvider>(
                    builder: (context,mProvider,child) {
                      return  mProvider.isLoading?
                      const Center(child: CircularProgressIndicator(),)
                          :SizedBox.shrink();
                    },
                  ),
                  fieldSpace,
                  _reasonDropDown(),
                  fieldSpace,
                  _dateField(),
                  fieldSpace,
                  _pickStratTime(),
                  fieldSpace,
                  _pickEndTime(),
                  fieldSpace,
                  _enterReasonTextField(),
                  fieldSpace,
                  fieldSpace,
                  _submitButton()
                ],
              ),
            )),
      ),
    );
  }

  Widget _enterReasonTextField(){
    return TextFormField(
      maxLines: 2,
      keyboardType: TextInputType.name,
      controller: _mEnterReasonController,
      decoration: InputDecoration(
        counterText: "",
        labelText: "Enter Remarks if any",
        border: const OutlineInputBorder(),
      ),
      validator: (_reasonValue){
        if(_reasonValue!.isEmpty){
          return "Enter Remarks if any";
        }else{
          return null;
        }
      },
      onSaved: (value){
        enteredReasonValue = value!;
      },

    );
  }

  Widget _dateField(){
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: "Date",
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),

          ),
        ),
        SizedBox(height: 10,),
        Container(
          height: 45,
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            border: Border.all(
                width: 1,
                color: Colors.black87
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(currentDate,style: TextTheme.of(context).titleMedium!.copyWith(
              color: Colors.black
          ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );

    /*return  CustomDateField(
      label: 'Select Date',
      controller: dateController,
      error: errors['Date'],
      onTap: () => _pickDate(context),
    );*/

  }

  Widget _submitButton(){
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
          style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
              foregroundColor: Colors.white
          ),
          onPressed: () async {
            // showConfirmDialog(context, AppColors.primaryColor, "Submit");
            if(selectedReason =="Select Break Reason"){
              showSnack("Select Break Reason");
            }else if(_fromHourController.text.isEmpty){
              showSnack("Select From Hour");
            }else if(_toHourController.text.isEmpty){
              showSnack("Select To Hour");
            }/*else if(_mEnterReasonController.text.isEmpty){
              showSnack("Enter Reasons if any");
            }*/else{

              /* TimeOfDay mFromtimeOfDay = getTimeOfDay(_fromHourController.text.toString());
              TimeOfDay mTotimeOfDay = getTimeOfDay(_toHourController.text.toString());*/

              String mFromTimeOfDayString = convertUsingIntl(_fromHourController.text.toString());
              String mToTimeOfDayString = convertUsingIntl(_toHourController.text.toString());

              TimeOfDay mFromtimeOfDay = getTimeOfDay(mFromTimeOfDayString);
              TimeOfDay mTotimeOfDay = getTimeOfDay(mToTimeOfDayString);

              DateTime nowDate = DateTime.now();
              DateTime mFromDateTime = DateTime(
                  nowDate.year,
                  nowDate.month,
                  nowDate.day,
                  mFromtimeOfDay.hour,
                  mFromtimeOfDay.minute,
                  nowDate.second
              );
              // DateTime mFromDateTime = DateTime(mFromtimeOfDay.hour,mFromtimeOfDay.minute);
              // DateTime mToDateTime = DateTime(mTotimeOfDay.hour,mTotimeOfDay.minute);
              DateTime mToDateTime = DateTime(
                  nowDate.year,
                  nowDate.month,
                  nowDate.day,
                  mTotimeOfDay.hour,
                  mTotimeOfDay.minute,
                  nowDate.second
              );
              if(mToDateTime.isBefore(DateTime.now())){
                showSnack("Can not apply break for past time");
                return;
              }

              if(mFromDateTime.isBefore(mToDateTime)
                  || mFromDateTime.isAtSameMomentAs(mToDateTime)
              ){
                final bool confirmed =
                    await CustomConfirmationDialog.show(
                      context,
                      title: 'TGTD',
                      content: 'Are you sure you want to Apply for Break?',
                      confirmText: 'Yes',
                      cancelText: 'No',
                    ) ??
                        false;
                if (confirmed != true) return;

                String fromDateTimeString = DateFormat('yyyy-MM-dd HH:mm:ss').format(mFromDateTime);
                String toDateTimeString = DateFormat('yyyy-MM-dd HH:mm:ss').format(mToDateTime);

                Map<String,String> data = {
                  "employeeid":userId,
                  "breakReason": selectedReason,
                  "breakOnDate":serverDateFormatToday,
                  "start_time":fromDateTimeString,
                  "end_time":toDateTimeString,
                  "entered_remarks":_mEnterReasonController.text
                };
                AppTextStyle.printGreen(data.toString());
                // showCustomLoader(mContext);
                ApplyLeaveBreakResp? applyLeaveBreakResp = await mApplyBreakProvider.applyBreak(data);
                if(applyLeaveBreakResp != null){
                  _showOkDialog(mContext, title: "TGTD", content: applyLeaveBreakResp.message,statusCode: applyLeaveBreakResp.statuscode);
                }
              }else{
                showSnack("End Time should be grater than Start Time");
              }
            }
          },
          child: mApplyBreakProvider.isLoading? CircularProgressIndicator(color: Colors.white,)
              :Text("Apply for Break",style: Theme.of(context).textTheme.bodyLarge!.copyWith(
              color: Colors.white
          ))
      ),


    );
  }

  Widget _reasonDropDown() {
    return CustomDropdown(
      isRequired: false,
      label: "Select Break Reason",
      items: breakReasonsList!.map((e) => e.breakType ?? "").toList(),
      selectedValue: selectedReason,
      onChanged: (value) {
        setState(() {
          selectedReason = value!;
          final mSelectedReason = breakReasonsList!.firstWhere(
                (e) => e.breakType == value,
            orElse: () => BreakType(id:"0", breakType: "Select Break Reason"),
          );
          selectedReasonValueID = mSelectedReason.breakType!;
          AppTextStyle.printBlue(selectedReasonValueID);
        });
      },
    );
  }

  Widget _pickStratTime() {
    return CustomDurationField(
      isRequired: false,
      label: "Start Time(HH:MM)",
      controller: _fromHourController,
      error: errors["FromTime"],
      onTap: () => pick12DurationUpcoming(context, _fromHourController),
    );
  }

  Widget _pickEndTime() {
    return CustomDurationField(
      isRequired: false,
      label: "End Time(HH:MM)",
      controller: _toHourController,
      error: errors["ToTime"],
      onTap: () => pick12DurationUpcoming(context, _toHourController),
    );
  }

  Widget _profileWidget(){
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Card(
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children:  [
                    Text(
                      authProvider.loginResp!.employeeDetails!.employeename!,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium!
                          .copyWith(color: Colors.black, letterSpacing: 1),
                    ),
                    Text(
                      authProvider.loginResp!.employeeDetails!.designation!,
                      style: Theme.of(context).textTheme.titleMedium!.copyWith(
                          color: AppColors.primaryColor, letterSpacing: 1),
                    )
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }


  void pickDuration(
      BuildContext context,
      TextEditingController mController) async {
    TimeOfDay mNowTime = TimeOfDay.now();
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: mNowTime,
      helpText: "From Time (HH:MM)",
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            alwaysUse24HourFormat: true,
          ),
          child: child!,
        );
      },
    );

    if (time != null) {
      mController.text =
      "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}";
    }
  }

  TimeOfDay getTimeOfDay(String time) {
    final parts = time.split(":");
    return TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );
  }

  String convertUsingIntl(String time12h) {
    final inputFormat = DateFormat("hh:mm a");
    final outputFormat = DateFormat("HH:mm");

    final dateTime = inputFormat.parse(time12h);
    return outputFormat.format(dateTime);
  }


  void pick12Duration(
      BuildContext context,
      TextEditingController mController,
      ) async {
    TimeOfDay mNowTime = TimeOfDay.now();

    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: mNowTime,
      helpText: "From Time (hh:mm a)",
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            alwaysUse24HourFormat: false,
          ),
          child: child!,
        );
      },
    );

    if (time != null) {
      // ✅ Convert to hh:mm a
      final now = DateTime.now();
      final dateTime = DateTime(
        now.year,
        now.month,
        now.day,
        time.hour,
        time.minute,
      );

      final hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
      final minute = dateTime.minute.toString().padLeft(2, '0');
      final period = dateTime.hour >= 12 ? "PM" : "AM";

      mController.text =
      "${hour.toString().padLeft(2, '0')}:$minute $period";
    }
  }

  void pick12DurationUpcoming(
      BuildContext context,
      TextEditingController mController,
      ) async {
    TimeOfDay mNowTime = TimeOfDay.now();

    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: mNowTime,
      helpText: "From Time (hh:mm a)",
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            alwaysUse24HourFormat: false,
          ),
          child: child!,
        );
      },
    );

    if (time != null) {
      final now = DateTime.now();

      final selectedDateTime = DateTime(
        now.year,
        now.month,
        now.day,
        time.hour,
        time.minute,
      );

      // ❌ Block past time
      if (selectedDateTime.isBefore(now)) {
        showSnack("Please select upcoming time");
        return;
      }

      // ✅ Format time (hh:mm a)
      final hour = selectedDateTime.hour % 12 == 0
          ? 12
          : selectedDateTime.hour % 12;
      final minute = selectedDateTime.minute.toString().padLeft(2, '0');
      final period = selectedDateTime.hour >= 12 ? "PM" : "AM";

      mController.text =
      "${hour.toString().padLeft(2, '0')}:$minute $period";
    }
  }


  @override
  void dispose() {
    super.dispose();
    _fromHourController.dispose();
    _toHourController.dispose();
  }

  /// Loading Overlay
  Widget _buildLoadingOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.5),
      child: const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFff9700)),
        ),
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

  /*Future<String?> showConfirmDialog(
      BuildContext context,
      Color bgColor,
      String name,
      ) {
    return showDialog<String>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.4),
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.white.withOpacity(0.1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.4),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Do you want to $name?",
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white),
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: const Text("Close"),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: bgColor,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () async{
                            Navigator.pop(context);
                            //fromTime
                            TimeOfDay mFromtimeOfDay = getTimeOfDay(_fromHourController.text.toString());
                            TimeOfDay mTotimeOfDay = getTimeOfDay(_toHourController.text.toString());

                            DateTime mFromDateTime = DateTime(mFromtimeOfDay.hour,mFromtimeOfDay.minute);
                            DateTime mToDateTime = DateTime(mTotimeOfDay.hour,mTotimeOfDay.minute);

                            String fromDateTimeString = DateFormat('yyyy-MM-dd HH:mm').format(mFromDateTime);
                            String toDateTimeString = DateFormat('yyyy-MM-dd HH:mm').format(mToDateTime);

                            Map<String,String> data = {
                              "employeeid":userId,
                              "breakReason": selectedReason,
                              "breakOnDate":serverDateFormatToday,
                              "start_time":fromDateTimeString,
                              "end_time":toDateTimeString,
                              "entered_remarks":_mEnterReasonController.text
                            };
                            AppTextStyle.printGreen(data.toString());
                            await mApplyBreakProvider.applyBreak(data);

                            showAlertInfo(context,Color(0xff60489c),"Break Applied Successfully");
                          },
                          child: const Text("Submit"),
                        )
                      ],
                    )
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }*/
  void _hideLoader(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }



  Future<String?> showAlertInfo(BuildContext context,Color bgColor,String message) {
    return showDialog<String>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.4),
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.white.withOpacity(0.1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.4),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      message,
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white),
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                            Navigator.pop(context);
                          },
                          child: const Text("Close"),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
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


  void _showOkDialog(
      BuildContext context,
      {
        required String title,
        required String content,
        required int statusCode
      }
      ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content:  Text(content),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                if(statusCode == 200)
                  Navigator.of(context).pop();
              },
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }
}
