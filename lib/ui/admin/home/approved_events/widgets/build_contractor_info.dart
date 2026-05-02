import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

import '../../../../../storage/get_storage.dart';
import '../../../../onboarding_contractor/controller/onboarding_controller.dart';
// import '../../../../storage/get_storage.dart' as app_storage;
import '../../../contractors/contractors_controlller.dart';
import '../../../widget/edit_contractor_dialog.dart';
import '../../helper/contractor_compliance_helper.dart';
import '../controller/admin_approved_event_and_positions_controller.dart';
import '../helpers/contact_info_popup_helper.dart';
import '../helpers/sms_consent_helper.dart';
// import 'package:showphaze/utils/sms_consent_helper.dart'; // Import the helper

Widget buildContractorInfo(BuildContext context, dynamic contractor,
    {bool isFlagged = false,
    bool isRestricted = false,
    bool isAssignedText = false,
    String? eventId,
    bool isFreelanceEC = false}) {
  if (contractor == null) {
    return const CustomText(
      text: "N/A",
      textColor: Colors.grey,
      textSize: 10,
      underline: false,
    );
  }

  if (contractor is String) {
    return CustomText(
      text: (isAssignedText ? "Assigned Contractor: " : "") +
          (contractor.isEmpty ? "N/A" : contractor),
      textColor: Colors.grey,
      textSize: 10,
      underline: false,
    );
  }
  // debugPrint('Building contractor info for: ${contractor}');

  // Determine message icon color based on conditions (only for Freelance EC)
  Color? messageIconColor =
      !isFreelanceEC ? SmsConsentHelper.getMessageIconColor(contractor) : null;

  // Extract contractor data based on isFreelanceEC
  String? contractorEmail;
  String? contractorMobile;
  String? contractorFirstName;
  String? contractorLastName;
  String? contractorMiddleName;
  String? contractorPreferredName;
  String? contractorPreferredname;

  if (isFreelanceEC) {
    // For freelance EC, use position's direct properties
    contractorEmail = contractor?.userRole == "thirdPartyContractor"
        ? contractor?.outSourceEmail ?? contractor?.email
        : contractor?.email;
    contractorMobile = contractor?.userRole == "thirdPartyContractor"
        ? contractor?.outSourceMobile ?? contractor?.mobile
        : contractor?.mobile;
    contractorPreferredName = contractor?.userRole == "thirdPartyContractor"
        ? contractor?.outSourcePreferredName ?? contractor?.preferredName
        : contractor?.preferredName;
    contractorPreferredname = contractor?.userRole == "thirdPartyContractor"
        ? contractor?.outSourcePreferredname ?? contractor?.preferredname
        : contractor?.preferredname;

    // Parse contractorName to get first/last names if needed
    if (contractor?.contractorName != null) {
      final displayName = contractor?.userRole == "thirdPartyContractor"
          ? (contractor?.outSourceContractorName ??
              contractor?.contractorName ??
              "Not Assigned")
          : (contractor?.preferredName != null &&
                  contractor.preferredName!.isNotEmpty)
              ? contractor.preferredName!
              : contractor?.contractorName!;

      final nameParts = displayName.split(' ');
      contractorFirstName = nameParts.isNotEmpty ? nameParts.first : null;
      contractorLastName = nameParts.length > 1 ? nameParts.last : null;
    }
  } else {
    // For non-freelance, use assignedContractor object properties
    contractorFirstName = contractor?.firstName;
    contractorLastName = contractor?.lastName;
    contractorMiddleName = contractor?.middleName;
    contractorPreferredName = contractor?.preferredName;
    contractorPreferredname = contractor?.preferredname;
    contractorEmail = contractor?.email;
    contractorMobile = contractor?.mobile;
  }

  // Check if contractor has valid name data
  bool hasValidName = (contractorPreferredName?.isNotEmpty ?? false) ||
      (isFreelanceEC && contractorFirstName != null) ||
      (contractorFirstName != null && contractorLastName != null);

  // If no valid name, return grey N/A without popup
  if (!hasValidName) {
    return const CustomText(
      text: "N/A",
      textColor: Colors.grey,
      textSize: 10,
      underline: false,
    );
  }

  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Expanded(
        child: InkWell(
          // onTapDown: (TapDownDetails details) {
          //   final RenderBox overlay =
          //       Overlay.of(context).context.findRenderObject() as RenderBox;

          //   showMenu(
          //     color: blackColor,
          //     position: RelativeRect.fromRect(
          //       details.globalPosition & const Size(20, 20),
          //       Offset.zero & overlay.size,
          //     ),
          //     context: context,
          //     items: [
          //       PopupMenuItem(
          //         child: Container(
          //           width: 250,
          //           padding: const EdgeInsets.all(12),
          //           decoration: BoxDecoration(
          //             color: blackColor,
          //             borderRadius: BorderRadius.circular(8),
          //             border: Border.all(color: pinkColor, width: 1),
          //           ),
          //           child: Column(
          //             crossAxisAlignment: CrossAxisAlignment.start,
          //             mainAxisSize: MainAxisSize.min,
          //             children: [
          //               Row(
          //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //                 children: [
          //                   const CustomText(
          //                     text: "Contact Info",
          //                     textColor: whiteColor,
          //                     textSize: 14,
          //                     fontWeight: FontWeight.bold,
          //                   ),
          //                   Row(
          //                     mainAxisSize: MainAxisSize.min,
          //                     children: [
          //                       // Edit Icon
          //                       if (!isFreelanceEC &&
          //                           Get.find<Storage>()
          //                                   .restoreUserData()
          //                                   .userRole !=
          //                               "coordinator")
          //                         InkWell(
          //                           onTap: () async {
          //                             Navigator.of(context).pop();

          //                             final submittedContractorsController =
          //                                 Get.put(SubmitContractors());
          //                             final onboardingController =
          //                                 Get.put(OnboardingController());

          //                             await submittedContractorsController
          //                                 .hitGetContractorsById(
          //                                     Id: contractor.id);

          //                             EditContractorDialog.show(
          //                               context: context,
          //                               userModel:
          //                                   submittedContractorsController
          //                                       .getAllContractorsModel.value,
          //                               submittedContractorsController:
          //                                   submittedContractorsController,
          //                               onboardingController:
          //                                   onboardingController,
          //                               onUpdateSuccess: () async {
          //                                 submittedContractorsController
          //                                     .hitGetAllContractorsApi();
          //                                 await Get.find<
          //                                         AdminApprovedEventAndPositionsController>()
          //                                     .fetchSessionPositions(
          //                                         eventIds: eventId ?? '');
          //                               },
          //                             );
          //                           },
          //                           child: Container(
          //                             padding: const EdgeInsets.all(6),
          //                             child: const Icon(
          //                               Icons.edit,
          //                               color: pinkColor,
          //                               size: 20,
          //                             ),
          //                           ),
          //                         ),
          //                       // Message Icon (only for Freelance EC)
          //                       if (messageIconColor != null)
          //                         InkWell(
          //                           onTap: () {
          //                             Navigator.of(context).pop();
          //                             if (CustomWidgets.getDisplayEmail(
          //                                     contractorEmail)
          //                                 .isEmpty) {
          //                               SmsConsentHelper.showEmailNotDialog(
          //                                   context);
          //                             } else {
          //                               SmsConsentHelper.handleMessageIconTap(
          //                                 context,
          //                                 contractor,
          //                                 messageIconColor,
          //                                 eventId: eventId,
          //                               );
          //                             }
          //                           },
          //                           child: Container(
          //                             padding: const EdgeInsets.all(6),
          //                             child: Icon(
          //                               Icons.message,
          //                               color: messageIconColor,
          //                               size: 20,
          //                             ),
          //                           ),
          //                         ),
          //                     ],
          //                   ),
          //                 ],
          //               ),
          //               Container(
          //                 height: 1,
          //                 color: whiteColor,
          //                 margin: const EdgeInsets.symmetric(vertical: 8),
          //               ),
          //               const SizedBox(height: 8),
          //               RichText(
          //                 text: TextSpan(
          //                   children: [
          //                     const TextSpan(
          //                       text: "Name : ",
          //                       style: TextStyle(
          //                         color: pinkColor,
          //                         fontSize: 15,
          //                         fontWeight: FontWeight.w500,
          //                       ),
          //                     ),
          //                     TextSpan(
          //                       text: (contractorFirstName != null &&
          //                               contractorLastName != null)
          //                           ? "$contractorFirstName${contractorMiddleName != null ? ' $contractorMiddleName' : ''} $contractorLastName"
          //                           : "N/A",
          //                       style: const TextStyle(
          //                         color: whiteColor,
          //                         fontSize: 15,
          //                         fontWeight: FontWeight.w300,
          //                       ),
          //                     ),
          //                   ],
          //                 ),
          //               ),
          //               const SizedBox(height: 8),
          //               if (!isFreelanceEC)
          //                 RichText(
          //                   text: TextSpan(
          //                     children: [
          //                       const TextSpan(
          //                         text: "HR Approved : ",
          //                         style: TextStyle(
          //                           color: pinkColor,
          //                           fontSize: 15,
          //                           fontWeight: FontWeight.w500,
          //                         ),
          //                       ),
          //                       TextSpan(
          //                         text: contractor.isGustoApproved == true
          //                             ? "Approved"
          //                             : "N/A",
          //                         style: TextStyle(
          //                           color: contractor.isGustoApproved == true
          //                               ? greenColor
          //                               : redColor,
          //                           fontSize: 15,
          //                           fontWeight: FontWeight.w300,
          //                         ),
          //                       ),
          //                     ],
          //                   ),
          //                 ),
          //               if (!isFreelanceEC) const SizedBox(height: 8),
          //               RichText(
          //                 text: TextSpan(
          //                   children: [
          //                     const TextSpan(
          //                       text: "Contractor Type : ",
          //                       style: TextStyle(
          //                         color: pinkColor,
          //                         fontSize: 15,
          //                         fontWeight: FontWeight.w500,
          //                       ),
          //                     ),
          //                     TextSpan(
          //                       text: isFreelanceEC
          //                           ? (contractor.outSourceContractorType ??
          //                               contractor.contractorType ??
          //                               "N/A")
          //                           : (contractor.contractorType ?? "N/A"),
          //                       style: const TextStyle(
          //                         color: whiteColor,
          //                         fontSize: 15,
          //                         fontWeight: FontWeight.w300,
          //                       ),
          //                     ),
          //                   ],
          //                 ),
          //               ),
          //               const SizedBox(height: 8),
          //               RichText(
          //                 text: TextSpan(
          //                   children: [
          //                     const TextSpan(
          //                       text: "Email : ",
          //                       style: TextStyle(
          //                         color: pinkColor,
          //                         fontSize: 15,
          //                         fontWeight: FontWeight.w500,
          //                       ),
          //                     ),
          //                     TextSpan(
          //                       text: CustomWidgets.getDisplayEmail(
          //                                   contractorEmail)
          //                               .isEmpty
          //                           ? "⚠ Missing Information"
          //                           : contractorEmail!,
          //                       style: TextStyle(
          //                         color: CustomWidgets.getDisplayEmail(
          //                                     contractorEmail)
          //                                 .isEmpty
          //                             ? orangeColor
          //                             : whiteColor,
          //                         fontSize: 15,
          //                         fontWeight: FontWeight.w300,
          //                       ),
          //                     ),
          //                   ],
          //                 ),
          //               ),
          //               const SizedBox(height: 8),
          //               RichText(
          //                 text: TextSpan(
          //                   children: [
          //                     const TextSpan(
          //                       text: "Mobile : ",
          //                       style: TextStyle(
          //                         color: pinkColor,
          //                         fontSize: 15,
          //                         fontWeight: FontWeight.w500,
          //                       ),
          //                     ),
          //                     TextSpan(
          //                       text: (contractorMobile?.isEmpty ?? true)
          //                           ? "⚠ Missing Information"
          //                           : CustomWidgets.formatMobileNumber(
          //                               contractorMobile!),
          //                       style: TextStyle(
          //                         color: (contractorMobile?.isEmpty ?? true)
          //                             ? orangeColor
          //                             : whiteColor,
          //                         fontSize: 15,
          //                         fontWeight: FontWeight.w300,
          //                       ),
          //                     ),
          //                   ],
          //                 ),
          //               ),
          //               if (contractor.flaggedRemark?.isNotEmpty ?? false)
          //                 const SizedBox(height: 8),
          //               if (contractor.flaggedRemark?.isNotEmpty ?? false)
          //                 RichText(
          //                   text: TextSpan(
          //                     children: [
          //                       const TextSpan(
          //                         text: "Flagged Remark : ",
          //                         style: TextStyle(
          //                           color: pinkColor,
          //                           fontSize: 15,
          //                           fontWeight: FontWeight.w500,
          //                         ),
          //                       ),
          //                       TextSpan(
          //                         text: contractor.flaggedRemark!,
          //                         style: const TextStyle(
          //                           color: whiteColor,
          //                           fontSize: 15,
          //                           fontWeight: FontWeight.w300,
          //                         ),
          //                       ),
          //                     ],
          //                   ),
          //                 ),
          //               if (contractor.restrictedRemark?.isNotEmpty ?? false)
          //                 const SizedBox(height: 8),
          //               if (contractor.restrictedRemark?.isNotEmpty ?? false)
          //                 RichText(
          //                   text: TextSpan(
          //                     children: [
          //                       const TextSpan(
          //                         text: "Restricted Remark : ",
          //                         style: TextStyle(
          //                           color: pinkColor,
          //                           fontSize: 15,
          //                           fontWeight: FontWeight.w500,
          //                         ),
          //                       ),
          //                       TextSpan(
          //                         text: contractor.restrictedRemark,
          //                         style: const TextStyle(
          //                           color: whiteColor,
          //                           fontSize: 15,
          //                           fontWeight: FontWeight.w300,
          //                         ),
          //                       ),
          //                     ],
          //                   ),
          //                 ),
          //             ],
          //           ),
          //         ),
          //       ),
          //     ],
          //   );
          // },
          onTapDown: (TapDownDetails details) {
            ContactInfoPopup.show(
              context: context,
              details: details,
              firstName: contractorFirstName,
              lastName: contractorLastName,
              middleName: contractorMiddleName,
              preferredName: contractorPreferredname ?? contractorPreferredName,
              email: contractorEmail,
              mobile: contractorMobile,
              contractorType: isFreelanceEC
                  ? (contractor?.outSourceContractorType ??
                      contractor?.contractorType)
                  : contractor?.contractorType,
              isApproved: contractor?.isApproved,
              isADPCompleted: contractor?.isADPCompleted,
              isActive: contractor?.isActive,
              isGustoApproved:
                  !isFreelanceEC ? contractor?.isGustoApproved : null,
              isContractorFlagged: contractor?.isContractorFlagged,
              isContractorRestricted: contractor?.isContractorRestricted,
              flaggedRemark: contractor?.flaggedRemark,
              restrictedRemark: contractor?.restrictedRemark,
              showHrApproved: !isFreelanceEC,
              contractorShowId: contractor?.profileId,
              workBookId: contractor?.workBookId,
              showContractorShowId: true,
              contractorId:
                  isFreelanceEC ? contractor?.sId : contractor?.id?.toString(),
              isFreelanceEC: isFreelanceEC,
              onRemarkUpdated: () async {
                // Refresh the session positions to get updated remarks
                await Get.find<AdminApprovedEventAndPositionsController>()
                    .fetchSessionPositions(eventIds: eventId ?? '');
              },
              headerActions: [
                if (!isFreelanceEC)
                  InkWell(
                    onTap: () async {
                      Navigator.of(context).pop();
                      final submittedContractorsController =
                          Get.put(SubmitContractors());
                      final onboardingController =
                          Get.put(OnboardingController());
                      await submittedContractorsController
                          .hitGetContractorsById(Id: contractor?.id);
                      EditContractorDialog.show(
                        context: context,
                        userModel: submittedContractorsController
                            .getAllContractorsModel.value,
                        submittedContractorsController:
                            submittedContractorsController,
                        onboardingController: onboardingController,
                        onUpdateSuccess: () async {
                          submittedContractorsController
                              .hitGetAllContractorsApi();
                          await Get.find<
                                  AdminApprovedEventAndPositionsController>()
                              .fetchSessionPositions(eventIds: eventId ?? '');
                        },
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      child: const Icon(Icons.edit, color: pinkColor, size: 20),
                    ),
                  ),
                if (messageIconColor != null)
                  InkWell(
                    onTap: () {
                      Navigator.of(context).pop();
                      if (CustomWidgets.getDisplayEmail(contractorEmail)
                          .isEmpty) {
                        SmsConsentHelper.showEmailNotDialog(context);
                      } else {
                        SmsConsentHelper.handleMessageIconTap(
                          context,
                          contractor,
                          messageIconColor,
                          eventId: eventId,
                        );
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      child: Icon(Icons.message,
                          color: messageIconColor, size: 20),
                    ),
                  ),
              ],
            );
          },
          child: CustomText(
            text: (contractorPreferredName?.isNotEmpty ?? false)
                ? (isAssignedText ? "Assigned Contractor: " : "") +
                    contractorPreferredName! +
                    (!isFreelanceEC &&
                            contractor?.abbreviatedCityName != null &&
                            contractor?.abbreviatedStateName != null
                        ? ', ${CustomWidgets.twoLetters(contractor?.abbreviatedCityName)}, ${CustomWidgets.twoLetters(contractor?.abbreviatedStateName)}'
                        : '')
                : (isAssignedText ? "Assigned Contractor: " : "") +
                    (contractorFirstName != null && contractorLastName != null
                        ? "$contractorFirstName $contractorLastName${!isFreelanceEC && (contractor?.abbreviatedCityName != null && contractor?.abbreviatedCityName != '') && (contractor?.abbreviatedStateName != null && contractor?.abbreviatedStateName != '') ? ', ${CustomWidgets.twoLetters(contractor?.abbreviatedCityName)}, ${CustomWidgets.twoLetters(contractor?.abbreviatedStateName)}' : ''}"
                        : "N/A"),
            // textColor: isFlagged
            //     ? flaggedColor
            //     : isMissingInfo
            //         ? greenColor
            //         : whiteColor,
            textColor: isRestricted
                ? restrictedColor
                : isFlagged
                    ? flaggedColor
                    : !ContractorComplianceHelper.isContractorCompliant(contractor)
                        ? complianceYellow
                        : (contractorMobile?.isEmpty ?? true)
                            ? blueColor
                            : (CustomWidgets.getDisplayEmail(contractorEmail)
                                    .isEmpty)
                                ? greenColor
                                : whiteColor,
            textSize: 10,
            overflow: TextOverflow.ellipsis,
            maxlines: 1,
            underline: true,
          ),
        ),
      ),
    ],
  );
}
