import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/routes/constants_keys.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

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

    Timer(const Duration(seconds: 3), () {
      if (token.isNotEmpty) {
        if((userModel.userRole??"") == "client"){
          Get.offAllNamed(Routes.clientMainScreen);
        }else {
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
        Get.offNamed(Routes.loginOptionScreen);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                  text: "LET US TAKE CARE OF YOUR CREWING NEEDS",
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
    );
  }
}
