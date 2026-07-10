import 'package:trasport_dept/api_services/api_Controllers.dart';
import 'package:trasport_dept/models/mis_resp_model.dart';

class MISRepository{

  MISRepository();

  Future<dynamic> getMISReport(Map<String,dynamic> data) async{
    return await AppSettings.callRemotePostAPI(
        payload: data,
      url: AppSettings.api['LeaveHistory'],
      urlRef: 'LeaveHistory',
    );
  }
}