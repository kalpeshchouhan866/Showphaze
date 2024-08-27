import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get_storage/get_storage.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/routes/constants_keys.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/onboarding_contractor/onboarding_screen.dart';
import 'package:showphaze/ui/authentication/security_pin_screen.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../network/client/api_url.dart';
import '../../network/client/dio_client.dart';
import '../../network/model/common_models/single_model.dart';
import '../../network/model/user_model.dart';
import '../../network/notifications_services.dart';
import '../../widgets/custom_model_dropdown.dart';
import '../onboarding_contractor/controller/onboarding_controller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  var isPasswordOn = false.obs;

  OnboardingController onboardingController = Get.put(OnboardingController());

  bool isFromClient = false;
  bool isFromAdmin = false;
  bool isFromBuildEvent = false;
  String buttonText() {
    if (isFromClient) {
      return "Client Login".toUpperCase();
    } else if (isFromAdmin) {
      return "Admin Login".toUpperCase();
    } else {
      return "Contractor Login".toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    isFromAdmin = Get.arguments?["isFromAdmin"] ?? false;
    isFromClient = Get.arguments?["isFromClient"] ?? false;
    isFromBuildEvent = Get.arguments?["isFromBuildEvent"] ?? false;
    return Scaffold(
      backgroundColor: blackColor,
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
                  height: isTab() ? 8.w : 15.h,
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
                CustomText(
                  text: "LOGIN",
                  fontWeight: FontWeight.w500,
                  textAlign: TextAlign.center,
                  textColor: whiteColor,
                  textSize: 30,
                ),
                SizedBox(
                  height: 3.h,
                ),
                CustomText(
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
                Align(
                  alignment: Alignment.centerRight,
                  child: InkWell(
                    onTap: () {
                      Get.toNamed(Routes.forgotPasswordScreen, arguments: {
                        "isFromClient": isFromClient,
                        "isFromAdmin": isFromAdmin,
                      });
                    },
                    child: CustomText(
                      text: "Forgot Password?",
                      underline: true,
                      fontWeight: FontWeight.w400,
                      textColor: whiteColor,
                      textSize: 12,
                    ),
                  ),
                ),
                SizedBox(
                  height: 3.h,
                ),
                CustomButton(
                    onTap: () {
                      hitLoginApi();
                      // Get.toNamed(Routes.securityPinScreen);
                    },
                    color: const Color(0xffD175B6),
                    title: buttonText()),
                SizedBox(
                  height: 2.h,
                ),
                isFromClient || isFromAdmin
                    ? Container()
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CustomText(
                            text: "Don’t have an account? ",
                            fontWeight: FontWeight.w400,
                            textAlign: TextAlign.center,
                            textColor: whiteColor,
                            textSize: 11,
                          ),
                          InkWell(
                            onTap: () {
                              Get.toNamed(Routes.onboardingScreen,
                                  arguments: {"isFromLogin": false, "page": 0});
                            },
                            child: CustomText(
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
                    Get.back();
                  },
                  child: CustomText(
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
    );
  }

  hitLoginApi() async {
    if (!validate()) {
      return;
    }
    String deviceToken = await NotificationServices().getDeviceToken();
    var map = {
      "email": emailController.text.trim(),
      "password": passwordController.text.trim(),
      "deviceToken": deviceToken
    };
    CustomWidgets.showLoader();
    String loginUrl = '';
    if (isFromClient) {
      loginUrl = ApiUrls.login;
    } else if (isFromAdmin) {
      loginUrl = ApiUrls.login;
    } else {
      loginUrl = ApiUrls.signInContractor;
    }
    await DioClient().post(loginUrl, map).then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<UserModel>.fromJson(
          value.data,
          (json) => UserModel.fromJson(json),
        );
        if (response.success ?? false) {
          UserModel userModel = response.data ?? UserModel();
          onboardingController.userModel.value = userModel;
          Get.find<Storage>().storeUserData(userModel);
          Get.find<Storage>().storeValue(
              ConstantKeys.loginTimeStamps, DateTime.now().toString());
          Get.find<Storage>()
              .storeValue(ConstantKeys.userToken, response.token ?? "");
          Get.find<Storage>().storeValue(
              ConstantKeys.refreshToken, response.refreshToken ?? "");

          if ((userModel.userRole ?? "") == "client") {
            if (userModel.isTwoFactorAuthentication ?? false) {
              Get.toNamed(Routes.securityPinScreen, arguments: {
                "userId": userModel.id,
                "email": emailController.text.trim(),
                "isFromBuildEvent": isFromBuildEvent,
                "isFromClient": isFromClient
              });
            } else {
              // if (isFromBuildEvent) {
              //   Get.back();
              // } else {
              Get.offAllNamed(Routes.clientMainScreen);
              // }
            }
          } else if ((userModel.userRole ?? "") == "superAdmin" ||
              (userModel.userRole ?? "") == "admin") {
            if (userModel.isTwoFactorAuthentication ?? false) {
              Get.toNamed(Routes.securityPinScreen, arguments: {
                "userId": userModel.id,
                "email": emailController.text.trim(),
                "isFromBuildEvent": isFromBuildEvent,
                "isFromClient": isFromClient
              });
            } else {
              Get.offAllNamed(Routes.adminHomeScreen);
            }
          } else {
            if (userModel.isTwoFactorAuthentication ?? false) {
              Get.toNamed(Routes.securityPinScreen, arguments: {
                "userId": userModel.id,
                "email": userModel.email,
                "isFromBuildEvent": isFromBuildEvent,
                "isFromClient": isFromClient
              });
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
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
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
