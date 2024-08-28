import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import '../../network/client/api_url.dart';
import '../../network/client/dio_client.dart';
import '../../routes/Routes.dart';
import '../../widgets/colors.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text.dart';
import '../../widgets/custom_text_field.dart';
import 'complete_forgot_password_screen.dart';
import 'complete_forgot_password_screen.dart';

class OtpVerifyScreen extends StatefulWidget {
  const OtpVerifyScreen({super.key});

  @override
  State<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends State<OtpVerifyScreen> {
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
  bool isFromAdmin = false;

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

  @override
  void initState() {
    startTimeout();
    userId = Get.arguments["userId"] ?? "";
    email = Get.arguments["email"] ?? "";
    isFromClient = Get.arguments?["isFromClient"] ?? false;
    isFromAdmin = Get.arguments?["isFromAdmin"] ?? false;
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
                  height: 12.h,
                ),
                Center(
                  child: CustomText(
                    text: "Forgot Password",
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
                    text:
                        "We have send a verification code to your\nemail address: $email.",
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
                  text: "Enter the code to continue.",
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
                      text: "Didn’t receive the code? ",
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
                        text: "Resend code",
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
    String url = isFromAdmin
        ? ApiUrls.generateOTPForgotPasswordV1
        : isFromClient
            ? ApiUrls.generateOTPForgotPasswordV1
            : ApiUrls.generateOTPForgotPasswordV2;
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

    var formData = {"otp": otp};
    CustomWidgets.showLoader();
    await DioClient()
        .post(ApiUrls.otpVerification + "/" + userId, formData)
        .then((value) {
      Get.back();
      if (value != null) {
        if (value.data["status"] == 200) {
          // Get.back();
          // Get.back();
          Get.toNamed(Routes.completeForgotPasswordScreen, arguments: {
            "userId": userId,
            "email": email,
            "isFromAdmin": isFromAdmin,
            "isFromClient": isFromClient
          });
        }
      }
    });
  }
}
