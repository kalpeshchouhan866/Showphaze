// import 'dart:developer';

// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:package_info_plus/package_info_plus.dart';
// import 'package:showphaze/routes/Routes.dart';
// import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
// import 'package:showphaze/widgets/colors.dart';
// import 'package:showphaze/widgets/custom_background_container.dart';
// import 'package:showphaze/widgets/custom_text.dart';
// import 'package:sizer/sizer.dart';

// class LoginOptionScreen extends StatefulWidget {
//   const LoginOptionScreen({super.key});

//   @override
//   State<LoginOptionScreen> createState() => _LoginOptionScreenState();
// }

// class _LoginOptionScreenState extends State<LoginOptionScreen> {
//   late RxString appVersion = "1.0.1".obs; // as default version
//   final OnboardingController onboardingController =
//       Get.put(OnboardingController());
//   @override
//   void initState() {
//     super.initState();

//     Future.delayed(const Duration(seconds: 0), () async {
//       //   // get available version
//       //   final appcast = Appcast();
//       //   final AppcastItem bestItem = appcast.bestItem() ?? AppcastItem();
//       //   final String? availableVersion = bestItem.displayVersionString;

//       //   // get current app version
//       final PackageInfo packageInfo = await PackageInfo.fromPlatform();
//       final installedVersion = packageInfo.version;
//       log("Installed version: $installedVersion");
//       //   log("Available version: $availableVersion");
//       appVersion.value = installedVersion ?? "";
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//         // appBar: CustomWidgets.noAppBar(),
//         body: CustomBackgroundContainer(
//       child: SafeArea(
//         child: Padding(
//           padding:
//               EdgeInsets.symmetric(horizontal: isTab() ? 40 : 15, vertical: 30),
//           child: Column(
//             children: [
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Image(
//                         image: const AssetImage(
//                             "assets/images/ic_splash_logo.png"),
//                         height: isTab() ? 12.w : null),
//                     // SizedBox(height: 18.h),
//                     const Spacer(),
//                     // const CustomText(
//                     //   text: "SHOWPHAZE",
//                     //   textColor: whiteColor,
//                     //   textSize: 24,
//                     //   fontWeight: FontWeight.bold,
//                     // ),
//                     // const CustomText(
//                     //   text: "CREWING MADE SIMPLE",
//                     //   textColor: Color(0xff00E5FF),
//                     //   textSize: 10,
//                     //   fontWeight: FontWeight.w500,
//                     // ),
//                     // SizedBox(height: 8.h),
//                     InkWell(
//                       onTap: () {
//                         Get.toNamed(Routes.loginScreen, arguments: {
//                           "isFromClient": false,
//                           "isFromBuildEvent": false
//                         });
//                       },
//                       child: Container(
//                         width: Get.width,
//                         height: 6.5.h,
//                         decoration: BoxDecoration(
//                           gradient: const LinearGradient(
//                               begin: Alignment.centerLeft,
//                               end: Alignment.centerRight,
//                               colors: [
//                                 Color(0xff3366FF),
//                                 Color(0xff00CCFF),
//                               ]),
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: const Center(
//                           child: CustomText(
//                             text: "Contractor Login",
//                             textColor: whiteColor,
//                             textSize: 16,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ),
//                     ),
//                     SizedBox(height: 3.h),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         InkWell(
//                           onTap: () {
//                             Get.toNamed(Routes.loginScreen, arguments: {
//                               "isFromClient": true,
//                               "isFromBuildEvent": false
//                             });
//                           },
//                           child: const CustomText(
//                             text: "Login as Client",
//                             textColor: Color(0xff00A4CC),
//                             textSize: 12,
//                             underline: true,
//                           ),
//                         ),
//                         SizedBox(width: 8.w),
//                         InkWell(
//                           onTap: () {
//                             Get.toNamed(Routes.loginScreen, arguments: {
//                               "isFromAdmin": true,
//                               "isFromBuildEvent": false
//                             });
//                           },
//                           child: const CustomText(
//                             text: "Login as Admin",
//                             textColor: Color(0xff00A4CC),
//                             textSize: 12,
//                             underline: true,
//                           ),
//                         ),
//                       ],
//                     ),
//                     const Spacer(),
//                     InkWell(
//                       onTap: () {
//                         Get.toNamed(Routes.buildYourEventScreen, arguments: {
//                           "isRequestCrew": true,
//                           "isCreatingEvent": false
//                         });
//                       },
//                       child: Container(
//                         width: Get.width,
//                         height: 6.5.h,
//                         decoration: BoxDecoration(
//                           gradient: const LinearGradient(
//                               begin: Alignment.centerLeft,
//                               end: Alignment.centerRight,
//                               colors: [
//                                 Color(0xff00A4CC),
//                                 Color(0xff2C5BAE),
//                                 pinkColor
//                               ]),
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             const Icon(
//                               Icons.people_outline,
//                               color: whiteColor,
//                               size: 28,
//                             ),
//                             SizedBox(width: 3.w),
//                             const CustomText(
//                               text: "REQUEST CREW",
//                               textColor: whiteColor,
//                               textSize: 16,
//                               fontWeight: FontWeight.w600,
//                               textAlign: TextAlign.center,
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                     SizedBox(height: 4.h),
//                   ],
//                 ),
//               ),
//               Align(
//                 alignment: Alignment.bottomCenter,
//                 child: Obx(
//                   () => CustomText(
//                     text: "VERSION ${appVersion.value}",
//                     textColor: dimGray,
//                     textSize: 10,
//                   ),
//                 ),
//               )

//               // CustomButton(
//               //     onTap: () {
//               //       Get.toNamed(Routes.buildYourEventScreen);
//               //     },
//               //     color: const Color(0xff6C61B0),
//               //     title: "Request Crew"),
//               // SizedBox(
//               //   height: 1.5.h,
//               // ),
//               // Row(
//               //   children: [
//               //     Expanded(
//               //         child: CustomButton(
//               //             onTap: () {
//               //               Get.toNamed(Routes.loginScreen, arguments: {
//               //                 "isFromClient": false,
//               //                 "isFromBuildEvent": false
//               //               });
//               //             },
//               //             color: const Color(0xff2C5BAE),
//               //             title: "Contractor Login")),
//               //     SizedBox(
//               //       width: 2.w,
//               //     ),
//               //     Expanded(
//               //         child: CustomButton(
//               //             onTap: () {
//               //               Get.toNamed(Routes.loginScreen, arguments: {
//               //                 "isFromClient": true,
//               //                 "isFromBuildEvent": false
//               //               });
//               //             },
//               //             color: const Color(0xff00A4CC),
//               //             title: "Client  Login"))
//               //   ],
//               // )
//             ],
//           ),
//         ),
//       ),
//     ));
//   }
// }

import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:sizer/sizer.dart';

class LoginOptionScreen extends StatefulWidget {
  const LoginOptionScreen({super.key});

  @override
  State<LoginOptionScreen> createState() => _LoginOptionScreenState();
}

class _LoginOptionScreenState extends State<LoginOptionScreen> {
  late RxString appVersion = "1.0.1".obs; // as default version
  final OnboardingController onboardingController =
      Get.put(OnboardingController());
  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 0), () async {
      //   // get available version
      //   final appcast = Appcast();
      //   final AppcastItem bestItem = appcast.bestItem() ?? AppcastItem();
      //   final String? availableVersion = bestItem.displayVersionString;

      //   // get current app version
      final PackageInfo packageInfo = await PackageInfo.fromPlatform();
      final installedVersion = packageInfo.version;
      log("Installed version: $installedVersion");
      //   log("Available version: $availableVersion");
      appVersion.value = installedVersion ?? "";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        // appBar: CustomWidgets.noAppBar(),
        body: CustomBackgroundContainer(
      child: SafeArea(
        child: Padding(
          padding:
              EdgeInsets.symmetric(horizontal: isTab() ? 40 : 15, vertical: 30),
          child: Column(
            children: [
              Image(
                  image: const AssetImage("assets/images/ic_splash_logo.png"),
                  height: isTab() ? 12.w : null),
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
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CustomButton(
                        onTap: () {
                          Get.toNamed(Routes.loginScreen, arguments: {
                            "isFromClient": false,
                            "isFromBuildEvent": false
                          });
                        },
                        height: 7.h,
                        color: const Color(0xff2C5BAE),
                        textSize: 16,
                        title: "Contractor Login"),
                    SizedBox(height: 4.h),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        InkWell(
                          onTap: () {
                            Get.toNamed(Routes.loginScreen, arguments: {
                              "isFromClient": true,
                              "isFromBuildEvent": false
                            });
                          },
                          child: const CustomText(
                            text: "Login as Client",
                            textColor: whiteColor,
                            textSize: 11,
                            underline: true,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        InkWell(
                          onTap: () {
                            Get.toNamed(Routes.loginScreen, arguments: {
                              "isFromAdmin": true,
                              "isFromBuildEvent": false
                            });
                          },
                          child: const CustomText(
                            text: "Login as Admin",
                            textColor: whiteColor,
                            textSize: 11,
                            underline: true,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4.h),
                    InkWell(
                      onTap: () {
                        Get.toNamed(Routes.buildYourEventScreen, arguments: {
                          "isRequestCrew": true,
                          "isCreatingEvent": false
                        });
                      },
                      child: Container(
                        width: Get.width,
                        height: 7.h,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0xff00A4CC),
                                Color(0xff2C5BAE),
                                pinkColor
                              ]),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Center(
                          child: CustomText(
                            text: "Request Crew",
                            textColor: whiteColor,
                            textSize: 16,
                            fontWeight: FontWeight.w600,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Obx(
                  () => CustomText(
                    text: " Version ${appVersion.value}",
                    textColor: dimGray,
                  ),
                ),
              )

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
