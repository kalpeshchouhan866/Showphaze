import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/ui/onboarding_contractor/onboarding1_screen.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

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


  final focusNode1 = FocusNode();
  final focusNode2 = FocusNode();
  final focusNode3 = FocusNode();
  final focusNode4 = FocusNode();
  final focusNode5 = FocusNode();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(15),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Image(
                image: const AssetImage(
                  "assets/images/ic_splash_logo.png",
                ),
                height: 15.h,
              ),
              CustomText(
                text: "LET US TAKE CARE OF YOUR CREWING NEEDS",
                fontWeight: FontWeight.w400,
                textAlign: TextAlign.center,
                textColor: whiteColor,
                textSize: 16,
              ),
              SizedBox(
                height: 10.h,
              ),
              CustomText(
                text: "Confirm It’s You".toUpperCase(),
                fontWeight: FontWeight.w400,
                textAlign: TextAlign.center,
                textColor: whiteColor,
                textSize: 30,
              ),
              SizedBox(
                height: 3.h,
              ),
              CustomText(
                text: "We have send an OPT to your\nphone number: +1 234 ***** 3.",
                fontWeight: FontWeight.w300,
                textAlign: TextAlign.center,
                textColor: whiteColor,
                textSize: 10,
              ),
              SizedBox(
                height: 4.h,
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
                        } else {
                          focusNode4.requestFocus();
                        }
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 4.h,
              ),
              CustomText(
                text: "01:30",
                fontWeight: FontWeight.w500,
                textAlign: TextAlign.center,
                textColor: pinkColor,
                textSize: 20,
              ),
              SizedBox(
                height: 3.h,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomText(
                    text: "Didn’t receive the OTP?",
                    fontWeight: FontWeight.w400,
                    textAlign: TextAlign.center,
                    underline: true,
                    textColor: whiteColor,
                    textSize: 11,
                  ),
                  InkWell(
                    onTap: () {
                      Get.to(const OnboardingScreen());
                    },
                    child: CustomText(
                      text: " Resend Code",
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
                height: 3.h,
              ),
              CustomButton(
                  onTap: () {
                    Get.toNamed(Routes.homeScreen);
                  },
                  color: const Color(0xffD175B6),
                  title: "Continue".toUpperCase()),
              SizedBox(
                height: 1.h,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
