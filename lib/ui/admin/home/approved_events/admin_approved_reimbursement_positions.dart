// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:showphaze/network/model/new_request_detail_model.dart';
// import 'package:showphaze/network/model/new_request_details_position_list.dart';
// import 'package:showphaze/routes/Routes.dart';
// import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_and_positions_controller.dart';
// import 'package:showphaze/ui/admin/home/approved_events/controller/admin_sow_and_po_controller.dart';
// import 'package:showphaze/widgets/colors.dart';
// import 'package:showphaze/widgets/common_toolbar.dart';
// import 'package:showphaze/widgets/custom_background_container.dart';
// import 'package:showphaze/widgets/custom_button.dart';
// import 'package:showphaze/widgets/custom_text.dart';
// import 'package:showphaze/widgets/custom_widgets.dart';
// import 'package:sizer/sizer.dart';
// import 'dart:math' as math;

// class AdminreimbursementPositionsScreen extends StatefulWidget {
//   const AdminreimbursementPositionsScreen({super.key});

//   @override
//   State<AdminreimbursementPositionsScreen> createState() =>
//       _AdminreimbursementPositionsScreenState();
// }

// class _AdminreimbursementPositionsScreenState
//     extends State<AdminreimbursementPositionsScreen> {
//   AdminSowAndPoController adminSowAndPoController =
//       Get.put(AdminSowAndPoController());

//   // final submittedEventsController = Get.put(SubmittedEventsController());
//   NewRequestDetailModel event = NewRequestDetailModel();

//   Map<String, dynamic> arguments = Get.arguments;
//   String? startDate;
//   String? endDates;
//   String? id;
//   String? eventId;
//   List<bool> expandedList = [];
//   @override
//   void initState() {
//     super.initState();
//     startDate = arguments['startDate'] as String?;
//     endDates = arguments['endDate'] as String?;
//     id = arguments['id'] as String?;
//     eventId = arguments['eventId'] as String?;
//     // WidgetsBinding.instance.addPostFrameCallback((_) {});
//     // submittedEventsController.hitGetActionRequiredDetailApi(eventId ?? '');
//     // submittedEventsController.sessionId.value = id!;
//     // submittedEventsController.hitGetSpecificEventApi();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Obx(() {
//       EventData eventData = Get.find<AdminApprovedEventAndPositionsController>()
//               .newRequestDetailModel
//               .value
//               .eventData ??
//           EventData();
//       SessionData sessionData =
//           Get.find<AdminApprovedEventAndPositionsController>()
//                   .newRequestDetailModel
//                   .value
//                   .sessionData
//                   ?.where((element) => element.sId == id)
//                   .first ??
//               SessionData();
//       List<PositionsDetails> positionsDetailsList =
//           Get.find<AdminApprovedEventAndPositionsController>()
//                   .sessionPositions[id] ??
//               [];
//       List<PositionsDetails> filteredPositionsList =
//           positionsDetailsList.where((positionsDetail) {
//         return positionsDetail.reImbursement != null &&
//             positionsDetail.reImbursement!.isNotEmpty;
//       }).toList();
//       List<ReImbursement> reImbursement = [];

// // Populate the reImbursement list safely
//       for (var positionsDetail in positionsDetailsList) {
//         if (positionsDetail.reImbursement != null) {
//           reImbursement.addAll(positionsDetail.reImbursement!);
//         }
//       }

