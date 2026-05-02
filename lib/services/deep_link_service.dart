import 'dart:async';
import 'dart:developer';
import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/routes/constants_keys.dart';
import 'package:showphaze/storage/get_storage.dart';

import '../clients/socket_client.dart';
import '../network/client/dio_client.dart';
import '../network/model/user_model.dart';
import '../services/device_registration_service.dart';
import '../ui/onboarding_contractor/controller/onboarding_controller.dart';
import '../widgets/colors.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_storke_btn.dart';
import '../widgets/custom_text.dart';
import 'package:sizer/sizer.dart';

class DeepLinkService {
  static final DeepLinkService _instance = DeepLinkService._internal();
  OnboardingController onboardingController = Get.put(OnboardingController());
  factory DeepLinkService() => _instance;
  DeepLinkService._internal();

  late AppLinks _appLinks;
  StreamSubscription? _linkSubscription;
  String? _pendingQRData;
  String? _pendingContractorId; // Store contractor ID for logged-in users
  bool _isContractorInvite = false; // Flag to distinguish invite vs signup
  bool _isInitialized = false;
  bool _isFromDeepLink = false; // Add this flag

  Future<void> initialize() async {
    if (_isInitialized) return;
    _isInitialized = true;

    _appLinks = AppLinks();

    // Handle initial deep link (app opened from terminated state)
    try {
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        log('🔗 Initial deep link: $initialUri');
        _handleDeepLinkUri(initialUri);
      }
    } catch (e) {
      log('❌ Failed to get initial link: $e');
    }

