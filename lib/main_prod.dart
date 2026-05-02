import 'package:flutter/widgets.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:showphaze/main.dart';

import 'app_flavor.dart';

// Reference the background handler from main.dart
// This is important for proper registration across flavors
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandlerProd(
    RemoteMessage message) async {
  // Ensure Firebase is initialized for background processing in prod flavor
  await Firebase.initializeApp();

  // Use the existing handler in main.dart
  // await firebaseMessagingBackgroundHandler(message);
}

void main() async {
  const baseUrl = String.fromEnvironment('BASE_URL',
      defaultValue: 'https://api-app.showphaze.com/mobile');
  AppFlavor.appFlavor = Flavor.prod;

  // Initialize Flutter bindings
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase for background processing registration
  await Firebase.initializeApp();

  // Register the background handler
  FirebaseMessaging.onBackgroundMessage(
      _firebaseMessagingBackgroundHandlerProd);

  // Firebase and Crashlytics will be initialized in runWithBaseUrl
  runWithBaseUrl(baseUrl);
}
