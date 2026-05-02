import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/routes/constants_keys.dart';
import 'package:showphaze/services/deep_link_service.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_heading.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../network/model/common_models/single_model.dart';
import '../../../network/model/user_model.dart';
import 'package:showphaze/widgets/custom_background_container.dart';

import '../../../widgets/custom_text_field.dart';
import '../../../widgets/phone_formatter.dart';

class TermsAndSmsConsentScreen extends StatefulWidget {
  const TermsAndSmsConsentScreen({super.key});

  @override
  State<TermsAndSmsConsentScreen> createState() =>
      _TermsAndSmsConsentScreenState();
}

class _TermsAndSmsConsentScreenState extends State<TermsAndSmsConsentScreen> {
  OnboardingController onboardingController = Get.put(OnboardingController());
  Map<String, dynamic> arguments = Get.arguments;

  bool isFromClient = false;
  bool isFromFreelanceEC = false;

  final numberController = TextEditingController();

  @override
  void initState() {
    if (arguments['isFromClient'] != null) {
      isFromClient = arguments['isFromClient'] as bool;
    }

    if (arguments['isFromFreelanceEC'] != null) {
      // Add this block
      isFromFreelanceEC = arguments['isFromFreelanceEC'] as bool;
    }

    super.initState();
  }

  @override
  void dispose() {
    numberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: blackColor,
      body: CustomBackgroundContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.max,
          children: [
            // Conditionally display CommonHeading
            CommonHeading(
                isProfileClickable: false, isNotificationClickable: false),
            Obx(
              () => Expanded(
                child: Center(
                  child: Container(
                    margin:
                        EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
                    padding: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.8),
                      border: Border.all(color: pinkColor, width: 2),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            isFromFreelanceEC
                                ? "Freelance EC Consent Terms"
                                : isFromClient
                                    ? "Client Consent Terms"
                                    : "Contractor Consent Terms",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          if (!isFromClient &&
                              onboardingController.userModel.value.userRole ==
                                  "contractor" &&
                              (onboardingController.userModel.value.mobile ==
                                      null ||
                                  onboardingController
                                      .userModel.value.mobile!.isEmpty)) ...[
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 3.w,
                                vertical: 1.h,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.orange.withOpacity(0.2),
                                border: Border.all(
                                  color: Colors.orange,
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.warning_amber_rounded,
                                    color: Colors.orange,
                                    size: 20,
                                  ),
                                  SizedBox(width: 2.w),
                                  Expanded(
                                    child: Text(
                                      "Your account is missing a required Mobile number.",
                                      style: TextStyle(
                                        color: Colors.orange,
                                        fontSize: 11.sp,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 1.h),
                            Padding(
                              padding: EdgeInsets.only(top: 1.h),
                              child: CustomTextField(
                                controller: numberController,
                                heading: "Phone Number",
                                hintText: "Enter phone number",
                                textInputType: TextInputType.number,
                                textInputAction: TextInputAction.done,
                                maxLength: 12,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  PhoneNumberFormatter(),
                                ],
                              ),
                            ),
                          ],
                          SizedBox(height: 1.h),
                          SizedBox(
                            width: 90.w,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                InkWell(
                                  onTap: () {
                                    onboardingController.isTerms.value =
                                        !onboardingController.isTerms.value;
                                  },
                                  child: onboardingController.isTerms.value
                                      ? Image(
                                          image: const AssetImage(
                                              "assets/images/ic_pink_check_box.png"),
                                          height: 2.5.h,
                                        )
                                      : Container(
                                          height: 2.5.h,
                                          width: 2.5.h,
                                          decoration: BoxDecoration(
                                              border:
                                                  Border.all(color: pinkColor),
                                              borderRadius:
                                                  BorderRadius.circular(4)),
                                        ),
                                ),
                                SizedBox(
                                  width: 2.w,
                                ),
                                Expanded(
                                  child: RichText(
                                    textAlign: TextAlign.start,
                                    text: TextSpan(
                                      style: TextStyle(
                                        color: whiteColor,
                                        fontSize: 11.sp,
                                        fontWeight: FontWeight.w300,
                                      ),
                                      children: [
                                        const TextSpan(text: "I accept the "),
                                        WidgetSpan(
                                          alignment:
                                              PlaceholderAlignment.middle,
                                          child: TextButton(
                                            style: TextButton.styleFrom(
                                              padding: EdgeInsets.zero,
                                              minimumSize: const Size(0, 0),
                                              tapTargetSize:
                                                  MaterialTapTargetSize
                                                      .shrinkWrap,
                                            ),
                                            onPressed: () {
                                              launchUrl(Uri.parse(
                                                  "https://dev-app.showphaze.com/terms-and-conditions"));
                                            },
                                            child: const CustomText(
                                              text: "Terms and Conditions",
                                              textColor: nameColor,
                                              textSize: 11,
                                              underline: true,
                                            ),
                                          ),
                                        ),
                                        const TextSpan(text: " and "),
                                        WidgetSpan(
                                          alignment:
                                              PlaceholderAlignment.middle,
                                          child: TextButton(
                                            style: TextButton.styleFrom(
                                              padding: EdgeInsets.zero,
                                              minimumSize: const Size(0, 0),
                                              tapTargetSize:
                                                  MaterialTapTargetSize
                                                      .shrinkWrap,
                                            ),
                                            onPressed: () {
                                              launchUrl(Uri.parse(
                                                  "https://dev-app.showphaze.com/privacy-policy"));
                                            },
                                            child: const CustomText(
                                              text: "Privacy Policy",
                                              textColor: nameColor,
                                              textSize: 11,
                                              underline: true,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: 2.h,
                          ),
                          SizedBox(
                            width: 90.w,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                InkWell(
                                  onTap: () {
                                    onboardingController
                                            .isSmsPermissionStatus.value =
                                        !onboardingController
                                            .isSmsPermissionStatus.value;
                                  },
                                  child: onboardingController
                                          .isSmsPermissionStatus.value
                                      ? Image(
                                          image: const AssetImage(
                                              "assets/images/ic_pink_check_box.png"),
                                          height: 2.5.h,
                                        )
                                      : Container(
                                          height: 2.5.h,
                                          width: 2.5.h,
                                          decoration: BoxDecoration(
                                              border:
                                                  Border.all(color: pinkColor),
                                              borderRadius:
                                                  BorderRadius.circular(4)),
                                        ),
                                ),
                                SizedBox(
                                  width: 2.w,
                                ),
                                Expanded(
                                  child: RichText(
                                    textAlign: TextAlign.start,
                                    text: TextSpan(
                                      style: TextStyle(
                                        color: whiteColor,
                                        fontSize: 11.sp,
                                        fontWeight: FontWeight.w300,
                                      ),
                                      children: [
                                        const TextSpan(
                                          text:
                                              "I agree to receive SMS updates from ShowPhaze about my account, event schedule, and important service messages. Message and data rates may apply. I understand I can opt out anytime by replying STOP. View full",
                                        ),
                                        WidgetSpan(
                                          alignment:
                                              PlaceholderAlignment.middle,
                                          child: TextButton(
                                            style: TextButton.styleFrom(
                                              padding: EdgeInsets.zero,
                                              minimumSize: const Size(0, 0),
                                              tapTargetSize:
                                                  MaterialTapTargetSize
                                                      .shrinkWrap,
                                            ),
                                            onPressed: () {
                                              CustomWidgets
                                                  .showSmsConsentDialog();
                                            },
                                            child: const CustomText(
                                              text: " SMS terms.",
                                              textColor: nameColor,
                                              textSize: 11,
                                              underline: true,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 1.h),
                          // After the SMS consent Row and before SizedBox(height: 1.h)

                          // TextButton(
                          //   onPressed: () {
                          //     CustomWidgets.showSmsConsentDialog();
                          //   },
                          //   child: Text(
                          //     "VIEW FULL SMS TERMS.",
                          //     style: TextStyle(
                          //       color: Colors.cyan,
                          //       fontSize: 12.sp,
                          //       decoration: TextDecoration.underline,
                          //     ),
                          //   ),
                          // ),
                          SizedBox(height: 3.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Expanded(
                                child: CustomStrokeBtn(
                                    onTap: () {
                                      onboardingController.logOutApi(
                                          showConfirm: true);
                                      // Get.offAllNamed(Routes.loginOptionScreen);
                                    },
                                    textColor: whiteColor,
                                    title: "Logout"),
                              ),
                              SizedBox(width: 2.w),
                              Expanded(
                                child: CustomButton(
                                    onTap: () {
                                      if (validate()) {
                                        // Handle submit

                                        hitTermsAndSmsConsentApi();
                                      }
                                      // Optionally, show a message or do nothing if not allowed
                                    },
                                    color: pinkColor,
                                    title: "Submit"),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  hitTermsAndSmsConsentApi() async {
    if (!validate()) {
      return;
    }
    final String userId = Get.find<Storage>().restoreUserData().id ?? '';
    CustomWidgets.showLoader();
    String apiEndpoint = isFromFreelanceEC
        ? ApiUrls.updateSmsStatusFreelanceEC
        : isFromClient
            ? ApiUrls.updateClientSmsStatus
            : '${ApiUrls.updateContractorSmsStatus}?userId=$userId';
    Map<String, dynamic> payload = {
      "termsAcceptedAt": onboardingController.isSmsPermissionStatus.value,
      "smsPermissionStatus": onboardingController.isTerms.value,
      if (!isFromClient &&
          onboardingController.userModel.value.userRole == "contractor" &&
          (onboardingController.userModel.value.mobile == null ||
              onboardingController.userModel.value.mobile!.isEmpty))
        "mobile": numberController.text.trim().replaceAll("-", ""),
    };
    await DioClient().put(apiEndpoint, payload).then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<UserModel>.fromJson(
          value.data,
          (json) => UserModel.fromJson(json),
        );
        if (response.success ?? false) {
          onboardingController.userModel.value = response.data ?? UserModel();

          Get.find<Storage>()
              .storeUserData(onboardingController.userModel.value);
          Get.find<Storage>().storeValue(
              ConstantKeys.loginTimeStamps, DateTime.now().toString());

          // Preserve existing tokens if response tokens are null
          String token = response.token ??
              Get.find<Storage>().getValue(ConstantKeys.userToken) ??
              "";

          String refreshToken = response.refreshToken ??
              Get.find<Storage>().getValue(ConstantKeys.refreshToken) ??
              "";

          Get.find<Storage>().storeValue(ConstantKeys.userToken, token);
          Get.find<Storage>()
              .storeValue(ConstantKeys.refreshToken, refreshToken);

          final userRole = onboardingController.userModel.value.userRole ?? "";

          // Handle FreelanceEC navigation
          if (userRole == "FreelanceEC") {
            Get.offAllNamed(Routes.freelanceMainScreen);
            return;
          }

          // Handle Client navigation
          if (userRole == "client") {
            Get.offAllNamed(Routes.clientMainScreen);
            return;
          }

          // Handle Contractor navigation
          if (userRole == "contractor") {
            final pendingQRData = DeepLinkService().getPendingQRData();
            if (pendingQRData != null && pendingQRData.isNotEmpty) {
              // Only for contractors (not clients/admins)
              if (userRole != "client" &&
                  userRole != "superAdmin" &&
                  userRole != "admin" &&
                  userRole != "coordinator" &&
                  userRole != "FreelanceEC") {
                if (onboardingController.userModel.value.isApproved != true) {
                  DeepLinkService().storePendingQRData(pendingQRData);
                  Get.offAllNamed(Routes.contractorProfileScreen);
                  return;
                }

                DeepLinkService().setDeepLinkFlag();

                Get.offAllNamed(Routes.scanQrDetailScreen,
                    arguments: {'qrData': pendingQRData});
                return;
              } else {
                // Clear the pending data since it's not applicable
                DeepLinkService().getPendingQRData(); // This clears it
              }
            }
            if (onboardingController.userModel.value.isAgreementAccepted ==
                false) {
              Get.offAllNamed(Routes.documentAndContractsScreen,
                  arguments: {"isFromConsent": true});
            } else if (onboardingController.userModel.value.isApproved ==
                true) {
              Get.offAllNamed(Routes.homeScreen);
            } else if (!(onboardingController.userModel.value.isApproved ??
                false)) {
              Get.offAllNamed(Routes.contractorProfileScreen);
            } else {
              Get.offAllNamed(Routes.homeScreen);
            }
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  bool validate() {
    if (onboardingController.isTerms.value &&
        onboardingController.isSmsPermissionStatus.value) {
      // Add phone validation for contractor
      if (!isFromClient &&
          onboardingController.userModel.value.userRole == "contractor" &&
          (onboardingController.userModel.value.mobile == null ||
              onboardingController.userModel.value.mobile!.isEmpty)) {
        if (numberController.text.trim().isEmpty) {
          CustomWidgets.errorSnackBar(content: "Please enter phone number");
          return false;
        }
        if (numberController.text.replaceAll("-", "").length < 10) {
          CustomWidgets.errorSnackBar(
              content: "Please enter valid phone number");
          return false;
        }
      }
      return true;
    } else {
      CustomWidgets.errorSnackBar(
        content:
            "Please agree to the Terms & Conditions, Privacy Policy, and SMS Consent to continue!",
      );
      return false;
    }
  }
}
