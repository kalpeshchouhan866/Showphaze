// import 'dart:math';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:get/get.dart';
// import 'package:open_filex/open_filex.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:share_plus/share_plus.dart';
// import 'package:showphaze/ui/home/notification/notification_screen.dart';

// class NotificationServices {
//   String navigationActionId = 'id_1';
//   String navigationActionId2 = 'id_2';
//   String darwinNotificationCategoryText = 'textCategory';
//   String darwinNotificationCategoryPlain = 'plainCategory';

//   FirebaseMessaging messaging = FirebaseMessaging.instance;

//   final FlutterLocalNotificationsPlugin _flutte
//rLocalNotificationsPlugin =
//       FlutterLocalNotificationsPlugin();

//   void firebaseInit() async {
//     await initNotifications();
//     FirebaseMessaging.onMessage.listen((message) {
//       log(message.data['type']);
//       log("hello 1");
//       log(message.data['id']);

//       showNotification(message);
//       log("Go go go");
//       // var notificationController = Get.put(NotificationController());
//       // notificationController.page.value = 1;
//       // notificationController.callGetNotificationsApi(showLoader: false);
//       // notificationController.newNotification();
//     });
//     // FirebaseMessaging.instance.requestPermission();
//     FirebaseMessaging.onMessageOpenedApp.listen((remoteMessage) {
//       handleMessage(
//         remoteMessage,
//       );
//     });
//     FirebaseMessaging.instance.getInitialMessage().then((remoteMessage) {
//       if (remoteMessage != null) {
//         handleMessage(remoteMessage);
//       }
//     });
//   }

//   Future<void> clearAllNotifications() async {
//     await _flutterLocalNotificationsPlugin.cancelAll();
//   }

//   Future<void> checkPendingNotifications() async {
//     final List<PendingNotificationRequest> pendingNotifications =
//         await _flutterLocalNotificationsPlugin.pendingNotificationRequests();

//     for (var pendingNotification in pendingNotifications) {
//       log('Pending Notification: ${pendingNotification.id}');
//       // You can access other details like title, body, scheduled time, etc.
//     }
//   }

//   Future<void> firebasemessagingBackgroundHander(RemoteMessage message) async {
//     log("backkkk");
//   }

//   Future<void> showNotification(RemoteMessage message) async {
//     int notificationId = Random.secure().nextInt(100000);
//     AndroidNotificationChannel channel = AndroidNotificationChannel(
//       notificationId.toString(),
//       'High Importance Notification',
//       importance: Importance.max,
//     );

//     AndroidNotificationDetails androidNotificationDetails =
//         AndroidNotificationDetails(
//       channel.id,
//       channel.name,
//       channelDescription: 'Your channel description',
//       importance: Importance.max,
//       priority: Priority.max,
//       icon: '@mipmap/ic_launcher',
//       ticker: 'ticker',
//     );

//     DarwinNotificationDetails darwinNotificationDetails =
//         const DarwinNotificationDetails(
//       presentAlert: true,
//       presentBadge: true,
//       presentSound: true,
//     );

//     NotificationDetails notificationDetails = NotificationDetails(
//       android: androidNotificationDetails,
//       iOS: darwinNotificationDetails,
//     );

//     await _flutterLocalNotificationsPlugin.show(
//       notificationId,
//       message.notification?.title ?? "",
//       message.notification?.body ?? "",
//       notificationDetails,
//       payload: message.data['id'],
//     );
//   }

//   Future<void> initNotifications() async {
//     AndroidInitializationSettings androidInitializationSettings =
//         const AndroidInitializationSettings('@mipmap/ic_launcher');
//     DarwinInitializationSettings darwinInitializationSettings =
//         const DarwinInitializationSettings(
//       requestAlertPermission: true,
//       requestBadgePermission: true,
//       requestSoundPermission: true,

//       defaultPresentAlert: true,
//       defaultPresentBadge: true,
//       defaultPresentSound: true,

//       // onDidReceiveLocalNotification:
//       //     (int id, String? title, String? body, String? payload) async {},
//     );

//     final InitializationSettings initializationSettings =
//         InitializationSettings(
//       android: androidInitializationSettings,
//       iOS: darwinInitializationSettings,
//     );

//     await _flutterLocalNotificationsPlugin.initialize(
//       initializationSettings,
//       onDidReceiveNotificationResponse:
//           (NotificationResponse notificationResponse) {
//         switch (notificationResponse.notificationResponseType) {
//           case NotificationResponseType.selectedNotification:
//             handleMessage(
//                 RemoteMessage(data: {'id': notificationResponse.payload}));
//             break;
//           case NotificationResponseType.selectedNotificationAction:
//             // Handle notification action
//             break;
//         }
//       },
//     );

//     // Set the background message handler separately
//     FlutterLocalNotificationsPlugin().resolvePlatformSpecificImplementation;
//     AndroidFlutterLocalNotificationsPlugin()
//         .createNotificationChannel(const AndroidNotificationChannel(
//       'high_importance_channel',
//       'High Importance Notifications',
//       description: 'This channel is used for important notifications.',
//       importance: Importance.high,
//     ));
//   }

//   Future<void> onSelectNotification(String payload) async {
//     // Handle notification click
//     log('Notification clicked with payload: $payload');
//   }

//   Future<String> getDeviceToken() async {
//     try {
//       // Retrieve the FCM token for Android
//       String? fcmToken = await messaging.getToken();
//       log("FCM Token (Android): $fcmToken");
//       return fcmToken ?? "";
//     } catch (e) {
//       String? fcmToken = await messaging.getAPNSToken();
//       return fcmToken ?? "";
//     }
//   }

//   void isTokenRefresh() {
//     messaging.onTokenRefresh.listen((event) {
//       event.toString();
//       log('refresh');
//     });
//   }

//   static void handleMessage(RemoteMessage message) {
//     if (message.data['id'].toString().contains('sample.xlsx')) {
//       OpenFilex.open(message.data['id']);
//       Share.shareXFiles([XFile(message.data['id'])]);
//     } else {
//       Get.to(const NotificationScreen(isClient: false));
//     }
//     // Get.to(const NotificationScreen(isClient: true));
//   }

//   static void handleBackgroundMessage(RemoteMessage message) {
//     Get.to(const NotificationScreen(isClient: true));
//   }

//   void requestNotificationPermission() async {
//     NotificationSettings settings = await messaging.requestPermission(
//       alert: true,
//       announcement: true,
//       badge: true,
//       carPlay: true,
//       criticalAlert: true,
//       provisional: true,
//       sound: true,
//     );
//     if (settings.authorizationStatus == AuthorizationStatus.authorized) {
//       log('user granted permission');
//     } else if (settings.authorizationStatus ==
//         AuthorizationStatus.provisional) {
//       log('user granted provisional permission');
//     } else {
//       log('user denied permission');
//     }
//   }

//   void requestStoragePermission() async {
//     PermissionStatus status = await Permission.storage.request();
//     // status = await Permission.manageExternalStorage.request();

//     if (status.isGranted) {
//       // You now have permission to access files
//       log('Storage permission granted');
//     } else if (status.isDenied) {
//       // Handle permission denial
//       log('Storage permission denied');
//     } else if (status.isPermanentlyDenied) {
//       // Open app settings to request permission again
//       openAppSettings();
//     }
//   }
// }
