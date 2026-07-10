import 'package:trasport_dept/api_services/api_Controllers.dart';
import 'package:trasport_dept/models/mis_resp_model.dart';

class LeaveApprovalRepository{

  LeaveApprovalRepository();

  Future<dynamic> getLeaveApprovalReport(Map<String,dynamic> data) async{
    return await AppSettings.callRemotePostAPI(
        payload: data,
      url: AppSettings.api['EmployeeLeaveHistoryReport'],
      urlRef: 'EmployeeLeaveHistoryReport',
    );
  }

  Future<dynamic> rejectLeave(Map<String,dynamic> data) async{
    return await AppSettings.callRemotePostAPI(
      payload: data,
      url: AppSettings.api['EmployeeLeaveApprovalInsert'],
      urlRef: 'EmployeeLeaveApprovalInsert',
    );

  }
}