// File: sms_consent_helper.dart
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';
import 'package:showphaze/ui/admin/widget/text_message_dialog.dart';
// import 'package:showphaze/widget/controller/text_message_dialog_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/network/model/assigned_user_model.dart';
import 'package:sizer/sizer.dart';

import '../../../widget/controller/text_message_dialog_controller.dart';

class SmsConsentHelper {
  // Helper function to determine message icon color
  static Color? getMessageIconColor(dynamic contractor) {
    if (contractor == null) return null;

    bool? smsConsent = contractor.smsConsentStatusBySms;
    bool? smsPermission = contractor.smsPermissionStatus;
    bool? smsOptedOut = contractor.smsOptedOut;

    // Condition 4: Opted Out (Red)
    if (smsOptedOut == true) {
      return redColor;
    }

    // Condition 2: SMS permission enabled, SMS consent disabled (Orange)
    if (smsPermission == true && smsConsent == false) {
      return orangeColor;
    }

    // Condition 1: No SMS consent (Yellow)
    if (smsConsent == false) {
      return softerYellow;
    }

    // Green - all good
    return darkGreenColor;
  }

  // Helper function to handle message icon tap based on color/condition
  static void handleMessageIconTap(
    BuildContext context,
    dynamic contractor,
    Color iconColor, {
    String? eventId,
  }) {
    bool? smsConsent = contractor.smsConsentStatusBySms;
    bool? smsPermission = contractor.smsPermissionStatus;
    bool? smsOptedOut = contractor.smsOptedOut;

    // Red - Opted Out
    if (smsOptedOut == true) {
      showConsentDialog(
        context: context,
        title: "User Opted Out",
        message: "This user has opted out of SMS communication.",
        showButtons: false,
      );
      return;
    }

    // Orange - SMS Permission enabled but consent not given
    if (smsPermission == true && smsConsent == false) {
      showConsentDialog(
        context: context,
        title: "User Consent Required",
        message:
            "The following user have not given consent to sent SMS. Send SMS requesting consent for SMS communication.",
        buttonText: "Send SMS Consent",
        onButtonTap: () async {
          Get.back(); // Close dialog first

          String userId = contractor.id ?? contractor.sId ?? '';
          if (userId.isEmpty) {
            CustomWidgets.errorSnackBar(content: "User ID not found");
            return;
          }

          // Call the API
          final controller = Get.put(TextMessageDialogController());
          final result = await controller.sendConsentSms(userId);

          if (result['success']) {
            // CustomWidgets.successSnackBar(content: result['message']);
            _showSuccessDialog(result['message'], context);
          }
        },
      );
      return;
    }

    // Yellow - No SMS consent
    if (smsConsent == false) {
      showConsentDialog(
        context: context,
        title: "User Consent Required",
        message:
            "The following user have not given consent to send SMS. Send email asking to login and provide consent.",
        buttonText: "Send Consent Email",
        onButtonTap: () async {
          Get.back(); // Close dialog first

          String userId = contractor.id ?? contractor.sId ?? '';
          String userEmail = contractor.email ?? '';

          if (userId.isEmpty) {
            CustomWidgets.errorSnackBar(content: "User ID not found");
            return;
          }

          if (userEmail.isEmpty) {
            CustomWidgets.errorSnackBar(content: "User email not found");
            return;
          }

          // Get contractor name
          String userName = contractor.preferredName != null &&
                  contractor.preferredName!.isNotEmpty
              ? contractor.preferredName!
              : "${contractor.firstName ?? ''} ${contractor.lastName ?? ''}"
                  .trim();

          if (userName.isEmpty) {
            userName = "User"; // Fallback name
          }

          // Call the email consent API
          final controller = Get.put(TextMessageDialogController());
          final result = await controller.sendConsentEmail(
            userId: userId,
            userName: userName,
            userEmail: userEmail,
          );

          if (result['success']) {
            // CustomWidgets.successSnackBar(content: result['message']);
            _showSuccessDialog(result['message'], context);
          }
        },
      );
      return;
    }

    // Green - All consents enabled, show text message dialog
    String contractorName = contractor.preferredName != null &&
            contractor.preferredName!.isNotEmpty
        ? contractor.preferredName!
        : "${contractor.firstName ?? ''} ${contractor.lastName ?? ''}".trim();

    // Prepare contractor data as an AssignedUserModel
    AssignedUserModel contractorUser = AssignedUserModel(
      id: contractor.id ?? contractor.sId,
      name: contractorName,
      email: contractor.email ?? '',
      userRole: 'Contractor',
      isGustoApproved: contractor.isGustoApproved,
      isADPCompleted: contractor.isADPCompleted,
      smsPermissionStatus: contractor.smsPermissionStatus,
      smsConsentStatusBySms: contractor.smsConsentStatusBySms,
      isAgreementAccepted: contractor.isAgreementAccepted,
    );

    // Show text message dialog with contractor pre-selected
    Get.dialog(
      TextMessageDialog(
        eventId: eventId ?? '',
        allUsers: [contractorUser], // Pre-populate with this contractor
        isContractorUser: true,
      ),
    );
  }

