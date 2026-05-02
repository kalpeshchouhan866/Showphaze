import 'dart:async';
import 'dart:developer';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';

import 'package:package_info_plus/package_info_plus.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';

import 'package:showphaze/network/model/common_models/single_model.dart';

import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/network/notifications_services.dart';

import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/routes/constants_keys.dart';
import 'package:showphaze/services/deep_link_service.dart';
import 'package:showphaze/storage/get_storage.dart';

import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/my_upgrade_alert.dart';
import 'package:upgrader/upgrader.dart';
import 'package:posthog_flutter/posthog_flutter.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  // Create and reuse a single Upgrader instance.
  final Upgrader upgraderInstance = Upgrader(
    messages: UpgraderMessages(code: 'en'),
    languageCode: 'en',
    // debugLogging: true,
    // debugDisplayAlways: true,
    durationUntilAlertAgain: Duration.zero, // Add this line
  );
  OnboardingController onboardingController = Get.put(OnboardingController());

  UserModel userModel = UserModel();
  late String token;

  @override
  void initState() {
    super.initState();

    userModel = Get.find<Storage>().restoreUserData();
    token = Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";

    // 🔥 FIX: Delay observable update
    WidgetsBinding.instance.addPostFrameCallback((_) {
      onboardingController.userModel.value = userModel;
    });

    _checkNotificationLaunch();
  }

  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

