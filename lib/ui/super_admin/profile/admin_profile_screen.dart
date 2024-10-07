import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_button_icon.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/phone_formatter.dart';
import 'package:sizer/sizer.dart';

import '../../../../widgets/colors.dart';
import '../../../../widgets/custom_text.dart';
import '../../../../widgets/custom_widgets.dart';

class AdminProfileScreen extends StatefulWidget {
  const AdminProfileScreen({super.key});

  @override
  State<AdminProfileScreen> createState() => _AdminProfileScreenState();
}

class _AdminProfileScreenState extends State<AdminProfileScreen> {
  bool showBackButton = false;
  OnboardingController onboardingController = Get.put(OnboardingController());
  @override
  Widget build(BuildContext context) {
    showBackButton = Get.arguments?["showBackButton"] ?? false;
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: Container(
        height: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: const AssetImage("assets/images/ic_loginbg.png"),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.7),
              BlendMode.darken,
            ),
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 3.h,
              ),
              showBackButton
                  ? CommonToolBar()
                  : Center(
                      child: Image(
                        image: const AssetImage(
                          'assets/images/ic_splash_logo.png',
                        ),
                        width: 70.w,
                      ),
                    ),
              SizedBox(
                height: 3.h,
              ),
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: Container(
                    height: 13.h,
                    width: 13.h,
                    decoration: BoxDecoration(
                        color: whiteColor,
                        borderRadius: BorderRadius.circular(100)),
                    child:
                        onboardingController.userModel.value.profileImageUrl !=
                                null
                            ? Image.network(
                                onboardingController
                                        .userModel.value.profileImageUrl ??
                                    "",
                                fit: BoxFit.cover,
                              )
                            : const Image(
                                image: AssetImage(
                                    'assets/images/ic_user_placeholder.png')),
                  ),
                ),
              ),
              SizedBox(
                height: 2.h,
              ),
              onboardingController.userModel.value.firstName == null
                  ? Container()
                  : Center(
                      child: CustomText(
                        text:
                            "${onboardingController.userModel.value.firstName}",
                        textColor: whiteColor,
                        textSize: 18,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
              // Center(
              //   child: CustomText(
              //     text:
              //         onboardingController.userModel.value.companyName ?? "N/A",
              //     textColor: whiteColor,
              //     textSize: 13,
              //     fontWeight: FontWeight.w300,
              //   ),
              // ),
              SizedBox(
                height: 2.h,
              ),
              Row(
                children: [
                  Expanded(
                      child: InkWell(
                    onTap: () {
                      Get.toNamed(Routes.changePasswordScreen);
                    },
                    child: Container(
                      height: 5.h,
                      decoration: BoxDecoration(
                        color: whiteColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image(
                            image: const AssetImage(
                                "assets/images/ic_lock_pink.png"),
                            height: 2.5.h,
                          ),
                          CustomText(
                            text: "  Change Password",
                            textColor: pinkColor,
                            textSize: 10,
                          )
                        ],
                      ),
                    ),
                  )),
                  SizedBox(
                    width: 3.w,
                  ),
                  Expanded(
                      child: InkWell(
                    onTap: () {
                      Get.toNamed(Routes.editProfileScreen,
                              arguments: {"isFromAdminProfile": true})
                          ?.then((value) {
                        onboardingController.userModel.value =
                            Get.find<Storage>().restoreUserData();
                        setState(() {});
                      });
                    },
                    child: Container(
                      height: 5.h,
                      decoration: BoxDecoration(
                        color: pinkColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image(
                            image:
                                const AssetImage("assets/images/ic_edit.png"),
                            height: 2.5.h,
                          ),
                          CustomText(
                            text: "  Edit Profile",
                            textColor: whiteColor,
                            textSize: 10,
                          )
                        ],
                      ),
                    ),
                  )),
                ],
              ),
              SizedBox(
                height: 2.h,
              ),
              Center(
                child: CustomText(
                  text: "Personal Information",
                  textColor: whiteColor,
                ),
              ),
              SizedBox(
                height: 2.h,
              ),
              InkWell(
                onTap: () {
                  bool isTwoFactor = onboardingController
                          .userModel.value.isTwoFactorAuthentication ??
                      false;
                  hitTwoFactorApi(isTwoFactor ? false : true);
                },
                child: Center(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      (onboardingController
                                  .userModel.value.isTwoFactorAuthentication ??
                              false)
                          ? Image(
                              image: const AssetImage(
                                  "assets/images/ic_pink_check_box.png"),
                              height: 2.5.h,
                            )
                          : Container(
                              height: 2.5.h,
                              width: 2.5.h,
                              decoration: BoxDecoration(
                                  border: Border.all(color: pinkColor),
                                  borderRadius: BorderRadius.circular(4)),
                            ),
                      SizedBox(
                        width: 2.w,
                      ),
                      CustomText(
                        text: "2FA Login?",
                        textColor: whiteColor,
                        textSize: 14,
                        fontWeight: FontWeight.w300,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                height: 2.h,
              ),
              Container(
                decoration: BoxDecoration(
                    border: Border.all(color: pinkColor),
                    borderRadius: BorderRadius.circular(6)),
                padding: const EdgeInsets.all(15),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: CustomText(
                            text: "Email Address:",
                            textColor: pinkColor,
                            textSize: 11,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                        Expanded(
                          child: CustomText(
                            text: onboardingController.userModel.value.email ??
                                "",
                            textColor: whiteColor,
                            textSize: 11,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: CustomText(
                            text: "Date Joined",
                            textColor: pinkColor,
                            textSize: 11,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                        Expanded(
                          child: CustomText(
                            text: onboardingController
                                        .userModel.value.createdAt !=
                                    null
                                ? CustomWidgets.formattedStringDate(
                                    onboardingController
                                            .userModel.value.createdAt ??
                                        "")
                                : "",
                            textColor: whiteColor,
                            textSize: 11,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: CustomText(
                            text: "Phone Number: ",
                            textColor: pinkColor,
                            textSize: 11,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                        Expanded(
                          child: CustomText(
                            text: PhoneNumberFormatter.formattedPhoneNumber(
                                onboardingController.userModel.value.mobile ??
                                    ""),
                            textColor: whiteColor,
                            textSize: 11,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 1.h,
              ),
              CustomText(
                text: "Email Notification Preference",
                textColor: whiteColor,
                textSize: 14,
              ),
              SizedBox(
                height: 1.h,
              ),
              Container(
                  padding: const EdgeInsets.only(
                      left: 15, top: 3, bottom: 3, right: 5),
                  decoration: BoxDecoration(
                    color: whiteColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: CustomText(
                          text: "Profile Login",
                          textColor: whiteColor,
                          textSize: 13,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Transform.scale(
                        scale: 0.70,
                        child: Switch(
                          value: onboardingController
                                  .userModel
                                  .value
                                  .emailNotificationPreference
                                  ?.isProfileLogin ??
                              false,
                          onChanged: (value) {
                            updateNotificationPreference(
                                "isProfileLogin", value);
                          },
                          activeColor: pinkColor,
                          activeTrackColor: whiteColor,
                          inactiveThumbColor: Colors.grey,
                          inactiveTrackColor: Colors.white,
                        ),
                      ),
                    ],
                  )),
              SizedBox(
                height: 1.h,
              ),
              Container(
                  padding: const EdgeInsets.only(
                      left: 15, top: 3, bottom: 3, right: 5),
                  decoration: BoxDecoration(
                    color: whiteColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: CustomText(
                          text: "Event Add",
                          textColor: whiteColor,
                          textSize: 13,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Transform.scale(
                        scale: 0.70,
                        child: Switch(
                          value: onboardingController.userModel.value
                                  .emailNotificationPreference?.isEventAdd ??
                              false,
                          onChanged: (value) {
                            updateNotificationPreference("isEventAdd", value);
                          },
                          activeColor: pinkColor,
                          activeTrackColor: whiteColor,
                          inactiveThumbColor: Colors.grey,
                          inactiveTrackColor: Colors.white,
                        ),
                      ),
                    ],
                  )),
              SizedBox(
                height: 1.h,
              ),
              Container(
                  padding: const EdgeInsets.only(
                      left: 15, top: 3, bottom: 3, right: 5),
                  decoration: BoxDecoration(
                    color: whiteColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: CustomText(
                          text: "Event Update",
                          textColor: whiteColor,
                          textSize: 13,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Transform.scale(
                        scale: 0.70,
                        child: Switch(
                          value: onboardingController.userModel.value
                                  .emailNotificationPreference?.isEventUpdate ??
                              false,
                          onChanged: (value) {
                            updateNotificationPreference(
                                "isEventUpdate", value);
                          },
                          activeColor: pinkColor,
                          activeTrackColor: whiteColor,
                          inactiveThumbColor: Colors.grey,
                          inactiveTrackColor: Colors.white,
                        ),
                      ),
                    ],
                  )),
              SizedBox(
                height: 1.h,
              ),
              Container(
                  padding: const EdgeInsets.only(
                      left: 15, top: 3, bottom: 3, right: 5),
                  decoration: BoxDecoration(
                    color: whiteColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: CustomText(
                          text: "Generate Estimate",
                          textColor: whiteColor,
                          textSize: 13,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Transform.scale(
                        scale: 0.70,
                        child: Switch(
                          value: onboardingController
                                  .userModel
                                  .value
                                  .emailNotificationPreference
                                  ?.isGenerateEstimate ??
                              false,
                          onChanged: (value) {
                            updateNotificationPreference(
                                "isGenerateEstimate", value);
                          },
                          activeColor: pinkColor,
                          activeTrackColor: whiteColor,
                          inactiveThumbColor: Colors.grey,
                          inactiveTrackColor: Colors.white,
                        ),
                      ),
                    ],
                  )),
              SizedBox(
                height: 2.h,
              ),
              CustomStrokeBtn(
                  onTap: () {
                    onboardingController.logOutApi();
                    Get.find<Storage>().clearData();
                    Get.offAllNamed(Routes.loginOptionScreen);
                  },
                  title: "LOGOUT"),
              SizedBox(
                height: 2.h,
              ),
            ],
          ),
        ),
      ),
    );
  }

  hitTwoFactorApi(bool isTwoFactorAuthentication) async {
    onboardingController.userModel.value =
        Get.find<Storage>().restoreUserData();

    var map = {"isTwoFactorAuthentication": isTwoFactorAuthentication};

    CustomWidgets.showLoader();

    await DioClient()
        .patch(
            "${ApiUrls.isTwoFactorAuthentication}/${onboardingController.userModel.value.id}",
            map)
        .then((value) {
      Get.back();
      if (value != null) {
        if (value.data["status"] == 200) {
          onboardingController.userModel.value.isTwoFactorAuthentication =
              isTwoFactorAuthentication;
          Get.find<Storage>()
              .storeUserData(onboardingController.userModel.value);
          setState(() {});
        }
      }
    });
  }

  void updateNotificationPreference(String key, bool value) async {
    onboardingController.userModel.value =
        Get.find<Storage>().restoreUserData();
    bool profileLogin = onboardingController
            .userModel.value.emailNotificationPreference?.isProfileLogin ??
        false;
    bool eventAdd = onboardingController
            .userModel.value.emailNotificationPreference?.isEventAdd ??
        false;
    bool eventUpdate = onboardingController
            .userModel.value.emailNotificationPreference?.isEventUpdate ??
        false;
    bool generateEstimate = onboardingController
            .userModel.value.emailNotificationPreference?.isGenerateEstimate ??
        false;
    var map = {
      "emailNotificationPreference": {
        "isProfileLogin": key == "isProfileLogin" ? value : profileLogin,
        "isEventAdd": key == "isEventAdd" ? value : eventAdd,
        "isEventUpdate": key == "isEventUpdate" ? value : eventUpdate,
        "isGenerateEstimate":
            key == "isGenerateEstimate" ? value : generateEstimate
      }
    };

    CustomWidgets.showLoader();

    await DioClient()
        .put(
            '${ApiUrls.emailNotificationPreference}/${onboardingController.userModel.value.id}',
            map)
        .then((value) {
      Get.back();
      if (value != null) {
        if (value.data["status"] == 200) {
          onboardingController.userModel.value.emailNotificationPreference =
              EmailNotificationPreference.fromJson(
                  value.data["data"]["emailNotificationPreference"]);
          Get.find<Storage>()
              .storeUserData(onboardingController.userModel.value);
          setState(() {});
        }
      }
    });
  }
}