//       if (expandedList.isEmpty) {
//         expandedList = List<bool>.generate(
//             filteredPositionsList.length, (index) => index == 0);
//       }
//       return Scaffold(
//         backgroundColor: Colors.transparent,
//         appBar: CustomWidgets.noAppBar(),
//         body: CustomBackgroundContainer(
//           child: SingleChildScrollView(
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
//               child: Column(
//                 children: [
//                   CommonToolBar(),
//                   SizedBox(
//                     height: 2.h,
//                   ),
//                   const Column(
//                     mainAxisAlignment: MainAxisAlignment.start,
//                     children: [
//                       CustomText(
//                         text: "Positions",
//                         textColor: whiteColor,
//                         textAlign: TextAlign.start,
//                       ),
//                       // CustomText(
//                       //   text: "(${sessionData.sessionName})",
//                       //   fontWeight: FontWeight.w300,
//                       //   textColor: greenColor,
//                       // )
//                     ],
//                   ),
//                   SizedBox(
//                     height: 2.h,
//                   ),
//                   filteredPositionsList.isEmpty
//                       ? SizedBox(
//                           height: Get.height * 0.8,
//                           child: const Center(
//                             child: CustomText(
//                               text: "No Reimbursements Found",
//                               textColor: whiteColor,
//                             ),
//                           ),
//                         )
//                       : ListView.builder(
//                           physics: const NeverScrollableScrollPhysics(),
//                           shrinkWrap: true,
//                           itemCount: filteredPositionsList.length,
//                           itemBuilder: (context, index) {
//                             PositionsDetails positionsDetails =
//                                 filteredPositionsList[index];

//                             // Collect distinct reimbursement types for the current position
//                             List<String> distinctTypes = positionsDetails
//                                     .reImbursement
//                                     ?.map((reimbursement) =>
//                                         reimbursement.reImbursementType ?? '')
//                                     .where((type) => type.isNotEmpty)
//                                     .toSet()
//                                     .toList() ??
//                                 [];

//                             // Join the types into a comma-separated string
//                             String typesText = distinctTypes.join(', ');
//                             final Map<String, dynamic> statusInfo =
//                                 getReimbursementStatus(
//                                     filteredPositionsList[index]
//                                         .reImbursement!);
//                             final int pendingCount = statusInfo['pendingCount'];

//                             final double totalApprovedAmount =
//                                 calculateApprovedAmount(
//                                     filteredPositionsList[index]
//                                         .reImbursement!);
//                             final double totalClaimedAmount =
//                                 calculateClaimedAmount(
//                                     filteredPositionsList[index]
//                                         .reImbursement!);

//                             bool isExpanded = expandedList[index];

