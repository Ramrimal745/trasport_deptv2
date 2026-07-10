import 'package:trasport_dept/api_services/api_Controllers.dart';

class LeavesRepository{

  LeavesRepository();

  Future<dynamic> getLeavesReport(Map<String,dynamic> data) async{
    return await AppSettings.callFormURLEncodePostAPI(
        payload: data,
        url: AppSettings.host
    );
  }
}