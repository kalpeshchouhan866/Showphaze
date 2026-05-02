import 'package:posthog_flutter/posthog_flutter.dart';

class LoggerService {
  static final LoggerService _instance = LoggerService._internal();

  factory LoggerService() {
    return _instance;
  }

  LoggerService._internal();

  void log(String message, {Map<String, dynamic>? properties}) {
    try {
      final Map<String, Object> props = {};
      if (properties != null) {
        properties.forEach((key, value) {
          if (value != null) {
            props[key] = value;
          }
        });
      }
      props['message'] = message;
      props['timestamp'] = DateTime.now().toIso8601String();

      Posthog().capture(
        eventName: 'app_log',
        properties: props,
      );
    } catch (e) {
      // Silently fail logging
    }
  }

  void error(String message,
      {dynamic error,
      StackTrace? stackTrace,
      Map<String, dynamic>? properties}) {
    try {
      final Map<String, Object> props = {};
      if (properties != null) {
        properties.forEach((key, value) {
          if (value != null) {
            props[key] = value;
          }
        });
      }
      props['message'] = message;
      if (error != null) {
        props['error'] = error.toString();
      }
      if (stackTrace != null) {
        props['stack_trace'] = stackTrace.toString();
      }
      props['timestamp'] = DateTime.now().toIso8601String();

      Posthog().capture(
        eventName: 'app_error',
        properties: props,
      );
    } catch (e) {
      // Silently fail logging
    }
  }
}
