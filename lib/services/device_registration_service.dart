import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:showphaze/clients/socket_client.dart';
import 'package:showphaze/network/notifications_services.dart';
import 'package:showphaze/routes/constants_keys.dart';
import 'package:showphaze/storage/get_storage.dart';

/// Service to manage periodic device registration via socket
/// Emits register_device event every 60 seconds for logged-in users
/// Handles app lifecycle to restart registration when app resumes
class DeviceRegistrationService with WidgetsBindingObserver {
  static DeviceRegistrationService? _instance;
  Timer? _registrationTimer;
  String? _cachedDeviceId;
  bool _isInitialized = false;

  // Private constructor for singleton
  DeviceRegistrationService._() {
    // Register as lifecycle observer
    WidgetsBinding.instance.addObserver(this);
  }

  /// Get singleton instance
  static DeviceRegistrationService get instance {
    _instance ??= DeviceRegistrationService._();
    return _instance!;
  }

  /// Handle app lifecycle changes
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    log('DeviceRegistrationService: App lifecycle changed to $state');

    if (state == AppLifecycleState.resumed) {
      // App came back to foreground, check if we should restart registration
      _checkAndStartRegistration();
    } else if (state == AppLifecycleState.paused) {
      // App went to background, but keep timer running
      log('DeviceRegistrationService: App paused, timer continues running');
    }
  }

  /// Check if user is logged in and start registration if needed
  Future<void> _checkAndStartRegistration() async {
    try {
      final token = Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";
      if (token.isNotEmpty) {
        // Only start if not already running
        if (_registrationTimer == null || !_registrationTimer!.isActive) {
          log('DeviceRegistrationService: User token found, starting periodic registration');
          await startPeriodicRegistration();
        } else {
          log('DeviceRegistrationService: Timer already running, skipping restart');
        }
      } else {
        log('DeviceRegistrationService: No user token found, skipping registration');
      }
    } catch (e) {
      log('DeviceRegistrationService: Error checking registration: $e');
    }
  }

  /// Initialize the service - checks if user is logged in and starts registration
  /// This should be called from main.dart on app startup
  Future<void> initialize() async {
    if (_isInitialized) {
      log('DeviceRegistrationService: Already initialized, skipping');
      return;
    }

    _isInitialized = true;
    await _checkAndStartRegistration();
  }

  /// Generate or retrieve unique device ID
  /// Format: app-platform-<<timestamp>> (e.g., app-ios-<<1767873713157>>)
  Future<String> getOrCreateDeviceId() async {
    try {
      // Return cached value if available
      if (_cachedDeviceId != null && _cachedDeviceId!.isNotEmpty) {
        return _cachedDeviceId!;
      }

      // Try to get from storage
      final storage = Get.find<Storage>();
      String? storedId = storage.getDeviceId();

      if (storedId != null && storedId.isNotEmpty) {
        _cachedDeviceId = storedId;
        return storedId;
      }

      // Generate new device ID with timestamp
      String platformName;

      if (Platform.isAndroid) {
        platformName = 'android';
      } else if (Platform.isIOS) {
        platformName = 'ios';
      } else {
        // Web or other platforms
        platformName = 'web';
      }

      // Get current timestamp in milliseconds
      final timestamp = DateTime.now().millisecondsSinceEpoch;

      // Create device ID with format: app-platform-<<timestamp>>
      final deviceId = 'app-$platformName-<<$timestamp>>';

      // Store in local storage
      storage.storeDeviceId(deviceId);
      _cachedDeviceId = deviceId;

      log('Generated new device ID: $deviceId');
      return deviceId;
    } catch (e) {
      log('Error generating device ID: $e');
      // Fallback to timestamp-based ID
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fallbackId = 'app-unknown-<<$timestamp>>';
      Get.find<Storage>().storeDeviceId(fallbackId);
      _cachedDeviceId = fallbackId;
      return fallbackId;
    }
  }

  /// Start periodic device registration (every 60 seconds)
  /// This is called after login or when app resumes
  Future<void> startPeriodicRegistration() async {
    try {
      // Stop existing timer if any
      stopPeriodicRegistration();

      // Emit immediately on start
      await _emitDeviceRegistration();

      // Start periodic timer (60 seconds)
      // Note: Timer runs on main thread but socket emission is async and non-blocking
      _registrationTimer = Timer.periodic(
        const Duration(seconds: 60),
        (_) async {
          await _emitDeviceRegistration();
        },
      );

      log('Device registration timer started (60 second interval)');
    } catch (e) {
      log('Error starting periodic registration: $e');
    }
  }

  /// Stop periodic device registration
  void stopPeriodicRegistration() {
    if (_registrationTimer != null) {
      _registrationTimer!.cancel();
      _registrationTimer = null;
      log('Device registration timer stopped');
    }
  }

  /// Emit register_device socket event
  /// This runs asynchronously and doesn't block the main thread
  Future<void> _emitDeviceRegistration() async {
    try {
      // Check if user is logged in
      final storage = Get.find<Storage>();
      final token = storage.getValue(ConstantKeys.userToken) ?? "";
      final userModel = Get.find<Storage>().restoreUserData();
      String deviceToken = await NotificationServices().getDeviceToken();

      if (token.isEmpty) {
        log('User not logged in, skipping device registration');
        stopPeriodicRegistration();
        return;
      }

      // Get device ID
      final deviceId = await getOrCreateDeviceId();

      // Prepare payload
      final payload = {
        'device': deviceId,
        'token': token,
        'userId': userModel.id,
        'deviceToken': deviceToken,
      };

      // Emit socket event asynchronously
      // Socket operations are non-blocking and run on their own event loop
      final socket = SocketClient.instance.socket;
      if (socket != null && socket.connected) {
        socket.emit('register_device', payload);
        log('Device registration emitted: device=$deviceId');
      } else {
        log('Socket not connected, skipping device registration');
      }
    } catch (e) {
      log('Error emitting device registration: $e');
    }
  }

  /// Clear cached device ID (useful for testing)
  void clearCache() {
    _cachedDeviceId = null;
  }

  /// Dispose service and cleanup resources
  void dispose() {
    stopPeriodicRegistration();
    _cachedDeviceId = null;
    WidgetsBinding.instance.removeObserver(this);
  }
}
