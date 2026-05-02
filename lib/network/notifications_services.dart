import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/storage/get_storage.dart';

@pragma('vm:entry-point') // Annotate the entire class
class NotificationServices {
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  static StreamSubscription<RemoteMessage>? _foregroundSubscription;
  static StreamSubscription<RemoteMessage>? _openedAppSubscription;
  static bool _listenersSetup = false;
  DateTime? _lastNotificationTime;

  static final NotificationServices _instance =
      NotificationServices._internal();
  factory NotificationServices() => _instance;

  static final Set<String> _processedMessageIds = {};

  @pragma('vm:entry-point') // Annotate the constructor
  NotificationServices._internal();

  bool _isInitialized = false;

  // Getters and setters for debugging
  static String bodyData2 = '';

  @pragma('vm:entry-point')
  Future<void> initialize() async {
    if (_isInitialized) return;

    await AwesomeNotifications().initialize(
      'resource://drawable/ic_notification',
      [
        // CHANGE 1: Updated chat_channel
        NotificationChannel(
          channelGroupKey: 'chat_group',
          channelKey: 'chat_channel',
          channelName: 'Chat Notifications',
          channelDescription: 'Notifications for chat messages',
          defaultColor: Colors.purple,
          ledColor: Colors.purple,
          importance: NotificationImportance.Max,
          playSound: true,
          enableVibration: true,
          groupAlertBehavior: GroupAlertBehavior.Summary, // CHANGED
          groupSort: GroupSort.Desc,
          groupKey: 'chat_group_key',
          onlyAlertOnce: true, // ADDED
        ),
        // CHANGE 2: Updated group_chat_channel
        NotificationChannel(
          channelGroupKey: 'group_chat_group',
          channelKey: 'group_chat_channel',
          channelName: 'Group Chat Notifications',
          channelDescription: 'Notifications for group chat messages',
          defaultColor: Colors.purple,
          ledColor: Colors.purple,
          importance: NotificationImportance.Max,
          playSound: true,
          enableVibration: true,
          groupAlertBehavior: GroupAlertBehavior.Summary, // CHANGED
          groupSort: GroupSort.Desc,
          groupKey: 'group_chat_group_key',
          onlyAlertOnce: true, // ADDED
        ),
        // CHANGE 3: Updated event_channel
        NotificationChannel(
          channelGroupKey: 'event_group',
          channelKey: 'event_channel',
          channelName: 'Event Notifications',
          channelDescription: 'Notifications for events',
          defaultColor: Colors.purple,
          ledColor: Colors.purple,
          importance: NotificationImportance.Max,
          playSound: true,
          enableVibration: true,
          groupAlertBehavior: GroupAlertBehavior.Summary, // CHANGED
          groupSort: GroupSort.Desc,
          groupKey: 'event_group_key',
          onlyAlertOnce: true, // ADDED
        ),
        // CHANGE 4: Updated basic_channel
        NotificationChannel(
          channelGroupKey: 'basic_group',
          channelKey: 'basic_channel',
          channelName: 'Basic Notifications',
          channelDescription: 'General notifications',
          defaultColor: Colors.purple,
          ledColor: Colors.purple,
          importance: NotificationImportance.Max,
          playSound: true,
          enableVibration: true,
          groupAlertBehavior: GroupAlertBehavior.Summary, // CHANGED
          groupSort: GroupSort.Desc,
          groupKey: 'basic_group_key', // ADDED
          onlyAlertOnce: true, // ADDED
        ),
      ],
      channelGroups: [
        NotificationChannelGroup(
          channelGroupKey: 'chat_group',
          channelGroupName: 'Chat Notifications',
        ),
        NotificationChannelGroup(
          channelGroupKey: 'group_chat_group',
          channelGroupName: 'Group Chat Notifications',
        ),
        NotificationChannelGroup(
          channelGroupKey: 'event_group',
          channelGroupName: 'Event Notifications',
        ),
        NotificationChannelGroup(
          channelGroupKey: 'basic_group',
          channelGroupName: 'Basic Notifications',
        ),
      ],
      debug: true,
    );

    await requestNotificationPermission();
    await setupNotificationActionListeners();
    if (!_listenersSetup) {
      setupFCMListeners();
      _listenersSetup = true;
      log('✅ FCM listeners set up for the first time');
    } else {
      log('⚠️ FCM listeners already set up, skipping');
    }

    _isInitialized = true;
  }

