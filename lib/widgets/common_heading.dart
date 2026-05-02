import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/ui/home/notification/controller/notification_controller.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:sizer/sizer.dart';
import '../storage/get_storage.dart';
import '../ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'colors.dart';
import 'custom_text.dart';

CommonHeading(
    {bool isProfileClickable = true, bool isNotificationClickable = true}) {
  OnboardingController onboardingController = Get.put(OnboardingController());
  final notificationController = Get.put(NotificationController());

  final UserModel userModel = Get.find<Storage>().restoreUserData();

  return Obx(() {
    final UserModel userModel = onboardingController.userModel.value;
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          Expanded(
            flex: 35,
            child: Image(
              image: const AssetImage("assets/images/ic_splash_logo.png"),
              height: 7.h,
            ),
          ),
          Expanded(
            flex: 65,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                SizedBox(
                  width: 4.w,
                ),
                if (userModel.userRole != 'client' ||
                    (userModel.isApproved ?? false))
                  const Spacer(),
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CustomText(
                            text: "Hi , ",
                            textColor: whiteColor,
                            textSize: 10,
                            fontWeight: FontWeight.w400,
                          ),
                          Flexible(
                            child: CustomText(
                              text: userModel.name ??
                                  "${userModel.firstName ?? ""} ${userModel.lastName ?? ""}",
                              textColor: nameColor,
                              textSize: 10,
                              fontWeight: FontWeight.w400,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const CustomText(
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
                isTab()
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(100),
                        child: InkWell(
                          onTap: isProfileClickable
                              ? () {
                                  if (userModel.userRole == "client") {
                                    Get.toNamed(Routes.clientProfileScreen,
                                        arguments: {
                                          "isRoutedFromHeader": true,
                                        });
                                  } else if (userModel.userRole ==
                                      "contractor") {
                                    Get.toNamed(Routes.contractorProfileScreen);
                                  } else if (userModel.userRole
                                          ?.toLowerCase()
                                          .contains("admin") ??
                                      false) {
                                    Get.toNamed(Routes.adminProfileScreen,
                                        arguments: {
                                          "showBackButton": true,
                                        });
                                  } else if (userModel.userRole ==
                                      "FreelanceEC") {
                                    Get.toNamed(Routes.freelanceProfileScreen);
                                  } else if (userModel.userRole != "client" &&
                                      userModel.userRole != "admin") {
                                    Get.toNamed(Routes.profileScreen);
                                  }
                                }
                              : null,
                          child: Container(
                            height: 4.5.h,
                            width: 7.5.w,
                            decoration: const BoxDecoration(
                                color: whiteColor, shape: BoxShape.circle),
                            child: userModel.profileImageUrl != null
                                ? CustomWidgets.cachedNetworkImageCustom(
                                    imageUrl: userModel.profileImageUrl ?? "")
                                : const Image(
                                    image: AssetImage(
                                        'assets/images/ic_user_placeholder.png')),
                          ),
                        ),
                      )
                    : Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(100),
                          child: InkWell(
                            onTap: isProfileClickable
                                ? () {
                                    if (userModel.userRole == "client") {
                                      Get.toNamed(Routes.clientProfileScreen,
                                          arguments: {
                                            "isRoutedFromHeader": true,
                                          });
                                    } else if (userModel.userRole ==
                                        "contractor") {
                                      Get.toNamed(
                                          Routes.contractorProfileScreen);
                                    } else if (userModel.userRole
                                            ?.toLowerCase()
                                            .contains("admin") ??
                                        false) {
                                      Get.toNamed(Routes.adminProfileScreen,
                                          arguments: {
                                            "showBackButton": true,
                                          });
                                    } else if (userModel.userRole ==
                                        "FreelanceEC") {
                                      Get.toNamed(
                                          Routes.freelanceProfileScreen);
                                    } else if (userModel.userRole != "client" &&
                                        userModel.userRole != "admin") {
                                      Get.toNamed(Routes.profileScreen);
                                    }
                                  }
                                : null,
                            child: Container(
                              height: isTab() ? 6.h : 4.5.h,
                              width: isTab() ? 7.h : 4.5.w,
                              decoration: const BoxDecoration(
                                  color: whiteColor, shape: BoxShape.circle),
                              child: userModel.profileImageUrl != null
                                  ? CustomWidgets.cachedNetworkImageCustom(
                                      imageUrl: userModel.profileImageUrl ?? "")
                                  : const Image(
                                      image: AssetImage(
                                          'assets/images/ic_user_placeholder.png')),
                            ),
                          ),
                        ),
                      ),
                SizedBox(width: 2.w),
                // Notification Icon
                if (userModel.userRole != 'client' ||
                    (userModel.isApproved ?? false))
                  InkWell(
                    onTap: isNotificationClickable
                        ? () => Get.toNamed(Routes.adminNotificationScreen)
                        : null,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        InkWell(
                          onTap: isNotificationClickable
                              ? () {
                                  Get.toNamed(Routes.adminNotificationScreen);
                                }
                              : null,
                          child: Image(
                              image: const AssetImage(
                                  "assets/images/ic_notification.png"),
                              height: 3.5.h),
                        ),
                        if (notificationController
                                .unreadNotificationsCount.value >
                            0)
                          Positioned(
                            right: -5,
                            top: -5,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: pinkColor,
                                shape: BoxShape.circle,
                              ),
                              constraints: const BoxConstraints(),
                              child: Text(
                                notificationController
                                            .unreadNotificationsCount.value >
                                        99
                                    ? "99+"
                                    : notificationController
                                        .unreadNotificationsCount.value
                                        .toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                if (userModel.userRole != 'client' ||
                    (userModel.isApproved ?? false))
                  SizedBox(
                    width: 2.w,
                  ),
                // if (userModel.userRole != 'client' ||
                //     (userModel.isApproved ?? false))
                //   InkWell(
                //     onTap: () => Get.toNamed(Routes.notesScreen),
                //     child: Stack(
                //       children: [
                //         InkWell(
                //           onTap: () {
                //             Get.toNamed(Routes.notesScreen);
                //           },
                //           child: Image(
                //               image: const AssetImage(
                //                   "assets/images/ic_notes.png"),
                //               height: 3.5.h),
                //         ),
                //         if (notesController.unreadNotesCount.value < 1)
                //           Positioned(
                //             right: 0,
                //             top: 0,
                //             child: Container(
                //               padding: const EdgeInsets.all(4),
                //               decoration: const BoxDecoration(
                //                 color: pinkColor,
                //                 shape: BoxShape.circle,
                //               ),
                //               constraints: const BoxConstraints(),
                //               child: Text(
                //                 notesController.unreadNotesCount.value < 100
                //                     ? notesController.unreadNotesCount.value
                //                         .toString()
                //                     : "",
                //                 style: const TextStyle(
                //                   color: Colors.white,
                //                   fontSize: 12,
                //                   fontWeight: FontWeight.bold,
                //                 ),
                //                 textAlign: TextAlign.center,
                //               ),
                //             ),
                //           )
                //         else
                //           Positioned(
                //             right: 0,
                //             top: 0,
                //             child: Container(
                //               padding: const EdgeInsets.all(4),
                //               decoration: const BoxDecoration(
                //                 color: pinkColor,
                //                 shape: BoxShape.circle,
                //               ),
                //               constraints: const BoxConstraints(),
                //               child: Text(
                //                 notesController.unreadNotesCount.value < 100
                //                     ? notesController.unreadNotesCount.value
                //                         .toString()
                //                     : "",
                //                 style: const TextStyle(
                //                   color: Colors.white,
                //                   fontSize: 12,
                //                   fontWeight: FontWeight.bold,
                //                 ),
                //                 textAlign: TextAlign.center,
                //               ),
                //             ),
                //           ),
                //       ],
                //     ),
                //   ),

                SizedBox(
                  width: 2.w,
                ),
                //  if(onboardingController.userModel.value.userRole
                //                   ?.toLowerCase()
                //                   .contains("admin") ??
                //               false)
              ],
            ),
          ),
        ],
      ),
    );
  });
}
