import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/ui/onboarding_contractor/onboarding_screen.dart';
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
import '../../routes/constants_keys.dart';
import '../../storage/get_storage.dart';
import '../onboarding_contractor/controller/onboarding_controller.dart';

class SecurityPinScreen extends StatefulWidget {
  const SecurityPinScreen({Key? key}) : super(key: key);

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
  bool isFromClient = false;
  bool isFromBuildEvent = false;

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
        print(timer.tick);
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image(
                  image: const AssetImage(
                    "assets/images/ic_splash_logo.png",
                  ),
                  height: 15.h,
                ),
                Center(
                  child: CustomText(
                    text: "LET US TAKE CARE OF YOUR CREWING NEEDS",
                    fontWeight: FontWeight.w400,
                    textAlign: TextAlign.center,
                    textColor: whiteColor,
                    textSize: 16,
                  ),
                ),
                SizedBox(
                  height: 8.h,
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
                    text: "We have send an OTP to your\nemail address: $email.",
                    fontWeight: FontWeight.w400,
                    textAlign: TextAlign.center,
                    textColor: whiteColor,
                    textSize: 12,
                  ),
                ),
                SizedBox(
                  height: 4.h,
                ),
                CustomText(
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
                        },
                      ),
                    ),
                    Center(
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
                        },
                      ),
                    ),
                    Center(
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
                        },
                      ),
                    ),
                    Center(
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
                        },
                      ),
                    ),
                    Center(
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
                        },
                      ),
                    ),
                    Center(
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
                    CustomText(
                      text: "Didn’t receive the OTP? ",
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
                    child: CustomText(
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

  callResendCodeApi() async {
    var formData = {"email": email};
    CustomWidgets.showLoader();
    await DioClient().post(ApiUrls.resendOtp, formData).then((value) {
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

    var formData = {
      "otp": otp,
      "email": email,
    };
    CustomWidgets.showLoader();
    await DioClient().post(ApiUrls.verifyOtp, formData).then((value) {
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
          Get.find<Storage>()
              .storeValue(ConstantKeys.userToken, response.token ?? "");
          Get.find<Storage>().storeValue(
              ConstantKeys.refreshToken, response.refreshToken ?? "");
          if ((userModel.userRole ?? "") == "client") {
            if (isFromBuildEvent) {
              Get.back();
              Get.back();
            } else {
              Get.offAllNamed(Routes.clientMainScreen);
            }
          } else if ((userModel.userRole ?? "")
              .toLowerCase()
              .contains("admin")) {
            Get.offAllNamed(Routes.adminHomeScreen);
          } else {
            Get.offAllNamed(Routes.homeScreen);
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }
}