  void setupFCMListeners() {
    log('🔵 Setting up FCM listeners...');

    // ✅ CRITICAL: Cancel any existing subscriptions first
    _foregroundSubscription?.cancel();
    _openedAppSubscription?.cancel();

    // Create new subscriptions and store them
    _foregroundSubscription =
        FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    _openedAppSubscription =
        FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationOpened);

    // Background handler is set up globally, no need to set it up multiple times
    // FirebaseMessaging.onBackgroundMessage is already set in main.dart

    log('✅ FCM listeners set up');
  }

  void dispose() {
    _foregroundSubscription?.cancel();
    _openedAppSubscription?.cancel();
    _foregroundSubscription = null;
    _openedAppSubscription = null;
  }

  final MethodChannel _methodChannel =
      const MethodChannel('push_notification_channel');

  void _setupMethodChannel() {
    // Setup method channel for iOS system notifications
    _methodChannel.setMethodCallHandler((call) async {
      if (call.method == 'notificationTapped') {
        try {
          Map<String, dynamic> payload;
          if (call.arguments is String) {
            payload = Map<String, dynamic>.from(json.decode(call.arguments));
          } else if (call.arguments is Map) {
            payload = Map<String, dynamic>.from(call.arguments);
          } else {
            log('Invalid notification payload type: ${call.arguments.runtimeType}');
            return;
          }

          log('=============== iOS SYSTEM NOTIFICATION TAPPED ===============');
          log('iOS Raw Arguments: ${call.arguments}');
          log('iOS Parsed Payload: $payload');
          log('==============================================================');

          // Use the same navigation handler as Android
          _handleNotificationNavigation(payload);
        } catch (e) {
          log('Error parsing iOS notification payload: $e');
          log('Raw arguments that caused error: ${call.arguments}');
        }
      }
    });
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    log('=============== FOREGROUND MESSAGE RECEIVED ===============');
    log('Notification Title: ${message.notification?.title}');
    log('Notification Body: ${message.notification?.body}');
    log('Data Payload: ${message.data}');
    log('========================================================');

    final hasNotification = message.notification != null;
    final hasData = message.data.isNotEmpty;

    if (!hasNotification && !hasData) {
      log('Skipping empty notification');
      return;
    }

    // On iOS, only show custom notification if the message doesn't have a notification payload
    if (Platform.isIOS && message.notification != null) {
      log('iOS: Skipping custom notification to prevent duplication');
      return;
    }

    await showNotificationFromMessage(message);
  }

  Future<void> _handleNotificationOpened(RemoteMessage message) async {
    log('=============== NOTIFICATION OPENED ===============');
    log('Notification Title: ${message.notification?.title}');
    log('Notification Body: ${message.notification?.body}');
    log('Data Payload: ${message.data}');
    log('==================================================');

    _handleNotificationNavigation(message.data);
  }

  // Dynamic notification navigation handler for all platforms and conditions
  void _handleNotificationNavigation(Map<String, dynamic> payload) {
    log('=============== HANDLING NOTIFICATION NAVIGATION ===============');
    log('Platform: ${Platform.isIOS ? 'iOS' : 'Android'}');
    log('Payload: $payload');
    log('Payload Keys: ${payload.keys.toList()}');
    log('===============================================================');

    try {
      // Handle group chat notifications
      if (payload['category'] == 'groupChat' && payload['roomId'] != null) {
        log('Navigating to group chat screen...');
        _navigateToGroupChatBasedOnUserRole(payload);
        return;
      }

      // Handle chat notifications
      if (payload['type'] == 'chat' || payload['category'] == 'chat') {
        log('Navigating to chat screen...');
        _navigateToChatBasedOnUserRole(payload);
        return;
      }

      // Auto-detect chat notifications based on payload structure
      if (payload['roomId'] != null && payload['senderId'] != null) {
        log('Auto-detecting chat notification, adding category...');
        payload['category'] = 'chat';
        _navigateToChatBasedOnUserRole(payload);
        return;
      }

      // Additional iOS-specific detection for common payload formats
      if (Platform.isIOS) {
        // Check for common iOS notification patterns
        if (payload.containsKey('senderName') &&
            payload.containsKey('senderId')) {
          log('iOS: Detected chat notification by senderName/senderId pattern');
          payload['category'] = 'chat';
          _navigateToChatBasedOnUserRole(payload);
          return;
        }

        // Check if this looks like a chat notification based on title
        if (payload['title'] != null &&
            payload['title'].toString().contains('● Messages')) {
          log('iOS: Detected chat notification by title pattern');
          payload['category'] = 'chat';
          _navigateToChatBasedOnUserRole(payload);
          return;
        }
      }

      log('No valid navigation data found in payload');
      log('Available keys: ${payload.keys.toList()}');
    } catch (e) {
      log('Error handling notification navigation: $e');
      log('Stack trace: ${StackTrace.current}');
    }
  }

  void _navigateToChatBasedOnUserRole(Map<String, dynamic> payload) {
    final chatId = payload['roomId'];
    final chatName = payload['senderName'] ?? 'Chat';
    final profileImage = payload['profileImage'];

    if (chatId == null) return;

    try {
      final userModel = Get.find<Storage>().restoreUserData();
      if (userModel == null) return;

      final role = userModel.userRole;

      switch (role) {
        case 'contractor':
          Get.toNamed(
            Routes.contractorAdminChatScreen,
            arguments: {
              'chatId': chatId,
              'chatName': chatName,
              'profileImage': profileImage,
              'userRole': role,
            },
          );
          break;
        case 'admin':
        case 'super-admin':
        case 'coordinator':
          Get.toNamed(
            Routes.adminClientChatScreen,
            arguments: {
              'chatId': chatId,
              'chatName': chatName,
              'profileImage': profileImage,
              'userRole': role,
            },
          );
          break;
        case 'client':
          Get.toNamed(
            Routes.adminChatScreen,
            arguments: {
              'chatId': chatId,
              'chatName': chatName,
              'profileImage': profileImage,
              'userRole': role,
            },
          );
          break;
        default:
          Get.toNamed(
            Routes.adminChatScreen,
            arguments: {
              'chatId': chatId,
              'chatName': chatName,
              'profileImage': profileImage,
              'userRole': role,
            },
          );
      }
    } catch (e) {
      log('Navigation error: $e');
    }
  }

  void _navigateToGroupChatBasedOnUserRole(Map<String, dynamic> payload) {
    final chatId = payload['roomId'];
    final chatName = payload['senderName'] ?? 'Chat';
    final profileImage = payload['profileImage'];

    if (chatId == null) return;

    try {
      final userModel = Get.find<Storage>().restoreUserData();
      final role = userModel.userRole;

      switch (role) {
        case 'contractor':
          Get.toNamed(
            Routes.contractorEventChatScreen,
            arguments: {
              'chatId': chatId,
              'chatName': chatName,
              'profileImage': profileImage,
              'userRole': role,
            },
          );
          break;
        case 'admin':
        case 'super-admin':
        case 'coordinator':
          Get.toNamed(
            Routes.adminEventChatScreen,
            arguments: {
              'chatId': chatId,
              'chatName': chatName,
              'profileImage': profileImage,
              'userRole': role,
            },
          );
          break;
        case 'client':
          Get.toNamed(
            Routes.eventChatScreen,
            arguments: {
              'chatId': chatId,
              'chatName': chatName,
              'profileImage': profileImage,
              'userRole': role,
            },
          );
          break;
        default:
          Get.toNamed(
            Routes.adminEventChatScreen,
            arguments: {
              'chatId': chatId,
              'chatName': chatName,
              'profileImage': profileImage,
              'userRole': role,
            },
          );
      }
    } catch (e) {
      log('Error navigating to chat screen: $e');
    }
  }

  Future<void> handleNotificationActionSplash(RemoteMessage message) async {
    final data = message.data;
    final userRole = Get.find<Storage>().restoreUserData().userRole ?? '';

    // 👇 Ensure base screen is loaded before navigating
    if (userRole == 'client') {
      Get.offAllNamed(Routes.clientMainScreen);
    } else if (userRole == 'admin' ||
        userRole == 'superAdmin' ||
        userRole == 'coordinator') {
      Get.offAllNamed(Routes.adminHomeScreen);
    } else {
      Get.offAllNamed(Routes.homeScreen);
    }

    Future.delayed(const Duration(milliseconds: 800), () {
      // Optional: Add guard check before navigating
      if (Get.currentRoute == Routes.clientMainScreen ||
          Get.currentRoute == Routes.adminHomeScreen ||
          Get.currentRoute == Routes.homeScreen) {
        _handleNotificationNavigation(data);
      }
    });
  }

  @pragma('vm:entry-point')
  static Future<void> firebaseMessagingBackgroundHandler(
      RemoteMessage message) async {
    await Firebase.initializeApp();
    // ADDED: Skip if no meaningful content
    final hasNotification = message.notification != null;
    final hasData = message.data.isNotEmpty;

    if (!hasNotification && !hasData) {
      log('Skipping empty notification');
      return;
    }

    final notificationServices = NotificationServices();
    await notificationServices.initialize();

    // On iOS, don't show custom notifications in background to prevent duplication
    // iOS will automatically show the system notification
    if (message.notification != null) {
      log('iOS Background: Skipping custom notification to prevent duplication');
      return;
    }

    final category = message.data['category'] ?? 'basic';
    final payload = message.data;

    List<NotificationActionButton> actionButtons = [];
    if (payload.containsKey('actionButtons')) {
      try {
        final List<dynamic> buttons = jsonDecode(payload['actionButtons']);
        actionButtons = buttons.map((button) {
          return NotificationActionButton(
            key: button['key'],
            label: button['label'],
            autoDismissible: button['autoDismissible'] ?? true,
            requireInputText: button['requireInputText'] ?? false,
          );
        }).toList();
      } catch (e) {
        log('Error parsing actionButtons: $e');
      }
    }

    if (category == 'groupChat') {
      await notificationServices._showGroupChatNotification(
        roomId: payload['roomId'] ?? 'unknown',
        senderId: payload['senderId'] ?? 'unknown',
        senderName: payload['senderName'] ?? 'Unknown User',
        body: payload['body'] ?? message.notification?.body ?? '',
        title: payload['title'] ??
            message.notification?.title ??
            'New Group Message',
        timestamp: DateTime.now().millisecondsSinceEpoch,
      );
    } else if (category == 'chat') {
      await NotificationServices()._showChatNotification(
          senderId: message.data['senderId'] ?? 'unknown',
          senderName: message.data['senderName'] ?? 'Unknown User',
          body: message.data['body'] ?? message.notification?.body ?? '',
          timestamp: DateTime.now().millisecondsSinceEpoch,
          roomId: message.data['roomId'],
          receiverId:
              (jsonDecode(message.data['receiverId']) as List).first ?? '',
          message: message);
    } else if (category == 'event') {
      await notificationServices._showEventNotification(
        title: payload['title'] ?? message.notification?.title ?? 'Event',
        body: payload['body'] ?? message.notification?.body ?? '',
        payload: payload,
        timestamp: DateTime.now().millisecondsSinceEpoch,
      );
    } else {
      await notificationServices._showBasicNotification(
        title:
            payload['title'] ?? message.notification?.title ?? 'Notification',
        body: payload['body'] ?? message.notification?.body ?? '',
        payload: payload,
      );
    }
  }

  @pragma('vm:entry-point')
  Future<void> showNotificationFromMessage(RemoteMessage message) async {
    await _ensureInitialized();
    final payload = message.data;
    final category = payload['category'] ?? 'basic';

    if (category == 'groupChat') {
      await _showGroupChatNotification(
        roomId: payload['roomId'] ?? 'unknown',
        senderId: payload['senderId'] ?? 'unknown',
        senderName: payload['senderName'] ?? 'Unknown User',
        body: payload['body'] ?? message.notification?.body ?? '',
        title: payload['title'] ??
            message.notification?.title ??
            'New Group Message',
        timestamp: DateTime.now().millisecondsSinceEpoch,
      );
    } else if (category == 'chat') {
      bodyData2 = message.notification!.body!;
      await _showChatNotification(
          senderId: payload['senderId'] ?? 'unknown',
          senderName: payload['senderName'] ?? 'Unknown User',
          body: message.data['body'] ?? message.notification?.body ?? '',
          timestamp: DateTime.now().millisecondsSinceEpoch,
          roomId: payload['roomId'],
          receiverId:
              (jsonDecode(message.data['receiverId']) as List).first ?? '',
          message: message);
    } else if (category == 'event') {
      await _showEventNotification(
        title: payload['title'] ?? message.notification?.title ?? 'Event',
        body: payload['body'] ?? message.notification?.body ?? '',
        payload: payload,
        timestamp: DateTime.now().millisecondsSinceEpoch,
      );
    } else {
      await _showBasicNotification(
        title:
            payload['title'] ?? message.notification?.title ?? 'Notification',
        body: payload['body'] ?? message.notification?.body ?? '',
        payload: payload,
      );
    }
  }

  @pragma('vm:entry-point')
  Future<void> _showGroupChatNotification({
    required String roomId,
    required String senderId,
    required String senderName,
    required String body,
    required String title,
    required int timestamp,
  }) async {
    if (!await _canShowNotification()) return;
    // CHANGED: Use static group key instead of dynamic
    const groupKey = 'group_chat_group_key';
    final int messageId = timestamp % 100000;

    try {
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: messageId,
          channelKey: 'group_chat_channel',
          actionType: ActionType.Default,
          title: title,
          body: body,
          notificationLayout: NotificationLayout.Messaging,
          category: NotificationCategory.Message,
          groupKey: groupKey,
          autoDismissible: true,
          icon: 'resource://drawable/ic_notification',
          largeIcon: 'asset://assets/images/appLogo.png',
          payload: {
            'type': 'groupChat',
            'roomId': roomId,
            'senderId': senderId,
            'senderName': senderName,
          },
        ),
        actionButtons: [
          NotificationActionButton(
            key: 'VIEW',
            label: 'View',
            autoDismissible: true,
          ),
        ],
      );
    } catch (e) {
      log('⚠️ Failed to create group chat notification: $e');
    }
  }

  @pragma('vm:entry-point')
  Future<void> _showChatNotification({
    required String senderId,
    required String senderName,
    required String body,
    required int timestamp,
    required String receiverId,
    String? roomId,
    required RemoteMessage message,
  }) async {
    if (!await _canShowNotification()) return;
    final int messageId = timestamp % 100000;

    try {
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: messageId,
          channelKey: 'chat_channel',
          title: '$senderName ● Messages',
          body: body,
          notificationLayout: NotificationLayout.Messaging,
          category: NotificationCategory.Message,
          // CHANGED: Use static group key to prevent orphaned summaries
          groupKey: 'chat_group_key',
          actionType: ActionType.Default,
          icon: 'resource://drawable/ic_notification',
          largeIcon: 'asset://assets/images/appLogo.png',
          autoDismissible: true,
          payload: {
            'type': 'chat',
            'senderId': senderId,
            'senderName': senderName,
            'roomId': roomId ?? '',
            'receiverId': receiverId,
          },
        ),
        actionButtons: [
          NotificationActionButton(
            key: 'VIEW',
            label: 'View',
            autoDismissible: true,
            actionType: ActionType.Default,
          ),
        ],
      );
    } catch (e) {
      log('⚠️ Failed to create chat notification: $e');
    }
  }

  @pragma('vm:entry-point')
  Future<void> _showEventNotification({
    required String title,
    required String body,
    required Map<String, dynamic> payload,
    required int timestamp,
  }) async {
    if (!await _canShowNotification()) return;
    const groupKey = 'event_group_key';
    final int messageId = timestamp % 100000;

    try {
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: messageId,
          channelKey: 'event_channel',
          title: 'ShowPhaze Events',
          body: body,
          notificationLayout: NotificationLayout.Messaging,
          groupKey: groupKey,
          icon: 'resource://drawable/ic_notification',
          largeIcon: 'asset://assets/images/appLogo.png',
          payload: payload.map((k, v) => MapEntry(k, v.toString())),
        ),
      );
    } catch (e) {
      log('⚠️ Failed to create event notification: $e');
    }
  }

  @pragma('vm:entry-point')
  Future<void> _showBasicNotification({
    required String title,
    required String body,
    required Map<String, dynamic> payload,
  }) async {
    if (!await _canShowNotification()) return;
    try {
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: DateTime.now().millisecondsSinceEpoch % 100000,
          channelKey: 'basic_channel',
          title: title,
          body: body,
          // ADDED: Use static group key
          groupKey: 'basic_group_key',
          payload: payload.map((k, v) => MapEntry(k, v.toString())),
        ),
      );
    } catch (e) {
      log('⚠️ Failed to create basic notification: $e');
    }
  }

  @pragma('vm:entry-point')
  Future<void> setupNotificationActionListeners() async {
    await AwesomeNotifications().setListeners(
      onActionReceivedMethod: _onActionReceivedMethod,
      onNotificationCreatedMethod: _onNotificationCreatedMethod,
      onNotificationDisplayedMethod: _onNotificationDisplayedMethod,
      onDismissActionReceivedMethod: _onDismissActionReceivedMethod,
    );
  }

  static final Set<int> _processedActions = {};

  // FIXED: Static method with proper API call handling
  @pragma('vm:entry-point')
  static Future<void> _onActionReceivedMethod(
      ReceivedAction receivedAction) async {
    log('=============== ACTION RECEIVED ===============');
    log('Action: ${receivedAction.buttonKeyPressed}');
    log('ActionType: ${receivedAction.actionType}');
    log('NotificationId: ${receivedAction.id}');
    log('Input: ${receivedAction.buttonKeyInput}');
    log('Payload: ${receivedAction.payload}');
    log('==============================================');

    if (receivedAction.id != null &&
        _processedActions.contains(receivedAction.id)) {
      log("Duplicate action ignored for ID: ${receivedAction.id}");
      return;
    }
    _processedActions.add(receivedAction.id!);

    final payload = receivedAction.payload;
    if (payload == null) return;

    // Handle REPLY action with direct API call
    if (receivedAction.buttonKeyPressed == 'REPLY' &&
        receivedAction.buttonKeyInput != null &&
        receivedAction.buttonKeyInput!.isNotEmpty) {
      if (payload['type'] == 'chat') {
        final chatId = payload['roomId'];
        final senderId = payload['senderId'];
        final receiverId = payload['receiverId'] ?? '';
        final message = receivedAction.buttonKeyInput;

        log('Sending chat reply "$message" to room $chatId');

        // Direct API call without dependencies
        await _sendQuickReplyDirect(
          chatId: chatId ?? '',
          receiverId: senderId ?? '',
          senderId: receiverId,
          content: message!,
        );

        // Dismiss the notification after successful send
        await AwesomeNotifications().dismiss(receivedAction.id!);
        return;
      }

      if (payload['type'] == 'groupChat') {
        final roomId = payload['roomId'];
        final senderId = payload['senderId'];
        final message = receivedAction.buttonKeyInput;

        log('Sending group chat reply "$message" to room $roomId');
        // Implement group chat reply API call here
        // await _sendGroupChatReplyDirect(...);

        // Dismiss the notification after successful send
        await AwesomeNotifications().dismiss(receivedAction.id!);
        return;
      }
    }

    // Handle VIEW action
    if (receivedAction.buttonKeyPressed == 'VIEW' ||
        receivedAction.actionType == ActionType.Default) {
      final type = payload['type'];

      if (type == 'groupChat' || type == 'group_chat_summary') {
        NotificationServices()._navigateToGroupChatBasedOnUserRole(payload);
      } else if (type == 'chat' || type == 'chat_summary') {
        NotificationServices()._navigateToChatBasedOnUserRole(payload);
      } else if (type == 'event' || type == 'event_summary') {
        // Event navigation
      } else {
        // Basic notification handling
      }
    }
  }

  // ADDED: Direct API call method for quick reply (works when app is killed)
  @pragma('vm:entry-point')
  static Future<void> _sendQuickReplyDirect({
    required String chatId,
    required String senderId,
    required String receiverId,
    required String content,
  }) async {
    try {
      final DioClient _dio = DioClient();

      final payload = {
        "chatId": chatId,
        "senderId": senderId,
        "receiverId": receiverId,
        "content": content,
      };

      log('Sending quick reply with payload: $payload');

      // Replace with your actual API endpoint
      final response = await _dio.put(ApiUrls.sendQuickReply, payload);

      if (response?.statusCode == 200) {
        log('Quick reply sent successfully');
      } else {
        throw Exception('Failed to send message: ${response?.statusCode}');
      }
    } catch (e) {
      log('Failed to send quick reply: $e');
    }
  }

  @pragma('vm:entry-point')
  static Future<void> _onNotificationCreatedMethod(
      ReceivedNotification receivedNotification) async {
    log('=============== NOTIFICATION CREATED ===============');
    log('NotificationId: ${receivedNotification.id}');
    log('ChannelKey: ${receivedNotification.channelKey}');
    log('Title: ${receivedNotification.title}');
    log('Body: ${receivedNotification.body}');
    log('Payload: ${receivedNotification.payload}');
    log('===================================================');
  }

  @pragma('vm:entry-point')
  static Future<void> _onNotificationDisplayedMethod(
      ReceivedNotification receivedNotification) async {
    log('=============== NOTIFICATION DISPLAYED ===============');
    log('NotificationId: ${receivedNotification.id}');
    log('ChannelKey: ${receivedNotification.channelKey}');
    log('Title: ${receivedNotification.title}');
    log('Body: ${receivedNotification.body}');
    log('GroupKey: ${receivedNotification.groupKey}');
    log('Payload: ${receivedNotification.payload}');
    log('=====================================================');
  }

  @pragma('vm:entry-point')
  static Future<void> _onDismissActionReceivedMethod(
      ReceivedAction receivedAction) async {
    log('=============== NOTIFICATION DISMISSED ===============');
    log('NotificationId: ${receivedAction.id}');
    log('ActionType: ${receivedAction.actionType}');
    log('Payload: ${receivedAction.payload}');
    log('GroupKey: ${receivedAction.groupKey}');
    log('ChannelKey: ${receivedAction.channelKey}');
    log('=====================================================');

    try {
      // Dismiss all notifications in the same group to prevent orphaned summaries
      final groupKey = receivedAction.groupKey;
      if (groupKey != null && groupKey.isNotEmpty) {
        await AwesomeNotifications().dismissNotificationsByGroupKey(groupKey);
        log('Dismissed notifications for groupKey: $groupKey');
      }
    } catch (e) {
      log('Error dismissing notifications: $e');
    }
  }

  @pragma('vm:entry-point')
  Future<void> requestNotificationPermission() async {
    try {
      // Check and request AwesomeNotifications permission first
      bool isAllowed = await AwesomeNotifications().isNotificationAllowed();
      if (!isAllowed) {
        await AwesomeNotifications().requestPermissionToSendNotifications();
      }

      // Always request FCM permission (iOS especially needs this)
      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );
    } catch (e) {
      log("Error requesting notification permission: $e");
      // Never crash the app because of this
    }
  }

  @pragma('vm:entry-point')
  Future<String> getDeviceToken() async {
    try {
      String? fcmToken = await messaging.getToken();
      // log("FCM Token: $fcmToken");
      return fcmToken ?? "";
    } catch (e) {
      log("Error fetching FCM token: $e");
      String? fcmToken = await messaging.getAPNSToken();
      return fcmToken ?? "";
    }
  }

  @pragma('vm:entry-point')
  Future<void> _ensureInitialized() async {
    if (!_isInitialized) {
      await initialize();
    }
  }

  /// Returns true only if AwesomeNotifications has been granted permission
  /// to post notifications. Safe to call at any time — never throws.
  Future<bool> _canShowNotification() async {
    try {
      return await AwesomeNotifications().isNotificationAllowed();
    } catch (e) {
      log('⚠️ Could not check notification permission: $e');
      return false;
    }
  }
}
