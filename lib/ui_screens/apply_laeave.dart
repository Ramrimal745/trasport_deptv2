import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:trasport_dept/api_services/api_Controllers.dart';
import 'package:trasport_dept/components/ConfirmationDialog.dart';
import 'package:trasport_dept/components/ConfirmationDialogOkButton.dart';
import 'package:trasport_dept/components/CustomDateField.dart';
import 'package:trasport_dept/components/CustomDropdown.dart';
import 'package:trasport_dept/components/CustomTextField.dart';
import 'package:trasport_dept/components/showOkDialog.dart';
import 'package:trasport_dept/main.dart';
import 'package:trasport_dept/models/HolidayModel.dart';
import 'package:trasport_dept/models/apply_leave_break.dart';
import 'package:trasport_dept/models/leave_balance_resp.dart';
import 'package:trasport_dept/models/login_resp.dart';
import 'package:trasport_dept/models/reasons_model.dart';
import 'package:trasport_dept/providers/AuthProvider.dart';
import 'package:trasport_dept/providers/apply_leave_provider.dart';
import 'package:trasport_dept/providers/firebase_notification_provider.dart';
import 'package:trasport_dept/providers/leave_balance_provider.dart';
import 'package:trasport_dept/route_helper.dart';
import 'package:trasport_dept/utils/global_colors.dart';
import 'package:trasport_dept/utils/progressIndicator.dart';

import '../providers/master_holiday_provider.dart';
import '../utils/styles.dart' as AppTextStyle;

class ApplyLaeave extends StatefulWidget {
  const ApplyLaeave({super.key});

  @override
  State<ApplyLaeave> createState() => _ApplyLaeaveState();
}

class _ApplyLaeaveState extends State<ApplyLaeave> {
  late TextEditingController fromDateController, toDateController;
  final TextEditingController noofDaysController =
      TextEditingController(text: "0");
  final TextEditingController mEnterReasonController = TextEditingController();
  Map<String, String> errors = {};
  final _formKey = GlobalKey<FormState>();
  DateTime mSelectedFromDateTime = DateTime.now();
  DateTime mSelectedToDateTime = DateTime.now();
  late FirebaseNotificationProvider mPushProvider;
  late AuthProvider mAuthProvider;
  late ApplyLeaveBreakProvider mApplyLeavesProvider;
  late LeaveBalanceProvider mLeaveBalanceProvide;
  late MasterHolidayProvider mMasterHolidayProvider;
  late BuildContext mContext;
  late String userId;
  String enteredReasonValue = "";

  String selectLeaveType = "Select Leave Type", selLeaveTypeValueID = "0";

  List<LeaveType> mLeaveTypes = [];
  ValueNotifier<String> noOfLeavesAvailable = ValueNotifier("");
  int differenceDays = 0;
  bool isHalfDaySelected = false;

  static const int FIRST_DAY_FIRST_HALF = 1;
  static const int FIRST_DAY_SECOND_HALF = 2;
  static const int END_DAY_FIRST_HALF = 1;
  static const int END_DAY_SECOND_HALF = 2;

  List<String> startDurationHalfsList = [
    "--Select Half--",
    "First Day - First Half",
    "First Day - Second Half"
  ];
  List<String> endDurationHalfsList = [
    "--Select Half--",
    "End Day - First Half",
    "End Day - Second Half"
  ];
  String halfListValueStartDuration = "--Select Half--";
  String halfListValueEndDuration = "--Select Half--";

  bool isFirstDayHalfAdded = false;
  bool isSecondDayHalfAdded = false;