    // Listen to incoming deep links (app in background/foreground)
    _linkSubscription = _appLinks.uriLinkStream.listen(
      (Uri? uri) {
        if (uri != null) {
          log('🔗 Incoming deep link: $uri');
          _handleDeepLinkUri(uri);
        }
      },
      onError: (err) {
        log('❌ Deep link error: $err');
      },
    );
  }

  void _handleDeepLinkUri(Uri uri) {
    log('🔗 Processing URI: $uri');
    log('🔗 Query parameters: ${uri.queryParameters}');

    // Check if this is a contractor signup URL
    if (uri.path.contains('/contractor-signup')) {
      log('✅ Contractor signup URL detected');
      _handleContractorSignup(uri);
      return;
    }

    // Check if this is a contractor invite URL
    if (uri.path.contains('/contractor-invite')) {
      log('✅ Contractor invite URL detected');
      _handleContractorInvite(uri);
      return;
    }

    // Check if this is an "open only" URL for Play/Apple stores
    if (uri.path.contains('/play') || uri.path.contains('/apple')) {
      log('✅ Open Only URL detected: ${uri.path}');
      return; // Just open the app, no navigation
    }

    // Otherwise, handle QR data
    final qrData = uri.queryParameters['data'];

    if (qrData != null && qrData.isNotEmpty) {
      log('✅ QR data found in deep link');
      _handleQRData(qrData);
    } else {
      log('⚠️ No QR data found in deep link');
    }
  }

  void _handleContractorSignup(Uri uri) {
    final contractorId = uri.queryParameters['provisionalContractorId'];

    if (contractorId == null || contractorId.isEmpty) {
      log('⚠️ No provisionalContractorId found in contractor signup URL');
      return;
    }

    log('✅ Contractor ID found: $contractorId');

    // Check if user is already logged in
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final token =
            Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";

        if (token.isNotEmpty) {
          // Case A: User is logged in - store contractor ID and wait for home page
          log('⚠️ User is logged in, storing contractor ID for dialog on home page');
          _pendingContractorId = contractorId;
          // Dialog will be shown when home page calls showPendingContractorDialog()
        } else {
          // Case B: User is NOT logged in - navigate directly
          log('✅ User is not logged in, navigating directly to signup');

          // Navigate to onboarding screen with contractor ID
          Get.offAllNamed(Routes.onboardingScreen,
              arguments: {'provisionalContractorId': contractorId});
          log('✅ Navigated to onboarding screen with contractor ID');
        }
      } catch (e) {
        log('❌ Error in contractor signup flow: $e');
        // Even if there's an error, try to navigate to signup
        Get.offAllNamed(Routes.onboardingScreen,
            arguments: {'provisionalContractorId': contractorId});
      }
    });
  }

  void _handleContractorInvite(Uri uri) {
    final inviteData = uri.queryParameters['data'];

    if (inviteData == null || inviteData.isEmpty) {
      log('⚠️ No data found in contractor invite URL');
      return;
    }

    log('✅ Contractor invite data found: $inviteData');

    // Check if user is already logged in
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final token =
            Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";

        if (token.isNotEmpty) {
          // Case A: User is logged in - store invite data and wait for home page
          log('⚠️ User is logged in, storing invite data for dialog on home page');
          _pendingContractorId =
              inviteData; // Reuse the same variable for invite data
          _isContractorInvite = true; // Mark this as contractor invite flow
          // Dialog will be shown when home page calls showPendingContractorDialog()
        } else {
          // Case B: User is NOT logged in - navigate directly
          log('✅ User is not logged in, navigating directly to signup');

          // Navigate to onboarding screen with invite data
          Get.offAllNamed(Routes.onboardingScreen,
              arguments: {'contractorInviteData': inviteData});
          log('✅ Navigated to onboarding screen with invite data');
        }
      } catch (e) {
        log('❌ Error in contractor invite flow: $e');
        // Even if there's an error, try to navigate to signup
        Get.offAllNamed(Routes.onboardingScreen,
            arguments: {'contractorInviteData': inviteData});
      }
    });
  }

  // Public method to show contractor signup dialog - call from home screen
  void showPendingContractorDialog() {
    if (_pendingContractorId == null) {
      log('ℹ️ No pending contractor ID to show dialog for');
      return;
    }

    final contractorId = _pendingContractorId!;
    final isInvite = _isContractorInvite; // Store the flag value
    _pendingContractorId = null; // Clear it so dialog only shows once
    _isContractorInvite = false; // Reset the flag

    log('✅ Showing contractor signup dialog on home page (isInvite: $isInvite)');

    // Use WidgetsBinding to ensure we're in a valid context
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.context != null) {
        showDialog(
          context: Get.context!,
          barrierDismissible: false,
          builder: (_) => AlertDialog(
            contentPadding: EdgeInsets.zero,
            insetPadding: EdgeInsets.zero,
            backgroundColor: Colors.black,
            content: Container(
              width: double.infinity,
              margin: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: blackColor,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: pinkColor, width: 1),
              ),
              padding: const EdgeInsets.all(15),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CustomText(
                    text: "You are currently logged in",
                    textColor: whiteColor,
                  ),
                  SizedBox(height: 2.h),
                  const CustomText(
                    text:
                        'You need to logout to sign up as a contractor. Would you like to logout and continue with signup?',
                    textColor: whiteColor,
                    textAlign: TextAlign.center,
                    textSize: 12,
                  ),
                  SizedBox(height: 2.5.h),
                  Row(
                    children: [
                      Expanded(
                        child: CustomStrokeBtn(
                          onTap: () {
                            // Stay Logged In - just close the dialog
                            Get.back();
                            log('✅ User chose to stay logged in');
                          },
                          title: "Stay Logged In",
                        ),
                      ),
                      SizedBox(width: 2.h),
                      Expanded(
                        child: CustomButton(
                          onTap: () async {
                            // Logout & Sign Up
                            Get.back(); // Close dialog first
                            log('⚠️ User chose to logout and sign up');

                            // Perform silent logout - clear storage without API call
                            try {
                              // DioClient().cancelAllRequests();
                              log('🚫 All pending API requests cancelled');
                              await onboardingController.logOutApi();
                              // await Get.find<Storage>().clearData();

                              // // Reset onboarding controller user model
                              // onboardingController.userModel.value =
                              //     UserModel();
                              onboardingController.newRequestList.clear();

                              // log('✅ Silent logout completed');

                              // // Verify token is cleared
                              final verifyToken = Get.find<Storage>()
                                      .getValue(ConstantKeys.userToken) ??
                                  "";
                              log('🔍 Token after logout: ${verifyToken.isEmpty ? "CLEARED" : "STILL EXISTS!"}');
                            } catch (e) {
                              log('❌ Error during silent logout: $e');
                            }

                            // Wait longer for cleanup to complete and for any pending API calls to be cancelled
                            // await Future.delayed(
                            //     const Duration(milliseconds: 1000));

                            // Navigate to onboarding screen with correct argument based on flow type
                            if (isInvite) {
                              // For contractor invite, pass as contractorInviteData
                              Get.offAllNamed(Routes.onboardingScreen,
                                  arguments: {
                                    'contractorInviteData': contractorId
                                  });
                              log('✅ Navigated to onboarding screen with contractor invite data');
                            } else {
                              // For contractor signup, pass as provisionalContractorId
                              Get.offAllNamed(Routes.onboardingScreen,
                                  arguments: {
                                    'provisionalContractorId': contractorId
                                  });
                              log('✅ Navigated to onboarding screen with contractor ID');
                            }
                          },
                          color: pinkColor,
                          title: "Logout & Sign Up",
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      } else {
        log('❌ No valid context to show dialog');
      }
    });
  }

  void _handleQRData(String qrData) {
    if (qrData.isEmpty) {
      log('⚠️ Empty QR data');
      return;
    }

    // Store the QR data
    _pendingQRData = qrData;

    // Check if user is logged in
    try {
      final token = Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";

      if (token.isEmpty) {
        log('⚠️ User not logged in, QR data stored for after login');
        return;
      }

      // User is logged in, navigate to scanQrDetailScreen
      log('✅ User logged in, navigating to scanQrDetailScreen');
      _navigateToScanQrScreen(qrData);
    } catch (e) {
      log('❌ Error checking user token: $e');
    }
  }

  void setDeepLinkFlag() {
    _isFromDeepLink = true;
    log('🔗 Set deep link flag to true');
  }

  void _navigateToScanQrScreen(String qrData) {
    final userModel = Get.find<Storage>().restoreUserData();

    final role = userModel.userRole;
    if (role != "client" &&
        role != "FreelanceEC" &&
        role != "superAdmin" &&
        role != "admin" &&
        role != "coordinator") {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        try {
          _isFromDeepLink = true; // Set flag before navigation

          Get.toNamed(Routes.scanQrDetailScreen, arguments: {'qrData': qrData});
          // _pendingQRData = null;
          // print('✅ Navigated to scanQrDetailScreen with QR data');
          log('✅ Navigated to scanQrDetailScreen with QR data');
        } catch (e) {
          log('❌ Error navigating to scanQrDetailScreen: $e');
        }
      });
    } else {
      DeepLinkService().getPendingQRData();
    }
  }

  // Public method to check if coming from deep link
  bool get isFromDeepLink => _isFromDeepLink;

  // Public method to reset deep link flag
  void resetDeepLinkFlag() {
    _isFromDeepLink = false;
    log('🔗 Reset deep link flag');
  }

  // Public method to store QR data (called from RouteGenerator)
  void storePendingQRData(String qrData) {
    _pendingQRData = qrData;
    log('🔗 Stored pending QR data');
  }

  // Public method to get and clear pending QR data
  String? getPendingQRData() {
    final data = _pendingQRData;
    _pendingQRData = null;
    return data;
  }

  // Call this after user logs in
  Future<void> processPendingDeepLink() async {
    if (_pendingQRData != null) {
      log('🔗 Processing pending QR data after login');
      final data = _pendingQRData;
      _pendingQRData = null;

      _isFromDeepLink = true; // Set flag before navigation
      // Navigate to scanQrDetailScreen
      Future.delayed(const Duration(milliseconds: 500), () {
        Get.toNamed(Routes.scanQrDetailScreen, arguments: {'qrData': data});
      });
    } else {
      log('ℹ️ No pending QR data to process');
    }
  }

  void dispose() {
    _linkSubscription?.cancel();
    _linkSubscription = null;
    _isInitialized = false;
    _pendingQRData = null;
  }
}
