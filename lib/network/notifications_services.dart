import 'dart:math';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:showphaze/ui/home/notification/notification_screen.dart';

class NotificationServices {
  String navigationActionId = 'id_1';
  String navigationActionId2 = 'id_2';
  String darwinNotificationCategoryText = 'textCategory';
  String darwinNotificationCategoryPlain = 'plainCategory';

  FirebaseMessaging messaging = FirebaseMessaging.instance;

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  void firebaseInit() async {
    await initNotifications();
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
    final List<PendingNotificationRequest> pendingNotifications =
    await _flutterLocalNotificationsPlugin.pendingNotificationRequests();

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
      notificationId.toString(),
      'High Importance Notification',
      importance: Importance.max,
    );

    AndroidNotificationDetails androidNotificationDetails = AndroidNotificationDetails(
      channel.id,
      channel.name,
      channelDescription: 'Your channel description',
      importance: Importance.max,
      priority: Priority.max,
      icon: '@mipmap/ic_launcher',
      ticker: 'ticker',
    );

    DarwinNotificationDetails darwinNotificationDetails = const DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
      iOS: darwinNotificationDetails,
    );

    await _flutterLocalNotificationsPlugin.show(
      notificationId,
      message.notification?.title ?? "",
      message.notification?.body ?? "",
      notificationDetails,
      payload: message.data['id'],
    );
  }

  Future<void> initNotifications() async {
    AndroidInitializationSettings androidInitializationSettings =
    const AndroidInitializationSettings('@mipmap/ic_launcher');
    DarwinInitializationSettings darwinInitializationSettings =
    DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
      onDidReceiveLocalNotification: (int id, String? title, String? body, String? payload) async {},
    );

    final InitializationSettings initializationSettings = InitializationSettings(
      android: androidInitializationSettings,
      iOS: darwinInitializationSettings,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse notificationResponse) {
        switch (notificationResponse.notificationResponseType) {
          case NotificationResponseType.selectedNotification:
            handleMessage(RemoteMessage(data: {'id': notificationResponse.payload}));
            break;
          case NotificationResponseType.selectedNotificationAction:
          // Handle notification action
            break;
        }
      },
    );

    // Set the background message handler separately
    FlutterLocalNotificationsPlugin().resolvePlatformSpecificImplementation;
    AndroidFlutterLocalNotificationsPlugin().createNotificationChannel(
        const AndroidNotificationChannel(
          'high_importance_channel',
          'High Importance Notifications',
          description: 'This channel is used for important notifications.',
          importance: Importance.high,
        ));
  }


  Future<void> onSelectNotification(String payload) async {
    // Handle notification click
    print('Notification clicked with payload: $payload');
  }

  Future<String> getDeviceToken() async {
    if (GetPlatform.isIOS) {
      String? apnsToken = await messaging.getAPNSToken();
      return apnsToken ?? "";
    } else {
      // Now get the FCM token
      String? fcmToken = await messaging.getToken();
      print('FCM Token: $fcmToken');
      return fcmToken ?? "";
    }
  }

  void isTokenRefresh() {
    messaging.onTokenRefresh.listen((event) {
      event.toString();
      print('refresh');
    });
  }

  static void handleMessage(RemoteMessage message) {
    Get.to(const NotificationScreen(isClient: true));
  }

  static void handleBackgroundMessage(RemoteMessage message) {
    Get.to(const NotificationScreen(isClient: true));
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
      print('user denied permission');
    }
  }
}
