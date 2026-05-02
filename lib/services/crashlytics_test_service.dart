import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';

class CrashlyticsTestService {
  static final CrashlyticsTestService _instance =
      CrashlyticsTestService._internal();

  factory CrashlyticsTestService() {
    return _instance;
  }

  CrashlyticsTestService._internal();

  // Method to test a non-fatal error
  Future<void> logNonFatal() async {
    try {
      // Intentionally throw an error
      throw Exception('Test non-fatal exception');
    } catch (e, stack) {
      // Log the error to Crashlytics
      await FirebaseCrashlytics.instance.recordError(e, stack,
          reason: 'Testing non-fatal error logging', fatal: false);

    }
  }

  // Method to cause a fatal crash
  Future<void> forceCrash() async {
    FirebaseCrashlytics.instance.log('About to crash the app');
    // Add some custom keys
    await FirebaseCrashlytics.instance
        .setCustomKey('test_scenario', 'manual_crash');
    await FirebaseCrashlytics.instance
        .setCustomKey('timestamp', DateTime.now().toString());

    // Force a crash
    FirebaseCrashlytics.instance.crash();
  }

  // Test an uncaught exception
  void throwUncaughtError() {
    // This should be caught by the global error handlers
    Future.delayed(const Duration(milliseconds: 100), () {
      throw StateError('Uncaught async exception test');
    });
  }
}
