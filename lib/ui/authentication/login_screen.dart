import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:showphaze/biometric_service/biometric_login_service.dart';
import 'package:showphaze/biometric_service/biometric_service.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/routes/constants_keys.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/biometric/biometric_widgets.dart';
import 'package:showphaze/utils/keyboard_dismiss_on_tap.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/services/deep_link_service.dart';
import 'package:showphaze/services/device_registration_service.dart';

import '../../network/client/api_url.dart';
import '../../network/client/dio_client.dart';
import '../../network/model/common_models/single_model.dart';
import '../../network/model/user_model.dart';
import '../../network/notifications_services.dart';
import '../onboarding_contractor/controller/onboarding_controller.dart';
import 'package:posthog_flutter/posthog_flutter.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  var isPasswordOn = false.obs;
  var biometricFailCount = 0.obs; // Observable fail count
  var isFreelanceEC = false.obs; // Toggle for Freelance EC login

  OnboardingController onboardingController = Get.put(OnboardingController());

  bool isFromClient = false;
  bool isFromAdmin = false;
  bool isFromFreelanceEC = false;
  bool isFromBuildEvent = false;
  String buttonText() {
    if (isFromClient) {
      return "Client Login".toUpperCase();
    } else if (isFromAdmin) {
      return isFreelanceEC.value
          ? "Freelance EC Login".toUpperCase()
          : "Admin Login".toUpperCase();
    } else {
      return "Contractor Login".toUpperCase();
    }
  }

  Color buttonColor() {
    if (isFromClient) {
      return const Color(0xff00A4CC);
    } else if (isFromAdmin) {
      return isFreelanceEC.value ? const Color(0xff9C27B0) : pinkColor;
    } else {
      return const Color(0xff2C5BAE);
    }
  }

  Future<bool> _handleBiometricSetupFailure(
      String userId, dynamic response) async {
    if (response == null || response.data == null) {
      await onboardingController.biometricService.removeKeys(userId);
      // CustomWidgets.errorSnackBar(
      //     content: "Biometric data not found. Please set up biometrics again.");
      return false;
    }

    var userListResponse = ListResponse<UserModel>.fromJson(
      response.data,
      (json) => UserModel.fromJson(json),
    );

    if (!(userListResponse.success ?? false) || userListResponse.data == null) {
      await onboardingController.biometricService.removeKeys(userId);
      // CustomWidgets.errorSnackBar(
      //     content:
      //         "Biometric registration not found. Please set up biometrics again.");
      return false;
    }

    // Check if the userId exists in the response
    bool userExists =
        userListResponse.data!.any((user) => user.userId == userId);
    if (!userExists) {
      // await onboardingController.biometricService.removeKeys(userId);
      // CustomWidgets.errorSnackBar(
      //     content:
      //         "Biometric registration not found. Please set up biometrics again.");
      return false;
    }

    return true;
  }

  initializeFailedCount() async {
    biometricFailCount.value =
        await onboardingController.biometricService.failedAttempts;
  }

  @override
  void initState() {
    // _checkBiometricAvailability();
    initializeFailedCount();

    onboardingController.checkBiometricAvailability(
        isFromAdmin: Get.arguments?["isFromAdmin"] ?? false,
        isFromClient: Get.arguments?["isFromClient"] ?? false,
        isFromFreelanceEC: Get.arguments?["isFromFreelanceEC"] ?? false);

    onboardingController.checkLocalBiometricAvailability(
        isFromAdmin: Get.arguments?["isFromAdmin"] ?? false,
        isFromClient: Get.arguments?["isFromClient"] ?? false,
        isFromFreelanceEC: Get.arguments?["isFromFreelanceEC"] ?? false);

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    isFromAdmin = Get.arguments?["isFromAdmin"] ?? false;
    isFromClient = Get.arguments?["isFromClient"] ?? false;
    isFromBuildEvent = Get.arguments?["isFromBuildEvent"] ?? false;
    return Scaffold(
      backgroundColor: blackColor,
      body: KeyboardDismissOnTap(
        child: CustomBackgroundContainer(
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(15),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Image(
                    image: const AssetImage(
                      "assets/images/ic_splash_logo.png",
                    ),
                    height: isTab() ? 12.w : 15.h,
                  ),
                  SizedBox(
                    height: isTab() ? 3.h : 0,
                  ),
                  CustomText(
                    text: isFromClient
                        ? "LET US TAKE CARE OF YOUR CREWING NEEDS"
                        : "Join The Team".toUpperCase(),
                    fontWeight: FontWeight.w400,
                    textAlign: TextAlign.center,
                    textColor: whiteColor,
                    textSize: 16,
                  ),
                  SizedBox(
                    height: 3.h,
                  ),
                  const CustomText(
                    text: "LOGIN",
                    fontWeight: FontWeight.w500,
                    textAlign: TextAlign.center,
                    textColor: whiteColor,
                    textSize: 30,
                  ),
                  SizedBox(
                    height: 3.h,
                  ),
                  const CustomText(
                    text: "Enter your credentials to continue.",
                    fontWeight: FontWeight.w400,
                    textAlign: TextAlign.center,
                    textColor: whiteColor,
                    textSize: 12,
                  ),
                  SizedBox(
                    height: 4.h,
                  ),
                  CustomTextField(
                      controller: emailController,
                      heading: "Email",
                      maxLines: 1,
                      hintText: "Enter your email",
                      textInputType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      prefixIcon: "assets/images/ic_mail.png"),
                  SizedBox(
                    height: 1.5.h,
                  ),
                  Obx(() {
                    return CustomTextField(
                        controller: passwordController,
                        heading: "Password",
                        hintText: "Enter password here",
                        password: !isPasswordOn.value,
                        maxLines: 1,
                        textInputAction: TextInputAction.done,
                        surfixIconColor: whiteColor,
                        onTapSurfix: () {
                          isPasswordOn.value = !isPasswordOn.value;
                        },
                        suffixIcon: isPasswordOn.value
                            ? "assets/images/ic_password_off.png"
                            : "assets/images/ic_password_on.png",
                        prefixIcon: "assets/images/ic_password.png");
                  }),
                  SizedBox(
                    height: 1.h,
                  ),
                  Row(
                    mainAxisAlignment: isFromAdmin
                        ? MainAxisAlignment.spaceBetween
                        : MainAxisAlignment.end,
                    children: [
                      if (isFromAdmin)
                        Obx(() => Row(
                              children: [
                                Checkbox(
                                  value: isFreelanceEC.value,
                                  side: const BorderSide(
                                    color: pinkColor,
                                  ),
                                  onChanged: (value) {
                                    isFreelanceEC.value = value ?? false;

                                    // Re-check biometric availability when toggling Freelance EC
                                    onboardingController
                                        .checkBiometricAvailability(
                                      isFromAdmin:
                                          isFromAdmin && !isFreelanceEC.value,
                                      isFromClient: isFromClient,
                                      isFromFreelanceEC: isFreelanceEC.value,
                                    );

                                    onboardingController
                                        .checkLocalBiometricAvailability(
                                      isFromAdmin:
                                          isFromAdmin && !isFreelanceEC.value,
                                      isFromClient: isFromClient,
                                      isFromFreelanceEC: isFreelanceEC.value,
                                    );
                                  },
                                  activeColor: pinkColor,
                                  checkColor: whiteColor,
                                ),
                                InkWell(
                                  onTap: () {
                                    isFreelanceEC.value = !isFreelanceEC.value;

                                    // Re-check biometric availability when toggling Freelance EC
                                    onboardingController
                                        .checkBiometricAvailability(
                                      isFromAdmin: isFromAdmin,
                                      isFromClient: isFromClient,
                                      isFromFreelanceEC: isFreelanceEC.value,
                                    );

                                    onboardingController
                                        .checkLocalBiometricAvailability(
                                      isFromAdmin: isFromAdmin,
                                      isFromClient: isFromClient,
                                      isFromFreelanceEC: isFreelanceEC.value,
                                    );
                                  },
                                  child: const CustomText(
                                    text: "Freelance EC?",
                                    fontWeight: FontWeight.w400,
                                    textColor: whiteColor,
                                    textSize: 12,
                                  ),
                                ),
                              ],
                            )),
                      InkWell(
                        onTap: () {
                          Get.toNamed(Routes.forgotPasswordScreen, arguments: {
                            "isFromClient": isFromClient,
                            "isFromAdmin": isFromAdmin && !isFreelanceEC.value,
                            "isFromFreelanceEC": isFreelanceEC.value,
                          });
                        },
                        child: const CustomText(
                          text: "Forgot Password?",
                          underline: true,
                          fontWeight: FontWeight.w400,
                          textColor: whiteColor,
                          textSize: 12,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(
                    height: 2.h,
                  ),
                  // Biometric Login Button
                  // if (!isFromAdmin)
                  //   if (isFromClient)
                  // Biometric Login Button
                  Obx(() {
                    if (onboardingController.isBiometricAvailable.value &&
                        biometricFailCount.value < 3) {
                      return InkWell(
                        onTap: onboardingController.isBiometricProcessing.value
                            ? null
                            : _tryBiometricLogin,
                        child: Column(
                          children: [
                            onboardingController.isBiometricProcessing.value
                                ? const CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        whiteColor))
                                : Icon(Icons.fingerprint,
                                    size: 5.h, color: whiteColor),
                            SizedBox(height: 0.5.h),
                            CustomText(
                              text: onboardingController
                                      .isBiometricProcessing.value
                                  ? "Processing..."
                                  : "Login with Biometrics",
                              fontWeight: FontWeight.w400,
                              textColor: whiteColor,
                              textSize: 12,
                            ),
                          ],
                        ),
                      );
                    } else if (onboardingController
                            .isBiometricAvailable.value &&
                        biometricFailCount.value >= 3) {
                      return const CustomText(
                        text:
                            "Biometric login has been locked due to too many failed attempts. Please log in with your password to unlock biometric access.",
                        fontWeight: FontWeight.w400,
                        textColor: whiteColor,
                        textSize: 12,
                      );
                    } else {
                      return Container();
                    }
                  }),
                  SizedBox(
                    height: 2.h,
                  ),
                  if (!isFromAdmin)
                    CustomButton(
                        onTap: () {
                          hitLoginApi();
                          // Get.toNamed(Routes.securityPinScreen);
                        },
                        color: buttonColor(),
                        title: buttonText()),
                  if (isFromAdmin)
                    Obx(() => CustomButton(
                        onTap: () {
                          hitLoginApi();
                          // Get.toNamed(Routes.securityPinScreen);
                        },
                        color: buttonColor(),
                        title: buttonText())),
                  SizedBox(
                    height: 2.h,
                  ),
                  isFromAdmin
                      ? Container()
                      : isFromClient
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const CustomText(
                                  text: "Don’t have an account? ",
                                  fontWeight: FontWeight.w400,
                                  textAlign: TextAlign.center,
                                  textColor: whiteColor,
                                  textSize: 11,
                                ),
                                InkWell(
                                  onTap: () {
                                    Get.toNamed(Routes.clientSignupScreen);
                                  },
                                  child: const CustomText(
                                    text: "Signup As Client",
                                    fontWeight: FontWeight.w400,
                                    textAlign: TextAlign.center,
                                    underline: true,
                                    textColor: whiteColor,
                                    textSize: 11,
                                  ),
                                ),
                              ],
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const CustomText(
                                  text: "Don’t have an account? ",
                                  fontWeight: FontWeight.w400,
                                  textAlign: TextAlign.center,
                                  textColor: whiteColor,
                                  textSize: 11,
                                ),
                                InkWell(
                                  onTap: () {
                                    Get.toNamed(Routes.onboardingScreen);
                                  },
                                  child: const CustomText(
                                    text: "Register As Contractor",
                                    fontWeight: FontWeight.w400,
                                    textAlign: TextAlign.center,
                                    underline: true,
                                    textColor: whiteColor,
                                    textSize: 11,
                                  ),
                                ),
                              ],
                            ),
                  SizedBox(
                    height: 6.h,
                  ),
                  InkWell(
                    onTap: () {
                      Get.offAllNamed(Routes.loginOptionScreen);

                      // Get.back();
                    },
                    child: const CustomText(
                      text: "Go Back",
                      underline: true,
                      fontWeight: FontWeight.w400,
                      textColor: whiteColor,
                      textSize: 12,
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  hitLoginApi() async {
    if (!validate()) return;

    String deviceToken = await NotificationServices().getDeviceToken();
    var map = {
      "email": CustomWidgets.sanitizeEmail(emailController.text),
      "password": passwordController.text.trim(),
      "deviceToken": deviceToken
    };

    CustomWidgets.showLoader();
    String loginUrl;
    if (isFreelanceEC.value) {
      loginUrl = ApiUrls.signInFreelanceEC;
    } else if (isFromClient || isFromAdmin) {
      loginUrl = ApiUrls.login;
    } else {
      loginUrl = ApiUrls.signInContractor;
    }

    // Use contractor login URL for Freelance EC, otherwise use admin/client login URL
    // String loginUrl = isFromClient || (isFromAdmin && !isFreelanceEC.value)
    //     ? ApiUrls.login
    //     : ApiUrls.signInContractor;

    await DioClient().post(loginUrl, map).then((value) async {
      // Don't hide loader yet - keep it visible during biometric checks
      if (value == null) {
        CustomWidgets.hideLoader();
        return;
      }

      var response = SingleResponse<UserModel>.fromJson(
        value.data,
        (json) => UserModel.fromJson(json),
      );

      if (!(response.success ?? false)) {
        CustomWidgets.hideLoader();
        CustomWidgets.errorSnackBar(content: response.message.toString());
        return;
      }

      UserModel userModel = response.data ?? UserModel();

      // Store user data
      onboardingController.userModel.value = userModel;
      Get.find<Storage>().storeUserData(userModel);

      try {
        final username = (userModel.name ??
                "${userModel.firstName ?? ''} ${userModel.lastName ?? ''}")
            .trim();
        Posthog().identify(userId: userModel.id ?? '', userProperties: {
          "name": username.isEmpty
              ? (userModel.email ??
                  CustomWidgets.sanitizeEmail(emailController.text))
              : username,
          "email": userModel.email ??
              CustomWidgets.sanitizeEmail(emailController.text),
          "role": userModel.userRole ?? '',
        });
      } catch (e) {
        log("Posthog identify error: $e");
      }
      Get.find<Storage>()
          .storeValue(ConstantKeys.loginTimeStamps, DateTime.now().toString());
      Get.find<Storage>()
          .storeValue(ConstantKeys.userToken, response.token ?? "");
      Get.find<Storage>()
          .storeValue(ConstantKeys.refreshToken, response.refreshToken ?? "");
      Get.find<Storage>().storeValue(ConstantKeys.userLogOut, false);

      // Start device registration service after successful login
      await DeviceRegistrationService.instance.startPeriodicRegistration();

      final userRole = userModel.userRole ?? "";
      final userId = userModel.id ?? '';
      final fullName =
          (userModel.firstName != null && userModel.lastName != null)
              ? "${userModel.firstName} ${userModel.lastName}"
              : userModel.name ?? "";

      // ✅ Check for pending QR data from deep link FIRST
      final pendingQRData = DeepLinkService().getPendingQRData();
      log('🔍 Checking for pending QR data: ${pendingQRData != null ? "Found" : "Not found"}');

      // 2FA flow (skip biometric)
      if (userModel.isTwoFactorAuthentication ?? false) {
        log('🔐 2FA enabled, navigating to security pin screen');

        // Store QR data back if it exists (will be processed after 2FA)
        if (pendingQRData != null && pendingQRData.isNotEmpty) {
          DeepLinkService().storePendingQRData(pendingQRData);
        }

        CustomWidgets.hideLoader();
        Get.toNamed(Routes.securityPinScreen, arguments: {
          "userId": userId,
          "email": CustomWidgets.sanitizeEmail(emailController.text),
          "isFromBuildEvent": isFromBuildEvent,
          "password": passwordController.text.trim(),
          "deviceToken": deviceToken,
          "isFromClient": isFromClient,
          "isFromFreelanceEC": isFreelanceEC.value,
        });
        return;
      }

      // Biometric handling (only when 2FA is OFF)
      // Loader is still showing during this process
      final biometricService = BiometricService();
      final checkBiometric = await biometricService.canCheckBiometrics();
      await Future.delayed(Durations.short2);

      if (checkBiometric) {
        if (biometricFailCount.value >= 3) {
          onboardingController.biometricService.resetAttempts;
        }

        bool isBiometricEnrolled =
            await biometricService.isBiometricEnrolled(userId);
        final deviceId = await biometricService.getOrCreateDeviceId();

        // Helper to handle backend registration
        Future<bool> backendRegistered() async {
          final resp = await DioClient()
              .get("${ApiUrls.getUsersList}?deviceId=$deviceId&userId=$userId");
          return await _handleBiometricSetupFailure(userId, resp);
        }

        if (!isBiometricEnrolled) {
          if (!await backendRegistered()) {
            // Hide loader before showing dialog
            CustomWidgets.hideLoader();
            bool didSetup = await BiometricWidgets.showBiometricOptInDialog(
              userId,
              userRole,
              emailController.text.trim(),
              fullName,
              Get.context!,
            );
            // Show loader again while checking backend
            CustomWidgets.showLoader();
            if (!didSetup) await backendRegistered();
          }
        } else {
          if (!await backendRegistered()) {
            // Hide loader before showing dialog
            CustomWidgets.hideLoader();
            bool didSetup = await BiometricWidgets.showBiometricOptInDialog(
              userId,
              userRole,
              emailController.text.trim(),
              fullName,
              Get.context!,
            );
            // Show loader again while checking backend
            CustomWidgets.showLoader();
            if (!didSetup) await backendRegistered();
          }
        }
      }

      // Hide loader before navigation
      CustomWidgets.hideLoader();

      if (userRole == "FreelanceEC") {
        // Freelance EC navigation - similar to contractor but simpler
        if (!(userModel.smsPermissionStatus ?? false) &&
            !(userModel.termsAcceptedAt?.isNotEmpty ?? false)) {
          Get.offAllNamed(Routes.termsAndSmsConsentScreen,
              arguments: {"isFromClient": false, "isFromFreelanceEC": true});
        } else {
          Get.offAllNamed(Routes
              .freelanceMainScreen); // Or create a specific Freelance EC home screen
        }
        return;
      }

      // ✅ Navigation logic - Check for pending QR data FIRST
      if (pendingQRData != null && pendingQRData.isNotEmpty) {
        log('🔗 Pending QR data found after login');

        // Only for contractors (not clients/admins)
        if (userRole != "client" &&
            userRole != "superAdmin" &&
            userRole != "admin" &&
            userRole != "coordinator" &&
            userRole != "FreelanceEC") {
          log('✅ User is contractor, navigating to ScanQrDetailScreen');

          // Check if contractor needs to complete onboarding
          if (!(userModel.smsPermissionStatus ?? false) &&
              !(userModel.termsAcceptedAt?.isNotEmpty ?? false)) {
            // Need to complete terms first, store QR data for after
            log('⚠️ Contractor needs to complete terms first');
            DeepLinkService().storePendingQRData(pendingQRData);
            Get.offAllNamed(Routes.termsAndSmsConsentScreen,
                arguments: {"isFromClient": false});
            return;
          }

          if (userModel.isApproved != true) {
            // Not approved yet, store QR data and go to profile
            log('⚠️ Contractor not approved yet');
            DeepLinkService().storePendingQRData(pendingQRData);
            Get.offAllNamed(Routes.contractorProfileScreen);
            return;
          }

          // ✅ All checks passed - Navigate DIRECTLY to ScanQrDetailScreen
          log('🎯 Navigating DIRECTLY to ScanQrDetailScreen');
          DeepLinkService().setDeepLinkFlag();

          Get.offAllNamed(Routes.scanQrDetailScreen,
              arguments: {'qrData': pendingQRData});
          return;
        } else {
          // QR data exists but user is not a contractor
          log('⚠️ QR data exists but user role is: $userRole (not contractor)');
          // Clear the pending data since it's not applicable
          DeepLinkService().getPendingQRData(); // This clears it
        }
      }

      // ✅ Normal navigation flow (no pending QR data)
      log('📱 Normal navigation flow for role: $userRole');

      if (userRole == "client") {
        if (!(userModel.smsPermissionStatus ?? false) &&
            !(userModel.termsAcceptedAt?.isNotEmpty ?? false)) {
          Get.offAllNamed(Routes.termsAndSmsConsentScreen,
              arguments: {"isFromClient": true});
        } else {
          Get.offAllNamed(Routes.clientMainScreen);
        }
      } else if (userRole == "superAdmin" ||
          userRole == "admin" ||
          userRole == "coordinator") {
        Get.offAllNamed(Routes.adminHomeScreen);
      } else {
        // contractor flow (no pending QR data)
        if (!(userModel.smsPermissionStatus ?? false) &&
            !(userModel.termsAcceptedAt?.isNotEmpty ?? false)) {
          Get.offAllNamed(Routes.termsAndSmsConsentScreen,
              arguments: {"isFromClient": false});
        } else if (userModel.isApproved == true) {
          Get.offAllNamed(Routes.homeScreen);
        } else {
          Get.offAllNamed(Routes.contractorProfileScreen);
        }
      }
    });
  }

  Future<void> _tryBiometricLogin() async {
    if (onboardingController.isBiometricProcessing.value) {
      return;
    }

    if (biometricFailCount.value >= 3) {
      CustomWidgets.errorSnackBar(
          content: "Too many failed attempts. Please use password login.");
      return;
    }

    onboardingController.isBiometricProcessing.value = true;
    try {
      final result = await BiometricLoginService()
          .biometricLogin(isFreelanceEC: isFreelanceEC.value);
      if (result != null) {
        biometricFailCount.value = 0;
        final token = result['token'];
        final refreshToken = result['refreshToken'];
        final role = result['role'];

        Get.find<Storage>().storeValue(ConstantKeys.userToken, token ?? "");
        Get.find<Storage>()
            .storeValue(ConstantKeys.refreshToken, refreshToken ?? "");
        Get.find<Storage>().storeValue(
            ConstantKeys.loginTimeStamps, DateTime.now().toString());
        Get.find<Storage>().storeValue(ConstantKeys.userLogOut, false);
        await DeviceRegistrationService.instance.startPeriodicRegistration();

        String url;
        if (role == "FreelanceEC") {
          url = ApiUrls.getUserProfileFreelanceEc;
        } else {
          url = ApiUrls.getUserProfile;
        }

        final userResponse = await DioClient().get(url);
        if (userResponse != null) {
          var response = SingleResponse<UserModel>.fromJson(
            userResponse.data,
            (json) => UserModel.fromJson(json),
          );
          if (response.success ?? false) {
            UserModel userModel = response.data ?? UserModel();
            onboardingController.userModel.value = userModel;
            Get.find<Storage>().storeUserData(userModel);

            try {
              final username = (userModel.name ??
                      "${userModel.firstName ?? ''} ${userModel.lastName ?? ''}")
                  .trim();
              Posthog().identify(userId: userModel.id ?? '', userProperties: {
                "name": username.isEmpty ? (userModel.email ?? '') : username,
                "email": userModel.email ?? '',
                "role": userModel.userRole ?? '',
              });
            } catch (e) {
              log("Posthog identify error: $e");
            }

            // ✅ Check for pending QR data from deep link
            final pendingQRData = DeepLinkService().getPendingQRData();
            log('🔍 Biometric Login - Checking for pending QR data: ${pendingQRData != null ? "Found" : "Not found"}');

            final userRole = userModel.userRole ?? "";

            // ✅ Handle QR data for contractors
            if (userRole == "FreelanceEC") {
              if (!(userModel.smsPermissionStatus ?? false) &&
                  !(userModel.termsAcceptedAt?.isNotEmpty ?? false)) {
                Get.offAllNamed(Routes.termsAndSmsConsentScreen, arguments: {
                  "isFromClient": false,
                  "isFromFreelanceEC": true
                });
              } else {
                Get.offAllNamed(Routes.freelanceMainScreen);
              }
              return;
            }
            // if (pendingQRData != null &&
            //     pendingQRData.isNotEmpty &&
            //     userRole != "client" &&
            //     userRole != "superAdmin" &&
            //     userRole != "admin" &&
            //     userRole != "coordinator") {
            //   log('🔗 Biometric Login - Contractor with pending QR data');
            // }

            // ✅ Handle QR data for contractors
            if (pendingQRData != null &&
                pendingQRData.isNotEmpty &&
                userRole != "client" &&
                userRole != "superAdmin" &&
                userRole != "admin" &&
                userRole != "coordinator" &&
                userRole != "FreelanceEC") {
              log('🔗 Biometric Login - Contractor with pending QR data');

              // Check if contractor needs to complete onboarding
              if (!(userModel.smsPermissionStatus ?? false) &&
                  !(userModel.termsAcceptedAt?.isNotEmpty ?? false)) {
                log('⚠️ Contractor needs to complete terms first');
                DeepLinkService().storePendingQRData(pendingQRData);
                Get.offAllNamed(Routes.termsAndSmsConsentScreen,
                    arguments: {"isFromClient": false});
                return;
              }

              if (userModel.isApproved != true) {
                log('⚠️ Contractor not approved yet');
                DeepLinkService().storePendingQRData(pendingQRData);
                Get.offAllNamed(Routes.contractorProfileScreen);
                return;
              }

              // ✅ Navigate directly to ScanQrDetailScreen
              log('🎯 Biometric Login - Navigating to ScanQrDetailScreen');
              DeepLinkService().setDeepLinkFlag();
              Get.offAllNamed(Routes.scanQrDetailScreen,
                  arguments: {'qrData': pendingQRData});
              return;
            }

            // ✅ Normal navigation flow (no pending QR data or not contractor)
            if (userRole == "client") {
              if (!(userModel.smsPermissionStatus ?? false) &&
                  !(userModel.termsAcceptedAt?.isNotEmpty ?? false)) {
                Get.offAllNamed(Routes.termsAndSmsConsentScreen,
                    arguments: {"isFromClient": true});
              } else {
                Get.offAllNamed(Routes.clientMainScreen);
              }
            } else if (userRole == "superAdmin" ||
                userRole == "admin" ||
                userRole == "coordinator") {
              Get.offAllNamed(Routes.adminHomeScreen);
            } else {
              // contractor flow (no pending QR data)
              if (!(userModel.smsPermissionStatus ?? false) &&
                  !(userModel.termsAcceptedAt?.isNotEmpty ?? false)) {
                Get.offAllNamed(Routes.termsAndSmsConsentScreen,
                    arguments: {"isFromClient": false});
              } else if (userModel.isApproved == true) {
                Get.offAllNamed(Routes.homeScreen);
              } else {
                Get.offAllNamed(Routes.contractorProfileScreen);
              }
            }
          } else {
            CustomWidgets.errorSnackBar(content: "Failed to fetch user data.");
          }
        }
      } else {
        biometricFailCount.value++;
        if (biometricFailCount.value >= 3) {
          CustomWidgets.errorSnackBar(
              content: "Too many failed attempts. Please use password login.");
        }
      }
    } on PlatformException catch (e) {
      if (e.code == "lockedOut" || e.code == "permanentlyLockedOut") {
        biometricFailCount.value = 3;
        CustomWidgets.errorSnackBar(
            content:
                "Biometric login is locked by the system. Please use password login.");
      } else {
        biometricFailCount.value++;
        if (biometricFailCount.value >= 3) {
          CustomWidgets.errorSnackBar(
              content: "Too many failed attempts. Please use password login.");
        } else {
          CustomWidgets.errorSnackBar(
              content: "Biometric login failed. Try again.");
        }
      }
    } catch (e) {
      CustomWidgets.errorSnackBar(content: "Biometric login failed: $e");
    } finally {
      onboardingController.isBiometricProcessing.value = false;
    }
  }

  bool validate() {
    if (emailController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter email");
      return false;
    }
    if (!CustomWidgets.validateEmail(emailController.text.trim())) {
      CustomWidgets.errorSnackBar(content: "Please enter valid email");
      return false;
    }
    if (passwordController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter password");
      return false;
    }
    return true;
  }
}
