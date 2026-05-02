import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:sizer/sizer.dart';
import '../storage/get_storage.dart';
import '../ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'colors.dart';
import 'custom_text.dart';

CommonHeadingClientLogin(bool isCreatingEvent) {
  UserModel userModel = Get.find<Storage>().restoreUserData();
  OnboardingController onboardingController = Get.put(OnboardingController());

  return isCreatingEvent
      ? Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Row(
            children: [
              InkWell(
                onTap: () {
                  Get.back();
                },
                child: Image(
                  image: const AssetImage("assets/images/ic_back.png"),
                  height: 4.h,
                ),
              ),
              Expanded(
                  child: Align(
                alignment: Alignment.center,
                child: Image(
                  image: const AssetImage("assets/images/ic_splash_logo.png"),
                  height: 5.h,
                ),
              ))
            ],
          ),
        )
      : Obx(() {
          return Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 4.5.h,
                    child: Align(
                      alignment: Alignment.center,
                      child: Image.asset("assets/images/ic_splash_logo.png"),
                    ),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      if ((onboardingController.userModel.value.name ?? "")
                          .isNotEmpty) {
                        return;
                      }
                      Get.toNamed(Routes.loginScreen, arguments: {
                        "isFromClient": true,
                        "isFromBuildEvent": true
                      });
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // CustomText(
                                //   text: "Hi, ",
                                //   textColor: whiteColor,
                                //   textSize: 10,
                                //   fontWeight: FontWeight.w400,
                                // ),
                                CustomText(
                                  text: onboardingController
                                          .userModel.value.name ??
                                      "Guest",
                                  textColor: Colors.white,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ],
                            ),
                            CustomText(
                              text:
                                  (onboardingController.userModel.value.name ??
                                              "")
                                          .isNotEmpty
                                      ? "Welcome back"
                                      : "Login as client",
                              underline:
                                  (onboardingController.userModel.value.name ??
                                          "")
                                      .isEmpty,
                              textColor:
                                  (onboardingController.userModel.value.name ??
                                              "")
                                          .isNotEmpty
                                      ? whiteColor
                                      : greenColor,
                              textSize: 10,
                              fontWeight: FontWeight.w300,
                            ),
                          ],
                        ),
                        SizedBox(
                          width: 1.5.w,
                        ),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(100),
                          child: InkWell(
                            onTap: () {
                              // Get.toNamed(Routes.profileScreen);
                            },
                            child: Container(
                              height: 4.5.h,
                              width: 4.5.h,
                              decoration: BoxDecoration(
                                  color: whiteColor,
                                  borderRadius: BorderRadius.circular(100)),
                              child: onboardingController
                                          .userModel.value.profileImageUrl !=
                                      null
                                  ? CustomWidgets.cachedNetworkImageCustom(
                                      imageUrl: onboardingController.userModel
                                              .value.profileImageUrl ??
                                          "")
                                  : const Image(
                                      image: AssetImage(
                                          'assets/images/ic_user_placeholder.png')),
                            ),
                          ),
                        ),
                        // SizedBox(
                        //   width: 2.w,
                        // ),
                        // InkWell(
                        //     onTap: () {
                        //       Get.toNamed(Routes.adminNotificationScreen);
                        //     },
                        //     child: Image(
                        //         image: const AssetImage("assets/images/ic_notification.png"),
                        //         height: 3.5.h)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        });
}
