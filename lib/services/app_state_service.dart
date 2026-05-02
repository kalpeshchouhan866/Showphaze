import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/notifications_services.dart';
import 'package:showphaze/routes/constants_keys.dart';
import 'package:showphaze/services/device_registration_service.dart';
import 'package:showphaze/storage/get_storage.dart';

/// Service to track app lifecycle state changes and send to backend
/// Tracks FOREGROUND, BACKGROUND, and KILL states
/// Sends state data to api/v4/usersStateData endpoint
class AppStateService with WidgetsBindingObserver {
  static AppStateService? _instance;
  AppLifecycleState? _lastState;
  String? _lastSentState; // Track last state sent to API
  bool _isInitialized = false;
  Timer? _debounceTimer; // Debounce timer to prevent rapid calls

  // Private constructor for singleton
  AppStateService._() {
    // Register as lifecycle observer
    WidgetsBinding.instance.addObserver(this);
  }

  /// Get singleton instance
  static AppStateService get instance {
    _instance ??= AppStateService._();
    return _instance!;
  }

  /// Initialize the service
  /// This should be called from main.dart on app startup
  Future<void> initialize() async {
    if (_isInitialized) {
      log('AppStateService: Already initialized, skipping');
      return;
    }

    _isInitialized = true;
    log('AppStateService: Initialized and listening for lifecycle changes');

    // Don't send initial state here - let the lifecycle observer handle it
    // This prevents duplicate calls when app opens
  }

  /// Handle app lifecycle changes
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    log('AppStateService: App lifecycle changed to $state');

    // Avoid duplicate calls for the same state
    if (_lastState == state) {
      log('AppStateService: Same state as before, skipping API call');
      return;
    }

    _lastState = state;

    // Map lifecycle states to API states
    String apiState;
    switch (state) {
      case AppLifecycleState.resumed:
        apiState = 'FOREGROUND';
        break;
      case AppLifecycleState.paused:
        apiState = 'BACKGROUND';
        break;
      case AppLifecycleState.detached:
        apiState = 'BACKGROUND';
        break;
      case AppLifecycleState.inactive:
        // Transitional state, don't send API call
        log('AppStateService: Inactive state (transitional), skipping API call');
        return;
      case AppLifecycleState.hidden:
        // Hidden state, treat as background
        apiState = 'BACKGROUND';
        break;
    }

    // Cancel any pending debounce timer
    _debounceTimer?.cancel();

    // Use debounce to prevent rapid successive calls
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _sendStateToAPI(apiState);
    });
  }

  /// Send state data to API
  Future<void> _sendStateToAPI(String state) async {
    try {
      // Prevent duplicate API calls for the same state
      if (_lastSentState == state) {
        log('AppStateService: Same state already sent ($state), skipping API call');
        return;
      }

      // Check if user is logged in
      final storage = Get.find<Storage>();
      final token = storage.getValue(ConstantKeys.userToken) ?? "";

      if (token.isEmpty) {
        log('AppStateService: User not logged in, skipping state API call');
        return;
      }

      final userModel = storage.restoreUserData();

      // Get device token
      String deviceToken = await NotificationServices().getDeviceToken();

      // Get device ID from DeviceRegistrationService
      final deviceId =
          await DeviceRegistrationService.instance.getOrCreateDeviceId();

      // Prepare payload
      final payload = {
        'data': {
          'userId': userModel.id,
          'deviceToken': deviceToken,
          'state': state,
          'device': deviceId,
        }
      };

      final dataMap = payload['data'] as Map<String, dynamic>;
      if (dataMap.values.any((v) => v == null || v == '')) {
        log('AppStateService: Payload contains null or empty values, skipping API call');
        return;
      }

      log('AppStateService: Sending state to API: $state, device: $deviceId');

      // Call API
      final response = await DioClient().post(
        ApiUrls.usersStateData,
        payload,
      );

      if (response != null && response.statusCode == 200) {
        log('AppStateService: State sent successfully: $state');
        // Update last sent state only after successful API call
        _lastSentState = state;
      } else {
        log('AppStateService: Failed to send state: ${response?.statusCode}');
      }
    } catch (e, stackTrace) {
      // Explicitly swallow network connectivity errors (e.g. "Software caused
      // connection abort") — these are transient failures that happen when the
      // OS tears down connections as the app backgrounds. They must NOT
      // propagate to PlatformDispatcher.onError where they get recorded as
      // fatal crashes. The state will be re-sent on the next lifecycle event.
      if (e is SocketException || e is HttpException) {
        log('AppStateService: Network connectivity error sending state (non-fatal, will retry): $e');
        return;
      }
      log('AppStateService: Error sending state to API: $e\n$stackTrace');
      // Don't throw error, just log it - app should continue working
    }
  }

  /// Dispose service and cleanup resources
  void dispose() {
    _debounceTimer?.cancel();
    _debounceTimer = null;
    WidgetsBinding.instance.removeObserver(this);
    _lastState = null;
    _lastSentState = null;
    _isInitialized = false;
  }
}