//                             return Container(
//                               width: double.infinity,
//                               padding: const EdgeInsets.all(10),
//                               margin: const EdgeInsets.only(bottom: 10),
//                               decoration: BoxDecoration(
//                                   border: Border.all(color: whiteColor),
//                                   color:
//                                       positionsDetails.isBackupPosition == true
//                                           ? highlightedColor.withOpacity(0.5)
//                                           : Colors.transparent,
//                                   borderRadius: BorderRadius.circular(5)),
//                               child: Column(
//                                 children: [
//                                   Row(
//                                     children: [
//                                       Expanded(
//                                           child: Column(
//                                         crossAxisAlignment:
//                                             CrossAxisAlignment.start,
//                                         children: [
//                                           CustomText(
//                                             text:
//                                                 positionsDetails.positionName ??
//                                                     "",
//                                             textColor: whiteColor,
//                                             textSize: 10,
//                                           ),
//                                           CustomText(
//                                             text:
//                                                 "${CustomWidgets.formattedStringDates(positionsDetails.startDate ?? "")} ${positionsDetails.timeIn == "TBD" ? "TBD" : "${CustomWidgets.utcToTimezone(positionsDetails.timeIn ?? "", eventData.eventTimeZone!)} - ${CustomWidgets.utcToTimezone(positionsDetails.timeOut ?? "", eventData.eventTimeZone!)}"}",
//                                             textColor: whiteColor,
//                                             textSize: isTab() ? 9 : 8,
//                                           )
//                                         ],
//                                       )),
//                                       Expanded(
//                                         child: InkWell(
//                                           onTap: () {
//                                             setState(() {
//                                               expandedList[index] =
//                                                   !expandedList[index];
//                                             });
//                                           },
//                                           child: Row(
//                                             children: [
//                                               Expanded(
//                                                 child: Row(
//                                                   mainAxisAlignment:
//                                                       MainAxisAlignment.end,
//                                                   children: [
//                                                     Column(
//                                                       crossAxisAlignment:
//                                                           CrossAxisAlignment
//                                                               .end,
//                                                       children: [
//                                                         Row(
//                                                           children: [
//                                                             CustomText(
//                                                               text:
//                                                                   "Status: ${statusInfo['status'] ?? 'N/A'} ",
//                                                               textColor:
//                                                                   whiteColor,
//                                                               textSize: isTab()
//                                                                   ? 9
//                                                                   : 8,
//                                                             ),
//                                                             CustomText(
//                                                               text: '',
//                                                               textColor:
//                                                                   whiteColor,
//                                                               textSize: isTab()
//                                                                   ? 9
//                                                                   : 8,
//                                                             )
//                                                           ],
//                                                         ),
//                                                       ],
//                                                     ),
//                                                   ],
//                                                 ),
//                                               ),
//                                               SizedBox(
//                                                 width: 2.w,
//                                               ),
//                                               Transform.rotate(
//                                                 angle: isExpanded
//                                                     ? -80 * math.pi / 80
//                                                     : 0,
//                                                 child: Image(
//                                                   image: const AssetImage(
//                                                       'assets/images/ic_arrow_down.png'),
//                                                   height: 3.h,
//                                                 ),
//                                               )
//                                             ],
//                                           ),
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                   Visibility(
//                                     visible: isExpanded,
//                                     child: Column(
//                                       children: [
//                                         Divider(
//                                           color: pinkColor,
//                                           height: 2.h,
//                                         ),
//                                         Row(
//                                           children: [
//                                             Expanded(
//                                               child: Row(
//                                                 children: [
//                                                   const CustomText(
//                                                     text: "Contractor Name: ",
//                                                     textColor: whiteColor,
//                                                     textSize: 10,
//                                                     fontWeight: FontWeight.w400,
//                                                   ),
//                                                   InkWell(
//                                                     onTapDown: (TapDownDetails
//                                                         details) {
//                                                       final RenderBox overlay =
//                                                           Overlay.of(context)
//                                                                   .context
//                                                                   .findRenderObject()
//                                                               as RenderBox;

//                                                       showMenu(
//                                                           color: blackColor,
//                                                           position: RelativeRect
//                                                               .fromRect(
//                                                             details.globalPosition &
//                                                                 const Size(
//                                                                     20, 20),
//                                                             Offset.zero &
//                                                               overlay.size,
//                                                           ),
//                                                           context: context,
//                                                           items: [
//                                                             PopupMenuItem(
//                                                               // height:
//                                                               //     200, // Increased height to accommodate new layout
//                                                               child: Container(
//                                                                 width: 250,
//                                                                 padding:
//                                                                     const EdgeInsets
//                                                                         .all(
//                                                                         12),
//                                                                 decoration:
//                                                                     BoxDecoration(
//                                                                   color:
//                                                                       blackColor,
//                                                                   borderRadius:
//                                                                       BorderRadius
//                                                                           .circular(
//                                                                               8),
//                                                                   border: Border.all(
//                                                                       color:
//                                                                           pinkColor,
//                                                                       width: 1),
//                                                                 ),
//                                                                 child: Column(
//                                                                   crossAxisAlignment:
//                                                                       CrossAxisAlignment
//                                                                           .start,
//                                                                   mainAxisSize:
//                                                                       MainAxisSize
//                                                                           .min,
//                                                                   children: [
//                                                                     const CustomText(
//                                                                       text:
//                                                                           "Contact Information",
//                                                                       textColor:
//                                                                           whiteColor,
//                                                                       textSize:
//                                                                           14,
//                                                                       fontWeight:
//                                                                           FontWeight
//                                                                               .bold,
//                                                                     ),
//                                                                     Container(
//                                                                       height: 1,
//                                                                       color:
//                                                                           whiteColor,
//                                                                       margin: const EdgeInsets
//                                                                           .symmetric(
//                                                                           vertical:
//                                                                               8),
//                                                                     ),
//                                                                     const SizedBox(
//                                                                         height:
//                                                                             8),
//                                                                     RichText(
//                                                                       text:
//                                                                           TextSpan(
//                                                                         children: [
//                                                                           const TextSpan(
//                                                                             text:
//                                                                                 "Name : ",
//                                                                             style:
//                                                                                 TextStyle(
//                                                                               color: pinkColor,
//                                                                               fontSize: 15,
//                                                                               fontWeight: FontWeight.w500,
//                                                                             ),
//                                                                           ),
//                                                                           TextSpan(
//                                                                             text: positionsDetails.assignedContractor?.firstName != null && positionsDetails.assignedContractor?.lastName != null
//                                                                                 ? "${positionsDetails.assignedContractor!.firstName} ${positionsDetails.assignedContractor!.lastName}"
//                                                                                 : "N/A",
//                                                                             style:
//                                                                                 const TextStyle(
//                                                                               color: whiteColor,
//                                                                               fontSize: 15,
//                                                                               fontWeight: FontWeight.w300,
//                                                                             ),
//                                                                           ),
//                                                                         ],
//                                                                       ),
//                                                                     ),
//                                                                     const SizedBox(
//                                                                         height:
//                                                                             8),
//                                                                     RichText(
//                                                                       text:
//                                                                           TextSpan(
//                                                                         children: [
//                                                                           const TextSpan(
//                                                                             text:
//                                                                                 "Email : ",
//                                                                             style:
//                                                                                 TextStyle(
//                                                                               color: pinkColor,
//                                                                               fontSize: 15,
//                                                                               fontWeight: FontWeight.w500,
//                                                                             ),
//                                                                           ),
//                                                                           TextSpan(
//                                                                             text: CustomWidgets.getDisplayEmail(positionsDetails.assignedContractor?.email).isEmpty
//                                                                                 ? "⚠ Missing Information"
//                                                                                 : positionsDetails.assignedContractor?.email!,
//                                                                             style:
//                                                                                 TextStyle(
//                                                                               color: CustomWidgets.getDisplayEmail(positionsDetails.assignedContractor?.email!).isEmpty ? orangeColor : whiteColor,
//                                                                               fontSize: 15,
//                                                                               fontWeight: FontWeight.w300,
//                                                                             ),
//                                                                           ),
//                                                                         ],
//                                                                       ),
//                                                                     ),
//                                                                     const SizedBox(
//                                                                         height:
//                                                                             8),
//                                                                     RichText(
//                                                                       text:
//                                                                           TextSpan(
//                                                                         children: [
//                                                                           const TextSpan(
//                                                                             text:
//                                                                                 "Mobile : ",
//                                                                             style:
//                                                                                 TextStyle(
//                                                                               color: pinkColor,
//                                                                               fontSize: 15,
//                                                                               fontWeight: FontWeight.w500,
//                                                                             ),
//                                                                           ),
//                                                                           TextSpan(
//                                                                             text: positionsDetails.assignedContractor?.mobile == null || positionsDetails.assignedContractor?.mobile!.isEmpty
//                                                                                 ? "⚠ Missing Information"
//                                                                                 : CustomWidgets.formatMobileNumber(positionsDetails.assignedContractor!.mobile!),
//                                                                             style:
//                                                                                 TextStyle(
//                                                                               color: (positionsDetails.assignedContractor?.mobile == null || positionsDetails.assignedContractor?.mobile!.isEmpty) ? orangeColor : whiteColor,
//                                                                               fontSize: 15,
//                                                                               fontWeight: FontWeight.w300,
//                                                                             ),
//                                                                           ),
//                                                                         ],
//                                                                       ),
//                                                                     ),
//                                                                   ],
//                                                                 ),
//                                                               ),
//                                                             ),
//                                                           ]);
//                                                     },
//                                                     // onTapDown: (TapDownDetails
//                                                     //     details) {
//                                                     //   final RenderBox overlay =
//                                                     //       Overlay.of(context)
//                                                     //               .context
//                                                     //               .findRenderObject()
//                                                     //           as RenderBox;

//                                                     //   showMenu(
//                                                     //     color: blackColor,
//                                                     //     position: RelativeRect
//                                                     //         .fromRect(
//                                                     //       details.globalPosition &
//                                                     //           const Size(
//                                                     //               40, 40),
//                                                     //       Offset.zero &
//                                                     //           overlay.size,
//                                                     //     ),
//                                                     //     context: context,
//                                                     //     items: [
//                                                     //       PopupMenuItem(
//                                                     //         height:
//                                                     //             140, // Increased height slightly
//                                                     //         child: Container(
//                                                     //           width: 250,
//                                                     //           padding:
//                                                     //               const EdgeInsets
//                                                     //                   .all(8),
//                                                     //           decoration:
//                                                     //               BoxDecoration(
//                                                     //             color:
//                                                     //                 blackColor,
//                                                     //             borderRadius:
//                                                     //                 BorderRadius
//                                                     //                     .circular(
//                                                     //                         4),
//                                                     //             border: Border.all(
//                                                     //                 color:
//                                                     //                     pinkColor,
//                                                     //                 width: 1),
//                                                     //           ),
//                                                     //           child: Column(
//                                                     //             crossAxisAlignment:
//                                                     //                 CrossAxisAlignment
//                                                     //                     .start,
//                                                     //             mainAxisSize:
//                                                     //                 MainAxisSize
//                                                     //                     .min, // Add this
//                                                     //             children: [
//                                                     //               const CustomText(
//                                                     //                 text:
//                                                     //                     "Contractor Information",
//                                                     //                 textColor:
//                                                     //                     whiteColor,
//                                                     //                 textSize:
//                                                     //                     12,
//                                                     //                 fontWeight:
//                                                     //                     FontWeight
//                                                     //                         .bold,
//                                                     //               ),
//                                                     //               const SizedBox(
//                                                     //                   height:
//                                                     //                       8),
//                                                     //               Row(
//                                                     //                 children: [
//                                                     //                   const CustomText(
//                                                     //                     text:
//                                                     //                         "Name: ",
//                                                     //                     textColor:
//                                                     //                         pinkColor,
//                                                     //                     textSize:
//                                                     //                         10,
//                                                     //                   ),
//                                                     //                   Expanded(
//                                                     //                     child:
//                                                     //                         CustomText(
//                                                     //                       text: positionsDetails.assignedContractor?.preferredName != null && positionsDetails.assignedContractor!.preferredName!.isNotEmpty
//                                                     //                           ? positionsDetails.assignedContractor!.preferredName!
//                                                     //                           : positionsDetails.assignedContractor?.firstName != null && positionsDetails.assignedContractor?.lastName != null
//                                                     //                               ? "${positionsDetails.assignedContractor!.firstName} ${positionsDetails.assignedContractor!.lastName}"
//                                                     //                               : "N/A",
//                                                     //                       textColor:
//                                                     //                           whiteColor,
//                                                     //                       fontWeight:
//                                                     //                           FontWeight.w300,
//                                                     //                       textSize:
//                                                     //                           10,
//                                                     //                     ),
//                                                     //                   ),
//                                                     //                 ],
//                                                     //               ),
//                                                     //               const SizedBox(
//                                                     //                   height:
//                                                     //                       4),
//                                                     //               Row(
//                                                     //                 children: [
//                                                     //                   const CustomText(
//                                                     //                     text:
//                                                     //                         "Email: ",
//                                                     //                     textColor:
//                                                     //                         pinkColor,
//                                                     //                     textSize:
//                                                     //                         10,
//                                                     //                   ),
//                                                     //                   Expanded(
//                                                     //                     child:
//                                                     //                         CustomText(
//                                                     //                       text: positionsDetails.assignedContractor?.email ??
//                                                     //                           "N/A",
//                                                     //                       textColor:
//                                                     //                           whiteColor,
//                                                     //                       fontWeight:
//                                                     //                           FontWeight.w300,
//                                                     //                       textSize:
//                                                     //                           10,
//                                                     //                     ),
//                                                     //                   ),
//                                                     //                 ],
//                                                     //               ),
//                                                     //               const SizedBox(
//                                                     //                   height:
//                                                     //                       4),
//                                                     //               Row(
//                                                     //                 children: [
//                                                     //                   const CustomText(
//                                                     //                     text:
//                                                     //                         "Mobile: ",
//                                                     //                     textColor:
//                                                     //                         pinkColor,
//                                                     //                     textSize:
//                                                     //                         10,
//                                                     //                   ),
//                                                     //                   Expanded(
//                                                     //                     child:
//                                                     //                         CustomText(
//                                                     //                       text: positionsDetails.assignedContractor?.mobile != null
//                                                     //                           ? CustomWidgets.formatMobileNumber(positionsDetails.assignedContractor!.mobile!)
//                                                     //                           : "N/A",
//                                                     //                       textColor:
//                                                     //                           whiteColor,
//                                                     //                       fontWeight:
//                                                     //                           FontWeight.w300,
//                                                     //                       textSize:
//                                                     //                           10,
//                                                     //                     ),
//                                                     //                   ),
//                                                     //                 ],
//                                                     //               ),
//                                                     //             ],
//                                                     //           ),
//                                                     //         ),
//                                                     //       ),
//                                                     //     ],
//                                                     //   );
//                                                     // },
//                                                     child: CustomText(
//                                                       text: positionsDetails
//                                                                       .assignedContractor
//                                                                       ?.preferredName !=
//                                                                   null &&
//                                                               positionsDetails
//                                                                   .assignedContractor!
//                                                                   .preferredName!
//                                                                   .isNotEmpty
//                                                           ? positionsDetails
//                                                               .assignedContractor!
//                                                               .preferredName!
//                                                           : positionsDetails
//                                                                           .assignedContractor
//                                                                           ?.firstName !=
//                                                                       null &&
//                                                                   positionsDetails
//                                                                           .assignedContractor
//                                                                           ?.lastName !=
//                                                                       null
//                                                               ? "${positionsDetails.assignedContractor!.firstName} ${positionsDetails.assignedContractor!.lastName}"
//                                                               : "",
//                                                       textColor: whiteColor,
//                                                       textSize: 10,
//                                                       fontWeight:
//                                                           FontWeight.w400,
//                                                       underline: true,
//                                                     ),
//                                                   ),
//                                                 ],
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                         Divider(
//                                           color: pinkColor,
//                                           height: 2.h,
//                                         ),
//                                         Row(
//                                           children: [
//                                             Expanded(
//                                               child: Row(
//                                                 children: [
//                                                   const CustomText(
//                                                     text:
//                                                         "Reimburesement Type: ",
//                                                     textColor: whiteColor,
//                                                     textSize: 10,
//                                                     fontWeight: FontWeight.w400,
//                                                   ),
//                                                   CustomText(
//                                                     text: typesText,
//                                                     textColor: whiteColor,
//                                                     textSize: 10,
//                                                     fontWeight: FontWeight.w400,
//                                                   ),
//                                                 ],
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                         Divider(
//                                           color: pinkColor,
//                                           height: 2.h,
//                                         ),
//                                         Row(
//                                           children: [
//                                             Expanded(
//                                               child: Row(
//                                                 children: [
//                                                   const CustomText(
//                                                     text:
//                                                         "Pending Reimburesement: ",
//                                                     textColor: whiteColor,
//                                                     textSize: 10,
//                                                     fontWeight: FontWeight.w400,
//                                                   ),
//                                                   CustomText(
//                                                     text: statusInfo[
//                                                             'pendingCount']
//                                                         .toString(),
//                                                     textColor: whiteColor,
//                                                     textSize: 10,
//                                                     fontWeight: FontWeight.w400,
//                                                   ),
//                                                 ],
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                         Divider(
//                                           color: pinkColor,
//                                           height: 2.h,
//                                         ),
//                                         Row(
//                                           mainAxisAlignment:
//                                               MainAxisAlignment.spaceBetween,
//                                           crossAxisAlignment:
//                                               CrossAxisAlignment.start,
//                                           children: [
//                                             Expanded(
//                                               child: CustomText(
//                                                 text:
//                                                     "Claimed Amount: \$$totalClaimedAmount",
//                                                 textColor: whiteColor,
//                                                 textSize: 10,
//                                                 fontWeight: FontWeight.w400,
//                                               ),
//                                             ),
//                                             Expanded(
//                                               child: CustomText(
//                                                 text:
//                                                     "Approved Amount: \$$totalApprovedAmount",
//                                                 textColor: whiteColor,
//                                                 textSize: 10,
//                                                 fontWeight: FontWeight.w400,
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                         SizedBox(
//                                           height: 2.h,
//                                         ),
//                                         CustomButton(
//                                             onTap: () {
//                                               Get.toNamed(
//                                                   Routes.adminReimbursement,
//                                                   arguments: {
//                                                     'reimbursementData':
//                                                         filteredPositionsList[
//                                                                 index]
//                                                             .reImbursement,
//                                                     "positionData":
//                                                         filteredPositionsList[
//                                                             index],
//                                                     "sessionId": id,
//                                                     "eventId": eventId,
//                                                   });
//                                             },
//                                             color: greenColor,
//                                             title: "View Details"),
//                                         SizedBox(
//                                           height: 1.5.h,
//                                         ),
//                                       ],
//                                     ),
//                                   )
//                                 ],
//                               ),
//                             );
//                           }),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       );
//     });
//   }

//   // hitSowDetailApi(contractorId) async {
//   //   CustomWidgets.showLoader();
//   //   await DioClient()
//   //       .get(
//   //           "${ApiUrls.getEventContractorDetailsForSow}?eventId=${eventId!}&contractorId=$contractorId")
//   //       .then((value) {
//   //     Get.back();
//   //     if (value != null) {
//   //       var response = SingleResponse<SowDetailModel>.fromJson(
//   //           value.data, (json) => SowDetailModel.fromJson(json));
//   //       adminSowAndPoController.sowDetailModel.value =
//   //           response.data ?? SowDetailModel();
//   //       adminSowAndPoController.positionDataList.clear();
//   //       for (PositionDataModel positionData
//   //           in (adminSowAndPoController.sowDetailModel.value.positionData ??
//   //               [])) {
//   //         adminSowAndPoController.positionDataList.add(positionData);
//   //       }
//   //       Get.toNamed(Routes.adminSowAndPoGenerateScreen, arguments: {
//   //         "isFromFrom": true,
//   //         "assignedContractor": contractorId
//   //       });
//   //     }
//   //   });
//   // }
//   Map<String, dynamic> getReimbursementStatus(
//       List<ReImbursement> reimbursements) {
//     int pendingCount = 0;
//     ReImbursement? latestRejected;

//     // Check for Pending and count them
//     for (var reimbursement in reimbursements) {
//       if (reimbursement.reImbursementStatus == 'Pending') {
//         pendingCount++;
//       }
//     }

//     // If any Pending found, return status as "Pending" and the count
//     if (pendingCount > 0) {
//       return {'status': 'Pending', 'pendingCount': pendingCount};
//     }

//     // Check for Accepted
//     for (var reimbursement in reimbursements) {
//       if (reimbursement.reImbursementStatus == 'Accepted') {
//         return {
//           'status': 'Accepted',
//           'pendingCount': 0
//         }; // No Pending if reaching here
//       }
//     }

//     // Find the latest Rejected status
//     for (var reimbursement in reimbursements) {
//       if (reimbursement.reImbursementStatus == 'Rejected') {
//         if (latestRejected == null ||
//             DateTime.parse(reimbursement.createdAt!)
//                 .isAfter(DateTime.parse(latestRejected.createdAt!))) {
//           latestRejected = reimbursement;
//         }
//       }
//     }

//     // If a latest Rejected exists, return it
//     if (latestRejected != null) {
//       return {'status': 'Rejected', 'pendingCount': 0};
//     }

//     // Default return if no status found
//     return {'status': 'N/A', 'pendingCount': 0};
//   }

//   double calculateApprovedAmount(List<ReImbursement> reimbursements) {
//     return reimbursements
//         .where(
//             (reimbursement) => reimbursement.reImbursementStatus == 'Accepted')
//         .fold(0.0,
//             (total, reimbursement) => total + reimbursement.approvedAmount!);
//   }

//   double calculateClaimedAmount(List<ReImbursement> reimbursements) {
//     return reimbursements
//         .where((reimbursement) =>
//             reimbursement.reImbursementStatus == 'Accepted' ||
//             reimbursement.reImbursementStatus == 'Pending')
//         .fold(
//             0.0, (total, reimbursement) => total + reimbursement.claimAmount!);
//   }
// }
