import 'package:trasport_dept/api_services/api_Controllers.dart';
import 'package:trasport_dept/providers/firebase_notification_provider.dart';

class NotificationsRepository{

  NotificationsRepository();

  Future<dynamic> pushNotification(Map<String, dynamic> data) async {
    return await AppSettings.callFormURLEncodePostAPI(
        payload: data,
        url: AppSettings.host
    );
  }
}