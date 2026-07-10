import 'package:trasport_dept/api_services/api_Controllers.dart';
import 'package:trasport_dept/providers/firebase_notification_provider.dart';

class LeaveBalanceRepository{

  LeaveBalanceRepository();

  Future<dynamic> getEmployeeCurrentLeaveBalance(Map<String, dynamic> data) async {
    return await AppSettings.callRemotePostAPI(
        payload: data,
        url: AppSettings.api['FetchEmployeeCurrentLeaveBalance'],
        urlRef: 'FetchEmployeeCurrentLeaveBalance',
    );
  }
}