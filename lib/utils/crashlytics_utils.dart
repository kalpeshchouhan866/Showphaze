import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import '../app_flavor.dart';

/// Utility class for Firebase Crashlytics
class CrashlyticsUtils {
  /// Log a message to Crashlytics
  static void log(String message) {
    if (!kIsWeb) {
      FirebaseCrashlytics.instance.log(message);
    }
  }

  /// Record a non-fatal error to Crashlytics
  static void recordError(dynamic exception, StackTrace? stack,
      {String? reason}) {
    if (!kIsWeb && !AppFlavor.isDev) {
      FirebaseCrashlytics.instance.recordError(
        exception,
        stack,
        reason: reason,
      );
    } else {
      // In development, print to console
      debugPrint('ERROR: $exception');
      if (stack != null) debugPrint('STACK: $stack');
      if (reason != null) debugPrint('REASON: $reason');
    }
  }

  /// Set a custom key/value pair to help with crash analysis
  static void setCustomKey(String key, dynamic value) {
    if (!kIsWeb) {
      FirebaseCrashlytics.instance.setCustomKey(key, value);
    }
  }

  /// Set user ID for better crash analysis
  static void setUserId(String userId) {
    if (!kIsWeb) {
      FirebaseCrashlytics.instance.setUserIdentifier(userId);
    }
  }

  /// Force a crash for testing purposes
  static void forceCrash() {
    if (!kIsWeb) {
      FirebaseCrashlytics.instance.crash();
    }
  }
}
