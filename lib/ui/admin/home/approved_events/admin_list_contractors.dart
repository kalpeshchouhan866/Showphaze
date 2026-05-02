// import 'package:dropdown_button2/dropdown_button2.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:showphaze/network/client/api_url.dart';
// import 'package:showphaze/network/client/dio_client.dart';
// import 'package:showphaze/network/model/admin_model/assigned_contractors.dart';
// import 'package:showphaze/network/model/new_request_detail_model.dart';
// import 'package:showphaze/network/model/sow_detail_model.dart';
// import 'package:showphaze/network/model/user_model.dart';
// import 'package:showphaze/routes/Routes.dart';
// import 'package:showphaze/storage/get_storage.dart';
// import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_and_positions_controller.dart';
// import 'package:showphaze/ui/admin/home/approved_events/widgets/po_time_sheet_status_dropdown.dart';
// import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
// import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
// import 'package:showphaze/ui/admin/onboarding_links/controller/onboarding_links_controller.dart';
// import 'package:showphaze/widgets/colors.dart';
// import 'package:showphaze/widgets/common_toolbar.dart';
// import 'package:showphaze/widgets/custom_background_container.dart';
// import 'package:showphaze/widgets/custom_button.dart';
// import 'package:showphaze/widgets/custom_storke_btn.dart';
// import 'package:showphaze/widgets/custom_text.dart';
// import 'package:showphaze/widgets/custom_widgets.dart';
// import 'package:sizer/sizer.dart';
// import 'dart:math' as math;

// import 'package:url_launcher/url_launcher.dart';

// import 'helpers/contact_info_popup_helper.dart';
// import 'helpers/sms_consent_helper.dart';

// class AdminContractosListScreen extends StatefulWidget {
//   const AdminContractosListScreen({super.key});

//   @override
//   State<AdminContractosListScreen> createState() =>
//       _AdminContractosListScreenState();
// }

// class _AdminContractosListScreenState extends State<AdminContractosListScreen> {
//   final buildYourEventController = Get.put(BuildYourEventController());
//   final onboardingController = Get.put(OnboardingController());
//   final OnboardingLinksController onboardingLinksController =
//       Get.put(OnboardingLinksController());
//   Map<String, dynamic> arguments = Get.arguments;
//   String? startDate;
//   String? endDates;
//   String? id;
//   String? eventId;
//   bool? isFromEventTab;
//   // List<Contractor> contractors = [];
//   AdminApprovedEventAndPositionsController approvedEventAndPositionsController =
//       Get.put(AdminApprovedEventAndPositionsController());

//   List<bool> expandedList = [];

//   String? selectedItem;
//   final List<String> options = ['w2', '1099', 'V.C.'];
//   bool sendOnboardingLink = false;
//   final UserModel userModel =
//       Get.find<Storage>().restoreUserData() ?? UserModel();

//   @override
//   void initState() {
//     super.initState();
//     // if (arguments['contractors'] != null) {
//     //   contractors = arguments['contractors'];
//     // }
//     eventId = arguments['eventId'] as String?;
//     isFromEventTab = arguments['isFromEventTab'];
//   }

//   String _formatStatus(String status) {
//     if (status.isEmpty) return status;
//     return status
//         .split('-')
//         .map((word) => word.isNotEmpty
//             ? word[0].toUpperCase() + word.substring(1).toLowerCase()
//             : word)
//         .join(' ');
//   }

