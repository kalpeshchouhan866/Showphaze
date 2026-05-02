import 'package:flutter/widgets.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'main.dart';
import 'app_flavor.dart';

// Reference the background handler from main.dart
// This is important for proper registration across flavors
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandlerDev(
    RemoteMessage message) async {
  // Ensure Firebase is initialized for background processing in dev flavor
  await Firebase.initializeApp();

  // Use the existing handler in main.dart
  // await firebaseMessagingBackgroundHandler(message);
}

void main() async {
  const baseUrl = String.fromEnvironment('BASE_URL',
      defaultValue: 'https://devapi-app.showphaze.com/mobile');
  AppFlavor.appFlavor = Flavor.dev;

  // Initialize Flutter bindings
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase for background processing registration
  await Firebase.initializeApp();

  // Register the background handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandlerDev);

  // Firebase and Crashlytics will be initialized in runWithBaseUrl
  runWithBaseUrl(baseUrl);
}
