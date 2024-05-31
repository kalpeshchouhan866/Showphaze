import 'dart:math';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationServices {
  String navigationActionId = 'id_1';
  String navigationActionId2 = 'id_2';
  String darwinNotificationCategoryText = 'textCategory';
  String darwinNotificationCategoryPlain = 'plainCategory';

  FirebaseMessaging messaging = FirebaseMessaging.instance;

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  void firebaseInit() async {
    FirebaseMessaging.onMessage.listen((message) {
      print(message.data['type']);
      print("hello 1");
      print(message.data['id']);

      showNotification(message);
      print("Go go go");
      // var notificationController = Get.put(NotificationController());
      // notificationController.page.value = 1;
      // notificationController.callGetNotificationsApi(showLoader: false);
      // notificationController.newNotification();
    });
    FirebaseMessaging.onMessageOpenedApp.listen((remoteMessage) {
      handleMessage(
        remoteMessage,
      );
    });
  }

  Future<void> clearAllNotifications() async {
    await _flutterLocalNotificationsPlugin.cancelAll();
  }

  Future<void> checkPendingNotifications() async {
    final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
        FlutterLocalNotificationsPlugin();
    final List<PendingNotificationRequest> pendingNotifications =
        await flutterLocalNotificationsPlugin.pendingNotificationRequests();

    for (var pendingNotification in pendingNotifications) {
      print('Pending Notification: ${pendingNotification.id}');
      // You can access other details like title, body, scheduled time, etc.
    }
  }

  Future<void> firebasemessagingBackgroundHander(RemoteMessage message) async {
    print("backkkk");
  }

  Future<void> showNotification(RemoteMessage message) async {
    int notificationId = Random.secure().nextInt(100000);
    AndroidNotificationChannel channel = AndroidNotificationChannel(
        notificationId.toString(), 'High Importance Notification',
        importance: Importance.max);
    bool requestValue = message.data['requestValue'] == 'Yes';
    String id = message.data['id'] ?? "";
    AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
      channel.id,
      channel.name.toString(),
      channelDescription: 'Yours channel description',
      importance: Importance.max,
      priority: Priority.max,
      icon: '@mipmap/ic_launcher',
      ticker: 'ticker',
    );

    DarwinNotificationDetails darwinNotificationDetails =
        const DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    NotificationDetails notificationDetails = NotificationDetails(
        android: androidNotificationDetails, iOS: darwinNotificationDetails);
    // Future.delayed(Duration.zero, () {
    _flutterLocalNotificationsPlugin.show(
        notificationId,
        message.notification?.title ?? "",
        message.notification?.body ?? "",
        notificationDetails);

    AndroidInitializationSettings androidInitializationSettings =
        const AndroidInitializationSettings('@mipmap/ic_launcher');
    DarwinInitializationSettings darwinInitializationSettings =
        DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
      onDidReceiveLocalNotification:
          (int id, String? title, String? body, String? payload) async {},
    );
    // var notificationController = Get.put(NotificationController());
    var initSettings = InitializationSettings(
        android: androidInitializationSettings,
        iOS: darwinInitializationSettings);
    _flutterLocalNotificationsPlugin.initialize(
      initSettings,
    );
  }

  Future<void> onSelectNotification(String payload) async {
    // Handle notification click
    print('Notification clicked with payload: $payload');
  }

  Future<String> getDeviceToken() async {

    // String? apnsToken = await messaging.getAPNSToken();
    // if (apnsToken == null) {
    //   // APNs token is not yet set, handle this situation accordingly
    //   print('APNs token not set');
    //   return "";
    // }

    // Now get the FCM token
    String? fcmToken = await messaging.getToken();
    print('FCM Token: $fcmToken');
    return fcmToken ?? "";
  }

  void isTokenRefresh() {
    messaging.onTokenRefresh.listen((event) {
      event.toString();
      print('refresh');
    });
  }

  void handleMessage(
    RemoteMessage message,
  ) {
    print("Go to next page");
  }

  void requestNotificationPermission() async {
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      announcement: true,
      badge: true,
      carPlay: true,
      criticalAlert: true,
      provisional: true,
      sound: true,
    );
    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('user granted permission');
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      print('user granted provisional permission');
    } else {
      print('user denied  permission');
    }
  }
}
