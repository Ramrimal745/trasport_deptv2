import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:trasport_dept/api_services/api_Controllers.dart';
import 'package:trasport_dept/models/leave_balance_resp.dart';
import 'package:trasport_dept/providers/AuthProvider.dart';
import 'package:trasport_dept/providers/leave_balance_provider.dart';
import 'package:trasport_dept/route_helper.dart';
import 'package:trasport_dept/ui_screens/item_dashboard.dart';
import 'package:trasport_dept/utils/exit_AppUi.dart';
import 'package:trasport_dept/utils/global_colors.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  late AuthProvider mProvider;
  String? employeeId,employeeName;
  Map<String, String> routeMap = {
    "1": RouteHelper.apply_break,
    "2": RouteHelper.apply_leave,
    "3": RouteHelper.mis_screen,
    "4": RouteHelper.leave_approvals,
    "5": RouteHelper.attendance_reports,
    "6": RouteHelper.calendar_current,
  };

  Map<String, String> imageMap = {
    "1": "break.png",
    "2": "attendance.png",
    "3": "mis.png",
    "4": "approved.png",
    "5": "schedule.png",
    "6": "attendance_img.png",
  };

  Future<bool> _onWillPop(BuildContext context) async {
    bool? shouldExit = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AnimatedDialog(),
    );
    return shouldExit ?? false;
  }



  @override
  Widget build(BuildContext context) {
    mProvider = Provider.of<AuthProvider>(context, listen: false);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryColor,
        centerTitle: true,
        elevation: 5,
        title: Text(
          "Dashboard",
          style: TextStyle(color: Colors.white),
        ),
        // leading: GestureDetector(
        //     onTap: () async{
        //       final shouldExit = await _onWillPop(context);
        //       if (shouldExit && context.mounted) {
        //         // If we manually want to let them leave now:
        //         Navigator.pop(context);
        //       }
        //     },
        //     child: Icon(
        //       Icons.arrow_back,
        //       color: Colors.white,
        //     )),



        leading:

        GestureDetector(
            onTap: () async{
              final shouldExit = await _onWillPop(context);
              // if (shouldExit && context.mounted) {
              //   Navigator.pop(context);
              // }


              if (shouldExit && context.mounted) {

                if (Theme.of(context).platform == TargetPlatform.android) {
                  SystemNavigator.pop();
                }
                else {

                  Future.delayed(const Duration(milliseconds: 200), () {
                    exit(0);
                  });

                }
              }
            },
            child: Icon(
              Icons.arrow_back,
              color: Colors.white,
            )),


        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: InkWell(
                onTap: () {
                  Navigator.pushNamed(context, RouteHelper.settings_screen);
                },
                child: Icon(
                  Icons.settings,
                  color: Colors.white,
                )),
          )
        ],
      ),
      body: Stack(
        children: [
          // PopScope(
          //   canPop: false,
          // onPopInvokedWithResult: (bool didPop, Object? result) async {
          //   if (didPop) return;
          //   // Your logic to check if the user should exit
          //   final shouldExit = await _onWillPop(context);
          //   if (shouldExit && context.mounted) {
          //     // If we manually want to let them leave now:
          //     Navigator.of(context).pop(result);
          //   }
          // },
          //     child: const SizedBox()
          // ),





          PopScope(
              canPop: false,
              onPopInvokedWithResult: (bool didPop, Object? result) async {
                if (didPop) return;
                // Your logic to check if the user should exit
                final shouldExit = await _onWillPop(context);
                if (shouldExit && context.mounted) {
                  // If we manually want to let them leave now:
                  SystemNavigator.pop();
                  //Navigator.of(context).pop(result);
                }
              },
              child: const SizedBox()
          ),







          Positioned.fill(
            child: Image.asset(
              'assets/images/bg_screen.jpg',
              fit: BoxFit
                  .fill, // makes sure the image fills the entire background
            ),
          ),
          Column(
            children: [
              _profileWidget(),
              const SizedBox(
                height: 20,
              ),
              Expanded(child: _dynamicDashboard()),
              _signatureWidge(),
            ],
          )
        ],
      ),
    );
  }

  Widget _dynamicDashboard(){
   return  Padding(
     padding: const EdgeInsets.only(left: 10, right: 10),
     child: GridView.count(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 20,
        children: mProvider.dashboardItems!.map((menu) {

          return GestureDetector(
            onTap: () {
              if(menu.menuId =="2"){
                double? casualLeaveBalance = double.tryParse(mProvider.loginResp!.employeeDetails!.casualLeaves!);
                double? optionalLeaveBalance = double.tryParse(mProvider.loginResp!.employeeDetails!.optionalHolidays!);
                if(casualLeaveBalance!>0.0
                    || optionalLeaveBalance! >0.0) {
                  Navigator.pushNamed(context, RouteHelper.apply_leave);
                }else{
                  AppSettings.displayLongErrorToast("Leaves not available");
                }
              }else{
                Navigator.pushNamed(
                  context,
                  routeMap[menu.menuId] ?? "",
                );
              }
            },
            child: ItemDashboard(
              image: imageMap[menu.menuId] ?? "default.png",
              title: menu.menuName!,
            ),
          );

        }).toList(),
      ),
   );
  }

  Widget _dashboardItems() {
    return Padding(
      padding: const EdgeInsets.only(left: 10, right: 10),
      child: GridView.count(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 20,
        children: [
          GestureDetector(
              onTap: () async {
                Navigator.pushNamed(context, RouteHelper.apply_break);
              },
              child:
                  ItemDashboard(image: "break.png", title: "Apply for Break")),
          GestureDetector(
              onTap: () {
                  double? casualLeaveBalance = double.tryParse(mProvider.loginResp!.employeeDetails!.casualLeaves!);
                  double? optionalLeaveBalance = double.tryParse(mProvider.loginResp!.employeeDetails!.optionalHolidays!);
                  if(casualLeaveBalance!>0.0
                  || optionalLeaveBalance! >0.0) {
                    Navigator.pushNamed(context, RouteHelper.apply_leave);
                  }else{
                    AppSettings.displayLongErrorToast("Leaves not available");
                  }
                /*String employeeId = await AppSettings.getData(AppSettings.USER_ID, SharedPreferenceIOType.STRING);
                Map<String,String> data  = {
                  "employeeid": employeeId,
                };
                LeaveBalanceResp? mLeaveBalance =await Provider.of<LeaveBalanceProvider>(context,listen: false).getEmpCurrentLeaveBalance(data);
                if(mLeaveBalance != null){
                  if(mLeaveBalance.statuscode == 200){
                    double? casualLeaveBalance = double.tryParse(mLeaveBalance.usercurrentleavebalance!.cLBalance!);
                    double? optionalLeaveBalance = double.tryParse(mLeaveBalance.usercurrentleavebalance!.oHBalance!);
                    if(casualLeaveBalance!>0.0
                        || optionalLeaveBalance! >0.0){
                      Navigator.pushNamed(context, RouteHelper.apply_leave);
                    }else{
                      AppSettings.displayLongErrorToast("No Leaves Available");
                    }
                  }
                }else{
                  AppSettings.displayLongErrorToast("Unable to fetch Leave Balance");
                }*/

              },
              child:
                  ItemDashboard(image: "attendance.png", title: "Apply Leave")
          ),

          GestureDetector(
              onTap: () {
                Navigator.pushNamed(context, RouteHelper.mis_screen);
              },
              child: ItemDashboard(image: "mis.png", title: "Leave History")),
          GestureDetector(
              onTap: () {
                Navigator.pushNamed(context, RouteHelper.leave_approvals);
              },
              child: ItemDashboard(image: "approved.png", title: "Leave Approval")
          ),

          Visibility(
            visible: false,
            child: GestureDetector(
                onTap: () {
                  Navigator.pushNamed(context, RouteHelper.apply_leave_new);
                },
                child: ItemDashboard(image: "calendar.png", title: "Attendance")
            ),
          ),
          GestureDetector(
              onTap: () {
                Navigator.pushNamed(context, RouteHelper.attendance_reports);
              },
              child: ItemDashboard(image: "schedule.png", title: "Attendance\n Report")
          ),

        ],
      ),
    );
  }

  Widget _profileWidget() {
    return Container(
      height: 120,
      decoration: BoxDecoration(
          color: AppColors.primaryColor,
          borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(50),
              bottomRight: Radius.circular(50)),
        gradient: const LinearGradient(
          colors: [Color(0xFFB7643A), Color(0xFFD28A63)],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    mProvider.loginResp != null
                        ? mProvider.loginResp!.employeeDetails!.employeename
                            .toString()
                        : "Employee Name",
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium!
                        .copyWith(color: Colors.white, letterSpacing: 1.5),
                  ),
                  Text(
                    mProvider.loginResp != null
                        ? mProvider.loginResp!.employeeDetails!.designation
                            .toString()
                        : "Designation",
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium!
                        .copyWith(color: Colors.white, letterSpacing: 1),
                    softWrap: true,
                  )
                ],
              ),
            ),
            CircleAvatar(
              radius: 40,
              backgroundImage: AssetImage("assets/images/user.png"),
            )
          ],
        ),
      ),
    );
  }

  Widget _signatureWidge() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(
            fontSize: 16,
            color: Colors.black54,
          ),
          children: [
            const TextSpan(text: 'Designed & Developed By '),
            TextSpan(
              text: 'APTOnline',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.blue[800], // Darker blue for APTOnline
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildExitAlert() {
    return AlertDialog(
      title: const Text('Exit App'),
      content: const Text('Are you sure you want to exit the app?'),
      actions: <Widget>[
        TextButton(
          onPressed: () {
            // User chose to stay, dismiss dialog and return false
            Navigator.of(context).pop(false);
          },
          child: const Text('No', style: TextStyle(color: Colors.grey)),
        ),
        ElevatedButton(
          onPressed: () {
            // User confirmed exit, dismiss dialog and return true
            Navigator.of(context).pop(true);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red, // Highlight the exit action
            foregroundColor: Colors.white,
          ),
          child: const Text('Yes'),
        ),
      ],
    );
  }






}





