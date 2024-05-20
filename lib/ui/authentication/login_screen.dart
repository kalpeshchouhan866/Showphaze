import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/ui/authentication/security_pin_screen.dart';
import 'package:showphaze/ui/onboarding_contractor/onboarding1_screen.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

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
                  prefixIcon: "assets/images/ic_mail.png"),
              SizedBox(
                height: 2.h,
              ),
              CustomTextField(
                  controller: passwordController,
                  heading: "Password:",
                  hintText: "Enter password here",
                  prefixIcon: "assets/images/ic_password.png"),
              SizedBox(
                height: 1.h,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: InkWell(
                  onTap: () {
                    Get.toNamed(Routes.forgotPasswordScreen);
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
                    Get.toNamed(Routes.securityPinScreen);
                  },
                  color: const Color(0xffD175B6),
                  title: "Contractor Login".toUpperCase()),
              SizedBox(
                height: 1.h,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomText(
                    text: "Don’t have an account?",
                    fontWeight: FontWeight.w400,
                    textAlign: TextAlign.center,
                    textColor: whiteColor,
                    textSize: 11,
                  ),
                  InkWell(
                    onTap: () {
                      Get.to(const OnboardingScreen());
                    },
                    child: CustomText(
                      text: " Register As Contractor",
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
                height: 1.h,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 15.w,
                    height: 1,
                    color: whiteColor,
                  ),
                  CustomText(
                    text: " Or   ",
                    fontWeight: FontWeight.w400,
                    textAlign: TextAlign.center,
                    textColor: whiteColor,
                    textSize: 16,
                  ),
                  Container(
                    width: 15.w,
                    height: 1,
                    color: whiteColor,
                  ),
                ],
              ),
              SizedBox(
                height: 1.h,
              ),
              Row(
                children: [
                  Expanded(
                      child: CustomStrokeBtn(
                    onTap: () {},
                    title: 'Client Login'.toUpperCase(),
                  )),
                  SizedBox(
                    width: 2.w,
                  ),
                  Expanded(
                      child: CustomStrokeBtn(
                    onTap: () {},
                    title: 'Admin Login'.toUpperCase(),
                  )),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
