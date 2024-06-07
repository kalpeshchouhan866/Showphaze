import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class LoginOptionScreen extends StatefulWidget {
  const LoginOptionScreen({super.key});

  @override
  State<LoginOptionScreen> createState() => _LoginOptionScreenState();
}

class _LoginOptionScreenState extends State<LoginOptionScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        // appBar: CustomWidgets.noAppBar(),
        body: Container(
      height: double.infinity,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage("assets/images/bg_login_options.png"),
          fit: BoxFit.cover,
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding:
              EdgeInsets.symmetric(horizontal: isTab() ? 40 : 15, vertical: 30),
          child: Column(
            children: [
              Image(
                  image: AssetImage("assets/images/ic_splash_logo.png"),
                  height: isTab() ? 8.w : null),
              SizedBox(
                height: 4.h,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image(
                    image: const AssetImage("assets/images/ic_fb.png"),
                    height: 4.h,
                  ),
                  SizedBox(
                    width: 8.w,
                  ),
                  Image(
                    image: const AssetImage("assets/images/ic_twitter.png"),
                    height: 4.h,
                  ),
                  SizedBox(
                    width: 8.w,
                  ),
                  Image(
                    image: const AssetImage("assets/images/ic_instagram.png"),
                    height: 4.h,
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomText(
                    text: "Ordering crew has never been this simple",
                    textColor: whiteColor,
                    textSize: isTab() ? 20 : 30,
                    fontWeight: FontWeight.w600,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(
                    height: 5.h,
                  ),
                  CustomText(
                    text:
                        "We take your events as seriously as you do. Our crews are made up of the best freelancers in the area and we hand-pick the technicians for your event with purpose. Only the best will do, every time, no exceptions.",
                    textColor: whiteColor,
                    textSize: 12,
                    fontWeight: FontWeight.w400,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(
                    height: 4.h,
                  ),
                  InkWell(
                    onTap: () {
                      Get.toNamed(Routes.buildYourEventScreen);
                    },
                    child: SizedBox(
                      width: isTab() ? 50.w : 70.w,
                      child: Stack(
                        children: [
                          Image(
                            image: const AssetImage(
                                "assets/images/bg_build_btn.png"),
                            width: 70.w,
                          ),
                          Positioned.fill(
                            child: Center(
                              child: CustomText(
                                text: "Build Your Event Now",
                                textColor: whiteColor,
                                textSize: 12,
                                fontWeight: FontWeight.w400,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 8.h,
                  ),
                ],
              ),
              CustomButton(
                  onTap: () {
                    Get.toNamed(Routes.loginScreen, arguments: {
                      "isFromClient": true,
                      "isFromBuildEvent": false
                    });
                  },
                  color: const Color(0xff6C61B0),
                  title: "Client Login"),
              SizedBox(
                height: 1.5.h,
              ),
              Row(
                children: [
                  Expanded(
                      child: CustomButton(
                          onTap: () {
                            Get.toNamed(Routes.loginScreen, arguments: {
                              "isFromClient": false,
                              "isFromBuildEvent": false
                            });
                          },
                          color: const Color(0xff2C5BAE),
                          title: "Contractor Login")),
                  SizedBox(
                    width: 2.w,
                  ),
                  Expanded(
                      child: CustomButton(
                          onTap: () {
                            Get.toNamed(Routes.adminHomeScreen);
                          },
                          color: const Color(0xff00A4CC),
                          title: "Admin Login"))
                ],
              )
            ],
          ),
        ),
      ),
    ));
  }
}
