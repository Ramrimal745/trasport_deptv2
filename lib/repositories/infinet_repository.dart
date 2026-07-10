import 'package:trasport_dept/api_services/api_Controllers.dart';
import 'package:trasport_dept/models/mis_resp_model.dart';

class InfinetRepository{

  InfinetRepository();

  Future<dynamic> getLeaveApprovalByLimit(Map<String,dynamic> data) async{
    return await AppSettings.callFormURLEncodePostAPI(
        payload: data,
      url: AppSettings.testHost,
    );
  }

}