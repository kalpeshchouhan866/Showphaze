import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/biometric_service/biometric_service.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/notifications_services.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/services/deep_link_service.dart';
import 'package:showphaze/services/device_registration_service.dart';
import 'package:showphaze/ui/biometric/biometric_widgets.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../network/client/api_url.dart';
import '../../network/client/dio_client.dart';
import '../../network/model/common_models/single_model.dart';
import '../../network/model/user_model.dart';
import '../../routes/constants_keys.dart';
import '../../storage/get_storage.dart';
import '../onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/custom_background_container.dart';

class SecurityPinScreen extends StatefulWidget {
  const SecurityPinScreen({super.key});

  @override
  State<SecurityPinScreen> createState() => _SecurityPinScreenState();
}

class _SecurityPinScreenState extends State<SecurityPinScreen> {
  final otp1Controller = TextEditingController();
  final otp2Controller = TextEditingController();
  final otp3Controller = TextEditingController();
  final otp4Controller = TextEditingController();
  final otp5Controller = TextEditingController();
  final otp6Controller = TextEditingController();

  final focusNode1 = FocusNode();
  final focusNode2 = FocusNode();
  final focusNode3 = FocusNode();
  final focusNode4 = FocusNode();
  final focusNode5 = FocusNode();
  final focusNode6 = FocusNode();

  String userId = '';
  String email = '';
  String deviceToken = '';
  String password = '';
  bool isFromClient = false;
  bool isFromBuildEvent = false;
  bool isFromFreelanceEC = false;

  var biometricFailCount = 0.obs;

  final interval = const Duration(seconds: 1);

  final int timerMaxSeconds = 90;

  int currentSeconds = 0;

  String get timerText =>
      '${((timerMaxSeconds - currentSeconds) ~/ 60).toString().padLeft(2, '0')}: ${((timerMaxSeconds - currentSeconds) % 60).toString().padLeft(2, '0')}';

  Timer? timer;

  startTimeout([int? milliseconds]) {
    var duration = interval;
    timer = Timer.periodic(duration, (timer) {
      setState(() {
        currentSeconds = timer.tick;
        if (timer.tick >= timerMaxSeconds) timer.cancel();
      });
    });
  }

  OnboardingController onboardingController = Get.put(OnboardingController());

