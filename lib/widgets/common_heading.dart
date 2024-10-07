import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:get/get.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:sizer/sizer.dart';
import '../storage/get_storage.dart';
import '../ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'colors.dart';
import 'custom_text.dart';

CommonHeading() {
  UserModel userModel = Get.find<Storage>().restoreUserData();
  OnboardingController onboardingController = Get.put(OnboardingController());

  return Obx(() {
    return Padding(
      padding: const EdgeInsets.all(15),
      child: Row(
        children: [
          Expanded(
            child: Image(
              image: const AssetImage("assets/images/ic_splash_logo.png"),
              height: 5.h,
            ),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                SizedBox(
                  width: 4.w,
                ),
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CustomText(
                            text: "Hi , ",
                            textColor: whiteColor,
                            textSize: 10,
                            fontWeight: FontWeight.w400,
                          ),
                          Flexible(
                            child: CustomText(
                              text:
                                  "${onboardingController.userModel.value.firstName ?? ""} ${onboardingController.userModel.value.lastName ?? ""}",
                              textColor: nameColor,
                              textSize: 10,
                              fontWeight: FontWeight.w400,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      CustomText(
                        text: "Welcome Back",
                        textColor: whiteColor,
                        textSize: 10,
                        fontWeight: FontWeight.w300,
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 2.w,
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(100),
                    child: InkWell(
                      onTap: () {
                        if (onboardingController.userModel.value.userRole ==
                            "client") {
                          Get.toNamed(Routes.clientProfileScreen, arguments: {
                            "isRoutedFromHeader": true,
                          });
                        }
                        if (onboardingController.userModel.value.userRole
                                ?.toLowerCase()
                                .contains("admin") ??
                            false) {
                          Get.toNamed(Routes.adminProfileScreen, arguments: {
                            "showBackButton": true,
                          });
                        } else {
                          Get.toNamed(Routes.profileScreen);
                        }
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
                                imageUrl: onboardingController
                                        .userModel.value.profileImageUrl ??
                                    "")
                            : Image(
                                image: AssetImage(
                                    'assets/images/ic_user_placeholder.png')),
                      ),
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
        ],
      ),
    );
  });
}
