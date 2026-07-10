
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trasport_dept/api_services/api_Controllers.dart';
import 'package:trasport_dept/providers/apply_leave_provider.dart';
import 'package:trasport_dept/providers/attendance_report_provider.dart';
import 'package:trasport_dept/providers/firebase_notification_provider.dart';
import 'package:trasport_dept/providers/leave_approval_provider.dart';
import 'package:trasport_dept/providers/leave_balance_provider.dart';
import 'package:trasport_dept/providers/master_holiday_provider.dart';
import 'package:trasport_dept/providers/mis_provider.dart';
import 'package:trasport_dept/providers/profile_image_provider.dart';
import 'package:trasport_dept/repositories/apply_leave_break_repository.dart';
import 'package:trasport_dept/repositories/attendance_report_repository.dart';
import 'package:trasport_dept/repositories/auth_repository.dart';
import 'package:trasport_dept/repositories/holiday_list_repositiry.dart';
import 'package:trasport_dept/repositories/infinet_repository.dart';
import 'package:trasport_dept/repositories/leave_approval_repository.dart';
import 'package:trasport_dept/repositories/leave_balance_repository.dart';
import 'package:trasport_dept/repositories/mis_repository.dart';
import 'package:trasport_dept/repositories/notifications_repository.dart';
import 'package:trasport_dept/route_helper.dart';
import 'package:trasport_dept/utils/deviceInfo.dart';

import 'notifications/notification_helper.dart';
import 'providers/AuthProvider.dart';



final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
final navigationKey = GlobalKey<NavigatorState>();



void main() async{
  WidgetsFlutterBinding.ensureInitialized();

  await NotificationHelper.initialize();

  await AppSettings.loadAppDataToRunTimeVariables();
  await FireBaseCore.init();

  runApp(const MyApp());
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
        providers: [
          Provider(create: (context)=>NotificationsRepository()),
          ChangeNotifierProvider(create: (context)=>FirebaseNotificationProvider(context.read<NotificationsRepository>())),
          Provider(create: (context)=>AuthRepository()),
          ChangeNotifierProvider(create: (context)=>AuthProvider(context.read<AuthRepository>())),
          Provider(create: (context)=>MISRepository()),
          ChangeNotifierProvider(create: (context)=>MISProvider(context.read<MISRepository>())),
          Provider(create: (context)=>LeaveApprovalRepository()),
          ChangeNotifierProvider(create: (context)=>LeaveApprovalProvider(context.read<LeaveApprovalRepository>())),
          Provider(create: (context)=>ApplyLeaveBreakRepository()),
          ChangeNotifierProvider(create: (context)=>ApplyLeaveBreakProvider(context.read<ApplyLeaveBreakRepository>())),
          Provider(create: (context)=>LeaveBalanceRepository()),
          ChangeNotifierProvider(create: (context)=>LeaveBalanceProvider(context.read<LeaveBalanceRepository>())),
          ChangeNotifierProvider(create: (context)=>ProfileProvider()),



          Provider(create: (context) => MasterHolidayRepository(),),
          ChangeNotifierProvider(create: (context)=>MasterHolidayProvider(context.read<MasterHolidayRepository>())),



          Provider(create: (context) => AttendanceReportRepository(),),
          ChangeNotifierProvider(create: (context)=>AttendanceReportProvider(context.read<AttendanceReportRepository>())),



        ],
      child: MaterialApp(
        title: 'TGTD',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        routes: RouteHelper.routes(),
        scaffoldMessengerKey: scaffoldMessengerKey,
        navigatorKey: navigationKey,
      ),
    );
  }
}