// 🔥 NEW METHOD: Check if app was launched from notification
  Future<void> _checkNotificationLaunch() async {
    // print('🚀 SPLASH: Checking notification sources...');

    // Check AwesomeNotifications (local notifications)
    // ReceivedAction? awesomeAction = await AwesomeNotifications()
    //     .getInitialNotificationAction(removeFromActionEvents: false);

    // Check Firebase (backend notifications) - THIS IS THE KEY!
    RemoteMessage? firebaseMessage =
        await FirebaseMessaging.instance.getInitialMessage();

    // print('🔔 SPLASH: AwesomeAction = ${awesomeAction?.payload}');
    // print('🔔 SPLASH: FirebaseMessage = ${firebaseMessage?.data}');

    // Handle Firebase notification (from backend)
    if (firebaseMessage != null) {
      // print('✅ SPLASH: Handling Firebase notification from terminated state');

      // Wait for GetX and app to be ready
      await Future.delayed(const Duration(milliseconds: 1500));
      // await _waitForGetXReady();

      // Navigate based on Firebase message
      NotificationServices().handleNotificationActionSplash(firebaseMessage);
      // _handleFirebaseNotification(firebaseMessage);
      return; // Don't do normal splash navigation
    }

    // Handle AwesomeNotifications (local notifications)
    // if (awesomeAction != null) {
    //   print('✅ SPLASH: Handling AwesomeNotification from terminated state');

    //   await Future.delayed(const Duration(milliseconds: 1500));
    //   // await _waitForGetXReady();

    //   NotificationServices().handleNotificationAction(awesomeAction);
    //   return; // Don't do normal splash navigation
    // }

    // Normal app launch - proceed with existing logic
    // print('📱 SPLASH: Normal launch - proceeding with version check');

    // Delay navigation to allow Upgrader to fetch version info.
    _timer = Timer(const Duration(seconds: 3), () async {
      // Check if the version info is available.
      final versionInfo = upgraderInstance.state.versionInfo;
      if (versionInfo == null) {
        log("Version info not available yet. Waiting a bit longer...");
        _timer = Timer(const Duration(seconds: 2), () => navigateNext());
      } else {
        await navigateNext();
      }
    });
  }

  Future<void> navigateNext() async {
    // ✅ Check if user is already on onboarding screen (from contractor signup deep link)
    final currentRoute = Get.currentRoute;
    if (currentRoute == Routes.onboardingScreen) {
      log('⚠️ User already on onboarding screen, skipping splash navigation');
      return;
    }

    // Get current installed version.
    final PackageInfo packageInfo = await PackageInfo.fromPlatform();
    final installedVersion = packageInfo.version;

    // Retrieve the store version from Upgrader.
    final versionInfo = upgraderInstance.state.versionInfo;

    log("Installed version: $installedVersion");
    if (versionInfo != null) {
      log("Store version: ${versionInfo.appStoreVersion}");
    }

    // Check for update
    if (versionInfo != null) {
      if (versionInfo.installedVersion! < versionInfo.appStoreVersion) {
        log("Update available. Waiting for user to update via dialog.");
        return;
      } else {
        log("App is up to date. Proceeding with navigation.");
      }
    }

    // ✅ Check for pending deep link FIRST
    final deepLinkService = DeepLinkService();
    final pendingQRData = deepLinkService.getPendingQRData();
    final hasDeepLink = pendingQRData != null || deepLinkService.isFromDeepLink;

    if (hasDeepLink) {
      log('🔗 SPLASH: Deep link detected, checking auth status');
    }

    // Navigation logic
    // Re-read token to get the latest value (in case it was cleared by logout)
    token = Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";

    if (token.isNotEmpty) {
      // User is logged in
      log('✅ User is logged in (token exists)');

      // If userModel is empty or missing critical data, fetch it first
      if (userModel.id == null || (userModel.userRole ?? "").isEmpty) {
        log('⚠️ UserModel is incomplete, fetching profile...');
        await updateUserProfile();
        // Re-read userModel after update
        userModel = Get.find<Storage>().restoreUserData();
      }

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

      if ((userModel.userRole ?? "") == "client") {
        await updateUserProfile();
        if (!(userModel.smsPermissionStatus ?? false) &&
            !(userModel.termsAcceptedAt?.isNotEmpty ?? false)) {
          // Client needs to accept terms
          if (hasDeepLink) {
            // Store QR data for after terms acceptance
            if (pendingQRData != null) {
              deepLinkService.storePendingQRData(pendingQRData);
            }
          }
          Get.offAllNamed(Routes.termsAndSmsConsentScreen,
              arguments: {"isFromClient": true});
        } else {
          Get.offAllNamed(Routes.clientMainScreen);
        }
      } else if ((userModel.userRole ?? "") == "FreelanceEC") {
        await updateUserProfile();
        if (!(userModel.smsPermissionStatus ?? false) &&
            !(userModel.termsAcceptedAt?.isNotEmpty ?? false)) {
          // Client needs to accept terms
          if (hasDeepLink) {
            // Store QR data for after terms acceptance
            if (pendingQRData != null) {
              deepLinkService.storePendingQRData(pendingQRData);
            }
          }
          Get.offAllNamed(Routes.termsAndSmsConsentScreen,
              arguments: {"isFromClient": false, "isFromFreelanceEC": true});
        } else {
          Get.offAllNamed(Routes.freelanceMainScreen);
        }
      } else if ((userModel.userRole ?? "") == "superAdmin" ||
          (userModel.userRole ?? "") == "admin" ||
          (userModel.userRole ?? "") == "coordinator") {
        // Admin/Coordinator
        Get.offAllNamed(Routes.adminHomeScreen);
      } else {
        // Contractor
        await fetchContractorDetail();

        if (!(userModel.smsPermissionStatus ?? false) &&
            !(userModel.termsAcceptedAt?.isNotEmpty ?? false)) {
          // Contractor needs to accept terms
          log('⚠️ Contractor needs to complete terms');
          if (hasDeepLink && pendingQRData != null) {
            deepLinkService.storePendingQRData(pendingQRData);
          }
          Get.offAllNamed(Routes.termsAndSmsConsentScreen,
              arguments: {"isFromClient": false});
        } else if (!(userModel.isApproved ?? false)) {
          // Contractor not approved
          log('⚠️ Contractor not approved yet');
          if (hasDeepLink && pendingQRData != null) {
            deepLinkService.storePendingQRData(pendingQRData);
          }
          Get.offAllNamed(Routes.contractorProfileScreen);
        } else {
          // ✅ Contractor is approved and terms accepted
          if (hasDeepLink && pendingQRData != null) {
            // log('🎯 SPLASH: Contractor approved + deep link, navigating to ScanQrDetailScreen');
            // print(
            //     '🎯 SPLASH: Contractor approved + deep link, navigating to ScanQrDetailScreen');

            // // Set deep link flag
            // deepLinkService.setDeepLinkFlag();

            // // Navigate DIRECTLY to ScanQrDetailScreen
            // Get.offAllNamed(Routes.scanQrDetailScreen,
            //     arguments: {'qrData': pendingQRData});
            return; // Critical: prevent falling through to homeScreen
          } else {
            // Normal contractor flow - no deep link
            print('📱 No deep link, going to normal home screen');
            log('📱 No deep link, going to normal home screen');
            Get.offAllNamed(Routes.homeScreen);
          }
        }
      }
    } else {
      // User is NOT logged in
      log('🔐 User not logged in');

      if (hasDeepLink && pendingQRData != null) {
        // Store QR data for after login
        log('🔗 Storing QR data for after login');
        deepLinkService.storePendingQRData(pendingQRData);
      }

      Get.offAllNamed(Routes.loginOptionScreen);
    }
  }

  Future<void> fetchContractorDetail() async {
    await DioClient()
        .get("${ApiUrls.getContractor}/${userModel.id}")
        .then((value) {
      if (value != null) {
        var response = SingleResponse<UserModel>.fromJson(
          value.data,
          (json) => UserModel.fromJson(json),
        );
        if (response.success ?? false) {
          if (mounted) {
            setState(() {
              userModel = response.data ?? UserModel();
            });
          } else {
            userModel = response.data ?? UserModel();
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  Future<void> updateUserProfile() async {
    try {
      String url;
      if ((userModel.userRole ?? "") == "FreelanceEC") {
        url = ApiUrls.getUserProfileFreelanceEc;
      } else {
        url = ApiUrls.getUserProfile;
      }
      final value = await DioClient().get(url);
      if (value != null && value.statusCode == 200) {
        final storage = Get.find<Storage>();
        final existingUser = storage.restoreUserData();
        final newUser = UserModel.fromJson(value.data['data']);

        if (mounted) {
          setState(() {
            userModel = newUser;
          });
        } else {
          userModel = newUser;
        }

        final mergedUser = existingUser.copyWithNonNull(newUser);
        storage.storeUserData(mergedUser);
      }
    } catch (e) {
      log("Error updating user profile: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppUpgradeAlert(
      dialogStyle: UpgradeDialogStyle.material,
      shouldPopScope: () => false,
      showIgnore: false,
      showLater: false,
      upgrader: upgraderInstance,
      child: Scaffold(
        backgroundColor: blackColor,
        body: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage("assets/images/App_screenV2.png"),
              fit: BoxFit.cover,
            ),
          ),
          child: const SafeArea(
            child: Padding(
              padding: EdgeInsets.all(25),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Image(
                  //   image: const AssetImage(
                  //     "assets/images/ic_loginbg.png",
                  //   ),
                  //   height: 15.h,
                  // ),
                  // CustomText(
                  //   text: "PROFESSIONAL CREWS FOR PRODUCTIONS AND EVENTS",
                  //   fontWeight: FontWeight.w500,
                  //   textAlign: TextAlign.center,
                  //   textColor: whiteColor,
                  //   textSize: 18,
                  // )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// raffle Widget commit for now
/*  Future<void> _showMyDialog() async {
    // get local promotion data
    PromotionDataModel promotionDataModel =
        Get.find<Storage>().restorePromotionData();
    bool dontShowAgain = false;
    final TextEditingController nameController = TextEditingController();
    final TextEditingController emailController = TextEditingController();
    final TextEditingController phoneController = TextEditingController();

    bool validateForm() {
      if (nameController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter your full name");
        return false;
      }
      // check email format
      if (!GetUtils.isEmail(emailController.text.trim())) {
        CustomWidgets.errorSnackBar(
            content: "Please enter a valid email address");
        return false;
      }
      if (emailController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter your email address");
        return false;
      }
      if (phoneController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter your phone number");
        return false;
      }
      // check phone number format
      if (phoneController.text.trim().length < 12) {
        CustomWidgets.errorSnackBar(
            content: "Please enter a valid phone number");
        return false;
      }
      return true;
    }

    hitApi() async {
      // close the keyboard
      // FocusScope.of(context).unfocus();
      // validate the form
      if (!validateForm()) {
        return;
      }
      log("Hit api called");
      String deviceToken = await NotificationServices().getDeviceToken();
      UserModel userModel = Get.find<Storage>().restoreUserData();
      Map<String, dynamic> body = {
        "userName": nameController.text,
        "email": CustomWidgets.sanitizeEmail(emailController.text),
        "mobile": phoneController.text.replaceAll("-", ""),
        "userId": userModel.id,
        "deviceToken": deviceToken,
      };
      CustomWidgets.showLoader();
      await DioClient()
          .post(ApiUrls.triggerRaffleNotification, body)
          .then((value) async {
        Get.back();
        if (value != null) {
          final PromotionDataResult promotionData =
              PromotionDataResult.fromJson(value.data);

          if (value.data["status"] == 200) {
            Get.back();
            CustomWidgets.successSnackBar(
                content: promotionData.message ?? "Success");
            promotionDataModel.dontShowAgain = true;
            Get.find<Storage>().storePromotionData(promotionDataModel);
          } else {
            CustomWidgets.errorSnackBar(
                content: promotionData.message ?? "Something went wrong");
            // Get.back();
          }
        }
        Get.back();
      });
    }

    // check if a dialog is already open
    if (Get.isDialogOpen!) {
      // log("Dialog is already open");
      return;
    }
    if (promotionDataModel.dontShowAgain ?? false) {
      log("Don't show again is checked");
      return;
    }
    Get.dialog(
      barrierDismissible: false,
      StatefulBuilder(builder: (BuildContext context, setState) {
        return GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          child: SimpleDialog(
            backgroundColor: blackColor,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
                side: const BorderSide(color: pinkColor)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 20,
            ),
            // title: Row(
            //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //   children: [
            //     CustomText(
            //       text: "Raffle",
            //       fontWeight: FontWeight.w500,
            //       textAlign: TextAlign.center,
            //       textColor: blackColor,
            //       textSize: 18,
            //     ),
            //     IconButton(
            //       onPressed: () {
            //         Get.back();
            //       },
            //       icon: const Icon(
            //         Icons.close,
            //         color: pinkColor,
            //         size: 30,
            //       ),
            //     ),
            //   ],
            // ),
            children: [
              const SizedBox(height: 10),
              SizedBox(
                  height: 80,
                  width: 80,
                  child: Image.asset('assets/images/ic_two_tickets.png')),
              CustomText(
                text: "Enter the raffle to get a chance to win Prizes.",
                fontWeight: FontWeight.w400,
                textAlign: TextAlign.center,
                textColor: whiteColor,
                textSize: 16,
              ),
              CustomTextField(
                prefixIcon: "assets/images/ic_user_sharing.png",
                isDark: true,
                controller: nameController,
                heading: "Full Name",
                hintText: "Enter your full name",
                textInputType: TextInputType.text,
                textInputAction: TextInputAction.next,
              ),
              CustomTextField(
                prefixIcon: "assets/images/ic_mail.png",
                isDark: true,
                controller: emailController,
                heading: "Email",
                hintText: "Enter your email address",
                textInputType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
              ),
              CustomTextField(
                prefixIcon: "assets/images/ic_calling.png",
                isDark: true,
                controller: phoneController,
                heading: "Phone Number",
                hintText: "Enter your phone number",
                textInputType: TextInputType.phone,
                maxLength: 12,
                textInputAction: TextInputAction.done,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  PhoneNumberFormatter(),
                ],
              ),
              const SizedBox(
                height: 10,
              ),
              // check box - Don't show this pop up again!
              Row(
                children: [
                  // Checkbox
                  Checkbox(
                      value: dontShowAgain,
                      activeColor: pinkColor,
                      // border color
                      side: const BorderSide(color: pinkColor),
                      onChanged: (v) {
                        setState(() {
                          dontShowAgain = v ?? false;
                        });
                      }),
                  Expanded(
                    child: CustomText(
                      text: "Don't show this pop up again!",
                      style: const TextStyle(
                        color: pinkColor,
                        fontSize: 16,
                      ),
                    ),
                  )
                ],
              ),
              const SizedBox(
                height: 10,
              ),
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      color: pinkColor,
                      title: "Participate Now",
                      onTap: () async {
                        log("Participate now clicked");
                        await hitApi();
                      },
                    ),
                  ),
                  const SizedBox(
                    width: 10,
                  ),
                  Expanded(
                    child: CustomStrokeBtn(
                      title: "Close",
                      onTap: () {
                        // check if the user has checked the don't show again checkbox
                        if (dontShowAgain) {
                          promotionDataModel.dontShowAgain = true;
                          Get.find<Storage>()
                              .storePromotionData(promotionDataModel);
                        }
                        Get.back();
                      },
                    ),
                  ),
                ],
              )
            ],
          ),
        );
      }),
    );
  }*/
// }
