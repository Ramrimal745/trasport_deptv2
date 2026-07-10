import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationHelper{
  static final notification = FlutterLocalNotificationsPlugin();
  
  static initialize() async{
    AndroidInitializationSettings androidInitializationSettings = AndroidInitializationSettings("@mipmap/ic_launcher");
    DarwinInitializationSettings darwinInitializationSettings = DarwinInitializationSettings();
    InitializationSettings initializationSettings = InitializationSettings(
      android: androidInitializationSettings,
      iOS: darwinInitializationSettings
    );
    notification.initialize(initializationSettings);
    if(Platform.isAndroid){
      await notification.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
    }else{
      await notification.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()?.requestPermissions();
    }
  }

  static show(RemoteMessage message) async{
    String reason = message.data['reason'];
    String person = message.data['person_name'];
    String timeInterval = message.data['time_interval'];
    print(reason);
    print(person);
    print(timeInterval);
    final InboxStyleInformation inboxStyle =
    InboxStyleInformation(
      [
        'From: ${message.data['person_name'] ?? 'N/A'}',
        'Reason: ${message.data['reason'] ?? 'N/A'}',
        'Time Interval: ${message.data['time_interval'] ?? 'N/A'}',
      ],
      contentTitle: 'New Request',
      summaryText: 'Tap to view details',

    );
    AndroidNotificationDetails androidNotificationDetails = AndroidNotificationDetails(
      "Leaves Channel",
        "Employee Leave apply",
      channelDescription: "Supervisors will get notification with this channel",
      priority: Priority.max,
      importance: Importance.max,
      styleInformation: inboxStyle
    );
    DarwinNotificationDetails darwinNotificationDetails = DarwinNotificationDetails();

    NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
      iOS: darwinNotificationDetails
    );
    await notification.show(message.notification.hashCode,
        person,
        reason,
        notificationDetails
    );
    
  }




  
}
