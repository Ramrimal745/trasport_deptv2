import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:trasport_dept/api_services/api_Controllers.dart';
import 'package:trasport_dept/models/HolidayModel.dart';
import 'package:trasport_dept/providers/master_holiday_provider.dart';
import 'package:trasport_dept/utils/global_colors.dart';

import '../utils/progressIndicator.dart';

class CurrentMonthCalendar extends StatefulWidget {
  const CurrentMonthCalendar({Key? key}) : super(key: key);

  @override
  State<CurrentMonthCalendar> createState() => _CurrentMonthCalendarState();
}

class _CurrentMonthCalendarState extends State<CurrentMonthCalendar> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  late MasterHolidayProvider mMasterHolidayProvider;

  late String userId;
  // Optimized Quick-Lookup Maps to prevent UI frame-drops
  final Map<String, Attendance> _mAttendanceMap = {};

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();

    WidgetsBinding.instance.addPostFrameCallback((_) async {

      _fetchDataForMonth(_focusedDay);

      final provider =
      Provider.of<MasterHolidayProvider>(
        context,
        listen: false,
      );

      await provider.getMasterHolidayList({});


      debugPrint(
        "HOLIDAY COUNT :: ${provider.holidayList.length}",
      );
    });


   /* WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Fetch initial data for the current month on startup
      _fetchDataForMonth(_focusedDay);
    });*/


  }

  /// Centralized method to handle API requests when the month updates
  Future<void> _fetchDataForMonth(DateTime targetMonth) async {
    showCustomLoaderLocal(context);
    try {
      final provider =
          Provider.of<MasterHolidayProvider>(context, listen: false);

      // 1. Prepare your Month Identifier payload (e.g., "5" for May, or "2026-05")
      final String monthId = targetMonth.month.toString();
      final String yearId = targetMonth.year.toString();

      // 2. Trigger your API updates
      // Assuming your provider handles both holiday and attendance logs:
      userId = await AppSettings.getData(
          AppSettings.USER_ID, SharedPreferenceIOType.STRING);

      await provider.getEmployeeworkingHoursReport({
        'EmployeeID': userId,
        'month': monthId,
        'year': yearId,
      });
      print("here in getting punch timings");

      // 3. Cache the parsed holiday strings into a hash-map for O(1) lightning-fast UI lookups
      _mAttendanceMap.clear();
      for (var mAttandance in provider.mAttendanceList!) {
        if (mAttandance.dates == null) continue;
        try {
          DateTime parsedDate =
              DateFormat("yyyy-MM-dd").parse(mAttandance.dates!);
          // Create a unique key string per date: "2026-05-22"
          String dateKey =
              "${parsedDate.year}-${parsedDate.month}-${parsedDate.day}";
          _mAttendanceMap[dateKey] = mAttandance;
        } catch (e) {
          debugPrint("PRE-PARSING ERROR :: $e");
        }
      }

      // 4. Force a clean rebuild now that new month data has arrived
      if (mounted) {
        setState(() {});
      }
      debugPrint(
          "DATA FETCHED FOR MONTH: $monthId, COUNT: ${provider.holidayList.length}");
    } catch (e) {
      debugPrint("FETCH ERROR :: $e");
    } finally {
      hideLocalLoader(context);
    }
  }

  // Instant map lookup replacing the expensive runtime `for` loop
  Attendance? getPunchTimeData(DateTime mDay) {
    String dateKey = "${mDay.year}-${mDay.month}-${mDay.day}";
    return _mAttendanceMap[dateKey];
  }



  String _getDayStatus(DateTime day) {
    final today = DateTime.now();
    final normalizedToday = DateTime(today.year, today.month, today.day);

    // 1. Check API Holiday status FIRST
    final holiday = getHolidayData(day);
    if (holiday != null) {
      if (holiday.holidayType == 'GH') return 'general_holiday';
      if (holiday.holidayType == 'OH') return 'optional_holiday';
    }

    // 2. Future dates
    if (day.isAfter(normalizedToday)) {
      return 'future';
    }

    // 3. Weekend Check: Sunday OR Second Saturday
    if (day.weekday == DateTime.sunday || _isSecondSaturday(day)) {
      return 'weekend';
    }

    // 4. Hardcoded Leave fallback
  /*  if (_getEventsForDay(day).contains('Leave')) {
      return 'leave';
    }*/


    // 5. Default Present
    return 'present';
  }


  MasterHolidaysList? getHolidayData(DateTime date) {
    if (mMasterHolidayProvider.holidayList.isEmpty) {
      return null;
    }

    for (var holiday in mMasterHolidayProvider.holidayList) {
      if (holiday.dateOfOccasion == null) continue;

      try {
        DateTime holidayDate = DateFormat("M/d/yyyy hh:mm:ss a").parse(holiday.dateOfOccasion!);

        if (holidayDate.year == date.year &&
            holidayDate.month == date.month &&
            holidayDate.day == date.day) {
          return holiday; // Returns the full object containing name and type
        }
      } catch (e) {
        debugPrint("DATE PARSE ERROR :: $e");
      }
    }

    return null;
  }

  bool _isSecondSaturday(DateTime date) {
    // Check if the day is a Saturday and its date falls in the 2nd week range (8th to 14th)
    return date.weekday == DateTime.saturday && date.day >= 8 && date.day <= 14;
  }


  @override
  Widget build(BuildContext context) {
    mMasterHolidayProvider = Provider.of<MasterHolidayProvider>(context, listen: true);
    final DateTime currentDateTimeYear = DateTime.now();
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: AppColors.primarySwatch,
        centerTitle: true,
        elevation: 0,
        title: const Text(
          'Attendance Report',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: InkWell(
          onTap: () => Navigator.pop(context),
          child: const Icon(
            Icons.arrow_back,
            color: Colors.white,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              /// Calendar
              TableCalendar(
                firstDay: DateTime.utc(currentDateTimeYear.year, 1, 1),
                lastDay: DateTime.utc(currentDateTimeYear.year, 12, 31),
                focusedDay: _focusedDay,
                selectedDayPredicate: (day) =>
                    isSameDay(_selectedDay, day),
                //eventLoader: _getEventsForDay,
                calendarFormat: CalendarFormat.month,
                startingDayOfWeek: StartingDayOfWeek.monday,

                /// Select day
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                },

                /// Swipe month
               /* onPageChanged: (focusedDay) {
                  _focusedDay = focusedDay;
                },*/

                /// CRITICAL FIX: Triggered when left/right arrows are pressed or months are swiped
                onPageChanged: (focusedDay) {
                  _focusedDay = focusedDay;
                  // Automatically trigger the new data fetch
                  // passing the context of the new month view
                  _fetchDataForMonth(focusedDay);
                },


                /// Header hidden (because screenshot has custom top UI)
                headerVisible: true,
                /// Header Style
                headerStyle: HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,

                  /// Month title style
                  titleTextStyle: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),

                  /// Left Chevron Icon
                  leftChevronIcon: const Icon(
                    Icons.chevron_left,
                    color: Colors.blue,
                    size: 30,
                  ),

                  /// Right Chevron Icon
                  rightChevronIcon: const Icon(
                    Icons.chevron_right,
                    color: Colors.blue,
                    size: 30,
                  ),

                  /// Padding around header
                  headerPadding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 8,
                  ),

                  /// Margins for icons
                  leftChevronMargin: const EdgeInsets.only(left: 8),
                  rightChevronMargin: const EdgeInsets.only(right: 8),

                  /// Optional icon padding
                  leftChevronPadding: const EdgeInsets.all(4),
                  rightChevronPadding: const EdgeInsets.all(4),
                ),


                /// Days of week
                daysOfWeekStyle: const DaysOfWeekStyle(
                  weekdayStyle: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                  weekendStyle: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),

                rowHeight: 90,

                /// Remove default decoration
                calendarStyle: CalendarStyle(
                  outsideDaysVisible: false,
                  isTodayHighlighted: false,
                  cellMargin: const EdgeInsets.all(3),
                  cellPadding: EdgeInsets.zero,
                  defaultDecoration: const BoxDecoration(
                    color: Colors.transparent,
                  ),
                  weekendDecoration: const BoxDecoration(
                    color: Colors.transparent,
                  ),
                  selectedDecoration: const BoxDecoration(
                    color: Colors.transparent,
                  ),
                  todayDecoration: const BoxDecoration(
                    color: Colors.transparent,
                  ),
                  defaultTextStyle:
                  const TextStyle(color: Colors.transparent),
                  weekendTextStyle:
                  const TextStyle(color: Colors.transparent),
                  selectedTextStyle:
                  const TextStyle(color: Colors.transparent),
                  todayTextStyle:
                  const TextStyle(color: Colors.transparent),
                ),

                /// Custom day cells
                calendarBuilders: CalendarBuilders(
                  defaultBuilder: (context, day, focusedDay) {
                    return _buildAttendanceDay(day);
                  },
                  todayBuilder: (context, day, focusedDay) {
                    return _buildAttendanceDay(day);
                  },
                  selectedBuilder:
                      (context, day, focusedDay) {
                    return _buildAttendanceDay(
                      day,
                      isSelected: true,
                    );
                  },
                  outsideBuilder:
                      (context, day, focusedDay) {
                    return const SizedBox.shrink();
                  },
                ),
              ),

              const SizedBox(height: 10,),

              //static description
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 10,
                children: [
                  ///
                  /// SUNDAY / 2ND SATURDAY
                  ///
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

                  ///
                  /// GENERAL HOLIDAY
                  ///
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

                  ///
                  /// OPTIONAL HOLIDAY
                  ///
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

                  ///
                  /// TODAY
                  ///
                 /* Row(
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
                  ),*/

                  ///
                  /// LoginTime
                  ///
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      Container(
                        width: 14,
                        height: 14,

                        decoration: const BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                        ),
                      ),

                      const SizedBox(width: 5),

                      const Text(
                        "Login Time",
                        style: TextStyle(fontSize: 11),
                      ),
                    ],
                  ),
                  ///
                  /// Logout time
                  ///
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      Container(
                        width: 14,
                        height: 14,

                        decoration: const BoxDecoration(
                          color: Colors.deepOrange,
                          shape: BoxShape.circle,
                        ),
                      ),

                      const SizedBox(width: 5),

                      const Text(
                        "Logout Time",
                        style: TextStyle(fontSize: 11),
                      ),
                    ],
                  ),

                  ///
                  /// time diffrence time
                  ///
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      Container(
                        width: 14,
                        height: 14,

                        decoration: const BoxDecoration(
                          color: AppColors.primarySwatch,
                          shape: BoxShape.circle,
                        ),
                      ),

                      const SizedBox(width: 5),

                      const Text(
                        "Time Difference",
                        style: TextStyle(fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }



  /// Calendar Day Widget
  /// Replace your existing _buildAttendanceDay() method with this code.

 /* Widget _buildAttendanceDay(DateTime day, {bool isSelected = false}) {
    final status = _getDayStatus(day);
    final holiday = getHolidayData(day); // Grab the holiday info for text rendering
    final mPunchTimeObj = getPunchTimeData(day);
    debugPrint("Punch Time :: $mPunchTimeObj");

    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final bool isToday = isSameDay(day, today);

    Color backgroundColor = Colors.white;

    /// Priority color rendering
    if (isToday) {
      backgroundColor = Colors.orangeAccent.shade100;
    } else if (status == 'general_holiday') {
      backgroundColor = Colors.blue.shade100;
    } else if (status == 'optional_holiday') {
      backgroundColor = Colors.purple.shade100;
    } else if (status == 'future') {
      backgroundColor = Colors.grey.shade200;
    } else if (status == 'weekend') {
      backgroundColor = Colors.grey.shade400;
    } else if (status == 'leave') {
      backgroundColor = Colors.red.shade100;
    }

    final bool isHolidayType = status == 'general_holiday' || status == 'optional_holiday' ;
   // final bool hideTimings = status == 'future' || isHolidayType ||status == 'weekend' || status == 'leave' ;
    final bool hideTimings = status == 'future' || status == 'leave';

    return Container(
      margin: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: isSelected ? Border.all(color: AppColors.primarySwatch, width: 2) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          /// Day Number
          Positioned(
            top: 8,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                '${day.day}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
          ),

          /// IF HOLIDAY: Display Occasion Name instead of punch logs
          if (isHolidayType
              && holiday != null
              && holiday.occasionName != null
               && (mPunchTimeObj == null ||
                  ((mPunchTimeObj.inTime ?? '').isEmpty &&
                      (mPunchTimeObj.outTime ?? '').isEmpty))

          )
            Positioned(
              top: 28,
              left: 4,
              right: 4,
              bottom: 4,
              child: Container(
                alignment: Alignment.center,
                child: Text(
                  holiday.occasionName!,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 8, // Kept small to fit inside the 90px row height grid cell
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),

          /// Total Time Widget (Only shows if NOT future/holiday)
          if (!hideTimings && mPunchTimeObj != null)
            Positioned(
              top: 26,
              left: 0,
              right: 0,
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  mPunchTimeObj.timeDiff??"",
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                    color: AppColors.primarySwatch,
                  ),
                ),
              ),
            ),

          /// Start and End Times (Only shows if NOT future/holiday)
          if (!hideTimings)
            Positioned(
              top: 40,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  Text(
                    mPunchTimeObj==null?'':mPunchTimeObj.inTime??"",
                    style: TextStyle(
                      fontSize: 10,
                      color: mPunchTimeObj?.inTime == 'No Show'
                          ? Colors.deepOrange
                          : Colors.green,
                      fontWeight: FontWeight.bold
                    ),
                  ),
                  Text(
                    mPunchTimeObj==null?'':mPunchTimeObj.outTime??"",
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.deepOrange,
                        fontWeight: FontWeight.bold
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }*/

  Widget _buildAttendanceDay(DateTime day, {bool isSelected = false}) {
    String status = _getDayStatus(day);
    final holiday = getHolidayData(day);
    final mPunchTimeObj = getPunchTimeData(day);

    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final bool isToday = isSameDay(day, today);

    Color backgroundColor = Colors.white;

    /// Priority color rendering
    if (isToday) {
      backgroundColor = Colors.orangeAccent.shade100;
    } else if (status == 'general_holiday') {
      backgroundColor = Colors.blue.shade100;
    } else if (status == 'optional_holiday') {
      backgroundColor = Colors.purple.shade100;
    } else if (status == 'future') {
      backgroundColor = Colors.grey.shade200;
    } else if (status == 'weekend') {
      backgroundColor = Colors.grey.shade400;
    } else if (status == 'leave') {
      backgroundColor = Colors.red.shade100;
    }

    final bool isHolidayType =
        status == 'general_holiday' || status == 'optional_holiday';

    final bool hideTimings =
        status == 'future' || status == 'leave';

    /// Attendance available if either InTime or OutTime exists
   /* final bool hasAttendance =
        mPunchTimeObj != null &&
            ((mPunchTimeObj.inTime?.trim().isNotEmpty ?? false) ||
                (mPunchTimeObj.outTime?.trim().isNotEmpty ?? false)
            );*/
    final bool hasAttendance =
        mPunchTimeObj != null &&
            (mPunchTimeObj.inTime?.trim() !="No Show");

    final bool leaveDayWithNoShow =
        mPunchTimeObj != null
            &&(mPunchTimeObj.inTime?.trim() =="No Show");

    return Container(
      margin: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: isSelected
            ? Border.all(
          color: AppColors.primarySwatch,
          width: 2,
        )
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          /// Day Number
          Positioned(
            top: 8,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                '${day.day}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
          ),

          /// Holiday Name
          /// Show only when no attendance data is available
          if (isHolidayType &&
              !hasAttendance &&
              holiday != null &&
              holiday.occasionName != null)
            Positioned(
              top: 28,
              left: 4,
              right: 4,
              bottom: 4,
              child: Container(
                alignment: Alignment.center,
                child: Text(
                  holiday.occasionName!,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),

          /// Time Difference
          if (!hideTimings && hasAttendance)
            Positioned(
              top: 26,
              left: 0,
              right: 0,
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  mPunchTimeObj?.timeDiff ?? "",
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                    color: AppColors.primarySwatch,
                  ),
                ),
              ),
            ),

          /// In Time / Out Time
          if (!hideTimings && hasAttendance)
            Positioned(
              top: 40,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  Text(
                    mPunchTimeObj?.inTime ?? "",
                    style: TextStyle(
                      fontSize: 10,
                      color: mPunchTimeObj?.inTime == 'No Show'
                          ? Colors.deepOrange
                          : Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    mPunchTimeObj?.outTime ?? "",
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.deepOrange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

          if (leaveDayWithNoShow
              && !isHolidayType
              && status != 'future'
              && status != 'weekend')
            Positioned(
              top: 40,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  Text(
                    'No Show',
                    style: TextStyle(
                      fontSize: 10,
                      color:  Colors.deepOrange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String? getHolidayType(DateTime date) {
    if (mMasterHolidayProvider.holidayList.isEmpty) {
      return null;
    }

    for (var holiday in mMasterHolidayProvider.holidayList) {
      if (holiday.dateOfOccasion == null) continue;

      try {
        // Your API string pattern: "1/1/2026 12:00:00 AM"
        DateTime holidayDate = DateFormat("M/d/yyyy hh:mm:ss a").parse(holiday.dateOfOccasion!);

        if (holidayDate.year == date.year &&
            holidayDate.month == date.month &&
            holidayDate.day == date.day) {
          return holiday.holidayType; // Returns "GH" or "OH"
        }
      } catch (e) {
        debugPrint("DATE PARSE ERROR :: $e");
      }
    }

    return null;
  }

  void showCustomLoaderLocal(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      },
    );
  }

  void hideLocalLoader(BuildContext context) {
    if (Navigator.canPop(context)) {
      Navigator.of(context, rootNavigator: true).pop();
    }

  }






}