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
        child: Padding(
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
              // Row(
              //   mainAxisAlignment: MainAxisAlignment.center,
              //   children: [
              //     Image(
              //       image: const AssetImage("assets/images/ic_fb.png"),
              //       height: 4.h,
              //     ),
              //     SizedBox(
              //       width: 8.w,
              //     ),
              //     Image(
              //       image: const AssetImage("assets/images/ic_twitter.png"),
              //       height: 4.h,
              //     ),
              //     SizedBox(
              //       width: 8.w,
              //     ),
              //     Image(
              //       image: const AssetImage("assets/images/ic_instagram.png"),
              //       height: 4.h,
              //     ),
              //   ],
              // ),
              // Spacer(),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    InkWell(
                      onTap: () {
                        Get.toNamed(Routes.buildYourEventScreen);
                      },
                      child: SizedBox(
                        width:Get.width,
                        height: 6.h,
                        child: Stack(
                          children: [
                            Image(
                              image: const AssetImage(
                                  "assets/images/bg_build_btn.png"),
                              fit: BoxFit.fill,
                              width:Get.width,
                              height: 6.h,
                            ),
                            Positioned.fill(
                              child: Center(
                                child: CustomText(
                                  text: "Request Crew",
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
                    CustomButton(
                        onTap: () {
                          Get.toNamed(Routes.loginScreen, arguments: {
                            "isFromClient": false,
                            "isFromBuildEvent": false
                          });
                        },
                        color: const Color(0xff2C5BAE),
                        title: "Contractor Login"),
                    CustomButton(
                        onTap: () {
                          Get.toNamed(Routes.loginScreen, arguments: {
                            "isFromClient": true,
                            "isFromBuildEvent": false
                          });
                        },
                        color: const Color(0xff00A4CC),
                        title: "Client  Login"),
                    CustomButton(
                        onTap: () {
                          Get.toNamed(Routes.loginScreen, arguments: {
                            "isFromAdmin": true,
                            "isFromClient": true,
                            "isFromBuildEvent": false
                          });
                        },
                        color: pinkColor,
                        title: "Admin  Login")
                  ],
                ),
              ),
              // CustomButton(
              //     onTap: () {
              //       Get.toNamed(Routes.buildYourEventScreen);
              //     },
              //     color: const Color(0xff6C61B0),
              //     title: "Request Crew"),
              // SizedBox(
              //   height: 1.5.h,
              // ),
              // Row(
              //   children: [
              //     Expanded(
              //         child: CustomButton(
              //             onTap: () {
              //               Get.toNamed(Routes.loginScreen, arguments: {
              //                 "isFromClient": false,
              //                 "isFromBuildEvent": false
              //               });
              //             },
              //             color: const Color(0xff2C5BAE),
              //             title: "Contractor Login")),
              //     SizedBox(
              //       width: 2.w,
              //     ),
              //     Expanded(
              //         child: CustomButton(
              //             onTap: () {
              //               Get.toNamed(Routes.loginScreen, arguments: {
              //                 "isFromClient": true,
              //                 "isFromBuildEvent": false
              //               });
              //             },
              //             color: const Color(0xff00A4CC),
              //             title: "Client  Login"))
              //   ],
              // )
            ],
          ),
        ),
      ),
    ));
  }
}