  // Helper function to show consent dialogs
  static void showConsentDialog({
    required BuildContext context,
    required String title,
    required String message,
    String? buttonText,
    VoidCallback? onButtonTap,
    bool showButtons = true,
  }) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: pinkColor, width: 2),
          ),
          child: Container(
            width: 400,
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: pinkColor,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  message,
                  style: const TextStyle(color: whiteColor, fontSize: 14),
                ),
                const SizedBox(height: 20),
                if (showButtons)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (buttonText != null && onButtonTap != null)
                          CustomButton(
                            title: buttonText,
                            onTap: onButtonTap,
                            color: pinkColor,
                            // height: 50,
                            // width: 180,
                          ),
                        SizedBox(
                          height: 20,
                        ),
                        CustomButton(
                          title: "Close",
                          onTap: () => Navigator.of(context).pop(),
                          color: dimGray,
                          // height: 50,
                          // width: 100,
                        ),
                      ],
                    ),
                  )
                else
                  Align(
                    alignment: Alignment.centerRight,
                    child: CustomButton(
                      title: "Close",
                      onTap: () => Navigator.of(context).pop(),
                      color: dimGray,
                      height: 40,
                      width: 100,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  static void _showSuccessDialog(String message, BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: pinkColor, width: 2),
          ),
          child: Container(
            width: 80.w,
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              // Add scrolling for long content
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Success",
                    style: TextStyle(
                      color: pinkColor,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Render HTML content
                  Html(
                    data: message,
                    style: {
                      "body": Style(
                        color: whiteColor,
                        fontSize: FontSize(14),
                        margin: Margins.zero,
                        padding: HtmlPaddings.zero,
                      ),
                      "p": Style(
                        color: whiteColor,
                        fontSize: FontSize(14),
                      ),
                      "strong": Style(
                        color: whiteColor,
                        fontWeight: FontWeight.bold,
                      ),
                      "li": Style(
                        color: whiteColor,
                        fontSize: FontSize(13),
                      ),
                      "ol": Style(
                        color: whiteColor,
                      ),
                      "ul": Style(
                        color: whiteColor,
                      ),
                    },
                  ),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop(); // Close success dialog
                        // Get.back(); // Close main dialog
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: dimGray,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        "Close",
                        style: TextStyle(color: whiteColor),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static void showEmailNotDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: pinkColor, width: 2),
          ),
          child: Container(
            width: 400,
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Missing Information",
                  style: const TextStyle(
                    color: pinkColor,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  "Email information is missing. Please add an email address to continue.",
                  style: const TextStyle(color: whiteColor, fontSize: 14),
                ),
                const SizedBox(height: 20),
                // if (showButtons)
                // Padding(
                //   padding: const EdgeInsets.symmetric(horizontal: 8),
                //   child: Column(
                //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //     children: [
                //       // if (buttonText != null && onButtonTap != null)
                //       //   CustomButton(
                //       //     title: buttonText,
                //       //     onTap: onButtonTap,
                //       //     color: pinkColor,
                //       //     // height: 50,
                //       //     // width: 180,
                //       //   ),
                //       // SizedBox(
                //       //   height: 20,
                //       // ),
                //       CustomButton(
                //         title: "Close",
                //         onTap: () => Navigator.of(context).pop(),
                //         color: dimGray,
                //         // height: 50,
                //         // width: 100,
                //       ),
                //     ],
                //   ),
                // )
                // else
                Align(
                  alignment: Alignment.centerRight,
                  child: CustomButton(
                    title: "Close",
                    onTap: () => Navigator.of(context).pop(),
                    color: dimGray,
                    height: 40,
                    width: 100,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
