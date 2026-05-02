import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/oneOnOne_room_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/biometric/security_biometric_settings.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/app_version_code_widget.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_switch.dart';
import 'package:showphaze/widgets/phone_formatter.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../widgets/colors.dart';
import '../../../widgets/common_toolbar.dart';
import '../../../widgets/custom_text.dart';
import '../../../widgets/custom_widgets.dart';
import 'package:showphaze/widgets/custom_background_container.dart';

class ClientProfileScreen extends StatefulWidget {
  const ClientProfileScreen({super.key});

  @override
  State<ClientProfileScreen> createState() => _ClientProfileScreenState();
}

class _ClientProfileScreenState extends State<ClientProfileScreen> {
  final bool? isRoutedFromHeader = Get.arguments?['isRoutedFromHeader'];
  OnboardingController onboardingController = Get.put(OnboardingController());
  bool profileLogin = false;
  bool eventAdd = false;
  bool eventUpdate = false;
  bool generateEstimate = false;
  bool blockEmails = false;

  @override
  void initState() {
    // TODO: implement initState
    onboardingController.updateUserProfile();
    super.initState();
  }

  void launchSupportEmail(String clientName, String? companyName) async {
    final hasCompany = companyName != null && companyName.trim().isNotEmpty;
    final String companyPart = hasCompany ? ', $companyName' : '';

    final String subject = Uri.encodeComponent(
      'Following Up on My Profile Review at ShowPhaze – $clientName$companyPart',
    );

    final String body = Uri.encodeComponent(
      '''Dear ShowPhaze Team,

I am writing to follow up on the status of my profile review.

Client Name: $clientName${hasCompany ? '\nCompany Name: $companyName' : ''}

Please let me know if you need anything further from my end.

Thank you,
$clientName''',
    );

    // final Uri emailUri =
    //     Uri.parse('mailto:support@showphaze.com?subject=$subject&body=$body');
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'support@showphaze.com',
      query: 'subject=$subject&body=$body',
    );
    try {
      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri, mode: LaunchMode.externalApplication);
      } else {}
    } catch (e) {}
  }

  @override
  Widget build(BuildContext context) {
    OnboardingController onboardingController = Get.put(OnboardingController());
    profileLogin = onboardingController
            .userModel.value.emailNotificationPreference?.isProfileLogin ??
        false;
    eventAdd = onboardingController
            .userModel.value.emailNotificationPreference?.isEventAdd ??
        false;
    eventUpdate = onboardingController
            .userModel.value.emailNotificationPreference?.isEventUpdate ??
        false;
    generateEstimate = onboardingController
            .userModel.value.emailNotificationPreference?.isGenerateEstimate ??
        false;
    blockEmails = onboardingController
            .userModel.value.emailNotificationPreference?.isBlockAllEmails ??
        false;
    onboardingController.initializePreferences();
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: CustomBackgroundContainer(
        child: RefreshIndicator(
          backgroundColor: pinkColor,
          color: whiteColor,
          onRefresh: () async {
            await onboardingController.updateUserProfile();
          },
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 15),
            child: Obx(
              () => onboardingController.userModel.value.id == null
                  ? const SizedBox.shrink()
                  : Column(
                      children: [
                        if (isRoutedFromHeader ?? false) CommonToolBar(),
                        if (!(isRoutedFromHeader ?? false))
                          Image(
                            image: const AssetImage(
                              'assets/images/ic_splash_logo.png',
                            ),
                            width: 70.w,
                          ),
                        SizedBox(
                          height: 3.h,
                        ),
                        if (!(onboardingController.userModel.value.isApproved ??
                            false))
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 8.0),
                            child: RichText(
                              textAlign: TextAlign.center,
                              text: TextSpan(
                                text:
                                    'We’re delighted to have you with us at ShowPhaze. Your profile is under review. For support, feel free to reach out at ',
                                style: const TextStyle(
                                  color: whiteColor,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                ),
                                children: [
                                  WidgetSpan(
                                    alignment: PlaceholderAlignment.middle,
                                    child: GestureDetector(
                                      onTap: () {
                                        launchSupportEmail(
                                          "${onboardingController.userModel.value.firstName} ${onboardingController.userModel.value.lastName}",
                                          onboardingController
                                              .userModel.value.companyName,
                                        );
                                      },
                                      child: const Text(
                                        'support@showphaze.com',
                                        style: TextStyle(
                                          color: whiteColor,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          decorationColor: whiteColor,
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        // CustomText(
                        //   text:
                        //       "We’re delighted to have you with us at ShowPhaze. Your profile is under review. For support, feel free to reach out at",
                        //   textSize: 12,
                        //   textColor: whiteColor,
                        //   textAlign: TextAlign.center,
                        // ),
                        if (!(onboardingController.userModel.value.isApproved ??
                            false))
                          SizedBox(
                            height: 2.h,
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
                          height: 2.h,
                        ),
                        CustomText(
                          text:
                              "${onboardingController.userModel.value.firstName} ${onboardingController.userModel.value.lastName}" ??
                                  "",
                          textColor: whiteColor,
                          textSize: 18,
                          fontWeight: FontWeight.w400,
                        ),
                        CustomText(
                          text: onboardingController
                                  .userModel.value.companyName ??
                              "",
                          textColor: whiteColor,
                          textSize: 13,
                          fontWeight: FontWeight.w300,
                        ),
                        if ((onboardingController
                                .userModel.value.companyName?.isNotEmpty) ??
                            false)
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
                                // check if user is client
                                // if (onboardingController.userModel.value.userRole ==
                                //     "client") {
                                Get.toNamed(Routes.editProfileScreenClient)
                                    ?.then((value) {
                                  // Add this callback to refresh data when returning
                                  setState(() {});
                                  onboardingController.updateUserProfile();
                                });
                                // } else {
                                //   Get.toNamed(Routes.editProfileScreen)
                                //       ?.then((value) {
                                //     // Add this callback for contractor edit screen too
                                //     setState(() {});
                                //     onboardingController.updateUserProfile();
                                //   });
                                // }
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
                              // Row(
                              //   children: [
                              //     Expanded(
                              //       child: CustomText(
                              //         text: "Mailing Address:",
                              //         textColor: pinkColor,
                              //         textSize: 11,
                              //         fontWeight: FontWeight.w300,
                              //       ),
                              //     ),
                              //     Expanded(
                              //       child: CustomText(
                              //         text: onboardingController
                              //                 .userModel.value.mailingAddress ??
                              //             "",
                              //         textColor: whiteColor,
                              //         textSize: 11,
                              //         fontWeight: FontWeight.w300,
                              //       ),
                              //     ),
                              //   ],
                              // ),
                              // SizedBox(
                              //   height: 1.h,
                              // ),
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
                                      text: (onboardingController.userModel
                                                      .value.companyName !=
                                                  null &&
                                              onboardingController
                                                  .userModel.value.companyName!
                                                  .trim()
                                                  .isNotEmpty)
                                          ? onboardingController.userModel.value
                                                  .companyName ??
                                              ""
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
                              // Row(
                              //   children: [
                              //     Expanded(
                              //       child: CustomText(
                              //         text: "EID Number:",
                              //         textColor: pinkColor,
                              //         textSize: 11,
                              //         fontWeight: FontWeight.w300,
                              //       ),
                              //     ),
                              //     Expanded(
                              //       child: CustomText(
                              //         text: onboardingController
                              //                     .userModel.value.einNumber !=
                              //                 0
                              //             ? onboardingController.userModel.value.einNumber
                              //                 .toString()
                              //             : "",
                              //         textColor: whiteColor,
                              //         textSize: 11,
                              //         fontWeight: FontWeight.w300,
                              //       ),
                              //     ),
                              //   ],
                              // ),
                              // SizedBox(
                              //   height: 1.h,
                              // ),
                              Row(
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
                                      text: onboardingController
                                              .userModel.value.email ??
                                          "",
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
                                          ? CustomWidgets.formattedStringDateYy(
                                              onboardingController.userModel
                                                      .value.createdAt ??
                                                  "")
                                          : "",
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
                                      text: PhoneNumberFormatter
                                          .formattedPhoneNumber(
                                              onboardingController
                                                      .userModel.value.mobile ??
                                                  ""),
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
                        SizedBox(height: 2.h),
                        // const CustomText(
                        //   text: "Email Notification Preference",
                        //   textColor: whiteColor,
                        // ),
                        // SizedBox(height: 2.h),

                        // Obx(
                        //   () => Column(
                        //     children: [
                        //       // Necessary Emails Section
                        //       GestureDetector(
                        //         onTap: onboardingController.toggleExpansion,
                        //         child: Container(
                        //           padding: const EdgeInsets.only(
                        //               left: 15, top: 3, bottom: 3, right: 5),
                        //           decoration: BoxDecoration(
                        //             color: whiteColor.withAlpha(25),
                        //             borderRadius: BorderRadius.circular(6),
                        //           ),
                        //           child: Row(
                        //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        //             children: [
                        //               const CustomText(
                        //                 text: 'Necessary Emails',
                        //                 textColor: pinkColor,
                        //                 textSize: 14,
                        //                 fontWeight: FontWeight.w400,
                        //               ),
                        //               Row(
                        //                 children: [
                        //                   CustomText(
                        //                     text: onboardingController.getCount(),
                        //                     textColor: pinkColor,
                        //                     textSize: 13,
                        //                     fontWeight: FontWeight.w400,
                        //                   ),
                        //                   Icon(
                        //                     onboardingController
                        //                             .isExpandedNecessary.value
                        //                         ? Icons.expand_less
                        //                         : Icons.expand_more,
                        //                     color: pinkColor,
                        //                   ),
                        //                 ],
                        //               ),
                        //             ],
                        //           ),
                        //         ),
                        //       ),
                        //       SizedBox(
                        //         height: 1.h,
                        //       ),
                        //       Container(
                        //         decoration: BoxDecoration(
                        //           color: whiteColor.withAlpha(25),
                        //           borderRadius: BorderRadius.circular(6),
                        //         ),
                        //         child: Column(
                        //           children: [
                        //             if (onboardingController
                        //                 .isExpandedNecessary.value) ...[
                        //               const SizedBox(height: 8.0),
                        //               if (onboardingController.mapUserRole(
                        //                       onboardingController
                        //                           .userModel.value.userRole) ==
                        //                   UserRole.CLIENT) ...[
                        //                 Container(
                        //                   padding: const EdgeInsets.only(
                        //                       left: 15, top: 3, bottom: 3, right: 5),
                        //                   child: Row(
                        //                     children: [
                        //                       const Expanded(
                        //                         child: CustomText(
                        //                           text: "Event Submission",
                        //                           textColor: whiteColor,
                        //                           textSize: 10,
                        //                           fontWeight: FontWeight.w400,
                        //                         ),
                        //                       ),
                        //                       Padding(
                        //                         padding: const EdgeInsets.symmetric(
                        //                             horizontal: 4),
                        //                         child: CustomSwitch(
                        //                           isActive:
                        //                               onboardingController.preferences[
                        //                                       'isEventSubmission'] ??
                        //                                   false,
                        //                           onChanged: (value) =>
                        //                               onboardingController
                        //                                   .updatePreference(
                        //                                       'isEventSubmission',
                        //                                       value),
                        //                         ),
                        //                       ),
                        //                     ],
                        //                   ),
                        //                 ),
                        //                 SizedBox(
                        //                   height: 1.h,
                        //                 ),
                        //                 Container(
                        //                   padding: const EdgeInsets.only(
                        //                       left: 15, top: 3, bottom: 3, right: 5),
                        //                   child: Row(
                        //                     children: [
                        //                       const Expanded(
                        //                         child: CustomText(
                        //                           text: "New Event Added",
                        //                           textColor: whiteColor,
                        //                           textSize: 10,
                        //                           fontWeight: FontWeight.w400,
                        //                         ),
                        //                       ),
                        //                       Padding(
                        //                         padding: const EdgeInsets.symmetric(
                        //                             horizontal: 4),
                        //                         child: CustomSwitch(
                        //                           isActive:
                        //                               onboardingController.preferences[
                        //                                       'isNewEventAdded'] ??
                        //                                   false,
                        //                           onChanged: (value) =>
                        //                               onboardingController
                        //                                   .updatePreference(
                        //                                       'isNewEventAdded', value),
                        //                         ),
                        //                       ),
                        //                     ],
                        //                   ),
                        //                 ),
                        //                 SizedBox(
                        //                   height: 1.h,
                        //                 ),
                        //                 Container(
                        //                   padding: const EdgeInsets.only(
                        //                       left: 15, top: 3, bottom: 3, right: 5),
                        //                   child: Row(
                        //                     children: [
                        //                       const Expanded(
                        //                         child: CustomText(
                        //                           text: "Estimate Received",
                        //                           textColor: whiteColor,
                        //                           textSize: 10,
                        //                           fontWeight: FontWeight.w400,
                        //                         ),
                        //                       ),
                        //                       Padding(
                        //                         padding: const EdgeInsets.symmetric(
                        //                             horizontal: 4),
                        //                         child: CustomSwitch(
                        //                           isActive:
                        //                               onboardingController.preferences[
                        //                                       'isEstimateReceived'] ??
                        //                                   false,
                        //                           onChanged: (value) =>
                        //                               onboardingController
                        //                                   .updatePreference(
                        //                                       'isEstimateReceived',
                        //                                       value),
                        //                         ),
                        //                       ),
                        //                     ],
                        //                   ),
                        //                 ),
                        //                 SizedBox(
                        //                   height: 1.h,
                        //                 ),
                        //                 Container(
                        //                   padding: const EdgeInsets.only(
                        //                       left: 15, top: 3, bottom: 3, right: 5),
                        //                   child: Row(
                        //                     children: [
                        //                       const Expanded(
                        //                         child: CustomText(
                        //                           text: "Estimate Approved",
                        //                           textColor: whiteColor,
                        //                           textSize: 10,
                        //                           fontWeight: FontWeight.w400,
                        //                         ),
                        //                       ),
                        //                       Padding(
                        //                         padding: const EdgeInsets.symmetric(
                        //                             horizontal: 4),
                        //                         child: CustomSwitch(
                        //                           isActive:
                        //                               onboardingController.preferences[
                        //                                       'isEstimateApproved'] ??
                        //                                   false,
                        //                           onChanged: (value) =>
                        //                               onboardingController
                        //                                   .updatePreference(
                        //                                       'isEstimateApproved',
                        //                                       value),
                        //                         ),
                        //                       ),
                        //                     ],
                        //                   ),
                        //                 ),
                        //                 SizedBox(
                        //                   height: 1.h,
                        //                 ),
                        //                 Container(
                        //                   padding: const EdgeInsets.only(
                        //                       left: 15, top: 3, bottom: 3, right: 5),
                        //                   child: Row(
                        //                     children: [
                        //                       const Expanded(
                        //                         child: CustomText(
                        //                           text: "Invoice Received",
                        //                           textColor: whiteColor,
                        //                           textSize: 10,
                        //                           fontWeight: FontWeight.w400,
                        //                         ),
                        //                       ),
                        //                       Padding(
                        //                         padding: const EdgeInsets.symmetric(
                        //                             horizontal: 4),
                        //                         child: CustomSwitch(
                        //                           isActive:
                        //                               onboardingController.preferences[
                        //                                       'isInvoiceReceived'] ??
                        //                                   false,
                        //                           onChanged: (value) =>
                        //                               onboardingController
                        //                                   .updatePreference(
                        //                                       'isInvoiceReceived',
                        //                                       value),
                        //                         ),
                        //                       ),
                        //                     ],
                        //                   ),
                        //                 ),
                        //               ],
                        //               if (onboardingController.mapUserRole(
                        //                       onboardingController
                        //                           .userModel.value.userRole) ==
                        //                   UserRole.CONTRACTOR) ...[
                        //                 SizedBox(
                        //                   height: 1.h,
                        //                 ),
                        //                 Container(
                        //                   padding: const EdgeInsets.only(
                        //                       left: 15, top: 3, bottom: 3, right: 5),
                        //                   child: Row(
                        //                     children: [
                        //                       const Expanded(
                        //                         child: CustomText(
                        //                           text: "HR Approved",
                        //                           textColor: whiteColor,
                        //                           textSize: 10,
                        //                           fontWeight: FontWeight.w400,
                        //                         ),
                        //                       ),
                        //                       Padding(
                        //                         padding: const EdgeInsets.symmetric(
                        //                             horizontal: 4),
                        //                         child: CustomSwitch(
                        //                           isActive:
                        //                               onboardingController.preferences[
                        //                                       'gustoApproved'] ??
                        //                                   false,
                        //                           onChanged: (value) =>
                        //                               onboardingController
                        //                                   .updatePreference(
                        //                                       'gustoApproved', value),
                        //                         ),
                        //                       ),
                        //                     ],
                        //                   ),
                        //                 ),
                        //                 SizedBox(
                        //                   height: 1.h,
                        //                 ),
                        //                 Container(
                        //                   padding: const EdgeInsets.only(
                        //                       left: 15, top: 3, bottom: 3, right: 5),
                        //                   child: Row(
                        //                     children: [
                        //                       const Expanded(
                        //                         child: CustomText(
                        //                           text: "Opportunities",
                        //                           textColor: whiteColor,
                        //                           textSize: 10,
                        //                           fontWeight: FontWeight.w400,
                        //                         ),
                        //                       ),
                        //                       Padding(
                        //                         padding: const EdgeInsets.symmetric(
                        //                             horizontal: 4),
                        //                         child: CustomSwitch(
                        //                           isActive:
                        //                               onboardingController.preferences[
                        //                                       'opportunities'] ??
                        //                                   false,
                        //                           onChanged: (value) =>
                        //                               onboardingController
                        //                                   .updatePreference(
                        //                                       'opportunities', value),
                        //                         ),
                        //                       ),
                        //                     ],
                        //                   ),
                        //                 ),
                        //                 SizedBox(
                        //                   height: 1.h,
                        //                 ),
                        //                 Container(
                        //                   padding: const EdgeInsets.only(
                        //                       left: 15, top: 3, bottom: 3, right: 5),
                        //                   child: Row(
                        //                     children: [
                        //                       const Expanded(
                        //                         child: CustomText(
                        //                           text: "New Position Assigned",
                        //                           textColor: whiteColor,
                        //                           textSize: 10,
                        //                           fontWeight: FontWeight.w400,
                        //                         ),
                        //                       ),
                        //                       Padding(
                        //                         padding: const EdgeInsets.symmetric(
                        //                             horizontal: 4),
                        //                         child: CustomSwitch(
                        //                           isActive:
                        //                               onboardingController.preferences[
                        //                                       'newPositionAssigned'] ??
                        //                                   false,
                        //                           onChanged: (value) =>
                        //                               onboardingController
                        //                                   .updatePreference(
                        //                                       'newPositionAssigned',
                        //                                       value),
                        //                         ),
                        //                       ),
                        //                     ],
                        //                   ),
                        //                 ),
                        //                 SizedBox(
                        //                   height: 1.h,
                        //                 ),
                        //                 Container(
                        //                   padding: const EdgeInsets.only(
                        //                       left: 15, top: 3, bottom: 3, right: 5),
                        //                   child: Row(
                        //                     children: [
                        //                       const Expanded(
                        //                         child: CustomText(
                        //                           text: "SOW Generated",
                        //                           textColor: whiteColor,
                        //                           textSize: 10,
                        //                           fontWeight: FontWeight.w400,
                        //                         ),
                        //                       ),
                        //                       Padding(
                        //                         padding: const EdgeInsets.symmetric(
                        //                             horizontal: 4),
                        //                         child: CustomSwitch(
                        //                           isActive:
                        //                               onboardingController.preferences[
                        //                                       'sowGenerated'] ??
                        //                                   false,
                        //                           onChanged: (value) =>
                        //                               onboardingController
                        //                                   .updatePreference(
                        //                                       'sowGenerated', value),
                        //                         ),
                        //                       ),
                        //                     ],
                        //                   ),
                        //                 ),
                        //                 SizedBox(
                        //                   height: 1.h,
                        //                 ),
                        //                 Container(
                        //                   padding: const EdgeInsets.only(
                        //                       left: 15, top: 3, bottom: 3, right: 5),
                        //                   child: Row(
                        //                     children: [
                        //                       const Expanded(
                        //                         child: CustomText(
                        //                           text: "PO Generated",
                        //                           textColor: whiteColor,
                        //                           textSize: 10,
                        //                           fontWeight: FontWeight.w400,
                        //                         ),
                        //                       ),
                        //                       Padding(
                        //                         padding: const EdgeInsets.symmetric(
                        //                             horizontal: 4),
                        //                         child: CustomSwitch(
                        //                           isActive: onboardingController
                        //                                   .preferences['poGenerated'] ??
                        //                               false,
                        //                           onChanged: (value) =>
                        //                               onboardingController
                        //                                   .updatePreference(
                        //                                       'poGenerated', value),
                        //                         ),
                        //                       ),
                        //                     ],
                        //                   ),
                        //                 ),
                        //                 SizedBox(
                        //                   height: 1.h,
                        //                 ),
                        //                 Container(
                        //                   padding: const EdgeInsets.only(
                        //                       left: 15, top: 3, bottom: 3, right: 5),
                        //                   child: Row(
                        //                     children: [
                        //                       const Expanded(
                        //                         child: CustomText(
                        //                           text: "Reimbursements",
                        //                           textColor: whiteColor,
                        //                           textSize: 10,
                        //                           fontWeight: FontWeight.w400,
                        //                         ),
                        //                       ),
                        //                       Padding(
                        //                         padding: const EdgeInsets.symmetric(
                        //                             horizontal: 4),
                        //                         child: CustomSwitch(
                        //                           isActive:
                        //                               onboardingController.preferences[
                        //                                       'reimbursements'] ??
                        //                                   false,
                        //                           onChanged: (value) =>
                        //                               onboardingController
                        //                                   .updatePreference(
                        //                                       'reimbursements', value),
                        //                         ),
                        //                       ),
                        //                     ],
                        //                   ),
                        //                 ),
                        //               ],
                        //               if (onboardingController.mapUserRole(
                        //                       onboardingController
                        //                           .userModel.value.userRole) ==
                        //                   UserRole.COORDINATOR) ...[
                        //                 Container(
                        //                   padding: const EdgeInsets.only(
                        //                       left: 15, top: 3, bottom: 3, right: 5),
                        //                   child: Row(
                        //                     children: [
                        //                       const Expanded(
                        //                         child: CustomText(
                        //                           text: "Event Submission",
                        //                           textColor: whiteColor,
                        //                           textSize: 10,
                        //                           fontWeight: FontWeight.w400,
                        //                         ),
                        //                       ),
                        //                       Padding(
                        //                         padding: const EdgeInsets.symmetric(
                        //                             horizontal: 4),
                        //                         child: CustomSwitch(
                        //                           isActive:
                        //                               onboardingController.preferences[
                        //                                       'isEventSubmission'] ??
                        //                                   false,
                        //                           onChanged: (value) =>
                        //                               onboardingController
                        //                                   .updatePreference(
                        //                                       'isEventSubmission',
                        //                                       value),
                        //                         ),
                        //                       ),
                        //                     ],
                        //                   ),
                        //                 ),
                        //                 Container(
                        //                   padding: const EdgeInsets.only(
                        //                       left: 15, top: 3, bottom: 3, right: 5),
                        //                   child: Row(
                        //                     children: [
                        //                       const Expanded(
                        //                         child: CustomText(
                        //                           text: "New Event Added",
                        //                           textColor: whiteColor,
                        //                           textSize: 10,
                        //                           fontWeight: FontWeight.w400,
                        //                         ),
                        //                       ),
                        //                       Padding(
                        //                         padding: const EdgeInsets.symmetric(
                        //                             horizontal: 4),
                        //                         child: CustomSwitch(
                        //                           isActive:
                        //                               onboardingController.preferences[
                        //                                       'isNewEventAdded'] ??
                        //                                   false,
                        //                           onChanged: (value) =>
                        //                               onboardingController
                        //                                   .updatePreference(
                        //                                       'isNewEventAdded', value),
                        //                         ),
                        //                       ),
                        //                     ],
                        //                   ),
                        //                 ),
                        //                 Container(
                        //                   padding: const EdgeInsets.only(
                        //                       left: 15, top: 3, bottom: 3, right: 5),
                        //                   child: Row(
                        //                     children: [
                        //                       const Expanded(
                        //                         child: CustomText(
                        //                           text: "Estimate Received",
                        //                           textColor: whiteColor,
                        //                           textSize: 10,
                        //                           fontWeight: FontWeight.w400,
                        //                         ),
                        //                       ),
                        //                       Padding(
                        //                         padding: const EdgeInsets.symmetric(
                        //                             horizontal: 4),
                        //                         child: CustomSwitch(
                        //                           isActive:
                        //                               onboardingController.preferences[
                        //                                       'isEstimateReceived'] ??
                        //                                   false,
                        //                           onChanged: (value) =>
                        //                               onboardingController
                        //                                   .updatePreference(
                        //                                       'isEstimateReceived',
                        //                                       value),
                        //                         ),
                        //                       ),
                        //                     ],
                        //                   ),
                        //                 ),
                        //                 Container(
                        //                   padding: const EdgeInsets.only(
                        //                       left: 15, top: 3, bottom: 3, right: 5),
                        //                   child: Row(
                        //                     children: [
                        //                       const Expanded(
                        //                         child: CustomText(
                        //                           text: "Estimate Approved",
                        //                           textColor: whiteColor,
                        //                           textSize: 10,
                        //                           fontWeight: FontWeight.w400,
                        //                         ),
                        //                       ),
                        //                       Padding(
                        //                         padding: const EdgeInsets.symmetric(
                        //                             horizontal: 4),
                        //                         child: CustomSwitch(
                        //                           isActive:
                        //                               onboardingController.preferences[
                        //                                       'isEstimateApproved'] ??
                        //                                   false,
                        //                           onChanged: (value) =>
                        //                               onboardingController
                        //                                   .updatePreference(
                        //                                       'isEstimateApproved',
                        //                                       value),
                        //                         ),
                        //                       ),
                        //                     ],
                        //                   ),
                        //                 ),
                        //                 Container(
                        //                   padding: const EdgeInsets.only(
                        //                       left: 15, top: 3, bottom: 3, right: 5),
                        //                   child: Row(
                        //                     children: [
                        //                       const Expanded(
                        //                         child: CustomText(
                        //                           text: "Invoice Received",
                        //                           textColor: whiteColor,
                        //                           textSize: 10,
                        //                           fontWeight: FontWeight.w400,
                        //                         ),
                        //                       ),
                        //                       Padding(
                        //                         padding: const EdgeInsets.symmetric(
                        //                             horizontal: 4),
                        //                         child: CustomSwitch(
                        //                           isActive:
                        //                               onboardingController.preferences[
                        //                                       'isInvoiceReceived'] ??
                        //                                   false,
                        //                           onChanged: (value) =>
                        //                               onboardingController
                        //                                   .updatePreference(
                        //                                       'isInvoiceReceived',
                        //                                       value),
                        //                         ),
                        //                       ),
                        //                     ],
                        //                   ),
                        //                 ),
                        //               ],
                        //               const SizedBox(height: 8.0),
                        //             ],
                        //           ],
                        //         ),
                        //       ),
                        //       SizedBox(
                        //         height: 1.h,
                        //       ),
                        //       // Optional Emails Section
                        //       GestureDetector(
                        //         onTap: () {
                        //           onboardingController.toggleOptionalExpansion();
                        //         },
                        //         child: Container(
                        //           padding: const EdgeInsets.only(
                        //               left: 15, top: 3, bottom: 3, right: 5),
                        //           decoration: BoxDecoration(
                        //             color: whiteColor.withAlpha(25),
                        //             borderRadius: BorderRadius.circular(6),
                        //           ),
                        //           child: Row(
                        //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        //             children: [
                        //               const CustomText(
                        //                 text: 'Optional Emails',
                        //                 textColor: pinkColor,
                        //                 textSize: 14,
                        //                 fontWeight: FontWeight.w400,
                        //               ),
                        //               Row(
                        //                 children: [
                        //                   CustomText(
                        //                     text: onboardingController
                        //                         .getCount(EmailType.optional),
                        //                     textColor: pinkColor,
                        //                     textSize: 13,
                        //                     fontWeight: FontWeight.w400,
                        //                   ),
                        //                   Icon(
                        //                     onboardingController
                        //                             .isExpandedOptional.value
                        //                         ? Icons.expand_less
                        //                         : Icons.expand_more,
                        //                     color: pinkColor,
                        //                   ),
                        //                 ],
                        //               ),
                        //             ],
                        //           ),
                        //         ),
                        //       ),
                        //       SizedBox(
                        //         height: 1.h,
                        //       ),
                        //       Container(
                        //         decoration: BoxDecoration(
                        //           color: whiteColor.withAlpha(25),
                        //           borderRadius: BorderRadius.circular(6),
                        //         ),
                        //         child: Column(
                        //           children: [
                        //             if (onboardingController
                        //                 .isExpandedOptional.value) ...[
                        //               const SizedBox(height: 8.0),
                        //               if (onboardingController.mapUserRole(
                        //                       onboardingController
                        //                           .userModel.value.userRole) ==
                        //                   UserRole.CLIENT) ...[
                        //                 Container(
                        //                   padding: const EdgeInsets.only(
                        //                       left: 15, top: 3, bottom: 3, right: 5),
                        //                   child: Row(
                        //                     children: [
                        //                       const Expanded(
                        //                         child: CustomText(
                        //                           text: "Event Details Updates",
                        //                           textColor: whiteColor,
                        //                           textSize: 10,
                        //                           fontWeight: FontWeight.w400,
                        //                         ),
                        //                       ),
                        //                       Padding(
                        //                         padding: const EdgeInsets.symmetric(
                        //                             horizontal: 4),
                        //                         child: CustomSwitch(
                        //                           isActive: onboardingController
                        //                                       .preferences[
                        //                                   'isEventDetailsUpdated'] ??
                        //                               false,
                        //                           onChanged: (value) =>
                        //                               onboardingController
                        //                                   .updatePreference(
                        //                                       'isEventDetailsUpdated',
                        //                                       value),
                        //                         ),
                        //                       ),
                        //                     ],
                        //                   ),
                        //                 ),
                        //                 SizedBox(
                        //                   height: 1.h,
                        //                 ),
                        //                 Container(
                        //                   padding: const EdgeInsets.only(
                        //                       left: 15, top: 3, bottom: 3, right: 5),
                        //                   child: Row(
                        //                     children: [
                        //                       const Expanded(
                        //                         child: CustomText(
                        //                           text: "Work Hours Updates",
                        //                           textColor: whiteColor,
                        //                           textSize: 10,
                        //                           fontWeight: FontWeight.w400,
                        //                         ),
                        //                       ),
                        //                       Padding(
                        //                         padding: const EdgeInsets.symmetric(
                        //                             horizontal: 4),
                        //                         child: CustomSwitch(
                        //                           isActive:
                        //                               onboardingController.preferences[
                        //                                       'isWorkHoursUpdated'] ??
                        //                                   false,
                        //                           onChanged: (value) =>
                        //                               onboardingController
                        //                                   .updatePreference(
                        //                                       'isWorkHoursUpdated',
                        //                                       value),
                        //                         ),
                        //                       ),
                        //                     ],
                        //                   ),
                        //                 ),
                        //                 SizedBox(
                        //                   height: 1.h,
                        //                 ),
                        //                 Container(
                        //                   padding: const EdgeInsets.only(
                        //                       left: 15, top: 3, bottom: 3, right: 5),
                        //                   child: Row(
                        //                     children: [
                        //                       const Expanded(
                        //                         child: CustomText(
                        //                           text: "Position Changes",
                        //                           textColor: whiteColor,
                        //                           textSize: 10,
                        //                           fontWeight: FontWeight.w400,
                        //                         ),
                        //                       ),
                        //                       Padding(
                        //                         padding: const EdgeInsets.symmetric(
                        //                             horizontal: 4),
                        //                         child: CustomSwitch(
                        //                           isActive:
                        //                               onboardingController.preferences[
                        //                                       'isPositionChanges'] ??
                        //                                   false,
                        //                           onChanged: (value) =>
                        //                               onboardingController
                        //                                   .updatePreference(
                        //                                       'isPositionChanges',
                        //                                       value),
                        //                         ),
                        //                       ),
                        //                     ],
                        //                   ),
                        //                 ),
                        //                 SizedBox(
                        //                   height: 1.h,
                        //                 ),
                        //                 Container(
                        //                   padding: const EdgeInsets.only(
                        //                       left: 15, top: 3, bottom: 3, right: 5),
                        //                   child: Row(
                        //                     children: [
                        //                       const Expanded(
                        //                         child: CustomText(
                        //                           text: "Session Changes",
                        //                           textColor: whiteColor,
                        //                           textSize: 10,
                        //                           fontWeight: FontWeight.w400,
                        //                         ),
                        //                       ),
                        //                       Padding(
                        //                         padding: const EdgeInsets.symmetric(
                        //                             horizontal: 4),
                        //                         child: CustomSwitch(
                        //                           isActive:
                        //                               onboardingController.preferences[
                        //                                       'isSessionChanges'] ??
                        //                                   false,
                        //                           onChanged: (value) =>
                        //                               onboardingController
                        //                                   .updatePreference(
                        //                                       'isSessionChanges',
                        //                                       value),
                        //                         ),
                        //                       ),
                        //                     ],
                        //                   ),
                        //                 ),
                        //                 SizedBox(
                        //                   height: 1.h,
                        //                 ),
                        //                 Container(
                        //                   padding: const EdgeInsets.only(
                        //                       left: 15, top: 3, bottom: 3, right: 5),
                        //                   child: Row(
                        //                     children: [
                        //                       const Expanded(
                        //                         child: CustomText(
                        //                           text: "New Note Added",
                        //                           textColor: whiteColor,
                        //                           textSize: 10,
                        //                           fontWeight: FontWeight.w400,
                        //                         ),
                        //                       ),
                        //                       Padding(
                        //                         padding: const EdgeInsets.symmetric(
                        //                             horizontal: 4),
                        //                         child: CustomSwitch(
                        //                           isActive:
                        //                               onboardingController.preferences[
                        //                                       'isNewNoteAdded'] ??
                        //                                   false,
                        //                           onChanged: (value) =>
                        //                               onboardingController
                        //                                   .updatePreference(
                        //                                       'isNewNoteAdded', value),
                        //                         ),
                        //                       ),
                        //                     ],
                        //                   ),
                        //                 ),
                        //                 SizedBox(
                        //                   height: 1.h,
                        //                 ),
                        //                 Container(
                        //                   padding: const EdgeInsets.only(
                        //                       left: 15, top: 3, bottom: 3, right: 5),
                        //                   child: Row(
                        //                     children: [
                        //                       const Expanded(
                        //                         child: CustomText(
                        //                           text: "Password Update",
                        //                           textColor: whiteColor,
                        //                           textSize: 10,
                        //                           fontWeight: FontWeight.w400,
                        //                         ),
                        //                       ),
                        //                       Padding(
                        //                         padding: const EdgeInsets.symmetric(
                        //                             horizontal: 4),
                        //                         child: CustomSwitch(
                        //                           isActive:
                        //                               onboardingController.preferences[
                        //                                       'passwordUpdated'] ??
                        //                                   false,
                        //                           onChanged: (value) =>
                        //                               onboardingController
                        //                                   .updatePreference(
                        //                                       'passwordUpdated', value),
                        //                         ),
                        //                       ),
                        //                     ],
                        //                   ),
                        //                 ),
                        //               ],
                        //               const SizedBox(height: 8.0),
                        //             ],
                        //           ],
                        //         ),
                        //       ),
                        //       SizedBox(
                        //         height: 1.5.h,
                        //       ),
                        //       // Block All Emails Section
                        //       Container(
                        //         padding: const EdgeInsets.only(
                        //             left: 15, top: 3, bottom: 3, right: 5),
                        //         decoration: BoxDecoration(
                        //           color: whiteColor.withAlpha(25),
                        //           borderRadius: BorderRadius.circular(6),
                        //         ),
                        //         child: Row(
                        //           children: [
                        //             const Expanded(
                        //               child: CustomText(
                        //                 text: "Block all emails",
                        //                 textColor: whiteColor,
                        //                 textSize: 10,
                        //                 fontWeight: FontWeight.w400,
                        //               ),
                        //             ),
                        //             Padding(
                        //               padding:
                        //                   const EdgeInsets.symmetric(horizontal: 4),
                        //               child: CustomSwitch(
                        //                 isActive: onboardingController
                        //                         .preferences['blockAllEmails'] ??
                        //                     false,
                        //                 onChanged: (value) => onboardingController
                        //                     .updatePreference('blockAllEmails', value),
                        //               ),
                        //             ),
                        //           ],
                        //         ),
                        //       ),
                        //     ],
                        //   ),
                        // ),
                        SizedBox(
                          height: 1.5.h,
                        ),
                        const SecuritySettingsScreen(),

                        SizedBox(
                          height: 2.h,
                        ),
                        /* (old notification preferences code commented out)
                  // CustomText(
                  //   text: "Notification Preferences",
                  //   textColor: whiteColor,
                  // ),
                  // SizedBox(
                  //   height: 2.h,
                  // ),
                  // Container(
                  //     padding: const EdgeInsets.only(
                  //         left: 15, top: 3, bottom: 3, right: 5),
                  //     decoration: BoxDecoration(
                  //       color: whiteColor.withAlpha(25),
                  //       borderRadius: BorderRadius.circular(6),
                  //     ),
                  //     child: Row(
                  //       children: [
                  //         Expanded(
                  //           child: CustomText(
                  //             text: "Profile Login",
                  //             textColor: whiteColor,
                  //             textSize: 13,
                  //             fontWeight: FontWeight.w400,
                  //           ),
                  //         ),
                  //         Transform.scale(
                  //           scale: 0.70,
                  //           child: Switch(
                  //             value: profileLogin,
                  //             onChanged: (value) {
                  //               setState(() {});
                  //               updateNotificationPreference(
                  //                   "isProfileLogin", value);
                  //             },
                  //             activeColor: pinkColor,
                  //             activeTrackColor: whiteColor,
                  //             inactiveThumbColor: Colors.grey,
                  //             inactiveTrackColor: Colors.white,
                  //           ),
                  //         ),
                  //       ],
                  //     )),
                  // SizedBox(
                  //   height: 1.h,
                  // ),
                  // Container(
                  //     padding: const EdgeInsets.only(
                  //         left: 15, top: 3, bottom: 3, right: 5),
                  //     decoration: BoxDecoration(
                  //       color: whiteColor.withAlpha(25),
                  //       borderRadius: BorderRadius.circular(6),
                  //     ),
                  //     child: Row(
                  //       children: [
                  //         Expanded(
                  //           child: CustomText(
                  //             text: "Event Add",
                  //             textColor: whiteColor,
                  //             textSize: 13,
                  //             fontWeight: FontWeight.w400,
                  //           ),
                  //         ),
                  //         Transform.scale(
                  //           scale: 0.70,
                  //           child: Switch(
                  //             value: eventAdd,
                  //             onChanged: (value) {
                  //               setState(() {});
                  //               updateNotificationPreference("isEventAdd", value);
                  //             },
                  //             activeColor: pinkColor,
                  //             activeTrackColor: whiteColor,
                  //             inactiveThumbColor: Colors.grey,
                  //             inactiveTrackColor: Colors.white,
                  //           ),
                  //         ),
                  //       ],
                  //     )),
                  // SizedBox(
                  //   height: 1.h,
                  // ),
                  // Container(
                  //     padding: const EdgeInsets.only(
                  //         left: 15, top: 3, bottom: 3, right: 5),
                  //     decoration: BoxDecoration(
                  //       color: whiteColor.withAlpha(25),
                  //       borderRadius: BorderRadius.circular(6),
                  //     ),
                  //     child: Row(
                  //       children: [
                  //         Expanded(
                  //           child: CustomText(
                  //             text: "Event Update",
                  //             textColor: whiteColor,
                  //             textSize: 13,
                  //             fontWeight: FontWeight.w400,
                  //           ),
                  //         ),
                  //         Transform.scale(
                  //           scale: 0.70,
                  //           child: Switch(
                  //             value: eventUpdate,
                  //             onChanged: (value) {
                  //               setState(() {});
                  //               updateNotificationPreference(
                  //                   "isEventUpdate", value);
                  //             },
                  //             activeColor: pinkColor,
                  //             activeTrackColor: whiteColor,
                  //             inactiveThumbColor: Colors.grey,
                  //             inactiveTrackColor: Colors.white,
                  //           ),
                  //         ),
                  //       ],
                  //     )),
                  // SizedBox(
                  //   height: 1.h,
                  // ),
                  // Container(
                  //     padding: const EdgeInsets.only(
                  //         left: 15, top: 3, bottom: 3, right: 5),
                  //     decoration: BoxDecoration(
                  //       color: whiteColor.withAlpha(25),
                  //       borderRadius: BorderRadius.circular(6),
                  //     ),
                  //     child: Row(
                  //       children: [
                  //         Expanded(
                  //           child: CustomText(
                  //             text: "Generate Estimate",
                  //             textColor: whiteColor,
                  //             textSize: 13,
                  //             fontWeight: FontWeight.w400,
                  //           ),
                  //         ),
                  //         Transform.scale(
                  //           scale: 0.70,
                  //           child: Switch(
                  //             value: generateEstimate,
                  //             onChanged: (value) {
                  //               setState(() {});
                  //               updateNotificationPreference(
                  //                   "isGenerateEstimate", value);
                  //             },
                  //             activeColor: pinkColor,
                  //             activeTrackColor: whiteColor,
                  //             inactiveThumbColor: Colors.grey,
                  //             inactiveTrackColor: Colors.white,
                  //           ),
                  //         ),
                  //       ],
                  //     )),
                  // SizedBox(
                  //   height: 1.h,
                  // ),
                  // Container(
                  //     padding: const EdgeInsets.only(
                  //         left: 15, top: 3, bottom: 3, right: 5),
                  //     decoration: BoxDecoration(
                  //       color: whiteColor.withAlpha(25),
                  //       borderRadius: BorderRadius.circular(6),
                  //     ),
                  //     child: Row(
                  //       children: [
                  //         Expanded(
                  //           child: CustomText(
                  //             text: "Block all emails",
                  //             textColor: whiteColor,
                  //             textSize: 13,
                  //             fontWeight: FontWeight.w400,
                  //           ),
                  //         ),
                  //         Transform.scale(
                  //           scale: 0.70,
                  //           child: Switch(
                  //             value: onboardingController
                  //                     .userModel
                  //                     .value
                  //                     .emailNotificationPreference
                  //                     ?.isBlockAllEmails ??
                  //                 false,
                  //             onChanged: (value) {
                  //               updateNotificationPreference(
                  //                   "blockAllEmails", value);
                  //             },
                  //             activeColor: pinkColor,
                  //             activeTrackColor: whiteColor,
                  //             inactiveThumbColor: Colors.grey,
                  //             inactiveTrackColor: Colors.white,
                  //           ),
                  //         ),
                  //       ],
                  //     )),
                  */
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

  void updateNotificationPreference(String key, bool value) async {
    var map = {
      "emailNotificationPreference": {
        "isProfileLogin": key == "isProfileLogin" ? value : profileLogin,
        "isEventAdd": key == "isEventAdd" ? value : eventAdd,
        "isEventUpdate": key == "isEventUpdate" ? value : eventUpdate,
        "isGenerateEstimate":
            key == "isGenerateEstimate" ? value : generateEstimate,
        "blockAllEmails": key == "blockAllEmails" ? value : blockEmails
      }
    };

    CustomWidgets.showLoader();

    await DioClient()
        .put(
            '${ApiUrls.emailNotificationPreference}/${onboardingController.userModel.value.id}',
            map)
        .then((value) {
      Get.back();
      if (value != null) {
        if (value.data["status"] == 200) {
          onboardingController.userModel.value.emailNotificationPreference =
              EmailNotificationPreference.fromJson(
                  value.data["data"]["emailNotificationPreference"]);
          Get.find<Storage>()
              .storeUserData(onboardingController.userModel.value);
          setState(() {});
        }
      }
    });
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
