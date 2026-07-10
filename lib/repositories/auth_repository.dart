import 'package:http/http.dart';
import 'package:trasport_dept/api_services/api_Controllers.dart';

class AuthRepository {

  AuthRepository();

  Future<dynamic> createMPIN(Map<String, dynamic> data) async {
    return await AppSettings.callRemotePostAPI(
        payload: data,
        urlRef: 'CreateMPIN',
        url: AppSettings.api['CreateMPIN']

    );
  }

  Future<dynamic> loginWithMPIN(Map<String,dynamic> data) async{
    return await AppSettings.callRemotePostAPI(
        payload: data,
        urlRef: 'UserLoginWithMPIN',
        url: AppSettings.api['UserLoginWithMPIN']
    );
  }

  Future<dynamic> verifyUser(Map<String,dynamic> data) async{
    return await AppSettings.callRemotePostAPI(
        payload: data,
        url: AppSettings.api['VERIFY_USER'],
        urlRef: 'VERIFY_USER',
    );
  }

  Future<dynamic> updateFirebaseRegID(Map<String,dynamic> data) async{
    return await AppSettings.callFormURLEncodePostAPI(
        payload: data,
        url: AppSettings.host
    );
  }


}