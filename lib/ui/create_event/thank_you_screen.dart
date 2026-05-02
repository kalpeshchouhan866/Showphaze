import 'package:flutter/material.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';
import '../../routes/Routes.dart';
import '../../widgets/colors.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text.dart';
import '../onboarding_contractor/controller/onboarding_controller.dart';

class ThankYouScreen extends StatefulWidget {
  const ThankYouScreen({super.key});

  @override
  State<ThankYouScreen> createState() => _ThankYouScreenState();
}

class _ThankYouScreenState extends State<ThankYouScreen> {
  final onboardingController = Get.put(OnboardingController());

  var isCreatingEvent;
  var isRequestCrew;

  @override
  void initState() {
    if (Get.arguments.containsKey("isCreatingEvent")) {
      isCreatingEvent = Get.arguments["isCreatingEvent"];
    }
    if (Get.arguments.containsKey("isRequestCrew")) {
      isRequestCrew = Get.arguments["isRequestCrew"];
    }
    // isCreatingEvent = Get.arguments;

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      body: CustomBackgroundContainer(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              Image(
                image: const AssetImage(
                  "assets/images/ic_splash_logo.png",
                ),
                height: 15.h,
              ),
              if (!isCreatingEvent)
                InkWell(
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
                    mainAxisAlignment: MainAxisAlignment.center,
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
                                text:
                                    onboardingController.userModel.value.name ??
                                        "Guest",
                                textColor: Colors.white,
                                textSize: 13,
                                fontWeight: FontWeight.w400,
                              ),
                            ],
                          ),
                          CustomText(
                            text: (onboardingController.userModel.value.name ??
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
                            textSize: 12,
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
                            height: 6.h,
                            width: 6.h,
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
              SizedBox(
                height: 3.h,
              ),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                      border: Border.all(color: pinkColor),
                      borderRadius: BorderRadius.circular(6)),
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const CustomText(
                        text: "Your event details have been submitted.",
                        fontWeight: FontWeight.w400,
                        textAlign: TextAlign.center,
                        textColor: whiteColor,
                        textSize: 12,
                      ),
                      SizedBox(
                        height: 8.h,
                      ),
                      const CustomText(
                        text: "Thank You!",
                        fontWeight: FontWeight.w500,
                        textAlign: TextAlign.center,
                        textColor: whiteColor,
                        textSize: 30,
                      ),
                      SizedBox(
                        height: 7.h,
                      ),
                      const CustomText(
                        text:
                            "A summary has been sent to your email address. We will be in touch shortly with further details and next steps.",
                        fontWeight: FontWeight.w400,
                        textAlign: TextAlign.center,
                        textColor: whiteColor,
                        textSize: 12,
                      ),
                      // SizedBox(
                      //   height: 10.h,
                      // ),
                      // CustomText(
                      //   text: "Contact Us for Logistics Solutions",
                      //   fontWeight: FontWeight.w400,
                      //   textAlign: TextAlign.center,
                      //   textColor: pinkColor,
                      //   underline: true,
                      //   textSize: 12,
                      // ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                height: 2.h,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        onTap: () {
                          if (isRequestCrew == true) {
                            Get.find<Storage>().clearCreateEventInfo();
                            Get.offAllNamed(Routes.loginOptionScreen);
                          } else {
                            if ((onboardingController.userModel.value.id ?? "")
                                .isNotEmpty) {
                              Get.find<Storage>().clearCreateEventInfo();
                              Get.offAllNamed(Routes.clientMainScreen);
                            } else {
                              Get.offAllNamed(Routes.loginOptionScreen);
                            }
                          }
                        },
                        color: whiteColor,
                        title: isCreatingEvent ? 'All Event' : 'Back Home',
                        textColor: pinkColor,
                      ),
                    ),
                    SizedBox(
                      width: 4.w,
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          Get.back();
                          if (!isCreatingEvent) {
                            Get.toNamed(Routes.buildYourEventScreen,
                                arguments: {
                                  "isCreatingEvent": isCreatingEvent,
                                  "isRequestCrew": isRequestCrew
                                });
                          } else {
                            Get.find<Storage>().clearCreateEventInfo();
                            Get.offAllNamed(Routes.clientMainScreen,
                                arguments: {"isFromBuildEvent": true});
                          }
                        },
                        child: SizedBox(
                          height: 5.5.h,
                          child: Stack(
                            children: [
                              const Image(
                                image: AssetImage(
                                    "assets/images/ic_gredient_btn.png"),
                                height: double.infinity,
                                width: double.infinity,
                                fit: BoxFit.fill,
                              ),
                              Positioned.fill(
                                child: Center(
                                  child: CustomText(
                                    text: isCreatingEvent
                                        ? 'Build New Event'
                                        : "Create New Event",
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
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
