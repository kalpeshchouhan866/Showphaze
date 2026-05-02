import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/admin_model/oneOnOne_room_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/ui/biometric/security_biometric_settings.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/app_version_code_widget.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_switch.dart';
import 'package:sizer/sizer.dart';
import '../../network/client/api_url.dart';
import '../../network/client/dio_client.dart';
import '../../storage/get_storage.dart';
import '../../widgets/colors.dart';
import '../../widgets/common_toolbar.dart';
import '../../widgets/custom_text.dart';
import '../../widgets/custom_widgets.dart';
import 'package:showphaze/widgets/custom_background_container.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    onboardingController.initializePreferences();
  }

  OnboardingController onboardingController = Get.put(OnboardingController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: CustomBackgroundContainer(
        child: SafeArea(
          child: Obx(
            () => onboardingController.userModel.value.id == null
                ? const SizedBox.shrink()
                : SingleChildScrollView(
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
                            const CustomText(
                              text: "Hi, ",
                              textColor: whiteColor,
                              textSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                            CustomText(
                              text: onboardingController.userModel.value.name ??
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
                            bool isTwoFactor = onboardingController.userModel
                                    .value.isTwoFactorAuthentication ??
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
                                          borderRadius:
                                              BorderRadius.circular(4)),
                                    ),
                              SizedBox(
                                width: 2.w,
                              ),
                              const CustomText(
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
                                      image: const AssetImage(
                                          "assets/images/ic_lock_pink.png"),
                                      height: 2.5.h,
                                    ),
                                    const CustomText(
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
                                Get.toNamed(Routes.editProfileScreen,
                                    arguments: {"isFromAdminProfile": true});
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
                                      image: const AssetImage(
                                          "assets/images/ic_edit.png"),
                                      height: 2.5.h,
                                    ),
                                    const CustomText(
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
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            CustomText(
                              text: "Personal Information",
                              textColor: whiteColor,
                            ),
                            CustomText(
                              text:
                                  "(To edit personal information click on Edit Profile)",
                              textColor: orangeColor,
                              textSize: 9,
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 2.h,
                        ),
                        Container(
                          decoration: BoxDecoration(
                              border: Border.all(color: pinkColor),
                              borderRadius: BorderRadius.circular(6)),
                          padding: const EdgeInsets.all(15),
                          child: Column(
                            children: [
                              if (onboardingController.mapUserRole(
                                      onboardingController
                                          .userModel.value.userRole) !=
                                  UserRole.COORDINATOR)
                                Column(
                                  children: [
                                    Row(
                                      children: [
                                        const Expanded(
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
                                                        .userModel
                                                        .value
                                                        .mailingAddress !=
                                                    null)
                                                ? onboardingController.userModel
                                                    .value.mailingAddress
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
                                        const Expanded(
                                          child: CustomText(
                                            text: "Company Name:",
                                            textColor: pinkColor,
                                            textSize: 11,
                                            fontWeight: FontWeight.w300,
                                          ),
                                        ),
                                        Expanded(
                                          child: CustomText(
                                            text: (onboardingController
                                                        .userModel
                                                        .value
                                                        .companyName
                                                        ?.isNotEmpty ??
                                                    false)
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
                                        const Expanded(
                                          child: CustomText(
                                            text: "EIN Number:",
                                            textColor: pinkColor,
                                            textSize: 11,
                                            fontWeight: FontWeight.w300,
                                          ),
                                        ),
                                        Expanded(
                                          child: CustomText(
                                            text: (onboardingController
                                                            .userModel
                                                            .value
                                                            .einNumber !=
                                                        null &&
                                                    onboardingController
                                                        .userModel
                                                        .value
                                                        .einNumber!
                                                        .isNotEmpty)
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
                                  ],
                                ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Expanded(
                                    child: CustomText(
                                      text: "Email Address:",
                                      textColor: pinkColor,
                                      textSize: 11,
                                      fontWeight: FontWeight.w300,
                                    ),
                                  ),
                                  Expanded(
                                    child: CustomText(
                                      text: ((onboardingController.userModel
                                                  .value.email?.isNotEmpty) ??
                                              false)
                                          ? onboardingController
                                              .userModel.value.email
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
                                  const Expanded(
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
                                              onboardingController.userModel
                                                      .value.createdAt ??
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
                                  const Expanded(
                                    child: CustomText(
                                      text: "Phone Number: ",
                                      textColor: pinkColor,
                                      textSize: 11,
                                      fontWeight: FontWeight.w300,
                                    ),
                                  ),
                                  Expanded(
                                    child: CustomText(
                                      text: ((onboardingController.userModel
                                                  .value.mobile?.isNotEmpty) ??
                                              false)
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
                          height: 2.h,
                        ),
                        const CustomText(
                          text: "Email Notification Preference",
                          textColor: whiteColor,
                        ),
                        SizedBox(height: 2.h),

                        Obx(
                          () => Column(
                            children: [
                              // Necessary Emails Section
                              GestureDetector(
                                onTap: onboardingController.toggleExpansion,
                                child: Container(
                                  padding: const EdgeInsets.only(
                                      left: 15, top: 3, bottom: 3, right: 5),
                                  decoration: BoxDecoration(
                                    color: whiteColor.withAlpha(25),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const CustomText(
                                        text: 'Necessary Emails',
                                        textColor: pinkColor,
                                        textSize: 14,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      Row(
                                        children: [
                                          CustomText(
                                            text:
                                                onboardingController.getCount(),
                                            textColor: pinkColor,
                                            textSize: 13,
                                            fontWeight: FontWeight.w400,
                                          ),
                                          Icon(
                                            onboardingController
                                                    .isExpandedNecessary.value
                                                ? Icons.expand_less
                                                : Icons.expand_more,
                                            color: pinkColor,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  color: whiteColor.withAlpha(25),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Column(children: [
                                  if (onboardingController
                                      .isExpandedNecessary.value) ...[
                                    const SizedBox(height: 8.0),
                                    if (onboardingController.mapUserRole(
                                            onboardingController
                                                .userModel.value.userRole) ==
                                        UserRole.COORDINATOR) ...[
                                      Container(
                                        padding: const EdgeInsets.only(
                                            left: 15,
                                            top: 3,
                                            bottom: 3,
                                            right: 5),
                                        child: Row(
                                          children: [
                                            const Expanded(
                                              child: CustomText(
                                                text: "New Event Assigned",
                                                textColor: whiteColor,
                                                textSize: 10,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 4),
                                              child: CustomSwitch(
                                                isActive: onboardingController
                                                            .preferences[
                                                        'isNewEventAdded'] ??
                                                    false,
                                                onChanged: (value) =>
                                                    onboardingController
                                                        .updatePreference(
                                                            'isNewEventAdded',
                                                            value),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.only(
                                            left: 15,
                                            top: 3,
                                            bottom: 3,
                                            right: 5),
                                        child: Row(
                                          children: [
                                            const Expanded(
                                              child: CustomText(
                                                text: "PO Generation",
                                                textColor: whiteColor,
                                                textSize: 10,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 4),
                                              child: CustomSwitch(
                                                isActive: onboardingController
                                                            .preferences[
                                                        'poGenerated'] ??
                                                    false,
                                                onChanged: (value) =>
                                                    onboardingController
                                                        .updatePreference(
                                                            'poGenerated',
                                                            value),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.only(
                                            left: 15,
                                            top: 3,
                                            bottom: 3,
                                            right: 5),
                                        child: Row(
                                          children: [
                                            const Expanded(
                                              child: CustomText(
                                                text: "PO Auto Accept",
                                                textColor: whiteColor,
                                                textSize: 10,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 4),
                                              child: CustomSwitch(
                                                isActive: onboardingController
                                                            .preferences[
                                                        'poAutoAccept'] ??
                                                    false,
                                                onChanged: (value) =>
                                                    onboardingController
                                                        .updatePreference(
                                                            'poAutoAccept',
                                                            value),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 8.0),
                                    ],
                                  ],
                                ]),
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              // Optional Emails Section
                              GestureDetector(
                                onTap: () {
                                  onboardingController
                                      .toggleOptionalExpansion();
                                },
                                child: Container(
                                  padding: const EdgeInsets.only(
                                      left: 15, top: 3, bottom: 3, right: 5),
                                  decoration: BoxDecoration(
                                    color: whiteColor.withAlpha(25),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const CustomText(
                                        text: 'Optional Emails',
                                        textColor: pinkColor,
                                        textSize: 14,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      Row(
                                        children: [
                                          CustomText(
                                            text: onboardingController
                                                .getCount(EmailType.optional),
                                            textColor: pinkColor,
                                            textSize: 13,
                                            fontWeight: FontWeight.w400,
                                          ),
                                          Icon(
                                            onboardingController
                                                    .isExpandedOptional.value
                                                ? Icons.expand_less
                                                : Icons.expand_more,
                                            color: pinkColor,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  color: whiteColor.withAlpha(25),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Column(
                                  children: [
                                    if (onboardingController
                                        .isExpandedOptional.value) ...[
                                      const SizedBox(height: 8.0),
                                      if (onboardingController.mapUserRole(
                                              onboardingController
                                                  .userModel.value.userRole) ==
                                          UserRole.COORDINATOR) ...[
                                        Container(
                                          padding: const EdgeInsets.only(
                                              left: 15,
                                              top: 3,
                                              bottom: 3,
                                              right: 5),
                                          child: Row(
                                            children: [
                                              const Expanded(
                                                child: CustomText(
                                                  text: "Event Details Updates",
                                                  textColor: whiteColor,
                                                  textSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 4),
                                                child: CustomSwitch(
                                                  isActive: onboardingController
                                                              .preferences[
                                                          'isEventDetailsUpdated'] ??
                                                      false,
                                                  onChanged: (value) =>
                                                      onboardingController
                                                          .updatePreference(
                                                              'isEventDetailsUpdated',
                                                              value),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(
                                          height: 1.h,
                                        ),
                                        Container(
                                          padding: const EdgeInsets.only(
                                              left: 15,
                                              top: 3,
                                              bottom: 3,
                                              right: 5),
                                          child: Row(
                                            children: [
                                              const Expanded(
                                                child: CustomText(
                                                  text: "Work Hours Updates",
                                                  textColor: whiteColor,
                                                  textSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 4),
                                                child: CustomSwitch(
                                                  isActive: onboardingController
                                                              .preferences[
                                                          'isWorkHoursUpdated'] ??
                                                      false,
                                                  onChanged: (value) =>
                                                      onboardingController
                                                          .updatePreference(
                                                              'isWorkHoursUpdated',
                                                              value),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(
                                          height: 1.h,
                                        ),
                                        Container(
                                          padding: const EdgeInsets.only(
                                              left: 15,
                                              top: 3,
                                              bottom: 3,
                                              right: 5),
                                          child: Row(
                                            children: [
                                              const Expanded(
                                                child: CustomText(
                                                  text: "Position Changes",
                                                  textColor: whiteColor,
                                                  textSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 4),
                                                child: CustomSwitch(
                                                  isActive: onboardingController
                                                              .preferences[
                                                          'isPositionChanges'] ??
                                                      false,
                                                  onChanged: (value) =>
                                                      onboardingController
                                                          .updatePreference(
                                                              'isPositionChanges',
                                                              value),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(
                                          height: 1.h,
                                        ),
                                        Container(
                                          padding: const EdgeInsets.only(
                                              left: 15,
                                              top: 3,
                                              bottom: 3,
                                              right: 5),
                                          child: Row(
                                            children: [
                                              const Expanded(
                                                child: CustomText(
                                                  text: "Session Changes",
                                                  textColor: whiteColor,
                                                  textSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 4),
                                                child: CustomSwitch(
                                                  isActive: onboardingController
                                                              .preferences[
                                                          'isSessionChanges'] ??
                                                      false,
                                                  onChanged: (value) =>
                                                      onboardingController
                                                          .updatePreference(
                                                              'isSessionChanges',
                                                              value),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(
                                          height: 1.h,
                                        ),
                                        Container(
                                          padding: const EdgeInsets.only(
                                              left: 15,
                                              top: 3,
                                              bottom: 3,
                                              right: 5),
                                          child: Row(
                                            children: [
                                              const Expanded(
                                                child: CustomText(
                                                  text: "New Note Added",
                                                  textColor: whiteColor,
                                                  textSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 4),
                                                child: CustomSwitch(
                                                  isActive: onboardingController
                                                              .preferences[
                                                          'isNewNoteAdded'] ??
                                                      false,
                                                  onChanged: (value) =>
                                                      onboardingController
                                                          .updatePreference(
                                                              'isNewNoteAdded',
                                                              value),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(
                                          height: 1.h,
                                        ),
                                        Container(
                                          padding: const EdgeInsets.only(
                                              left: 15,
                                              top: 3,
                                              bottom: 3,
                                              right: 5),
                                          child: Row(
                                            children: [
                                              const Expanded(
                                                child: CustomText(
                                                  text: "PO Approval",
                                                  textColor: whiteColor,
                                                  textSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 4),
                                                child: CustomSwitch(
                                                  isActive: onboardingController
                                                              .preferences[
                                                          'poApproval'] ??
                                                      false,
                                                  onChanged: (value) =>
                                                      onboardingController
                                                          .updatePreference(
                                                              'poApproval',
                                                              value),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(
                                          height: 1.h,
                                        ),
                                        Container(
                                          padding: const EdgeInsets.only(
                                              left: 15,
                                              top: 3,
                                              bottom: 3,
                                              right: 5),
                                          child: Row(
                                            children: [
                                              const Expanded(
                                                child: CustomText(
                                                  text: "HR Approval Reminder",
                                                  textColor: whiteColor,
                                                  textSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 4),
                                                child: CustomSwitch(
                                                  isActive: onboardingController
                                                              .preferences[
                                                          'gustoApprovalRemainders'] ??
                                                      false,
                                                  onChanged: (value) =>
                                                      onboardingController
                                                          .updatePreference(
                                                              'gustoApprovalRemainders',
                                                              value),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(
                                          height: 1.h,
                                        ),
                                        Container(
                                          padding: const EdgeInsets.only(
                                              left: 15,
                                              top: 3,
                                              bottom: 3,
                                              right: 5),
                                          child: Row(
                                            children: [
                                              const Expanded(
                                                child: CustomText(
                                                  text: "Reported Issues",
                                                  textColor: whiteColor,
                                                  textSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 4),
                                                child: CustomSwitch(
                                                  isActive: onboardingController
                                                              .preferences[
                                                          'issueReported'] ??
                                                      false,
                                                  onChanged: (value) =>
                                                      onboardingController
                                                          .updatePreference(
                                                              'issueReported',
                                                              value),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(
                                          height: 1.h,
                                        ),
                                        Container(
                                          padding: const EdgeInsets.only(
                                              left: 15,
                                              top: 3,
                                              bottom: 3,
                                              right: 5),
                                          child: Row(
                                            children: [
                                              const Expanded(
                                                child: CustomText(
                                                  text: "Password update",
                                                  textColor: whiteColor,
                                                  textSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 4),
                                                child: CustomSwitch(
                                                  isActive: onboardingController
                                                              .preferences[
                                                          'passwordUpdated'] ??
                                                      false,
                                                  onChanged: (value) =>
                                                      onboardingController
                                                          .updatePreference(
                                                              'passwordUpdated',
                                                              value),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 8.0),
                                    ],
                                  ],
                                ),
                              ),
                              SizedBox(
                                height: 1.5.h,
                              ),
                              // Block All Emails Section
                              Container(
                                padding: const EdgeInsets.only(
                                    left: 15, top: 3, bottom: 3, right: 5),
                                decoration: BoxDecoration(
                                  color: whiteColor.withAlpha(25),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  children: [
                                    const Expanded(
                                      child: CustomText(
                                        text: "Block all emails",
                                        textColor: whiteColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 4),
                                      child: CustomSwitch(
                                        isActive:
                                            onboardingController.preferences[
                                                    'blockAllEmails'] ??
                                                false,
                                        onChanged: (value) =>
                                            onboardingController
                                                .updatePreference(
                                                    'blockAllEmails', value),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 1.5.h,
                        ),
                        const SecuritySettingsScreen(),

                        SizedBox(
                          height: 4.h,
                        ),
                        if (onboardingController.mapUserRole(
                                onboardingController
                                    .userModel.value.userRole) !=
                            UserRole.COORDINATOR)
                          CustomButton(
                              onTap: () {
                                Get.toNamed(Routes.reportedIssueScreen);
                              },
                              color: nameColor,
                              title: "Issue resolutions"),
                        SizedBox(
                          height: 1.h,
                        ),
                        AppVersionCodeWidget(),

                        SizedBox(
                          height: 1.h,
                        ),
                        CustomStrokeBtn(
                            onTap: () {
                              onboardingController.logOutApi(showConfirm: true);
                              // Get.find<Storage>().clearData();
                              // Get.offAllNamed(Routes.loginOptionScreen);
                            },
                            title: "LOGOUT"),
                        SizedBox(
                          height: 2.h,
                        ),
                      ],
                    ),
                  ),
          ),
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
