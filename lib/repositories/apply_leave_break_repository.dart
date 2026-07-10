import 'package:trasport_dept/api_services/api_Controllers.dart';
import 'package:trasport_dept/providers/firebase_notification_provider.dart';

class ApplyLeaveBreakRepository{

  ApplyLeaveBreakRepository();

  Future<dynamic> applyLeave(Map<String, dynamic> data) async {
    return await AppSettings.callRemotePostAPI(
        payload: data,
        url: AppSettings.api['APPLY_LEAVE'],
        urlRef: 'APPLY_LEAVE',
    );
  }

  Future<dynamic> applyBreak(Map<String, dynamic> data) async {
    return await AppSettings.callRemotePostAPI(
      payload: data,
      url: AppSettings.api['APPLY_BREAK'],
      urlRef: 'APPLY_BREAK',
    );
  }
}