import 'package:flutter/material.dart';
import 'package:trasport_dept/auth/login_page.dart';
import 'package:trasport_dept/splash_screen.dart';
import 'package:trasport_dept/ui_screens/AttendanceReports.dart';
import 'package:trasport_dept/ui_screens/apply_break.dart';
import 'package:trasport_dept/ui_screens/apply_laeave.dart';
import 'package:trasport_dept/ui_screens/biometric_screen.dart';
import 'package:trasport_dept/auth/create_mpin.dart';
import 'package:trasport_dept/ui_screens/current_month_calendar.dart';
import 'package:trasport_dept/ui_screens/dashboard.dart';
import 'package:trasport_dept/ui_screens/leave_approvals.dart';
import 'package:trasport_dept/ui_screens/location_screen.dart';
import 'package:trasport_dept/ui_screens/mis_screen.dart';
import 'package:trasport_dept/ui_screens/newtest.dart';
import 'package:trasport_dept/ui_screens/settigs_screen.dart';
import 'package:trasport_dept/ui_screens/splash_screen_three.dart';
import 'package:trasport_dept/ui_screens/splash_screen_two.dart';
import 'package:trasport_dept/ui_screens/test.dart';

import 'auth/verify_user.dart';

class RouteHelper{
  static String initial = "/";
  static String verifyUser = "/verifyUser";
  static String location_page = "/location";
  static String apply_break = "/applybreak";
  static String dashboard = "/dashboard";
  static String createMPIN = "/createMPIN";
  static String loginWithMPIN = "/loginWithMPIN";
  static String forgotMPIN = "/forgotMPIN";
  static String biometric_screen = "/biometrics";
  static String settings_screen = "/settings";
  static String apply_leave = "/applyLeave";
  static String apply_leave_new = "/applyLeaveNew";
  static String calendar_current = "/currentMonth";
  static String leave_approvals = "/leaveApprovals";

  /// New Attendance_Report :--

  static String attendance_reports = "/attendanceReports";


  static String leave_history = "/leaveHistory";
  static String mis_screen = "/mis";
  static String error = "/error";

  static Map<String,WidgetBuilder> routes() =>{
    initial: (context) =>  SplashScreenThree(),
    location_page: (context) =>  LocationScreen(),
    verifyUser: (context) =>  VerifyUser(),
    dashboard: (context) =>  Dashboard(),
    createMPIN: (context) => CreateMpin(),
    loginWithMPIN: (context) => LoginPage(),
    settings_screen: (context) => SettigsScreen(),
    forgotMPIN: (context) => CreateMpin(),
    apply_leave: (context) => ApplyLaeave(),
    apply_break: (context) => ApplyBreak(),
    mis_screen: (context) => MisScreen(),
    calendar_current: (context) => CurrentMonthCalendar(),
    leave_approvals:(context) => LeaveApprovals(),
    attendance_reports:(context)  => Attendancereports(),
    leave_history:(context) => LeaveHistoryScreen(),
    biometric_screen:(context) => BiometricScreen()

  };




}