  @override
  void initState() {
    startTimeout();
    userId = Get.arguments["userId"] ?? "";
    email = Get.arguments["email"] ?? "";
    isFromClient = Get.arguments["isFromClient"] ?? false;
    isFromBuildEvent = Get.arguments["isFromBuildEvent"] ?? false;
    isFromFreelanceEC = Get.arguments["isFromFreelanceEC"] ?? false;
    password = Get.arguments["password"] ?? "";
    deviceToken = Get.arguments["deviceToken"] ?? "";
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
    timer!.cancel();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: CustomWidgets.noAppBar(),
      backgroundColor: blackColor,
      body: CustomBackgroundContainer(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(15),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image(
                  image: const AssetImage(
                    "assets/images/ic_splash_logo.png",
                  ),
                  height: isTab() ? 12.w : 15.h,
                ),
                // Center(
                //   child: CustomText(
                //     text: "LET US TAKE CARE OF YOUR CREWING NEEDS",
                //     fontWeight: FontWeight.w400,
                //     textAlign: TextAlign.center,
                //     textColor: whiteColor,
                //     textSize: 16,
                //   ),
                // ),
                SizedBox(
                  height: 7.h,
                ),
                Center(
                  child: CustomText(
                    text: "Confirm it's you".toUpperCase(),
                    fontWeight: FontWeight.w500,
                    textAlign: TextAlign.center,
                    textColor: whiteColor,
                    textSize: 30,
                  ),
                ),
                SizedBox(
                  height: 3.h,
                ),
                Center(
                  child: CustomText(
                    text: "An OTP has been sent to your email address: $email.",
                    fontWeight: FontWeight.w400,
                    textAlign: TextAlign.center,
                    textColor: whiteColor,
                    textSize: 12,
                  ),
                ),
                SizedBox(
                  height: 4.h,
                ),
                const CustomText(
                  text: "Enter the OTP to continue.",
                  textColor: Colors.white,
                  fontWeight: FontWeight.w300,
                  textSize: 12,
                ),
                SizedBox(
                  height: 1.h,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: CustomTextField(
                        maxLength: 1,
                        height: 7.h,
                        controller: otp1Controller,
                        textInputType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        textAlign: TextAlign.center,
                        borderRadius: 15,
                        focusNode: focusNode1,
                        expands: true,
                        onChanged: (value) {
                          if ((value ?? "").isNotEmpty) {
                            focusNode2.requestFocus();
                          }
                          return null;
                        },
                      ),
                    ),
                    const Center(
                      child: CustomText(
                        text: " - ",
                        textColor: whiteColor,
                      ),
                    ),
                    Expanded(
                      child: CustomTextField(
                        maxLength: 1,
                        height: 7.h,
                        controller: otp2Controller,
                        textInputType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        textAlign: TextAlign.center,
                        borderRadius: 15,
                        focusNode: focusNode2,
                        expands: true,
                        onChanged: (value) {
                          if ((value ?? "").isNotEmpty) {
                            focusNode3.requestFocus();
                          } else {
                            focusNode1.requestFocus();
                          }
                          return null;
                        },
                      ),
                    ),
                    const Center(
                      child: CustomText(
                        text: " - ",
                        textColor: whiteColor,
                      ),
                    ),
                    Expanded(
                      child: CustomTextField(
                        maxLength: 1,
                        height: 7.h,
                        controller: otp3Controller,
                        textInputType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        textAlign: TextAlign.center,
                        borderRadius: 15,
                        focusNode: focusNode3,
                        expands: true,
                        onChanged: (value) {
                          if ((value ?? "").isNotEmpty) {
                            focusNode4.requestFocus();
                          } else {
                            focusNode2.requestFocus();
                          }
                          return null;
                        },
                      ),
                    ),
                    const Center(
                      child: CustomText(
                        text: " - ",
                        textColor: whiteColor,
                      ),
                    ),
                    Expanded(
                      child: CustomTextField(
                        maxLength: 1,
                        height: 7.h,
                        controller: otp4Controller,
                        textInputType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        textAlign: TextAlign.center,
                        borderRadius: 15,
                        focusNode: focusNode4,
                        expands: true,
                        onChanged: (value) {
                          if ((value ?? "").isNotEmpty) {
                            focusNode5.requestFocus();
                          } else {
                            focusNode3.requestFocus();
                          }
                          return null;
                        },
                      ),
                    ),
                    const Center(
                      child: CustomText(
                        text: " - ",
                        textColor: whiteColor,
                      ),
                    ),
                    Expanded(
                      child: CustomTextField(
                        maxLength: 1,
                        height: 7.h,
                        controller: otp5Controller,
                        textInputType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        textAlign: TextAlign.center,
                        borderRadius: 15,
                        focusNode: focusNode5,
                        expands: true,
                        onChanged: (value) {
                          if ((value ?? "").isNotEmpty) {
                            focusNode6.requestFocus();
                          } else {
                            focusNode4.requestFocus();
                          }
                          return null;
                        },
                      ),
                    ),
                    const Center(
                      child: CustomText(
                        text: " - ",
                        textColor: whiteColor,
                      ),
                    ),
                    Expanded(
                      child: CustomTextField(
                        maxLength: 1,
                        height: 7.h,
                        controller: otp6Controller,
                        textInputType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        textAlign: TextAlign.center,
                        borderRadius: 15,
                        focusNode: focusNode6,
                        expands: true,
                        onChanged: (value) {
                          if ((value ?? "").isNotEmpty) {
                          } else {
                            focusNode5.requestFocus();
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 3.h,
                ),
                Center(
                    child: CustomText(
                  text: timerText,
                  textColor: pinkColor,
                )),
                SizedBox(
                  height: 1.h,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CustomText(
                      text: "Didn't receive the OTP? ",
                      textColor: whiteColor,
                      textSize: 12,
                      fontWeight: FontWeight.w300,
                    ),
                    InkWell(
                      onTap: () {
                        if (currentSeconds == 90) {
                          callResendCodeApi();
                        }
                      },
                      child: CustomText(
                        text: "Resend Code",
                        textColor: currentSeconds != 90
                            ? whiteColor.withAlpha(90)
                            : pinkColor,
                        textSize: 12,
                        fontWeight: FontWeight.w500,
                        underline: true,
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 3.h,
                ),
                CustomButton(
                    onTap: () {
                      callVerifyApi();
                    },
                    color: const Color(0xffD175B6),
                    title: "Verify".toUpperCase()),
                SizedBox(
                  height: 2.h,
                ),
                Center(
                  child: InkWell(
                    onTap: () {
                      Get.back();
                    },
                    child: const CustomText(
                      text: "Go Back",
                      textSize: 12,
                      underline: true,
                      textColor: whiteColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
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

  callResendCodeApi() async {
    var formData;
    if (isFromFreelanceEC) {
      formData = {
        "email": email,
        "password": password,
        "deviceToken": deviceToken
      };
    } else {
      formData = {"email": email};
    }

    CustomWidgets.showLoader();
    String url;
    if (isFromFreelanceEC) {
      url = ApiUrls.signInFreelanceEC;
    } else {
      url = ApiUrls.resendOtp;
    }
    await DioClient().post(url, formData).then((value) {
      Get.back();
      if (value != null) {
        if (value.data["status"] == 200) {
          startTimeout();
        }
      }
    });
  }

  callVerifyApi() async {
    String otp = otp1Controller.text.trim() +
        otp2Controller.text.trim() +
        otp3Controller.text.trim() +
        otp4Controller.text.trim() +
        otp5Controller.text.trim() +
        otp6Controller.text.trim();

    if (otp.length < 6) {
      CustomWidgets.errorSnackBar(content: "Please enter valid OTP");
      return;
    }
    String deviceToken = await NotificationServices().getDeviceToken();

    var formData = {"otp": otp, "email": email, "deviceToken": deviceToken};
    CustomWidgets.showLoader();
    String url;
    if (isFromFreelanceEC) {
      url = ApiUrls.verifyOTPFreelanceEc;
    } else {
      url = ApiUrls.verifyOtp;
    }
    await DioClient().post(url, formData).then((value) async {
      CustomWidgets.hideLoader(); // hide loader before biometric dialog
      if (value == null) return;

      var response = SingleResponse<UserModel>.fromJson(
        value.data,
        (json) => UserModel.fromJson(json),
      );

      if (!(response.success ?? false)) {
        CustomWidgets.errorSnackBar(content: response.message.toString());
        return;
      }

      // ──────────────────────────────────────────────────────
      // 1. Store final token / user data
      // ──────────────────────────────────────────────────────
      UserModel userModel = response.data ?? UserModel();
      onboardingController.userModel.value = userModel;
      Get.find<Storage>().storeUserData(userModel);
      Get.find<Storage>()
          .storeValue(ConstantKeys.userToken, response.token ?? "");
      Get.find<Storage>()
          .storeValue(ConstantKeys.refreshToken, response.refreshToken ?? "");

      // Start device registration service after successful 2FA login
      await DeviceRegistrationService.instance.startPeriodicRegistration();

      final userRole = userModel.userRole ?? "";
      final fullName =
          (userModel.firstName != null && userModel.lastName != null)
              ? "${userModel.firstName} ${userModel.lastName}"
              : userModel.name ?? "";

      // ──────────────────────────────────────────────────────
      // 2. **Ask for biometric** (only once, after OTP)
      // ──────────────────────────────────────────────────────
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
            bool didSetup = await BiometricWidgets.showBiometricOptInDialog(
              userId,
              userRole,
              email,
              fullName,
              Get.context!,
            );
            if (!didSetup) await backendRegistered();
          }
        } else {
          if (!await backendRegistered()) {
            bool didSetup = await BiometricWidgets.showBiometricOptInDialog(
              userId,
              userRole,
              email,
              fullName,
              Get.context!,
            );
            if (!didSetup) await backendRegistered();
          }
        }
      }

      final pendingQRData = DeepLinkService().getPendingQRData();
      log('🔍 Checking for pending QR data: ${pendingQRData != null ? "Found" : "Not found"}');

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

      // ──────────────────────────────────────────────────────
      // 3. Final navigation (unchanged)
      // ──────────────────────────────────────────────────────
      if ((userModel.userRole ?? "") == "client") {
        if (isFromBuildEvent) {
          Get.back();
          Get.back();
        } else {
          Get.offAllNamed(Routes.clientMainScreen);
        }
      } else if ((userModel.userRole ?? "").toLowerCase().contains("admin")) {
        Get.offAllNamed(Routes.adminHomeScreen);
      } else if ((userModel.userRole ?? "")
          .toLowerCase()
          .contains("freelanceec")) {
        Get.offAllNamed(Routes.freelanceMainScreen);
      } else {
        Get.offAllNamed(Routes.homeScreen);
      }
    });
  }
}
