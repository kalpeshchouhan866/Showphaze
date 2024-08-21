import 'dart:async';
import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get/get_connect/http/src/utils/utils.dart';
import 'package:package_info/package_info.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/promotion_data_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/network/notifications_services.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/routes/constants_keys.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/my_upgrade_alert.dart';
import 'package:showphaze/widgets/phone_formatter.dart';
import 'package:sizer/sizer.dart';
import 'package:upgrader/upgrader.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  OnboardingController onboardingController = Get.put(OnboardingController());

  @override
  void initState() {
    super.initState();

    UserModel userModel = Get.find<Storage>().restoreUserData() ?? UserModel();
    onboardingController.userModel.value = userModel;
    String token = Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";

    Timer(const Duration(seconds: 3), () async {
      // get available version
      final appcast = Appcast();
      final AppcastItem bestItem = appcast.bestItem() ?? AppcastItem();
      final String? availableVersion = bestItem.displayVersionString;

      // get current app version
      final PackageInfo packageInfo = await PackageInfo.fromPlatform();
      final installedVersion = packageInfo.version;
      log("Installed version: $installedVersion");
      log("Available version: $availableVersion");

      if ((availableVersion != installedVersion) &&
          (availableVersion != null)) {
        log("Update available");
        return;
      }

      if (token.isNotEmpty) {
        if ((userModel.userRole ?? "") == "client") {
          Get.offAllNamed(Routes.clientMainScreen);
        } else if ((userModel.userRole ?? "") == "superAdmin") {
          Get.offAllNamed(Routes.adminHomeScreen);
        } else if ((userModel.userRole ?? "") == "admin") {
          Get.offAllNamed(Routes.adminHomeScreen);
        } else {
          if (!(userModel.isRoleInformationAdded ?? false)) {
            Get.offAllNamed(Routes.onboardingScreen,
                arguments: {"isFromLogin": true, "page": 1});
          } else if (!(userModel.isCareerGoalsAdded ?? false)) {
            Get.offAllNamed(Routes.onboardingScreen,
                arguments: {"isFromLogin": true, "page": 2});
          } else if (((userModel.roleExperience ?? []).isEmpty)) {
            Get.offAllNamed(Routes.onboardingScreen,
                arguments: {"isFromLogin": true, "page": 3});
          } else {
            Get.offAllNamed(Routes.homeScreen);
          }
        }
      } else {
        Get.offAllNamed(Routes.loginOptionScreen);
      }
      // _showMyDialog();
    });

    /// raffle commit for now
    // call function every 10 seconds
    /* Timer.periodic(const Duration(seconds: 180), (timer) {
      // log("Pop up called");
      _showMyDialog();
    });*/
  }

  @override
  Widget build(BuildContext context) {
    return AppUpgradeAlert(
      dialogStyle: UpgradeDialogStyle.material,
      shouldPopScope: () => false,
      showIgnore: false,
      showLater: false,
      upgrader: Upgrader(
        messages: UpgraderMessages(
          code: 'en',
        ),
        languageCode: 'en',
        //debugDisplayAlways: true,
        debugLogging: false,
      ),
      child: Scaffold(
        // appBar: CustomWidgets.noAppBar(),
        backgroundColor: blackColor,
        body: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage("assets/images/ic_splashbg.png"),
              fit: BoxFit.cover,
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(25),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image(
                    image: const AssetImage(
                      "assets/images/ic_splash_logo.png",
                    ),
                    height: 15.h,
                  ),
                  CustomText(
                    text: "PROFESSIONAL CREWS FOR PRODUCTIONS AND EVENTS",
                    fontWeight: FontWeight.w500,
                    textAlign: TextAlign.center,
                    textColor: whiteColor,
                    textSize: 18,
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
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
        "email": emailController.text,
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
}
