import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:newrelic_mobile/config.dart';
import 'package:newrelic_mobile/newrelic_mobile.dart';

class NewRelicService {
  static final NewRelicService _instance = NewRelicService._internal();
  static NewRelicService get instance => _instance;
  bool _isInitialized = false;

  NewRelicService._internal();

  Future<void> initialize() async {
    if (_isInitialized) {
      debugPrint('New Relic already initialized');
      return;
    }

    try {
      // Skip New Relic initialization on iOS
      if (Platform.isIOS) {
        debugPrint('New Relic: Disabled for iOS platform');
        return;
      }

      // Check if we're running on a supported platform
      if (!Platform.isAndroid) {
        debugPrint('New Relic: Unsupported platform');
        return;
      }

      // Set app token for Android only
      String? appToken;
      if (Platform.isAndroid) {
        appToken = 'AA3ee979cad991cb41b2dd54940283e3a116af4871-NRMA';
      }

      if (appToken == null || appToken.isEmpty) {
        debugPrint('New Relic: Invalid app token');
        return;
      }

      // Configure New Relic
      Config config = Config(
        accessToken: appToken,
        analyticsEventEnabled: true,
        networkErrorRequestEnabled: true,
        networkRequestEnabled: true,
        crashReportingEnabled: true,
        interactionTracingEnabled: true,
        httpResponseBodyCaptureEnabled: true,
        loggingEnabled: true,
        webViewInstrumentation: true,
        printStatementAsEventsEnabled: true,
        httpInstrumentationEnabled: true,
      );

      // Initialize the agent
      final instance = NewrelicMobile.instance;
      if (instance != null) {
        await instance.startAgent(config);
        _isInitialized = true;
        debugPrint('New Relic initialized successfully');
      } else {
        debugPrint('New Relic instance is null');
      }
    } catch (e, stackTrace) {
      debugPrint('New Relic initialization error: $e');
      debugPrint('Stack trace: $stackTrace');
      // Don't rethrow the error, as this could cause app startup to fail
    }
  }

  void recordError(dynamic error, StackTrace stackTrace) {
    if (!_isInitialized || Platform.isIOS) {
      return;
    }

    try {
      final instance = NewrelicMobile.instance;
      if (instance != null) {
        instance.recordError(error, stackTrace);
      }
    } catch (e) {
      debugPrint('Failed to record error to New Relic: $e');
    }
  }

  // Track network request start
  void startNetworkRequest(String url, String method) {
    if (!_isInitialized || Platform.isIOS) return;

    try {
      final instance = NewrelicMobile.instance;
      if (instance != null) {
        instance.startInteraction('NetworkRequest: $method $url');
      }
    } catch (e) {
      debugPrint('Failed to start network request tracking: $e');
    }
  }

  // Track network request end
  void endNetworkRequest(String url, String method, int statusCode,
      int bytesSent, int bytesReceived, int startTime, int endTime) {
    if (!_isInitialized || Platform.isIOS) return;

    try {
      final instance = NewrelicMobile.instance;
      if (instance == null) return;

      final requestDuration = endTime - startTime;

      // Record network request as custom event with detailed metrics
      Map<String, dynamic> attributes = {
        'url': url,
        'method': method,
        'statusCode': statusCode,
        'bytesSent': bytesSent,
        'bytesReceived': bytesReceived,
        'requestDuration': requestDuration,
      };

      instance.recordCustomEvent('NetworkRequest', eventAttributes: attributes);
      instance.endInteraction('NetworkRequest: $method $url');
    } catch (e) {
      debugPrint('Failed to record network request metrics: $e');
    }
  }

  // Record network error
  void recordNetworkError(
      String url, String method, dynamic error, int statusCode) {
    if (!_isInitialized || Platform.isIOS) return;

    try {
      final instance = NewrelicMobile.instance;
      if (instance == null) return;

      Map<String, dynamic> attributes = {
        'url': url,
        'method': method,
        'errorType': error.toString(),
        'statusCode': statusCode,
      };

      instance.recordCustomEvent('NetworkError', eventAttributes: attributes);
    } catch (e) {
      debugPrint('Failed to record network error: $e');
    }
  }

  // Record memory warning/potential leak
  void recordMemoryWarning(int currentMemoryUsage) {
    if (!_isInitialized || Platform.isIOS) return;

    try {
      final instance = NewrelicMobile.instance;
      if (instance == null) return;

      Map<String, dynamic> attributes = {
        'memoryUsageMB': currentMemoryUsage / (1024 * 1024), // Convert to MB
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };

      instance.recordCustomEvent('MemoryWarning', eventAttributes: attributes);
    } catch (e) {
      debugPrint('Failed to record memory warning: $e');
    }
  }
}
