import 'package:flutter/cupertino.dart';
import 'package:trasport_dept/models/send_notification_response.dart';

import '../api_services/api_Controllers.dart';
import '../repositories/notifications_repository.dart';

class FirebaseNotificationProvider with ChangeNotifier{

    NotificationsRepository notificationsRepository;
    bool isLoading = false;

    FirebaseNotificationProvider(this.notificationsRepository);

    Future<dynamic> pushNotification(Map<String,dynamic> data) async{
      isLoading = true;
      notifyListeners();
      await notificationsRepository.pushNotification(data);
      isLoading = false;
      notifyListeners();
    }






}