//   @override
//   void dispose() {
//     // Remove the clear() call - the list will be garbage collected automatically
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Obx(() {
//       List<Contractor> contractors = approvedEventAndPositionsController
//               .assignedContractor.value.contractors ??
//           [];
//       EventData eventData = Get.find<AdminApprovedEventAndPositionsController>()
//               .newRequestDetailModel
//               .value
//               .eventData ??
//           EventData();

//       // Adjust expandedList size if contractors list changes
//       if (expandedList.length != contractors.length) {
//         expandedList = List.filled(contractors.length, false, growable: true);
//       }

//       return Scaffold(
//         backgroundColor: Colors.transparent,
//         appBar: CustomWidgets.noAppBar(),
//         body: CustomBackgroundContainer(
//           child: SingleChildScrollView(
//             child: Padding(
//               padding: EdgeInsets.symmetric(
//                 horizontal: 3.w,
//                 vertical: 2.h,
//               ),
//               child: Column(
//                 children: [
//                   CommonToolBar(),
//                   SizedBox(height: 2.h),
//                   Row(
//                     mainAxisAlignment: eventData.chatId != null
//                         ? MainAxisAlignment.spaceBetween
//                         : MainAxisAlignment.center,
//                     children: [
//                       const CustomText(
//                         text: "List of Contractors",
//                         textColor: whiteColor,
//                       ),
//                       if (eventData.chatId != null)
//                         InkWell(
//                           onTap: () {
//                             Get.toNamed(
//                               Routes.adminEventChatScreen,
//                               arguments: {"chatId": eventData.chatId},
//                             );
//                           },
//                           child: Container(
//                             padding: EdgeInsets.symmetric(
//                                 horizontal: 6, vertical: 4),
//                             decoration: BoxDecoration(
//                               color: pinkColor,
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                             child: Row(
//                               children: [
//                                 CustomText(
//                                   text: "Event Chat",
//                                   textColor: whiteColor,
//                                   textSize: 12,
//                                   // underline: true,
//                                 ),
//                                 SizedBox(width: 1.w),
//                                 Icon(Icons.arrow_outward_rounded,
//                                     color: whiteColor)
//                               ],
//                             ),
//                           ),
//                         )
//                     ],
//                   ),
//                   SizedBox(height: 2.h),
//                   ListView.builder(
//                     physics: const NeverScrollableScrollPhysics(),
//                     shrinkWrap: true,
//                     itemCount: contractors.length,
//                     itemBuilder: (context, index) {
//                       Contractor contractor = contractors[index];
//                       bool isExpanded = expandedList[index];

//                       return Container(
//                         width: double.infinity,
//                         padding: EdgeInsets.all(2.w),
//                         margin: EdgeInsets.only(bottom: 1.h),
//                         decoration: BoxDecoration(
//                           border: Border.all(color: whiteColor),
//                           borderRadius: BorderRadius.circular(5),
//                         ),
//                         child: Column(
//                           children: [
//                             Row(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 // Left side - Contractor Name and Positions
//                                 Expanded(
//                                   flex: 4,
//                                   child: Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       InkWell(
//                                         onTapDown: (TapDownDetails details) {
//                                           _showContactInfoPopup(
//                                               context, details, contractor);
//                                         },
//                                         child: CustomText(
//                                           text:
//                                               "${contractor.contractorName ?? ""}${contractor.profileId != null ? ' (${contractor.profileId})' : ''}",
//                                           textColor: contractor
//                                                       .isContractorRestricted ==
//                                                   true
//                                               ? restrictedColor
//                                               : contractor.isContractorFlagged ==
//                                                       true
//                                                   ? flaggedColor
//                                                   : whiteColor,
//                                           textSize: 12,
//                                           fontWeight: FontWeight.w600,
//                                           underline: true,
//                                           maxlines: 2,
//                                           overflow: TextOverflow.ellipsis,
//                                         ),
//                                       ),
//                                       SizedBox(height: 0.5.h),
//                                       CustomText(
//                                         text:
//                                             "${contractor.positionNames!.length} Positions",
//                                         textColor: whiteColor,
//                                         textSize: 9,
//                                       )
//                                     ],
//                                   ),
//                                 ),
//                                 SizedBox(width: 2.w),

//                                 // Right side - Status and Expand button
//                                 Expanded(
//                                   flex: 5,
//                                   child: InkWell(
//                                     onTap: () {
//                                       setState(() {
//                                         expandedList[index] =
//                                             !expandedList[index];
//                                       });
//                                     },
//                                     child: Row(
//                                       crossAxisAlignment:
//                                           CrossAxisAlignment.start,
//                                       children: [
//                                         Expanded(
//                                           child: Column(
//                                             crossAxisAlignment:
//                                                 CrossAxisAlignment.end,
//                                             mainAxisSize: MainAxisSize.min,
//                                             children: [
//                                               // Gusto Approved Row
//                                               Row(
//                                                 mainAxisAlignment:
//                                                     MainAxisAlignment.end,
//                                                 mainAxisSize: MainAxisSize.min,
//                                                 children: [
//                                                   Flexible(
//                                                     child: CustomText(
//                                                       text: "HR Approved: ",
//                                                       textColor: whiteColor
//                                                           .withAlpha(90),
//                                                       textSize: 8.1,
//                                                       maxlines: 1,
//                                                       overflow:
//                                                           TextOverflow.ellipsis,
//                                                     ),
//                                                   ),
//                                                   contractor.gustoApprovedOn !=
//                                                           null
//                                                       ? Flexible(
//                                                           child: CustomText(
//                                                             text: CustomWidgets
//                                                                     .formattedStringDateMonthDayYear(
//                                                                         contractor.gustoApprovedOn ??
//                                                                             "") ??
//                                                                 "",
//                                                             textColor:
//                                                                 whiteColor,
//                                                             textSize: 8.5,
//                                                             maxlines: 1,
//                                                             overflow:
//                                                                 TextOverflow
//                                                                     .ellipsis,
//                                                           ),
//                                                         )
//                                                       : userModel.userRole ==
//                                                                   'coordinator' ||
//                                                               (userModel.userRole ==
//                                                                       'admin' &&
//                                                                   userModel
//                                                                           .canManageGusto ==
//                                                                       false)
//                                                           ? CustomText(
//                                                               text: "N/A",
//                                                               textColor:
//                                                                   whiteColor,
//                                                               textSize: 8.5,
//                                                               maxlines: 1,
//                                                               overflow:
//                                                                   TextOverflow
//                                                                       .ellipsis,
//                                                             )
//                                                           : GestureDetector(
//                                                               onTap: () {
//                                                                 if (contractor.contractorType != null &&
//                                                                     contractor
//                                                                             .contractorType !=
//                                                                         'NA' &&
//                                                                     contractor
//                                                                             .contractorType !=
//                                                                         'TBD') {
//                                                                   hitUpdateContractorsIsApproveApi(
//                                                                       value: contractor
//                                                                           .contractorId);
//                                                                   // ShowPasswordDialog
//                                                                   //     .showConfirmTextFieldDialog(
//                                                                   //   onTap: () {
//                                                                   //     Get.back();
//                                                                   //     hitUpdateContractorsIsApproveApi(
//                                                                   //         value: contractor
//                                                                   //             .contractorId);
//                                                                   //   },
//                                                                   //   title:
//                                                                   //       'Please type "Confirm" to approve ${contractor.contractorName ?? "N/A"}',
//                                                                   // );
//                                                                 } else {
//                                                                   _showGustoApprovedDialog(
//                                                                       contractor);
//                                                                   // CustomWidgets
//                                                                   //     .errorSnackBar(
//                                                                   //         content:
//                                                                   //             'You have to assign contractor type first.');
//                                                                 }
//                                                               },
//                                                               child: Container(
//                                                                 padding: EdgeInsets
//                                                                     .symmetric(
//                                                                         horizontal:
//                                                                             4),
//                                                                 decoration:
//                                                                     BoxDecoration(
//                                                                   borderRadius:
//                                                                       BorderRadius
//                                                                           .circular(
//                                                                               4),
//                                                                   border: Border
//                                                                       .all(
//                                                                     color:
//                                                                         whiteColor,
//                                                                   ),
//                                                                 ),
//                                                                 child:
//                                                                     const CustomText(
//                                                                   text:
//                                                                       "Approve",
//                                                                   textColor:
//                                                                       pinkColor,
//                                                                   // underline: true,
//                                                                   textSize: 11,
//                                                                 ),
//                                                               ),
//                                                             )
//                                                 ],
//                                               ),
//                                               SizedBox(height: 0.3.h),

//                                               // SOW Status Row
//                                               Row(
//                                                 mainAxisAlignment:
//                                                     MainAxisAlignment.end,
//                                                 mainAxisSize: MainAxisSize.min,
//                                                 children: [
//                                                   Flexible(
//                                                     child: CustomText(
//                                                       text: "PO Link: ",
//                                                       textColor: whiteColor
//                                                           .withAlpha(90),
//                                                       textSize: 8.5,
//                                                       maxlines: 1,
//                                                       overflow:
//                                                           TextOverflow.ellipsis,
//                                                     ),
//                                                   ),
//                                                   Flexible(
//                                                     child: InkWell(
//                                                       onTap:
//                                                           contractor.poGenerated![
//                                                                       0] ==
//                                                                   true
//                                                               ? () {
//                                                                   launchUrl(Uri.parse(
//                                                                       contractor
//                                                                               .poLinks?[0] ??
//                                                                           ""));
//                                                                 }
//                                                               : null,
//                                                       child: CustomText(
//                                                         text:
//                                                             contractor.poGenerated![
//                                                                         0] ==
//                                                                     true
//                                                                 ? "View PO"
//                                                                 : "Pending",
//                                                         textColor:
//                                                             contractor.poGenerated![
//                                                                         0] ==
//                                                                     true
//                                                                 ? pinkColor
//                                                                 : whiteColor,
//                                                         underline: contractor
//                                                                     .poGenerated![
//                                                                 0] ==
//                                                             true,
//                                                         textSize: 10,
//                                                         maxlines: 1,
//                                                         overflow: TextOverflow
//                                                             .ellipsis,
//                                                       ),
//                                                     ),
//                                                   )
//                                                 ],
//                                               ),
//                                               SizedBox(height: 0.3.h),
//                                               // Row(
//                                               //   mainAxisAlignment:
//                                               //       MainAxisAlignment.end,
//                                               //   mainAxisSize: MainAxisSize.min,
//                                               //   children: [
//                                               //     Flexible(
//                                               //       child: CustomText(
//                                               //         text: "SOW Status: ",
//                                               //         textColor: whiteColor
//                                               //             .withAlpha(90),
//                                               //         textSize: 8.5,
//                                               //         maxlines: 1,
//                                               //         overflow:
//                                               //             TextOverflow.ellipsis,
//                                               //       ),
//                                               //     ),
//                                               //     Flexible(
//                                               //       child: CustomText(
//                                               //         text:
//                                               //             contractor.sowGenerated![
//                                               //                         0] ==
//                                               //                     true
//                                               //                 ? "Generated"
//                                               //                 : "Pending",
//                                               //         textColor: whiteColor,
//                                               //         textSize: 8.5,
//                                               //         maxlines: 1,
//                                               //         overflow:
//                                               //             TextOverflow.ellipsis,
//                                               //       ),
//                                               //     )
//                                               //   ],
//                                               // ),
//                                               // SizedBox(height: 0.3.h),

//                                               // SOW Link Row
//                                               Row(
//                                                 mainAxisAlignment:
//                                                     MainAxisAlignment.end,
//                                                 mainAxisSize: MainAxisSize.min,
//                                                 children: [
//                                                   Flexible(
//                                                     child: CustomText(
//                                                       text: "SOW Link: ",
//                                                       textColor: whiteColor
//                                                           .withAlpha(90),
//                                                       textSize: 8.5,
//                                                       maxlines: 1,
//                                                       overflow:
//                                                           TextOverflow.ellipsis,
//                                                     ),
//                                                   ),
//                                                   Flexible(
//                                                     child: InkWell(
//                                                       onTap:
//                                                           contractor.sowLinkSend![
//                                                                       0] ==
//                                                                   true
//                                                               ? () {
//                                                                   launchUrl(Uri.parse(
//                                                                       contractor
//                                                                               .sowLinks?[0] ??
//                                                                           ""));
//                                                                 }
//                                                               : null,
//                                                       child: CustomText(
//                                                         text:
//                                                             contractor.sowLinkSend![
//                                                                         0] ==
//                                                                     true
//                                                                 ? "View SOW"
//                                                                 : "Pending",
//                                                         textColor: contractor
//                                                                 .sowLinkSend![0]
//                                                             ? pinkColor
//                                                             : whiteColor,
//                                                         textSize: 10,
//                                                         underline: contractor
//                                                                     .sowLinkSend![
//                                                                 0] ==
//                                                             true,
//                                                         maxlines: 1,
//                                                         overflow: TextOverflow
//                                                             .ellipsis,
//                                                       ),
//                                                     ),
//                                                   )
//                                                 ],
//                                               ),
//                                             ],
//                                           ),
//                                         ),
//                                         SizedBox(width: 2.w),
//                                         Transform.rotate(
//                                           angle: isExpanded ? math.pi / 2 : 0,
//                                           child: const Icon(
//                                             Icons.arrow_forward_ios_rounded,
//                                             size: 12,
//                                             color: whiteColor,
//                                           ),
//                                         )
//                                       ],
//                                     ),
//                                   ),
//                                 )
//                               ],
//                             ),

//                             // Expanded content
//                             if (isExpanded)
//                               Container(
//                                 padding: EdgeInsets.symmetric(
//                                   horizontal: 1.w,
//                                   vertical: 1.h,
//                                 ),
//                                 color: Colors.transparent,
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Column(
//                                       crossAxisAlignment:
//                                           CrossAxisAlignment.start,
//                                       children: [
//                                         const CustomText(
//                                           text: "Position's : ",
//                                           textColor: whiteColor,
//                                           textSize: 12,
//                                         ),
//                                         SizedBox(height: 0.5.h),
//                                         ...contractor.positionNames!.map((val) {
//                                           return Padding(
//                                             padding:
//                                                 EdgeInsets.only(bottom: 0.3.h),
//                                             child: CustomText(
//                                               //       '${position['name'] ?? ""}'
//                                               // '${position['positionOrder'] != "0" ? " -${position['positionOrder']}" : ""} - ${CustomWidgets.formattedStringDates(position['startDate'] ?? '')}';
//                                               text:
//                                                   "${CustomWidgets.formattedStringDateMonthDayYear(val.startDate!)} - ${val.positionName}${val.positionOrder != 0 ? " -${val.positionOrder}" : ""}",
//                                               textColor: whiteColor,
//                                               textSize: 9,
//                                               maxlines: 2,
//                                               overflow: TextOverflow.ellipsis,
//                                             ),
//                                           );
//                                         })
//                                       ],
//                                     ),
//                                     SizedBox(height: 1.h),
//                                     Divider(
//                                       color: pinkColor,
//                                       height: 0.5.h,
//                                     ),
//                                     SizedBox(height: 1.h),

//                                     // Phone Row
//                                     Row(
//                                       crossAxisAlignment:
//                                           CrossAxisAlignment.start,
//                                       children: [
//                                         const CustomText(
//                                           text: "Phone : ",
//                                           textColor: whiteColor,
//                                           textSize: 11,
//                                         ),
//                                         Expanded(
//                                           child: CustomText(
//                                             text: CustomWidgets
//                                                 .formatMobileNumber(
//                                                     contractor.mobile ?? ""),
//                                             textColor: whiteColor,
//                                             textSize: 9,
//                                             maxlines: 1,
//                                             overflow: TextOverflow.ellipsis,
//                                           ),
//                                         )
//                                       ],
//                                     ),
//                                     SizedBox(height: 1.h),
//                                     Divider(
//                                       color: pinkColor,
//                                       height: 0.5.h,
//                                     ),
//                                     SizedBox(height: 1.h),

//                                     // Email Row
//                                     Row(
//                                       crossAxisAlignment:
//                                           CrossAxisAlignment.start,
//                                       children: [
//                                         const CustomText(
//                                           text: "Email : ",
//                                           textColor: whiteColor,
//                                           textSize: 11,
//                                         ),
//                                         Expanded(
//                                           child: CustomText(
//                                             text: CustomWidgets.getDisplayEmail(
//                                                         contractor.email)
//                                                     .isEmpty
//                                                 ? "N/A"
//                                                 : contractor.email!,
//                                             textColor: whiteColor,
//                                             textSize: 9,
//                                             maxlines: 2,
//                                             overflow: TextOverflow.ellipsis,
//                                           ),
//                                         )
//                                       ],
//                                     ),
//                                     Divider(
//                                       color: pinkColor,
//                                       height: 2.h,
//                                     ),
//                                     Row(
//                                       children: [
//                                         Expanded(
//                                           child: PoTimeSheetStatusDropdown(
//                                             positionsDetails:
//                                                 contractor.positionNames![0],
//                                             eventId: eventData.sId ?? "",
//                                             contractorId:
//                                                 contractor.contractorId,
//                                             isFromContractor: true,
//                                           ),
//                                         ),
//                                         // SizedBox(width: 1.w),
//                                         IconButton(
//                                             onPressed: () {
//                                               showPoTimeSheetStatus(contractor
//                                                       .positionNames?[0]
//                                                       .latestPODocId
//                                                       ?.poStatusTimestamps ??
//                                                   []);
//                                             },
//                                             icon: const Icon(
//                                               Icons.info_rounded,
//                                               color: whiteColor,
//                                             ))
//                                       ],
//                                     ),
//                                     // Divider(
//                                     //   color: pinkColor,
//                                     //   height: 2.h,
//                                     // ),
//                                     // SOW Link Button
//                                     // if (contractor.sowLinkSend![0] == true) ...[
//                                     //   SizedBox(height: 1.5.h),
//                                     //   Padding(
//                                     //     padding: EdgeInsets.symmetric(
//                                     //         horizontal: 10.w),
//                                     //     child: CustomStrokeBtn(
//                                     //       onTap: () {
//                                     //         launchUrl(Uri.parse(
//                                     //             contractor.sowLinks?[0] ?? ""));
//                                     //       },
//                                     //       textColor: pinkColor,
//                                     //       title: "Click to open Link",
//                                     //     ),
//                                     //   )
//                                     // ]
//                                   ],
//                                 ),
//                               ),
//                           ],
//                         ),
//                       );
//                     },
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       );
//     });
//   }

//   void _showGustoApprovedDialog(Contractor contractor) {
//     showDialog(
//         context: context,
//         builder: (context) {
//           return StatefulBuilder(builder: (context, setState) {
//             return Dialog(
//                 child: Container(
//               // margin: EdgeInsets.all(24),
//               padding: const EdgeInsets.all(12),
//               width: double.infinity,
//               decoration: BoxDecoration(
//                 color: blackColor,
//                 border: Border.all(color: pinkColor),
//                 borderRadius: BorderRadius.circular(5),
//               ),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 mainAxisAlignment: MainAxisAlignment.start,
//                 children: [
//                   CustomText(
//                     text: "HR Approve Contractor",
//                     textColor: pinkColor,
//                     textSize: 14,
//                   ),
//                   SizedBox(
//                     height: 1.h,
//                   ),
//                   CustomText(
//                     text:
//                         "Are you sure, you want to HR approve ${contractor.contractorName ?? "N/A"}?",
//                     textColor: whiteColor,
//                     textSize: 10,
//                     fontWeight: FontWeight.w400,
//                     textAlign: TextAlign.center,
//                   ),
//                   SizedBox(
//                     height: 2.h,
//                   ),
//                   CustomText(
//                     text: "Assign Contractor Type:",
//                     textSize: 10,
//                     textColor: whiteColor,
//                   ),
//                   SizedBox(
//                     height: 1.h,
//                   ),
//                   (contractor.contractorType == "thirdParty" ||
//                           contractor.contractorType == "outSource")
//                       ? Container(
//                           padding: const EdgeInsets.symmetric(
//                               vertical: 12, horizontal: 16),
//                           decoration: BoxDecoration(
//                             borderRadius: BorderRadius.circular(8),
//                             border: Border.all(color: whiteColor),
//                           ),
//                           child: Row(
//                             mainAxisSize: MainAxisSize.min,
//                             children: [
//                               CustomText(
//                                 text: contractor.contractorType == "thirdParty"
//                                     ? "Third Party"
//                                     : "Out Source",
//                                 textSize: 10,
//                                 textColor: whiteColor,
//                               ),
//                               // Only show icon for third party contractors
//                               if (contractor.contractorType ==
//                                   "thirdParty") ...[
//                                 const SizedBox(width: 8),
//                                 // Icon(
//                                 //   contractor.isOnBoarding == false
//                                 //       ? Icons.cancel // Red X icon for false
//                                 //       : Icons.check_circle, // Green checkmark for true
//                                 //   size: 16,
//                                 //   color: contractor.isOnBoarding == false ? Colors.red : Colors.green,
//                                 // ),
//                               ],
//                             ],
//                           ),
//                         )
//                       :
//                       // Show the dropdown for other contractor types
//                       Container(
//                           padding: const EdgeInsets.symmetric(vertical: 8),
//                           decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(8),
//                               border: Border.all(color: whiteColor)),
//                           child: DropdownButtonHideUnderline(
//                             child: DropdownButton2<String>(
//                               isDense: true,
//                               value: selectedItem,
//                               dropdownStyleData: DropdownStyleData(
//                                 decoration: BoxDecoration(
//                                   border: Border.all(color: whiteColor),
//                                   borderRadius: BorderRadius.circular(8),
//                                   color: Colors
//                                       .black, // Background color for dropdown
//                                 ),
//                               ),
//                               items: options.map((item) {
//                                 return DropdownMenuItem<String>(
//                                   value: item,
//                                   child: CustomText(
//                                     text: item,
//                                     textSize: 10,
//                                     textColor: whiteColor,
//                                   ),
//                                 );
//                               }).toList(),
//                               onChanged: (String? value) {
//                                 setState(() {
//                                   selectedItem = value;
//                                 });
//                                 // CustomAlertDialog.showAlertDialog(
//                                 //     onTap: () {
//                                 //       Get.back();
//                                 //     },
//                                 //     title: "Confirmation!",
//                                 //     subTitle: "Are you sure you want to assign type '$value' to '${contractor.firstName ?? "N/A"} ${contractor.lastName ?? "N/A"}'?",
//                                 //     btnText: "Ok");
//                               },
//                               hint: const Text(
//                                 "Select Contractor Type",
//                                 style: TextStyle(color: Colors.grey),
//                               ),
//                               style: const TextStyle(color: Colors.black),
//                             ),
//                           ),
//                         ),
//                   SizedBox(
//                     height: 2.h,
//                   ),
//                   Builder(builder: (context) {
//                     var linkData = onboardingLinksController.contractorTypeLinks
//                         .firstWhereOrNull((element) =>
//                             element.contractorType == selectedItem);
//                     bool hasLink = linkData?.link?.isNotEmpty ?? false;

//                     if (!onboardingController.isThirdPartyContractor.value &&
//                         contractor.contractorType != "thirdParty" &&
//                         contractor.contractorType != "outSource" &&
//                         selectedItem != null &&
//                         selectedItem != "w2") {
//                       bool showAddLinkMessage = false;
//                       bool showContactPayrollMessage = false;

//                       if (userModel.userRole == "admin") {
//                         // Admin logic
//                         if (userModel.canManageGusto == true) {
//                           if (userModel.addAdpLink == true) {
//                             showAddLinkMessage = true;
//                           } else {
//                             showContactPayrollMessage = true;
//                           }
//                         }
//                         // if canManageGusto is false -> both remain false (Show nothing)
//                       } else {
//                         // Logic for other roles (superAdmin, etc) - Default behavior
//                         showAddLinkMessage = true;
//                       }

//                       return Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           if (!hasLink) ...[
//                             if (showAddLinkMessage)
//                               Padding(
//                                 padding: const EdgeInsets.only(top: 8.0),
//                                 child: InkWell(
//                                   onTap: () {
//                                     Get.back();
//                                     Get.toNamed('/adminOnboardingLinksScreen');
//                                   },
//                                   child: RichText(
//                                     text: const TextSpan(
//                                       children: [
//                                         TextSpan(
//                                           text:
//                                               'No onboarding link is currently set up for this contractor type. ',
//                                           style: TextStyle(
//                                             color: whiteColor,
//                                             fontSize: 16,
//                                             fontFamily: 'Kanit',
//                                           ),
//                                         ),
//                                         TextSpan(
//                                           text: 'Click here',
//                                           style: TextStyle(
//                                             color: pinkColor,
//                                             fontSize: 16,
//                                             decoration:
//                                                 TextDecoration.underline,
//                                             decorationColor: pinkColor,
//                                             fontFamily: 'Kanit',
//                                           ),
//                                         ),
//                                         TextSpan(
//                                           text: ' to add.',
//                                           style: TextStyle(
//                                             color: whiteColor,
//                                             fontSize: 16,
//                                             fontFamily: 'Kanit',
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ),
//                               )
//                             else if (showContactPayrollMessage)
//                               const Padding(
//                                 padding: EdgeInsets.only(top: 8.0),
//                                 child: CustomText(
//                                   text:
//                                       "No onboarding link is currently set up for this contractor type. Please contact payroll to add/update links.",
//                                   textColor: whiteColor,
//                                   textSize: 12,
//                                 ),
//                               ),
//                           ],
//                           if (hasLink &&
//                               (userModel.userRole != "admin" ||
//                                   userModel.canManageGusto == true))
//                             Padding(
//                               padding: const EdgeInsets.only(top: 8.0),
//                               child: Row(
//                                 children: [
//                                   Checkbox(
//                                     materialTapTargetSize:
//                                         MaterialTapTargetSize.shrinkWrap,
//                                     visualDensity: VisualDensity.compact,
//                                     value: sendOnboardingLink,
//                                     activeColor: pinkColor,
//                                     side: const BorderSide(color: whiteColor),
//                                     onChanged: (bool? value) {
//                                       setState(() {
//                                         sendOnboardingLink = value ?? false;
//                                       });
//                                     },
//                                   ),
//                                   const Expanded(
//                                     child: CustomText(
//                                       text:
//                                           "Send an onboarding link to contractor",
//                                       textColor: whiteColor,
//                                       textSize: 12,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                         ],
//                       );
//                     }
//                     return const SizedBox();
//                   }),
//                   SizedBox(
//                     height: 2.h,
//                   ),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: CustomStrokeBtn(
//                             onTap: () {
//                               Get.back();
//                             },
//                             title: "Cancel",
//                             textColor: whiteColor),
//                       ),
//                       SizedBox(
//                         width: 2.w,
//                       ),
//                       Expanded(
//                           child: CustomButton(
//                               onTap: () async {
//                                 if (selectedItem != null) {
//                                   Get.back();
//                                   CustomWidgets.showLoader();
//                                   var linkData = onboardingLinksController
//                                       .contractorTypeLinks
//                                       .firstWhereOrNull((element) =>
//                                           element.contractorType ==
//                                           selectedItem);
//                                   bool hasLink =
//                                       linkData?.link?.isNotEmpty ?? false;

//                                   final response = await DioClient().patch(
//                                     "${ApiUrls.toggleContractorType}?id=${contractor.contractorId}",
//                                     {
//                                       "value": selectedItem,
//                                       "triggerEmail": selectedItem != "w2" &&
//                                           hasLink &&
//                                           sendOnboardingLink,
//                                     },
//                                   );
//                                   if (response?.data['success'] == true) {
//                                     await DioClient().put(
//                                       "${ApiUrls.toggleGustoContractor}?contractorId=${contractor.contractorId}",
//                                       {},
//                                     ).then((value) {
//                                       // Get.back();
//                                       CustomWidgets.hideLoader();
//                                       CustomWidgets.successSnackBar(
//                                         content: response?.data['message'] ??
//                                             'Contractor approved successfully',
//                                       );
//                                       Get.find<
//                                               AdminApprovedEventAndPositionsController>()
//                                           .hitGetAssignedContractorsForEventApi(
//                                               eventId,
//                                               isLoading: true);
//                                     });
//                                   } else {
//                                     CustomWidgets.hideLoader();
//                                     // Get.back();
//                                     CustomWidgets.errorSnackBar(
//                                       content: response?.data['message'] ??
//                                           'Something went wrong',
//                                     );
//                                   }
//                                   // ShowPasswordDialog
//                                   //     .showConfirmTextFieldDialog(
//                                   //   onTap: () {
//                                   //     Get.back();
//                                   //     hitUpdateContractorsIsApproveApi(
//                                   //         value: contractor.contractorId);
//                                   //   },
//                                   //   title:
//                                   //       'Please type "Confirm" to approve ${contractor.contractorName ?? "N/A"}',
//                                   // );
//                                 } else {
//                                   CustomWidgets.errorSnackBar(
//                                       content:
//                                           'Please select contractor type.');
//                                 }
//                               },
//                               color: pinkColor,
//                               title: "HR Approved"))
//                     ],
//                   )
//                 ],
//               ),
//             ));
//           });
//         }).then((val) {
//       if (mounted) {
//         setState(() {
//           selectedItem = null;
//           sendOnboardingLink = false;
//         });
//       }
//     });
//   }

//   void _showContactInfoPopup(
//       BuildContext context, TapDownDetails details, Contractor contractor) {
//     Color? messageIconColor = SmsConsentHelper.getMessageIconColor(contractor);

//     ContactInfoPopup.show(
//       context: context,
//       details: details,
//       firstName: contractor.firstName,
//       lastName: contractor.lastName,
//       middleName: contractor.middleName,
//       // preferredName: contractor.preferredName,
//       preferredName: contractor.preferredname ?? contractor.preferredName,
//       email: contractor.email,
//       mobile: contractor.mobile,
//       contractorType: contractor.contractorType,
//       isGustoApproved: contractor.isGustoApproved,
//       isContractorFlagged: contractor.isContractorFlagged,
//       isContractorRestricted: contractor.isContractorRestricted,
//       flaggedRemark: contractor.flaggedRemark,
//       restrictedRemark: contractor.restrictedRemark,
//       contractorId: contractor.contractorId,
//       contractorShowId: contractor.profileId,
//       showContractorShowId: true,
//       onRemarkUpdated: () async {
//         // Refresh the contractors list to get updated remarks
//         await Get.find<AdminApprovedEventAndPositionsController>()
//             .hitGetAssignedContractorsForEventApi(eventId, isLoading: true);
//       },
//       headerActions: [
//         if (messageIconColor != null)
//           InkWell(
//             onTap: () {
//               Navigator.of(context).pop();
//               SmsConsentHelper.handleMessageIconTap(
//                 context,
//                 contractor,
//                 messageIconColor,
//                 eventId: eventId,
//               );
//             },
//             child: Container(
//               padding: const EdgeInsets.all(6),
//               child: Icon(Icons.message, color: messageIconColor, size: 20),
//             ),
//           ),
//       ],
//     );
//   }

//   // void _showContactInfoPopup(
//   //     BuildContext context, TapDownDetails details, Contractor contractor) {
//   //   final RenderBox overlay =
//   //       Overlay.of(context).context.findRenderObject() as RenderBox;

//   //   Color? messageIconColor = SmsConsentHelper.getMessageIconColor(contractor);

//   //   showMenu(
//   //     color: blackColor,
//   //     position: RelativeRect.fromRect(
//   //       details.globalPosition & const Size(20, 20),
//   //       Offset.zero & overlay.size,
//   //     ),
//   //     context: context,
//   //     items: [
//   //       PopupMenuItem(
//   //         child: Container(
//   //           width: 60.w, // Responsive width
//   //           constraints: const BoxConstraints(
//   //             maxWidth: 300,
//   //             minWidth: 200,
//   //           ),
//   //           padding: EdgeInsets.all(3.w),
//   //           decoration: BoxDecoration(
//   //             color: blackColor,
//   //             borderRadius: BorderRadius.circular(8),
//   //             border: Border.all(color: pinkColor, width: 1),
//   //           ),
//   //           child: Column(
//   //             crossAxisAlignment: CrossAxisAlignment.start,
//   //             mainAxisSize: MainAxisSize.min,
//   //             children: [
//   //               Row(
//   //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//   //                 children: [
//   //                   const CustomText(
//   //                     text: "Contact Information",
//   //                     textColor: whiteColor,
//   //                     textSize: 14,
//   //                     fontWeight: FontWeight.bold,
//   //                   ),
//   //                   if (messageIconColor != null)
//   //                     InkWell(
//   //                       onTap: () {
//   //                         Navigator.of(context).pop(); // Close the menu first
//   //                         SmsConsentHelper.handleMessageIconTap(
//   //                           context,
//   //                           contractor,
//   //                           messageIconColor,
//   //                           eventId: eventId,
//   //                         );
//   //                       },
//   //                       child: Container(
//   //                         padding: const EdgeInsets.all(6),
//   //                         child: Icon(
//   //                           Icons.message,
//   //                           color: messageIconColor,
//   //                           size: 20,
//   //                         ),
//   //                       ),
//   //                     ),
//   //                 ],
//   //               ),
//   //               Container(
//   //                 height: 1,
//   //                 color: whiteColor,
//   //                 margin: EdgeInsets.symmetric(vertical: 1.h),
//   //               ),
//   //               SizedBox(height: 0.5.h),

//   //               // Name
//   //               _buildInfoRow(
//   //                 "Name : ",
//   //                 "${contractor.firstName ?? ""}${contractor.middleName != null ? " ${contractor.middleName}" : " "} ${contractor.lastName ?? ""}",
//   //               ),
//   //               const SizedBox(height: 8),
//   //               RichText(
//   //                 text: TextSpan(
//   //                   children: [
//   //                     const TextSpan(
//   //                       text: "HR Approved : ",
//   //                       style: TextStyle(
//   //                         color: pinkColor,
//   //                         fontSize: 15,
//   //                         fontWeight: FontWeight.w500,
//   //                       ),
//   //                     ),
//   //                     TextSpan(
//   //                       text: contractor.isGustoApproved == true
//   //                           ? "Approved"
//   //                           : "N/A",
//   //                       style: TextStyle(
//   //                         color: whiteColor,
//   //                         fontSize: 15,
//   //                         fontWeight: FontWeight.w300,
//   //                       ),
//   //                     ),
//   //                   ],
//   //                 ),
//   //               ),
//   //               const SizedBox(height: 8),
//   //               RichText(
//   //                 text: TextSpan(
//   //                   children: [
//   //                     const TextSpan(
//   //                       text: "Contractor Type : ",
//   //                       style: TextStyle(
//   //                         color: pinkColor,
//   //                         fontSize: 15,
//   //                         fontWeight: FontWeight.w500,
//   //                       ),
//   //                     ),
//   //                     TextSpan(
//   //                       text: contractor.contractorType ?? "N/A",
//   //                       style: const TextStyle(
//   //                         color: whiteColor,
//   //                         fontSize: 15,
//   //                         fontWeight: FontWeight.w300,
//   //                       ),
//   //                     ),
//   //                   ],
//   //                 ),
//   //               ),
//   //               const SizedBox(height: 8),
//   //               // Email
//   //               RichText(
//   //                 text: TextSpan(
//   //                   children: [
//   //                     const TextSpan(
//   //                       text: "Email : ",
//   //                       style: TextStyle(
//   //                         color: pinkColor,
//   //                         fontSize: 15,
//   //                         fontWeight: FontWeight.w500,
//   //                       ),
//   //                     ),
//   //                     TextSpan(
//   //                       text: CustomWidgets.getDisplayEmail(contractor.email)
//   //                               .isEmpty
//   //                           ? "⚠ Missing Information"
//   //                           : contractor.email!,
//   //                       style: TextStyle(
//   //                         color:
//   //                             CustomWidgets.getDisplayEmail(contractor.email!)
//   //                                     .isEmpty
//   //                                 ? orangeColor
//   //                                 : whiteColor,
//   //                         fontSize: 15,
//   //                         fontWeight: FontWeight.w300,
//   //                       ),
//   //                     ),
//   //                   ],
//   //                 ),
//   //               ),
//   //               const SizedBox(height: 8),
//   //               // Mobile
//   //               RichText(
//   //                 text: TextSpan(
//   //                   children: [
//   //                     const TextSpan(
//   //                       text: "Mobile : ",
//   //                       style: TextStyle(
//   //                         color: pinkColor,
//   //                         fontSize: 15,
//   //                         fontWeight: FontWeight.w500,
//   //                       ),
//   //                     ),
//   //                     TextSpan(
//   //                       text: contractor.mobile == null ||
//   //                               contractor.mobile!.isEmpty
//   //                           ? "⚠ Missing Information"
//   //                           : CustomWidgets.formatMobileNumber(
//   //                               contractor.mobile!),
//   //                       style: TextStyle(
//   //                         color: (contractor.mobile == null ||
//   //                                 contractor.mobile!.isEmpty)
//   //                             ? orangeColor
//   //                             : whiteColor,
//   //                         fontSize: 15,
//   //                         fontWeight: FontWeight.w300,
//   //                       ),
//   //                     ),
//   //                   ],
//   //                 ),
//   //               ),
//   //               if (contractor.isContractorRestricted == true ||
//   //                   contractor.isContractorFlagged == true)
//   //                 const SizedBox(height: 8),
//   //               if (contractor.isContractorRestricted == true ||
//   //                   contractor.isContractorFlagged == true)
//   //                 RichText(
//   //                   text: TextSpan(
//   //                     children: [
//   //                       TextSpan(
//   //                         text: contractor.isContractorRestricted == true
//   //                             ? "Restricted Remark : "
//   //                             : "Flagged Remark : ",
//   //                         style: const TextStyle(
//   //                           color: pinkColor,
//   //                           fontSize: 15,
//   //                           fontWeight: FontWeight.w500,
//   //                         ),
//   //                       ),
//   //                       TextSpan(
//   //                         text: (contractor.flaggedRemark != null &&
//   //                                 contractor.flaggedRemark!.isNotEmpty)
//   //                             ? contractor.flaggedRemark
//   //                             : contractor.restrictedRemark,
//   //                         style: const TextStyle(
//   //                           color: whiteColor,
//   //                           fontSize: 15,
//   //                           fontWeight: FontWeight.w300,
//   //                         ),
//   //                       ),
//   //                     ],
//   //                   ),
//   //                 ),
//   //             ],
//   //           ),
//   //         ),
//   //       ),
//   //     ],
//   //   );
//   // }

//   Widget _buildInfoRow(String label, String value) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: const TextStyle(
//             color: pinkColor,
//             fontSize: 15,
//             fontWeight: FontWeight.w500,
//           ),
//         ),
//         Expanded(
//           child: Text(
//             value,
//             style: const TextStyle(
//               color: whiteColor,
//               fontSize: 15,
//               fontWeight: FontWeight.w300,
//             ),
//             maxLines: 3,
//             overflow: TextOverflow.ellipsis,
//           ),
//         ),
//       ],
//     );
//   }

//   void showPoTimeSheetStatus(List<PoStatusTimestamp> poStatusTimestamp) {
//     // final submittedEventsController = Get.put(SubmittedEventsController());

//     // Filter and sort the list: only include items with status != null, sorted by updatedAt descending (most recent first)
//     List<PoStatusTimestamp> validStatuses =
//         poStatusTimestamp.where((e) => e.status != null).toList()
//           ..sort((a, b) {
//             DateTime? dateA =
//                 a.updatedAt != null ? DateTime.tryParse(a.updatedAt!) : null;
//             DateTime? dateB =
//                 b.updatedAt != null ? DateTime.tryParse(b.updatedAt!) : null;
//             if (dateA == null && dateB == null) return 0;
//             if (dateA == null) return 1;
//             if (dateB == null) return -1;
//             return dateB.compareTo(dateA);
//           });

//     showDialog(
//         context: Get.context!,
//         builder: (context) {
//           return Dialog(
//             // insetPadding: EdgeInsets.zero,
//             child: Container(
//               // margin: EdgeInsets.all(24),
//               padding: const EdgeInsets.all(12),
//               width: double.infinity,
//               decoration: BoxDecoration(
//                 color: blackColor,
//                 border: Border.all(color: pinkColor),
//                 borderRadius: BorderRadius.circular(5),
//               ),
//               child: SingleChildScrollView(
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     if (validStatuses.isEmpty)
//                       const CustomText(
//                         text: "No status updates available.",
//                         textColor: whiteColor,
//                         textSize: 12,
//                       )
//                     else
//                       for (var i = 0; i < validStatuses.length; i++)
//                         Column(
//                           children: [
//                             Row(
//                               children: [
//                                 const CustomText(
//                                   text: "Status: ",
//                                   textColor: pinkColor,
//                                   textSize: 10,
//                                 ),
//                                 // SizedBox(
//                                 //   width: 2.w,
//                                 // ),
//                                 Expanded(
//                                   child: CustomText(
//                                     text: _formatStatus(
//                                         validStatuses[i].status ?? ""),
//                                     textColor: whiteColor,
//                                     textSize: 10,
//                                   ),
//                                 )
//                               ],
//                             ),
//                             Row(
//                               children: [
//                                 const CustomText(
//                                   text: "At: ",
//                                   textColor: pinkColor,
//                                   textSize: 10,
//                                 ),
//                                 SizedBox(
//                                   width: 2.w,
//                                 ),
//                                 Expanded(
//                                   child: CustomText(
//                                     text: CustomWidgets
//                                             .formattedStringDateAndTime(
//                                                 validStatuses[i].updatedAt ??
//                                                     "",
//                                                 false) ??
//                                         "",
//                                     textColor: whiteColor,
//                                     textSize: 10,
//                                   ),
//                                 )
//                               ],
//                             ),
//                             if (i != validStatuses.length - 1)
//                               Divider(
//                                 color: pinkColor,
//                                 height: 2.h,
//                               ),
//                           ],
//                         )
//                   ],
//                 ),
//               ),
//             ),
//           );
//         });
//   }

//   hitUpdateContractorsIsApproveApi({value}) async {
//     CustomWidgets.showLoader();
//     await DioClient().patch(
//       "${ApiUrls.approveContractor}/$value",
//       {},
//     ).then((value) {
//       Get.back();
//       Get.find<AdminApprovedEventAndPositionsController>()
//           .hitGetAssignedContractorsForEventApi(eventId);
//       // submittedContractorsController.hitGetContractorsById(Id: id);
//     });
//   }
// }
