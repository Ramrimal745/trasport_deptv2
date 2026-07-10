import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:trasport_dept/api_services/api_Controllers.dart';
import 'package:trasport_dept/components/ConfirmationDialog.dart';
import 'package:trasport_dept/components/showOkDialog.dart';
import 'package:trasport_dept/main.dart';
import 'package:trasport_dept/models/common_response.dart';
import 'package:trasport_dept/models/mis_resp_model.dart';
import 'package:trasport_dept/providers/AuthProvider.dart';
import 'package:trasport_dept/providers/leave_approval_provider.dart';
import 'package:trasport_dept/providers/mis_provider.dart';
import 'package:trasport_dept/ui_screens/item_leave_approval.dart';
import 'package:trasport_dept/ui_screens/item_mis_data.dart';
import 'package:trasport_dept/utils/global_colors.dart';
import 'package:trasport_dept/utils/progressIndicator.dart';

class LeaveApprovals extends StatefulWidget {
  const LeaveApprovals({super.key});

  @override
  State<LeaveApprovals> createState() => _LeaveApprovalsState();
}

class _LeaveApprovalsState extends State<LeaveApprovals> {
  late LeaveApprovalProvider leaveApprovalProvider;
  String userId = "";
  DateTime? selectedFromDate,selectedToDate;

  @override
  void initState() {
    super.initState();
    final DateTime today = DateTime.now();
    String todayDate = DateFormat('yyyy-MM-dd').format(today);
    // Start of the month
    DateTime startOfMonth = DateTime(today.year, today.month, 1);
    String startOfMonthDate = DateFormat('yyyy-MM-dd').format(startOfMonth);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Map<String,dynamic> data = {
        "fromdate":startOfMonthDate,
        "todate":todayDate,
        "employeeid": userId,
      };
      context.read<LeaveApprovalProvider>().getLeaveApprovalReport(data);
    });
  }

  Future<void> getLeavesData() async{
    final DateTime today = DateTime.now();
    String todayDate = DateFormat('yyyy-MM-dd').format(today);
    // Start of the month
    DateTime startOfMonth = DateTime(today.year, today.month, 1);
    String startOfMonthDate = DateFormat('yyyy-MM-dd').format(startOfMonth);

      Map<String,dynamic> data = {
        "fromdate":startOfMonthDate,
        "todate":todayDate,
        "employeeid": userId,
      };
      context.read<LeaveApprovalProvider>().getLeaveApprovalReport(data);
  }


  @override
  Widget build(BuildContext context) {
    leaveApprovalProvider = context.watch<LeaveApprovalProvider>();
    userId = context.read<AuthProvider>().loginResp!.employeeDetails!.loginid ?? "";
    print(userId);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primarySwatch,
        title: Text("Leave Approvals",style: TextStyle(color: Colors.white),),
        centerTitle: true,
        leading: InkWell(
            onTap: (){
              Navigator.pop(context);
            },
            child: Icon(Icons.arrow_back,color: Colors.white,)
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
                'assets/images/bg_screen.jpg',
                fit: BoxFit.cover
            ),
          ),
          _leaveApprovalListView()
        ],
      ),
    );
  }

  Widget _leaveApprovalListView() {
    if (leaveApprovalProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    // 2. Check if the list is null or empty safely
    if (leaveApprovalProvider.leaveApprovalList == null
        || leaveApprovalProvider.leaveApprovalList!.isEmpty) {
      return Center(
        child: Text(
          "No Data Found",
          style: Theme.of(context).textTheme.titleMedium!.copyWith(
            color: Colors.brown,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    return ListView.builder(
        itemCount: leaveApprovalProvider.leaveApprovalList!.length,
        itemBuilder: (context, index) {
          LeaveObject mData = leaveApprovalProvider.leaveApprovalList![index];
          print(mData.reason);
          return ItemLeaveApproval(
             indexValue: index+1,
             itemObject:  leaveApprovalProvider.leaveApprovalList![index],
              color: pastel(index),
              onAcceptOrReject: onAcceptOrRejectPressed,
          );
        });
  }

  Future<void> onAcceptOrRejectPressed(LeaveObject item,bool isAccept) async {
    final isConfirm =
        await CustomConfirmationDialog.show(
          context,
          title: isAccept?'Accept':'Reject?',
          content: 'Are you sure you want to ${isAccept?'Accept':'Reject'}',
          confirmText: 'Yes',
          cancelText: 'No',
        ) ??
            false;
    if (isConfirm) {
      Map<String, dynamic> data = {
        "leaverequestid": item.leaveRequestID,
        "leavestatus": isAccept?AppSettings.ACCEPT_LEAVE:AppSettings.REJECT_LEAVE,
        "employeeid": item.employeeID,
        "leaveincharge": item.selectedInchargeEmployeeID,
      };
      showCustomLoader(context);
      CommonResponse? resp = await leaveApprovalProvider.rejectOrAcceptLeave(data);
      _hideLoader(context);
      if (resp != null) {
        if (resp.statuscode == 200) {
          showOkNonDismissableDialog(message: resp.message,onOk: getLeavesData);
        } else {
          showOkNonDismissableDialog(message: resp.message);
        }
      }
    }
  }



  // Future<void> onAcceptOrRejectPressed(
  //     LeaveObject item,
  //     bool isAccept,
  //     ) async {
  //
  //   final isConfirm =
  //       await CustomConfirmationDialog.show(
  //         context,
  //         title: isAccept ? 'Approve' : 'Reject',
  //         content:
  //         'Are you sure you want to ${isAccept ? 'Approve' : 'Reject'}?',
  //         confirmText: 'Yes',
  //         cancelText: 'No',
  //       ) ??
  //           false;
  //
  //   if (!isConfirm) return;
  //
  //   Map<String, dynamic> data = {
  //     "leaverequestid": item.leaveRequestID ?? "",
  //
  //     "leavestatus":
  //     isAccept
  //         ? AppSettings.ACCEPT_LEAVE
  //         : AppSettings.REJECT_LEAVE,
  //
  //     "employeeid": userId,
  //
  //     "leaveincharge": userId,
  //   };
  //
  //   print("REQUEST DATA :: $data");
  //
  //   showCustomLoader(context);
  //
  //   CommonResponse? resp =
  //   await leaveApprovalProvider.rejectOrAcceptLeave(data);
  //
  //   _hideLoader(context);
  //
  //   if (resp != null) {
  //     showOkNonDismissableDialog(
  //       message: resp.message ?? "Success",
  //       onOk: () async {
  //         Navigator.pop(context);
  //         await getLeavesData();
  //       },
  //     );
  //   }
  // }









  Color pastel(int index) {
    final baseColor = Colors.primaries[index % Colors.primaries.length];
    return baseColor.shade700;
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

  void _hideLoader(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  Future<void> showOkNonDismissableDialog({
    required String message,
    VoidCallback? onOk
  }) async {
    showDialog<String>(
        context: navigationKey.currentState!.context,
        barrierColor: Colors.black12,
        barrierDismissible: false,
        builder: (context) {
          return Dialog(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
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
                    child: Text("TGTD", style: Theme
                        .of(context)
                        .textTheme
                        .titleMedium!
                        .copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold
                    ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Text(
                    message,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 24),
                Center(

                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      onOk?.call();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                      padding: const EdgeInsets.symmetric(
                          vertical: 12, horizontal: 10),
                    ),
                    child: const Text(
                      "OK",
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        }
    );
  }
}


