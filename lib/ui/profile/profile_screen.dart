import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_button_icon.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:sizer/sizer.dart';
import '../../network/client/api_url.dart';
import '../../network/client/dio_client.dart';
import '../../storage/get_storage.dart';
import '../../widgets/colors.dart';
import '../../widgets/common_toolbar.dart';
import '../../widgets/custom_text.dart';
import '../../widgets/custom_widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  OnboardingController onboardingController = Get.put(OnboardingController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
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
        child: SafeArea(
          child: Obx(() {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Column(
                children: [
                  CommonToolBar(),
                  SizedBox(
                    height: 5.h,
                  ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(100),
                    child: Container(
                      height: 13.h,
                      width: 13.h,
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
                  SizedBox(
                    height: 3.h,
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomText(
                        text: "Hi, ",
                        textColor: whiteColor,
                        textSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                      CustomText(
                        text:
                            "${onboardingController.userModel.value.firstName ?? ""} ${onboardingController.userModel.value.lastName ?? ""}",
                        textColor: nameColor,
                        textSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 2.h,
                  ),
                  InkWell(
                    onTap: () {
                      bool isTwoFactor = onboardingController
                              .userModel.value.isTwoFactorAuthentication ??
                          false;
                      hitTwoFactorApi(isTwoFactor ? false : true);
                    },
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        (onboardingController.userModel.value
                                    .isTwoFactorAuthentication ??
                                false)
                            ? Image(
                                image: const AssetImage(
                                    "assets/images/ic_pink_check_box.png"),
                                height: 2.5.h,
                              )
                            : Container(
                                height: 2.5.h,
                                width: 2.5.h,
                                decoration: BoxDecoration(
                                    border: Border.all(color: pinkColor),
                                    borderRadius: BorderRadius.circular(4)),
                              ),
                        SizedBox(
                          width: 2.w,
                        ),
                        CustomText(
                          text: "2FA Login?",
                          textColor: whiteColor,
                          textSize: 14,
                          fontWeight: FontWeight.w300,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 2.h,
                  ),
                  Row(
                    children: [
                      Expanded(
                          child: InkWell(
                        onTap: () {
                          Get.toNamed(Routes.changePasswordScreen)!
                              .then((value) => {setState(() {})});
                        },
                        child: Container(
                          height: 5.h,
                          decoration: BoxDecoration(
                            color: whiteColor,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image(
                                image: AssetImage(
                                    "assets/images/ic_lock_pink.png"),
                                height: 2.5.h,
                              ),
                              CustomText(
                                text: "  Change Password",
                                textColor: pinkColor,
                                textSize: 10,
                              )
                            ],
                          ),
                        ),
                      )),
                      SizedBox(
                        width: 3.w,
                      ),
                      Expanded(
                          child: InkWell(
                        onTap: () {
                          Get.toNamed(Routes.editProfileScreen);
                        },
                        child: Container(
                          height: 5.h,
                          decoration: BoxDecoration(
                            color: pinkColor,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image(
                                image: AssetImage("assets/images/ic_edit.png"),
                                height: 2.5.h,
                              ),
                              CustomText(
                                text: "  Edit Profile",
                                textColor: whiteColor,
                                textSize: 10,
                              )
                            ],
                          ),
                        ),
                      )),
                    ],
                  ),
                  SizedBox(
                    height: 2.h,
                  ),
                  CustomText(
                    text: "Personal Information",
                    textColor: whiteColor,
                  ),
                  SizedBox(
                    height: 2.h,
                  ),
                  Container(
                    decoration: BoxDecoration(
                        border: Border.all(color: pinkColor),
                        borderRadius: BorderRadius.circular(6)),
                    padding: EdgeInsets.all(15),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: CustomText(
                                text: "Mailing Address:",
                                textColor: pinkColor,
                                textSize: 11,
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                            Expanded(
                              child: CustomText(
                                text: (onboardingController
                                            .userModel.value.mailingAddress !=
                                        null)
                                    ? onboardingController
                                        .userModel.value.mailingAddress
                                        .toString()
                                    : "N/A",
                                textColor: whiteColor,
                                textSize: 11,
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: CustomText(
                                text: "Company Name:",
                                textColor: pinkColor,
                                textSize: 11,
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                            Expanded(
                              child: CustomText(
                                text: (onboardingController.userModel.value
                                        .companyName!.isNotEmpty)
                                    ? onboardingController
                                        .userModel.value.companyName
                                        .toString()
                                    : "N/A",
                                textColor: whiteColor,
                                textSize: 11,
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: CustomText(
                                text: "EID Number:",
                                textColor: pinkColor,
                                textSize: 11,
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                            Expanded(
                              child: CustomText(
                                text: (onboardingController
                                                .userModel.value.einNumber !=
                                            null &&
                                        onboardingController
                                                .userModel.value.einNumber !=
                                            0)
                                    ? onboardingController
                                        .userModel.value.einNumber
                                        .toString()
                                    : "N/A",
                                textColor: whiteColor,
                                textSize: 11,
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: CustomText(
                                text: "Email Address:",
                                textColor: pinkColor,
                                textSize: 11,
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                            Expanded(
                              child: CustomText(
                                text: (onboardingController
                                        .userModel.value.email!.isNotEmpty)
                                    ? onboardingController.userModel.value.email
                                        .toString()
                                    : "N/A",
                                textColor: whiteColor,
                                textSize: 11,
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: CustomText(
                                text: "Date Joined:",
                                textColor: pinkColor,
                                textSize: 11,
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                            Expanded(
                              child: CustomText(
                                text: onboardingController
                                            .userModel.value.createdAt !=
                                        null
                                    ? CustomWidgets.formattedStringDate(
                                        onboardingController
                                                .userModel.value.createdAt ??
                                            "N/A")
                                    : "N/A",
                                textColor: whiteColor,
                                textSize: 11,
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: CustomText(
                                text: "Phone Number: ",
                                textColor: pinkColor,
                                textSize: 11,
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                            Expanded(
                              child: CustomText(
                                text: (onboardingController
                                        .userModel.value.mobile!.isNotEmpty)
                                    ? onboardingController
                                        .userModel.value.mobile
                                        .toString()
                                    : "N/A",
                                textColor: whiteColor,
                                textSize: 11,
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Spacer(),
                  SizedBox(
                    height: 4.h,
                  ),
                  CustomButton(
                      onTap: () {
                        Get.toNamed(Routes.reportedIssueScreen);
                      },
                      color: nameColor,
                      title: "Track Issues"),
                  SizedBox(
                    height: 2.h,
                  ),
                  CustomStrokeBtn(
                      onTap: () {
                        onboardingController.logOutApi();
                        Get.find<Storage>().clearData();
                        Get.offAllNamed(Routes.loginOptionScreen);
                      },
                      title: "LOGOUT"),
                  SizedBox(
                    height: 2.h,
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  hitTwoFactorApi(bool isTwoFactorAuthentication) async {
    onboardingController.userModel.value =
        Get.find<Storage>().restoreUserData();

    var map = {"isTwoFactorAuthentication": isTwoFactorAuthentication};

    CustomWidgets.showLoader();

    await DioClient().patch(ApiUrls.is2FAContractor, map).then((value) {
      Get.back();
      if (value != null) {
        if (value.data["status"] == 200) {
          onboardingController.userModel.value.isTwoFactorAuthentication =
              isTwoFactorAuthentication;
          Get.find<Storage>()
              .storeUserData(onboardingController.userModel.value);
          setState(() {});
        }
      }
    });
  }
}
