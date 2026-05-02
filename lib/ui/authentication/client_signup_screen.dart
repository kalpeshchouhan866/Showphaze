import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/notifications_services.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';

import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/phone_formatter.dart';
import 'package:sizer/sizer.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:dio/dio.dart' as Dio;
import 'package:url_launcher/url_launcher.dart';

class ClientSignupScreen extends StatefulWidget {
  const ClientSignupScreen({super.key});

  @override
  State<ClientSignupScreen> createState() => _ClientSignupScreenState();
}

class _ClientSignupScreenState extends State<ClientSignupScreen> {
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final companyNameController = TextEditingController();

  var isPasswordOn = false.obs;
  String selectedProfileType = "Representative Profile";

  // OnboardingController onboardingController = Get.put(OnboardingController());
  bool isTerms = false;
  bool isSmsPermissionStatus = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: blackColor,
      body: CustomBackgroundContainer(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(15),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Image(
                  image: const AssetImage(
                    "assets/images/ic_splash_logo.png",
                  ),
                  height: isTab() ? 12.w : 15.h,
                ),
                const CustomText(
                  text: "Client Signup",
                  fontWeight: FontWeight.w500,
                  textAlign: TextAlign.center,
                  textColor: whiteColor,
                  textSize: 24,
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: firstNameController,
                  heading: "First Name",
                  maxLines: 1,
                  hintText: "Enter your first name",
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: lastNameController,
                  heading: "Last Name",
                  maxLines: 1,
                  hintText: "Enter your last name",
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: emailController,
                  heading: "Email",
                  maxLines: 1,
                  hintText: "Enter your email",
                  textInputType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: phoneController,
                  heading: "Phone",
                  hintText: "Enter your mobile number",
                  textInputType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  maxLength: 12,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    PhoneNumberFormatter(),
                  ],
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: companyNameController,
                  heading: "Company Name",
                  maxLines: 1,
                  hintText: "Enter your company name",
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(
                  height: 1.h,
                ),
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Radio<String>(
                            value: "Primary Contact",
                            groupValue: selectedProfileType,
                            activeColor: pinkColor,
                            fillColor: MaterialStateProperty.resolveWith<Color>(
                              (Set<MaterialState> states) {
                                if (states.contains(MaterialState.selected)) {
                                  return pinkColor;
                                }
                                return whiteColor;
                              },
                            ),
                            onChanged: (String? value) {
                              setState(() {
                                selectedProfileType = value!;
                              });
                            },
                          ),
                          const Expanded(
                            child: CustomText(
                              text: "Primary Contact",
                              textColor: whiteColor,
                              textSize: 9,
                            ),
                          ),
                          Tooltip(
                            decoration: BoxDecoration(
                              color: blackColor,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: pinkColor),
                            ),
                            triggerMode: TooltipTriggerMode.tap,
                            message:
                                "Please select this profile, if you are primary contact of your comany or identifies yourself as a business owner or you are an individual.",
                            child: const Icon(
                              Icons.info,
                              color: whiteColor,
                              size: 18,
                            ),
                          )
                          // const Icon(
                          //   Icons.info,
                          //   color: whiteColor,
                          //   size: 18,
                          // ),
                        ],
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Expanded(
                      child: Row(
                        children: [
                          Radio<String>(
                            value: "Representative Profile",
                            groupValue: selectedProfileType,
                            activeColor: pinkColor,
                            fillColor: MaterialStateProperty.resolveWith<Color>(
                              (Set<MaterialState> states) {
                                if (states.contains(MaterialState.selected)) {
                                  return pinkColor;
                                }
                                return whiteColor;
                              },
                            ),
                            onChanged: (String? value) {
                              setState(() {
                                selectedProfileType = value!;
                              });
                            },
                          ),
                          const Expanded(
                            child: CustomText(
                              text: "Representative Profile",
                              textColor: whiteColor,
                              textSize: 9,
                            ),
                          ),
                          Tooltip(
                            decoration: BoxDecoration(
                              color: blackColor,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: pinkColor),
                            ),
                            triggerMode: TooltipTriggerMode.tap,
                            message:
                                "This profile identifies you as a representative of a registered business.",
                            child: const Icon(
                              Icons.info,
                              color: whiteColor,
                              size: 18,
                            ),
                          )
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 1.5.h,
                ),
                SizedBox(
                  width: 90.w,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      InkWell(
                        onTap: () {
                          setState(() {
                            isTerms = !isTerms;
                          });
                        },
                        child: isTerms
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
                                alignment: PlaceholderAlignment.middle,
                                child: TextButton(
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    minimumSize: const Size(0, 0),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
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
                                alignment: PlaceholderAlignment.middle,
                                child: TextButton(
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    minimumSize: const Size(0, 0),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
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
                  height: 1.5.h,
                ),
                SizedBox(
                  width: 90.w,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () {
                          setState(() {
                            isSmsPermissionStatus = !isSmsPermissionStatus;
                          });
                        },
                        child: isSmsPermissionStatus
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
                                alignment: PlaceholderAlignment.middle,
                                child: TextButton(
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    minimumSize: const Size(0, 0),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  onPressed: () {
                                    CustomWidgets.showSmsConsentDialog();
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
                SizedBox(
                  height: 5.h,
                ),
                CustomButton(
                  isEnabled: isTerms && isSmsPermissionStatus,
                  onTap: () {
                    hitSignupApi();
                    // Get.toNamed(Routes.securityPinScreen);
                  },
                  color: isTerms && isSmsPermissionStatus
                      ? pinkColor
                      : lightWhiteColor,
                  title: "Sign Up",
                ),
                SizedBox(
                  height: 2.h,
                ),
                InkWell(
                  onTap: () {
                    Get.back();
                  },
                  child: const CustomText(
                    text: "Go Back",
                    underline: true,
                    fontWeight: FontWeight.w400,
                    textColor: whiteColor,
                    textSize: 12,
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  hitSignupApi() async {
    if (!validate()) return;
    try {
      String deviceToken = await NotificationServices().getDeviceToken();

      CustomWidgets.showLoader();
      Dio.FormData formData = Dio.FormData.fromMap({
        "email": CustomWidgets.sanitizeEmail(emailController.text),
        "firstName": firstNameController.text.trim(),
        "lastName": lastNameController.text.trim(),
        "mobile": phoneController.text.replaceAll("-", "").trim(),
        "companyName": companyNameController.text.trim(),
        "isBusinessProfile": selectedProfileType == "Primary Contact",
        "forceAdd": false,
        "isSameAddress": true,
        // "deviceToken": deviceToken,
        "smsPermissionStatus": isSmsPermissionStatus,
        "termsAcceptedAt": isTerms,
        "clientDetails": {
          "emails": {
            "depositInvoiceEmails": [],
            "invoiceEmails": [],
            "estimateEmails": []
          },
          "companyAddress": "",
          "COIAddress": ""
        },
        "emails": {
          "estimateEmails": [],
          "invoiceEmails": [],
          "depositInvoiceEmails": []
        }
      });

      await DioClient()
          .postMultipartApi(ApiUrls.addClientV4, formData)
          .then((value) {
        // Get.back();
        CustomWidgets.hideLoader();

        if (value != null) {
          if (value.data["success"] ?? false) {
            // Get.back();
            _showSignupDialog(value.data['message']);
            // CustomWidgets.successSnackBar(content: value.data['message']);
            // Future.delayed(const Duration(seconds: 1));
          } else {
            CustomWidgets.errorSnackBar(content: value.data['message']);
          }
        }
      });
    } catch (e) {
      //CustomWidgets.errorSnackBar(content: "Something went wrong");
    }
  }

  void _showSignupDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          backgroundColor: Colors.green[100]!.withOpacity(0.8),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Image(
              //   image: const AssetImage("assets/images/ic_success.png"),
              //   height: 10.h,
              // ),
              // SizedBox(
              //   height: 2.h,
              // ),
              const CustomText(
                text: "Welcome to ShowPhaze",
                textColor: blackColor,
                textSize: 16,
                fontWeight: FontWeight.w500,
                textAlign: TextAlign.center,
              ),
              SizedBox(
                height: 2.h,
              ),
              const CustomText(
                text:
                    "Your account has been created. Your login password has been sent to your email. Please check your inbox.",
                textColor: blackColor,
                textSize: 14,
                fontWeight: FontWeight.w400,
                textAlign: TextAlign.center,
              ),
              SizedBox(
                height: 3.h,
              ),
              CustomButton(
                onTap: () {
                  Get.offAndToNamed(Routes.loginScreen, arguments: {
                    "isFromClient": true,
                    "isFromBuildEvent": false
                  });
                },
                color: const Color(0xff200445),
                title: "Ok",
              ),
            ],
          ),
        );
      },
    ).then(
      (value) {
        Get.offAndToNamed(Routes.loginScreen,
            arguments: {"isFromClient": true, "isFromBuildEvent": false});
      },
    );
  }

  bool validate() {
    if (firstNameController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter first name");
      return false;
    }
    if (lastNameController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter last name");
      return false;
    }
    if (emailController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter email");
      return false;
    }
    if (!CustomWidgets.validateEmail(emailController.text.trim())) {
      CustomWidgets.errorSnackBar(content: "Please enter valid email");
      return false;
    }
    if (phoneController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter phone number");
      return false;
    }

    if (phoneController.text.replaceAll("-", "").trim().length < 10) {
      CustomWidgets.errorSnackBar(content: "Please enter valid phone number");
      return false;
    }
    return true;
  }
}