  @override
  void initState() {
    super.initState();

    final DateTime today = DateTime.now();

    String formattedDate = DateFormat('dd-MMM-yyyy').format(today);

    fromDateController = TextEditingController(text: formattedDate);

    toDateController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider =
          Provider.of<MasterHolidayProvider>(context, listen: false);

      MasterHolidayResp? masterHolidays =
          await provider.getMasterHolidayList({});
      if (masterHolidays != null) {
        setState(() {});
      }

      debugPrint(
        "HOLIDAY COUNT :: ${provider.holidayList.length}",
      );
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mAuthProvider.loginResp != null &&
          mAuthProvider.loginResp!.leavetypelist != null) {
        mLeaveTypes = List.from(
          mAuthProvider.loginResp!.leavetypelist!,
        );

        if (mLeaveTypes.isEmpty || mLeaveTypes.first.id != "0") {
          mLeaveTypes.insert(
            0,
            LeaveType("0", "Select Leave Type"),
          );
        }

        initializeData();

        setState(() {});
      }
    });
  }

  void initializeData() async {
    userId = await AppSettings.getData(
        AppSettings.USER_ID, SharedPreferenceIOType.STRING);
    Map<String, String> data = {
      "employeeid": userId,
    };
    LeaveBalanceResp? mLeaveBalance =
        await mLeaveBalanceProvide.getEmpCurrentLeaveBalance(data);
    if (mLeaveBalance != null) {}
  }

  /// new holiday list type :-
  ///

  bool isHoliday(DateTime date) {
    debugPrint(
        "TOTAL HOLIDAYS :: ${mMasterHolidayProvider.holidayList.length}");

    if (mMasterHolidayProvider.holidayList.isEmpty) {
      debugPrint("HOLIDAY LIST EMPTY");
      return false;
    }

    for (var holiday in mMasterHolidayProvider.holidayList) {
      if (holiday.dateOfOccasion == null) continue;

      try {
        DateTime holidayDate =
            DateFormat("M/d/yyyy hh:mm:ss a").parse(holiday.dateOfOccasion!);

        debugPrint("CHECKING :: ${holiday.occasionName}");
        debugPrint("PARSED DATE :: $holidayDate");

        if (holidayDate.year == date.year &&
            holidayDate.month == date.month &&
            holidayDate.day == date.day) {
          debugPrint("HOLIDAY MATCH FOUND :: ${holiday.occasionName}");
          debugPrint("HOLIDAY TYPE :: ${holiday.holidayType}");

          return true;
        }
      } catch (e) {
        debugPrint("DATE PARSE ERROR :: $e");
      }
    }

    return false;
  }

  /// GET HOLIDAY COLOR
  ///

  Color getHolidayColor(DateTime date) {
    /// FIRST CHECK API HOLIDAYS
    for (var holiday in mMasterHolidayProvider.holidayList) {
      if (holiday.dateOfOccasion == null) continue;

      try {
        DateTime holidayDate =
            DateFormat("M/d/yyyy hh:mm:ss a").parse(holiday.dateOfOccasion!);

        if (holidayDate.year == date.year &&
            holidayDate.month == date.month &&
            holidayDate.day == date.day) {
          debugPrint("HOLIDAY FOUND :: ${holiday.occasionName}");
          debugPrint("HOLIDAY TYPE :: ${holiday.holidayType}");

          /// GH = BLUE
          if (holiday.holidayType == "GH") {
            return Colors.blue;
          }

          /// OH = PURPLE
          if (holiday.holidayType == "OH") {
            return Colors.purple;
          }

          return Colors.purple;
        }
      } catch (e) {
        debugPrint("HOLIDAY COLOR ERROR :: $e");
      }
    }

    /// SUNDAY = GREY
    if (date.weekday == DateTime.sunday) {
      return Colors.grey;
    }

    /// 2ND SATURDAY = GREY
    if (date.weekday == DateTime.saturday) {
      int saturdayCount = 0;

      for (int i = 1; i <= date.day; i++) {
        DateTime checkDate = DateTime(date.year, date.month, i);

        if (checkDate.weekday == DateTime.saturday) {
          saturdayCount++;
        }
      }

      if (saturdayCount == 2) {
        return Colors.grey;
      }
    }

    return Colors.transparent;
  }

  Color hexToColor(String code) {
    try {
      code = code.replaceAll("#", "");

      if (code.length == 6) {
        code = "FF$code";
      }

      return Color(int.parse(code, radix: 16));
    } catch (e) {
      debugPrint("HEX COLOR ERROR :: $e");

      return Colors.purple;
    }
  }

  @override
  Widget build(BuildContext context) {
    mContext = context;
    mMasterHolidayProvider = Provider.of<MasterHolidayProvider>(
      context,
      listen: true,
    );
    //mMasterHolidayProvider = Provider.of<MasterHolidayProvider>(context, listen: false);
    mLeaveBalanceProvide =
        Provider.of<LeaveBalanceProvider>(context, listen: false);
    mApplyLeavesProvider =
        Provider.of<ApplyLeaveBreakProvider>(context, listen: false);
    mAuthProvider = Provider.of<AuthProvider>(context, listen: false);
    mPushProvider =
        Provider.of<FirebaseNotificationProvider>(context, listen: false);
    userId = mAuthProvider.loginResp!.employeeDetails!.loginid!;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primarySwatch,
        title: Text(
          "Apply Leave",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        leading: InkWell(
            onTap: () {
              Navigator.pop(context);
            },
            child: Icon(
              Icons.arrow_back,
              color: Colors.white,
            )),
      ),
      body: SizedBox.expand(
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/images/bg_screen.jpg',
                fit: BoxFit.cover,
              ),
            ),
            SafeArea(
              child: SingleChildScrollView(
                child: Container(
                  margin: const EdgeInsets.all(10),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      _profileWidget(),
                      const SizedBox(height: 10),
                      // _buildLeavesAvailableWidget(),
                      // const SizedBox(height: 10,),
                      _formWidget(),
                      const SizedBox(
                        height: 20,
                      ),
                      _submitButton(),
                    ],
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _formWidget() {
    return Card(
      child: Container(
        padding: const EdgeInsets.only(right: 10, left: 10),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(
                height: 20,
              ),
              _leavesTypeDropDown(),
              const SizedBox(
                height: 10,
              ),
              _fromDateField(),
              const SizedBox(
                height: 10,
              ),
              _toDateField(),
              const SizedBox(
                height: 10,
              ),
              _halfDayCheckBox(),
              const SizedBox(
                height: 10,
              ),
              _durationFirstDayWidget(),
              _durationSecondDayWidget(),
              const SizedBox(
                height: 10,
              ),
              _noOfDaysField(),
              const SizedBox(
                height: 10,
              ),
              _enterReasonTextField(),
              const SizedBox(
                height: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fromDateField() {
    return CustomDateField(
      label: 'Select From Date',
      controller: fromDateController,
      error: errors['fromDate'],
      onTap: () => _fromPickDate(context),
    );
  }

  Widget _toDateField() {
    return CustomDateField(
      label: 'Select To Date',
      controller: toDateController,
      error: errors['toDate'],
      onTap: () => _toPickDate(context),
    );
  }

  Widget _noOfDaysField() {
    return CustomTextField(
        label: "No.of Days",
        maxLength: 3,
        keyboardType: TextInputType.number,
        readOnly: false,
        controller: noofDaysController,
        isRequired: false);
  }

  Widget _halfDayCheckBox() {
    return Container(
      decoration: BoxDecoration(
          color: Colors.white54,
          borderRadius: BorderRadius.circular(5),
          shape: BoxShape.rectangle),
      child: CheckboxListTile(
          title: Text("Half Day"),
          controlAffinity: ListTileControlAffinity.leading,
          value: isHalfDaySelected,
          onChanged: (bool? mHalfDaySelected) {
            setState(() {
              isHalfDaySelected = mHalfDaySelected!;
              noofDaysController.text = differenceDays.toString();

              halfListValueStartDuration = "--Select Half--";
              halfListValueEndDuration = "--Select Half--";
              isSecondDayHalfAdded = false;
              isFirstDayHalfAdded = false;
            });
          }),
    );
  }

  Widget _enterReasonTextField() {
    return TextFormField(
      maxLines: 2,
      keyboardType: TextInputType.name,
      controller: mEnterReasonController,
      decoration: InputDecoration(
        counterText: "",
        labelText: "Enter Remarks if any",
        border: const OutlineInputBorder(),
      ),
      validator: (_reasonValue) {
        if (_reasonValue!.isEmpty) {
          return "Enter Remarks if any";
        } else {
          return null;
        }
      },
      onSaved: (value) {
        enteredReasonValue = value!;
      },
    );
  }

  Widget _durationFirstDayWidget() {
    return Column(
      children: [
        Visibility(
            visible: isHalfDaySelected,
            child: Column(children: [
              _startDurationDropdown(),
            ])),
      ],
    );
  }

  Widget _durationSecondDayWidget() {
    num noOfDays = noofDaysController.text.isEmpty
        ? 0
        : double.parse(noofDaysController.text);
    return Column(
      children: [
        Visibility(
            visible:
                (isHalfDaySelected && noOfDays > 1) || isSecondDayHalfAdded,
            child: Column(children: [
              const SizedBox(
                height: 10,
              ),
              _endDurationDropdown()
            ])),
      ],
    );
  }

  Widget _startDurationDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Start Duration",
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey, width: 1),
          ),
          child: DropdownButton(
              isExpanded: true,
              underline: const SizedBox(),
              value: halfListValueStartDuration,
              items: startDurationHalfsList
                  .map((String item) =>
                      DropdownMenuItem(value: item, child: Text(item)))
                  .toList(),
              onChanged: (String? value) {
                setState(() {
                  halfListValueStartDuration = value!;
                  if (isHalfDaySelected) {
                    if (!isFirstDayHalfAdded) {
                      if (halfListValueStartDuration ==
                              "First Day - First Half" ||
                          halfListValueStartDuration ==
                              "First Day - Second Half") {
                        isFirstDayHalfAdded = true;
                        num totalDays = differenceDays;
                        num noofDaysTxtValue =
                            double.tryParse(noofDaysController.text) ?? 0;
                        totalDays = noofDaysTxtValue - 0.5;
                        noofDaysController.text = totalDays.toString();
                      }
                    }

                    if (halfListValueStartDuration == "--Select Half--") {
                      if (isFirstDayHalfAdded) {
                        num totalDays = differenceDays;
                        num noofDaysTxtValue =
                            double.tryParse(noofDaysController.text) ?? 0;
                        totalDays = noofDaysTxtValue + 0.5;

                        isFirstDayHalfAdded = false;

                        noofDaysController.text = totalDays.toString();
                      }
                    }
                  }
                });
              }),
        ),
      ],
    );
  }

  Widget _endDurationDropdown() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(
        "End Duration",
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey, width: 1),
        ),
        child: DropdownButton(
            isExpanded: true,
            underline: const SizedBox(),
            value: halfListValueEndDuration,
            items: endDurationHalfsList
                .map((String item) =>
                    DropdownMenuItem(value: item, child: Text(item)))
                .toList(),
            onChanged: (String? value) {
              setState(() {
                halfListValueEndDuration = value!;
                if (isHalfDaySelected) {
                  if (!isSecondDayHalfAdded) {
                    if (halfListValueEndDuration == "End Day - First Half" ||
                        halfListValueEndDuration == "End Day - Second Half") {
                      isSecondDayHalfAdded = true;

                      // num totalDays = differenceDays;
                      num noofDaysTxtValue =
                          double.tryParse(noofDaysController.text) ?? 0;
                      num totalDays = noofDaysTxtValue - 0.5;
                      noofDaysController.text = totalDays.toString();
                    }
                  }
                }

                if (halfListValueEndDuration == "--Select Half--") {
                  if (isSecondDayHalfAdded) {
                    num totalDays = differenceDays;
                    num noofDaysTxtValue =
                        double.tryParse(noofDaysController.text) ?? 0;
                    totalDays = noofDaysTxtValue + 0.5;

                    isSecondDayHalfAdded = false;

                    noofDaysController.text = totalDays.toString();
                  }
                }
              });
            }),
      ),
    ]);
  }

  Widget _submitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
          style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primarySwatch,
              foregroundColor: Colors.white),
          onPressed: () async {
            double enteredDays = double.tryParse(noofDaysController.text) ?? 0;
            double casulaLeaves = double.tryParse(mLeaveBalanceProvide
                    .leaveBalanceResp!.usercurrentleavebalance!.cLBalance
                    .toString()) ??
                0;
            double optionalLeaves = double.tryParse(mLeaveBalanceProvide
                    .leaveBalanceResp!.usercurrentleavebalance!.oHBalance
                    .toString()) ??
                0;

            if (fromDateController.text.isEmpty) {
              showSnack("Select From Date");
            } else if (toDateController.text.isEmpty) {
              showSnack("Select To Date");
            } else if (selectLeaveType == "Select Leave Type") {
              showSnack("Select Leave Type");
            } else if (noofDaysController.text.isEmpty) {
              showSnack("Enter No.of Days");
            } else if (selLeaveTypeValueID == "1" &&
                mAuthProvider.loginResp!.employeeDetails!.casualLeaves
                        .toString() ==
                    "0.0") {
              showSnack(" Your Casual Leaves is Zero");
              return;
            } else if (selLeaveTypeValueID == "2" &&
                mAuthProvider.loginResp!.employeeDetails!.optionalHolidays
                        .toString() ==
                    '0.0') {
              showSnack(" Your optional Holidays is Zero");
              return;
            } else if (noofDaysController.text.isEmpty || enteredDays == 0) {
              showSnack("Enter No.of Days");
              return;
            } else if (selLeaveTypeValueID == '1' &&
                enteredDays > casulaLeaves) {
              showSnack("Entered days exceed available casual leaves");
              return;
            } else if (selLeaveTypeValueID == '2' &&
                enteredDays > optionalLeaves) {
              showSnack("Entered days exceed available optional holidays");
              return;
            } else {
              // showConfirmDialog(context, Color(0xff60489c), "Apply Leave");
              final inputFormat = DateFormat('dd-MMM-yyyy');
              DateTime fromDateTime =
                  inputFormat.parse(fromDateController.text.toString());
              DateTime toDateTime =
                  inputFormat.parse(toDateController.text.toString());
              if (fromDateTime.isBefore(toDateTime) ||
                  fromDateTime.isAtSameMomentAs(toDateTime)) {
                final bool confirmed = await CustomConfirmationDialog.show(
                      context,
                      title: 'TGTD',
                      content: 'Are you sure you want to Apply Leave?',
                      confirmText: 'Yes',
                      cancelText: 'No',
                    ) ??
                    false;
                if (confirmed != true) return;

                String todateServerFormat =
                    convertDateFormat(toDateController.text.toString());
                String fromdateServerFormat =
                    convertDateFormat(fromDateController.text.toString());

                String noOfDays = noofDaysController.text.toString();

                int FIRST_DAY_HALF = 0;
                int SECOND_DAY_HALF = 0;

                if (halfListValueStartDuration == "--Select Half--") {
                  FIRST_DAY_HALF = 0;
                } else if (halfListValueStartDuration ==
                    "First Day - First Half") {
                  FIRST_DAY_HALF = FIRST_DAY_FIRST_HALF;
                } else if (halfListValueStartDuration ==
                    "First Day - Second Half") {
                  FIRST_DAY_HALF = FIRST_DAY_SECOND_HALF;
                }

                if (halfListValueEndDuration == "--Select Half--") {
                  SECOND_DAY_HALF = 0;
                } else if (halfListValueEndDuration == "End Day - First Half") {
                  SECOND_DAY_HALF = END_DAY_FIRST_HALF;
                } else if (halfListValueEndDuration ==
                    "End Day - Second Half") {
                  SECOND_DAY_HALF = END_DAY_SECOND_HALF;
                }

                num isHalfDaySelectedFalg = 0;
                if (isHalfDaySelected) {
                  isHalfDaySelectedFalg = 1;
                } else {
                  isHalfDaySelectedFalg = 0;
                }

                Map<String, dynamic> data = {
                  "employeeid": userId,
                  "leavetypeid": selLeaveTypeValueID,
                  "fromdate": fromdateServerFormat,
                  "todate": todateServerFormat,
                  "half_day_flag": isHalfDaySelectedFalg,
                  "half_day_start_day_flag": FIRST_DAY_HALF,
                  "half_day_end_day_flag": SECOND_DAY_HALF,
                  "no_of_days": noOfDays,
                  "reason": mEnterReasonController.text,
                };
                AppTextStyle.printGreen(data.toString());
                showCustomLoader(mContext);
                ApplyLeaveBreakResp? applyLeaveBreakResp =
                    await mApplyLeavesProvider.applyLeave(data);
                if (applyLeaveBreakResp != null) {
                  _hideLoader(mContext);
                  _showOkDialog(context,
                      title: "TGTD",
                      content: applyLeaveBreakResp!.message,
                      statusCode: applyLeaveBreakResp!.statuscode);
                }
              } else {
                showSnack("From date should not be grater than To date");
              }
            }
          },
          child: Text(
            "Submit",
            style: Theme.of(context)
                .textTheme
                .titleMedium!
                .copyWith(color: Colors.white),
          )),
    );
  }

  // int calculateLeaveDays(DateTime fromDate, DateTime toDate) {
  //   final start = DateTime(fromDate.year, fromDate.month, fromDate.day);
  //   final end = DateTime(toDate.year, toDate.month, toDate.day);
  //
  //   return end.difference(start).inDays + 1;
  // }

  int calculateLeaveDays(
    DateTime fromDate,
    DateTime toDate,
  ) {
    int count = 0;
    final start = DateTime(fromDate.year, fromDate.month, fromDate.day);

    final end = DateTime(toDate.year, toDate.month, toDate.day);

    for (DateTime date = start;
        !date.isAfter(end);
        date = date.add(const Duration(days: 1))) {
      if (isSunday(date)) {
        continue;
      }

      if (isSecondSaturday(date)) {
        continue;
      }

      bool isGeneralHoliday = false;

      for (var holiday in mMasterHolidayProvider.holidayList) {
        if (holiday.dateOfOccasion == null) {
          continue;
        }

        try {
          DateTime holidayDate =
              DateFormat("M/d/yyyy hh:mm:ss a").parse(holiday.dateOfOccasion!);
          if (holidayDate.year == date.year &&
              holidayDate.month == date.month &&
              holidayDate.day == date.day) {
            if (holiday.holidayType == "GH") {
              isGeneralHoliday = true;
            }

            break;
          }
        } catch (e) {
          debugPrint("LEAVE CALCULATION ERROR :: $e");
        }
      }

      if (isGeneralHoliday) {
        continue;
      }

      count++;
    }

    return count;
  }

  bool isSunday(DateTime date) {
    return date.weekday == DateTime.sunday;
  }

  bool isSecondSaturday(DateTime date) {
    if (date.weekday != DateTime.saturday) {
      return false;
    }

    int saturdayCount = 0;

    for (int i = 1; i <= date.day; i++) {
      DateTime tempDate = DateTime(date.year, date.month, i);

      if (tempDate.weekday == DateTime.saturday) {
        saturdayCount++;
      }
    }

    return saturdayCount == 2;
  }

  bool isTodayDate(DateTime date) {
    DateTime today = DateTime.now();

    return today.year == date.year &&
        today.month == date.month &&
        today.day == date.day;
  }

  String getHolidayName(DateTime date) {
    for (var holiday in mMasterHolidayProvider.holidayList) {
      if (holiday.dateOfOccasion == null) continue;

      try {
        DateTime holidayDate =
            DateFormat("M/d/yyyy hh:mm:ss a").parse(holiday.dateOfOccasion!);

        if (holidayDate.year == date.year &&
            holidayDate.month == date.month &&
            holidayDate.day == date.day) {
          return holiday.occasionName ?? "Holiday";
        }
      } catch (_) {}
    }

    return "Holiday";
  }

  Future<void> _fromPickDate(BuildContext context) async {
    final DateTime today = DateTime.now();
    final DateTime previousYearStrat = DateTime(today.year - 1, 1, 1);

    DateTime focusedDay = today;
    DateTime? selectedDay;

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          contentPadding: const EdgeInsets.all(10),
          content: SizedBox(
            height: 480,
            width: 370,
            child: Column(
              children: [
                Expanded(
                  child: TableCalendar(
                    calendarFormat: CalendarFormat.month,
                    availableCalendarFormats: const {
                      CalendarFormat.month: 'Month',
                    },
                    headerStyle: const HeaderStyle(
                      formatButtonVisible: false,
                      titleCentered: true,
                    ),
                    firstDay: previousYearStrat,
                    lastDay: DateTime.now().add(
                      const Duration(days: 365),
                    ),
                    focusedDay: focusedDay,
                    selectedDayPredicate: (day) {
                      return isSameDay(selectedDay, day);
                    },
                    onDaySelected: (selected, focused) {
                      if (isSunday(selected)) {
                        showSnack(
                          "Sunday cannot be selected",
                        );

                        return;
                      }

                      if (isSecondSaturday(selected)) {
                        showSnack(
                          "2nd Saturday cannot be selected",
                        );

                        return;
                      }

                      String getHolidayType(DateTime date) {
                        for (var holiday
                            in mMasterHolidayProvider.holidayList) {
                          if (holiday.dateOfOccasion == null) {
                            continue;
                          }

                          try {
                            DateTime holidayDate =
                                DateFormat("M/d/yyyy hh:mm:ss a")
                                    .parse(holiday.dateOfOccasion!);

                            if (holidayDate.year == date.year &&
                                holidayDate.month == date.month &&
                                holidayDate.day == date.day) {
                              return holiday.holidayType ?? "";
                            }
                          } catch (e) {
                            debugPrint(
                              "HOLIDAY TYPE ERROR :: $e",
                            );
                          }
                        }

                        return "";
                      }

                      if (isHoliday(selected)) {
                        String holidayType = getHolidayType(selected);

                        if (holidayType == "GH") {
                          String holidayName = getHolidayName(selected);

                          showSnack(
                            "$holidayName holiday cannot be selected",
                          );

                          return;
                        }
                      }

                      selectedDay = selected;
                      focusedDay = focused;

                      Navigator.pop(context);

                      setState(() {
                        fromDateController.text =
                            DateFormat('dd-MMM-yyyy').format(selected);

                        mSelectedFromDateTime = selected;

                        toDateController.text = "";
                        noofDaysController.text = "";
                        differenceDays = 0;
                        isHalfDaySelected = false;
                        isFirstDayHalfAdded = false;
                        isSecondDayHalfAdded = false;
                      });
                    },
                    calendarStyle: CalendarStyle(
                      todayDecoration: const BoxDecoration(
                        color: Colors.orangeAccent,
                        shape: BoxShape.circle,
                      ),
                      selectedDecoration: BoxDecoration(
                        color: AppColors.primarySwatch,
                        shape: BoxShape.circle,
                      ),
                      weekendTextStyle: const TextStyle(
                        color: Colors.black,
                      ),
                    ),
                    calendarBuilders: CalendarBuilders(
                      defaultBuilder: (context, day, focusedDay) {
                        if (isHoliday(day)) {
                          return Container(
                            margin: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: getHolidayColor(day),
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${day.day}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        }

                        if (isSunday(day)) {
                          return Container(
                            margin: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: Colors.grey,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${day.day}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        }

                        if (isSecondSaturday(day)) {
                          return Container(
                            margin: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: Colors.grey,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${day.day}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        }

                        if (isTodayDate(day)) {
                          return Container(
                            margin: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: Colors.orangeAccent,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${day.day}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        }

                        return null;
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 10,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 14,
                          height: 14,
                          decoration: const BoxDecoration(
                            color: Colors.grey,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Text(
                          "Sunday / 2nd Saturday",
                          style: TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 14,
                          height: 14,
                          decoration: const BoxDecoration(
                            color: Colors.blue,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Text(
                          "General Holiday",
                          style: TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 14,
                          height: 14,
                          decoration: const BoxDecoration(
                            color: Colors.purple,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Text(
                          "Optional Holiday",
                          style: TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 14,
                          height: 14,
                          decoration: const BoxDecoration(
                            color: Colors.orangeAccent,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Text(
                          "Today",
                          style: TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _toPickDate(BuildContext context) async {
    final DateTime today = DateTime.now();

    DateTime focusedDay = mSelectedFromDateTime;
    DateTime? selectedDay;

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          contentPadding: const EdgeInsets.all(10),
          content: SizedBox(
            height: 480,
            width: 370,
            child: Column(
              children: [
                Expanded(
                  child: TableCalendar(
                    availableCalendarFormats: const {
                      CalendarFormat.month: 'Month',
                    },

                    headerStyle: const HeaderStyle(
                      formatButtonVisible: false,
                      titleCentered: true,
                    ),

                    /// START FROM SELECTED FROM DATE
                    firstDay: mSelectedFromDateTime,

                    lastDay: DateTime.now().add(
                      const Duration(days: 365),
                    ),

                    focusedDay: focusedDay,

                    selectedDayPredicate: (day) {
                      return isSameDay(selectedDay, day);
                    },

                    onDaySelected: (selected, focused) {
                      if (selected.isBefore(
                        DateTime(
                          mSelectedFromDateTime.year,
                          mSelectedFromDateTime.month,
                          mSelectedFromDateTime.day,
                        ),
                      )) {
                        showSnack(
                          "To Date should be greater than From Date",
                        );

                        return;
                      }

                      if (isSunday(selected)) {
                        showSnack(
                          "Sunday cannot be selected",
                        );

                        return;
                      }

                      if (isSecondSaturday(selected)) {
                        showSnack(
                          "2nd Saturday cannot be selected",
                        );

                        return;
                      }

                      String getHolidayType(DateTime date) {
                        for (var holiday
                            in mMasterHolidayProvider.holidayList) {
                          if (holiday.dateOfOccasion == null) {
                            continue;
                          }

                          try {
                            DateTime holidayDate =
                                DateFormat("M/d/yyyy hh:mm:ss a")
                                    .parse(holiday.dateOfOccasion!);

                            if (holidayDate.year == date.year &&
                                holidayDate.month == date.month &&
                                holidayDate.day == date.day) {
                              return holiday.holidayType ?? "";
                            }
                          } catch (e) {
                            debugPrint(
                              "HOLIDAY TYPE ERROR :: $e",
                            );
                          }
                        }

                        return "";
                      }

                      if (isHoliday(selected)) {
                        String holidayType = getHolidayType(selected);

                        if (holidayType == "GH") {
                          String holidayName = getHolidayName(selected);

                          showSnack(
                            "$holidayName holiday cannot be selected",
                          );

                          return;
                        }
                      }

                      selectedDay = selected;
                      focusedDay = focused;

                      Navigator.pop(context);

                      setState(() {
                        toDateController.text =
                            DateFormat('dd-MMM-yyyy').format(selected);

                        mSelectedToDateTime = selected;

                        differenceDays = calculateLeaveDays(
                          mSelectedFromDateTime,
                          mSelectedToDateTime,
                        );

                        noofDaysController.text = differenceDays.toString();

                        isHalfDaySelected = false;
                        isFirstDayHalfAdded = false;
                        isSecondDayHalfAdded = false;
                      });
                    },

                    calendarStyle: CalendarStyle(
                      todayDecoration: const BoxDecoration(
                        color: Colors.orangeAccent,
                        shape: BoxShape.circle,
                      ),
                      selectedDecoration: BoxDecoration(
                        color: AppColors.primarySwatch,
                        shape: BoxShape.circle,
                      ),
                      weekendTextStyle: const TextStyle(
                        color: Colors.black,
                      ),
                    ),

                    calendarBuilders: CalendarBuilders(
                      defaultBuilder: (context, day, focusedDay) {
                        if (isHoliday(day)) {
                          return Container(
                            margin: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: getHolidayColor(day),
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${day.day}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        }

                        if (isSunday(day)) {
                          return Container(
                            margin: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: Colors.grey,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${day.day}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        }

                        if (isSecondSaturday(day)) {
                          return Container(
                            margin: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: Colors.grey,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${day.day}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        }

                        if (isTodayDate(day)) {
                          return Container(
                            margin: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: Colors.orangeAccent,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${day.day}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        }

                        return null;
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 10,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 14,
                          height: 14,
                          decoration: const BoxDecoration(
                            color: Colors.grey,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Text(
                          "Sunday / 2nd Saturday",
                          style: TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 14,
                          height: 14,
                          decoration: const BoxDecoration(
                            color: Colors.blue,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Text(
                          "Holiday",
                          style: TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 14,
                          height: 14,
                          decoration: const BoxDecoration(
                            color: Colors.purple,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Text(
                          "Optional Holiday",
                          style: TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 14,
                          height: 14,
                          decoration: const BoxDecoration(
                            color: Colors.orangeAccent,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Text(
                          "Today",
                          style: TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  ///

  Widget _leavesTypeDropDown() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        CustomDropdown(
          isRequired: false,
          label: "Select Leave Type",
          items: mLeaveTypes.map((e) => e.leave_type ?? "").toList(),
          selectedValue: selectLeaveType,
          onChanged: (value) {
            setState(() {
              selectLeaveType = value!;
              final mSelectedReason = mLeaveTypes.firstWhere(
                (e) => e.leave_type == value,
                orElse: () => LeaveType("0", "Select Leave Type"),
              );
              selLeaveTypeValueID = mSelectedReason.id!;
              AppTextStyle.printBlue(selLeaveTypeValueID);
              if (selLeaveTypeValueID == "0") {
                noOfLeavesAvailable.value = "";
              } else if (selLeaveTypeValueID == "1") {
                double casualLeave = 0;
                if (mLeaveBalanceProvide
                        .leaveBalanceResp!.usercurrentleavebalance!.cLBalance ==
                    null) {
                  casualLeave = 0;
                } else {
                  casualLeave = double.parse(mLeaveBalanceProvide
                      .leaveBalanceResp!.usercurrentleavebalance!.cLBalance
                      .toString());
                }
                noOfLeavesAvailable.value =
                    "Available Casual Leaves ${casualLeave.toInt()}";
              } else if (selLeaveTypeValueID == "2") {
                double optionalHol = 0;
                if (mLeaveBalanceProvide
                        .leaveBalanceResp!.usercurrentleavebalance!.oHBalance ==
                    null) {
                  optionalHol = 0;
                } else {
                  optionalHol = double.parse(mLeaveBalanceProvide
                      .leaveBalanceResp!.usercurrentleavebalance!.oHBalance
                      .toString());
                }
                noOfLeavesAvailable.value =
                    "Available Optional Holidays ${optionalHol.toInt()}";
              }
            });
          },
        ),
        Container(
            width: double.infinity,
            margin: const EdgeInsets.only(right: 10),
            child: Text(
              noOfLeavesAvailable.value,
              style: TextStyle(color: Colors.red.shade300),
              textAlign: TextAlign.right,
            ))

        /*Flexible(
          flex: 2,
          child: ValueListenableBuilder(
            valueListenable: noOfLeavesAvailable,
            builder: (context, value, child) {
              return Container(
                width: 50,
                height: 50,
                margin: const EdgeInsets.only(top: 25),
                decoration: BoxDecoration(
                  color: AppColors.primarySwatch.shade300,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$value',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium!
                      .copyWith(color: Colors.white),
                ),
                alignment: Alignment.center,
              );
            }
          ),
        )*/

        /*CircleAvatar(
          radius: 25,
          backgroundColor: AppColors.primarySwatch.shade300,
          child: Text("2",style: Theme.of(context).textTheme.titleMedium!.copyWith(
            color: Colors.black
          ),
          ),*/
      ],
    );
  }

  @override
  void dispose() {
    fromDateController.dispose();
    toDateController.dispose();
    super.dispose();
  }

  Future<String?> showConfirmDialog(
      BuildContext context, Color bgColor, String name) {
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
                            //  getApproveAndRejectApi(id:scheduleID.toString(),flag: "",notification: "");
                            Navigator.pop(context);
                          },
                          child: const Text("Close"),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: bgColor,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () async {
                            Navigator.pop(context);
                            String mtimeinterval =
                                fromDateController.text.trim().toString() +
                                    " - " +
                                    toDateController.text.trim().toString();
                            Map<String, String> data = {
                              "request": "insert_leave",
                              "user_id": userId,
                              "reason": selectLeaveType,
                              "from_date": fromDateController.text,
                              "to_date": toDateController.text,
                              "no_of_days": noofDaysController.text,
                              "time_interwal": mtimeinterval
                            };
                            AppTextStyle.printGreen(data.toString());
                            showCustomLoader(mContext);
                            await mPushProvider.pushNotification(data);
                            _hideLoader(mContext);
                            showAlertInfo(mContext, Color(0xff60489c),
                                "Leave Applied Successfully");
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
  }

  Widget _profileRow() {
    return SizedBox(
      height: 100,
      width: double.infinity,
      child: Card(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    mAuthProvider.loginResp!.employeeDetails!.employeename!,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium!
                        .copyWith(color: Colors.black, letterSpacing: 1),
                  ),
                  Text(
                    mAuthProvider.loginResp!.employeeDetails!.designation!,
                    style: Theme.of(context).textTheme.titleMedium!.copyWith(
                        color: AppColors.primaryColor, letterSpacing: 1),
                  )
                ],
              ),
              Spacer(),
              Expanded(
                child: Container(
                  height: 70,
                  width: 70,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.primarySwatch,
                    image: DecorationImage(
                        image: AssetImage("assets/images/user.png")),
                    shape: BoxShape.circle,
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _profileWidget() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const CircleAvatar(
                radius: 35,
                backgroundImage: AssetImage("assets/images/user.png")),
            const SizedBox(width: 15),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mAuthProvider.loginResp!.employeeDetails!.employeename!,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium!
                      .copyWith(color: Colors.black, letterSpacing: 1),
                ),
                Text(
                  mAuthProvider.loginResp!.employeeDetails!.designation!,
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

  Widget _buildLeavesAvailableColumn() {
    return Row(
      children: [
        Expanded(
          child: _leaveCard("2", "Casual Leaves", Colors.green),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _leaveCard("5", "Optional Holiday", Colors.red),
        ),
      ],
    );
  }

  Widget _leaveCard(String count, String title, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            count,
            style: const TextStyle(
                fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white),
          )
        ],
      ),
    );
  }

  Widget _buildLeavesAvailableWidget() {
    return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white54,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(children: [
          Text(
            "Available Leaves",
            style: Theme.of(context).textTheme.titleMedium!,
          ),
          const Spacer(),
          Row(
            children: [
              Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.blueAccent,
                    ),
                    child: Text(
                      mLeaveBalanceProvide.leaveBalanceResp
                              ?.usercurrentleavebalance?.cLBalance
                              ?.toString() ??
                          "0",
                      style: Theme.of(context).textTheme.titleMedium!.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  Text(
                    "OH",
                    style: Theme.of(context).textTheme.titleMedium!.copyWith(
                          color: Colors.black,
                        ),
                  ),
                ],
              ),
              const SizedBox(
                width: 10,
              ),
              Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.purpleAccent,
                    ),
                    child: Text(
                      mLeaveBalanceProvide.leaveBalanceResp
                              ?.usercurrentleavebalance!.oHBalance ??
                          "0",
                      style: Theme.of(context).textTheme.titleMedium!.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  Text(
                    "CL",
                    style: Theme.of(context).textTheme.titleMedium!.copyWith(
                          color: Colors.black,
                        ),
                  ),
                ],
              ),
            ],
          ),
        ]));
  }

  Widget _buildOptionalHolidayCard(String title, String count, Color color) {
    return InkWell(
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 250),
        opacity: 1.0,
        child: Container(
          width: MediaQuery.of(context).size.width * .2,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Text(count,
                  style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
              Text(
                title,
                style: const TextStyle(fontSize: 12, color: Colors.white),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCasualLeaveCard(String title, String count, Color color) {
    return Container(
      width: MediaQuery.of(context).size.width * .2,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(count,
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.white)),
          Text(title,
              style: const TextStyle(fontSize: 12, color: Colors.white)),
        ],
      ),
    );
  }

  Future<String?> showAlertInfo(
      BuildContext context, Color bgColor, String message) {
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

  void _hideLoader(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  void showSnack(String msg, {bool error = true}) {
    scaffoldMessengerKey.currentState!.showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: error ? Colors.red.shade800 : Colors.green.shade800,
      ),
    );
  }

  void _showOkDialog(BuildContext context,
      {required String title,
      required String content,
      required int statusCode}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(content),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                if (statusCode == 200) Navigator.of(context).pop();
              },
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  String convertDateFormat(String inputDateString) {
    // 1. Define the input format
    final inputFormat = DateFormat('dd-MMM-yyyy');
    // 2. Parse the input string into a DateTime object
    DateTime dateTime = inputFormat.parse(inputDateString);
    // 3. Define the output format
    final outputFormat = DateFormat('yyyy-MM-dd');
    // 4. Format the DateTime object into the desired output string
    String outputDateString = outputFormat.format(dateTime);

    return outputDateString;
  }
}
