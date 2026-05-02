// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:intl/intl.dart';
// import 'package:flutter/services.dart';
// import 'package:showphaze/ui/admin/create_event/widget/build_additional_field_widget.dart';
// import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_and_positions_controller.dart';
// import 'package:showphaze/ui/admin/home/widgets/admin_add_position_dialog.dart';
// import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
// import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
// import 'package:showphaze/widgets/colors.dart';
// import 'package:showphaze/widgets/custom_calendar_dropdown.dart';
// import 'package:showphaze/widgets/custom_model_dropdown.dart';
// import 'package:showphaze/widgets/custom_text.dart';
// import 'package:showphaze/widgets/custom_text_field.dart';
// import 'package:sizer/sizer.dart';
// import 'package:dio/dio.dart';

// class AddPositionDialog {
//   static void show({
//     required BuildContext context,
//     required String startDate,
//     required String endDates,
//     required TextEditingController positionStartDateController,
//     required TextEditingController timeInController,
//     required TextEditingController timeEndController,
//     required TextEditingController numberOfHoursController,
//     required TextEditingController quantityController,
//     required TextEditingController attireController,
//     required TextEditingController additionalCommentController,
//     required RxList<Map<String, dynamic>> fieldsList,
//     required RxList<Map<String, dynamic>> additionalEntriesList,
//     required RxList<Map<String, dynamic>> positionsList,
//     required List<TextEditingController> startDateControllers,
//     required void Function(VoidCallback) setState,
//     required BuildYourEventController buildYourEventController,
//     required OnboardingController onboardingController,
//     required AdminApprovedEventAndPositionsController adminController,
//     required String eventId,
//     required String id,
//     required void Function(int) deleteField,
//     required Function(List<DateTime>) handleCalendarDates,
//     required Function(BuildContext, bool, int, bool,
//             {bool isFromAdditional, bool isFromCaledarPick})
//         selectTime,
//     required Function(BuildContext, bool, String, String, int, bool)
//         selectDatePosition,
//     required Function(DateTime, DateTime) selectAllDatesInSession,
//     required Function() clearAllDates,
//     required Function({Map<String, dynamic>? fieldData, DateTime? date})
//         addNewField,
//     required Function({Map<String, dynamic>? fieldData}) addNewAdditionalField,
//     required Function(BuildContext) showManagePositionsDialog,
//     required Function(int, {bool isFromCaledarPick}) togglePickTimeTBD,
//     required Function() clearFields,
//     required Color pinkColor,
//     required Color blackColor,
//     required Color whiteColor,
//   }) {
//     showDialog(
//       context: context,
//       builder: (_) => Dialog(
//         insetPadding: EdgeInsets.zero,
//         backgroundColor: Colors.black,
//         child: LayoutBuilder(builder: (context, constraints) {
//           return GestureDetector(
//             onTap: () {
//               FocusScope.of(context).unfocus();
//             },
//             child: Container(
//               width: double.infinity,
//               height: constraints.maxHeight * 0.8,
//               margin: const EdgeInsets.all(15),
//               decoration: BoxDecoration(
//                 color: blackColor,
//                 borderRadius: BorderRadius.circular(6),
//                 border: Border.all(color: pinkColor, width: 1),
//               ),
//               padding: const EdgeInsets.all(15),
//               child: Padding(
//                 padding: EdgeInsets.only(
//                   bottom: MediaQuery.of(context).viewInsets.bottom,
//                 ),
//                 child: Obx(() {
//                   return SingleChildScrollView(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         SizedBox(height: 0.5.h),
//                         const CustomText(
//                           text: "Position",
//                           fontWeight: FontWeight.w400,
//                           textAlign: TextAlign.center,
//                           textColor: lightWhiteColor,
//                           textSize: 14,
//                         ),
//                         SizedBox(height: 1.5.h),
//                         SizedBox(
//                           width: double.infinity,
//                           child: CustomSearchableDropdown(
//                             items: onboardingController.positionsList,
//                             onChanged: (value) {
//                               buildYourEventController.selectedPositions.value =
//                                   value;
//                             },
//                           ),
//                         ),
//                         SizedBox(height: 1.h),
//                         Container(
//                           decoration: BoxDecoration(
//                             border: Border.all(width: 1, color: pinkColor),
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                           child: Container(
//                             decoration: BoxDecoration(
//                               border: Border.all(width: 1, color: pinkColor),
//                               color: blackColor,
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Container(
//                                   color: blackColor,
//                                   child: CustomCalendarDropdown(
//                                     initialDate: DateTime.parse(startDate),
//                                     showRange: buildYourEventController
//                                         .addAllDatesofSession.value,
//                                     sessionStartDate: DateTime.parse(startDate),
//                                     sessionEndDate: DateTime.parse(endDates),
//                                     onDatesSelected: handleCalendarDates,
//                                     additionalWidget: Column(
//                                       children: [
//                                         if (buildYourEventController
//                                             .isCalendarVisible.value)
//                                           if (buildYourEventController
//                                               .selectedDates.isNotEmpty)
//                                             Obx(
//                                               () =>
//                                                   buildYourEventController
//                                                           .isCalendarVisible
//                                                           .value
//                                                       ? SizedBox(
//                                                           width:
//                                                               double.infinity,
//                                                           child: Wrap(
//                                                             spacing: 2.0,
//                                                             runSpacing: 8.0,
//                                                             crossAxisAlignment:
//                                                                 WrapCrossAlignment
//                                                                     .start,
//                                                             children:
//                                                                 buildYourEventController
//                                                                     .selectedDates
//                                                                     .map(
//                                                                         (date) {
//                                                               return Padding(
//                                                                 padding: const EdgeInsets
//                                                                     .symmetric(
//                                                                     horizontal:
//                                                                         4),
//                                                                 child:
//                                                                     Container(
//                                                                   decoration:
//                                                                       BoxDecoration(
//                                                                     color: const Color(
//                                                                         0xFFD175B6),
//                                                                     borderRadius:
//                                                                         BorderRadius.circular(
//                                                                             15.5),
//                                                                     border: Border.all(
//                                                                         color: Colors
//                                                                             .white,
//                                                                         width:
//                                                                             1),
//                                                                   ),
//                                                                   child:
//                                                                       Padding(
//                                                                     padding: const EdgeInsets
//                                                                         .symmetric(
//                                                                         horizontal:
//                                                                             8,
//                                                                         vertical:
//                                                                             4),
//                                                                     child: Row(
//                                                                       mainAxisSize:
//                                                                           MainAxisSize
//                                                                               .min,
//                                                                       children: [
//                                                                         CustomText(
//                                                                           text:
//                                                                               buildYourEventController.getFormattedDate(date),
//                                                                           textColor:
//                                                                               Colors.white,
//                                                                           textSize:
//                                                                               9.5,
//                                                                         ),
//                                                                         const SizedBox(
//                                                                             width:
//                                                                                 8),
//                                                                         GestureDetector(
//                                                                           onTap:
//                                                                               () {
//                                                                             buildYourEventController.removeDate(date,
//                                                                                 sessionStart: startDate,
//                                                                                 sessionEnd: endDates);
//                                                                             if (buildYourEventController.selectedDates.isEmpty) {
//                                                                               quantityController.clear();
//                                                                             }
//                                                                             buildYourEventController.selectedDates.refresh();
//                                                                             fieldsList.removeWhere((field) =>
//                                                                                 field['date'] ==
//                                                                                 date);
//                                                                           },
//                                                                           child:
//                                                                               Container(
//                                                                             decoration:
//                                                                                 BoxDecoration(
//                                                                               border: Border.all(color: whiteColor),
//                                                                               shape: BoxShape.circle,
//                                                                             ),
//                                                                             padding:
//                                                                                 const EdgeInsets.all(2),
//                                                                             child:
//                                                                                 const Icon(
//                                                                               Icons.close_sharp,
//                                                                               color: Colors.white,
//                                                                               size: 12,
//                                                                             ),
//                                                                           ),
//                                                                         ),
//                                                                       ],
//                                                                     ),
//                                                                   ),
//                                                                 ),
//                                                               );
//                                                             }).toList(),
//                                                           ),
//                                                         )
//                                                       : const SizedBox.shrink(),
//                                             ),
//                                       ],
//                                     ),
//                                   ),
//                                 ),
//                                 if (buildYourEventController
//                                     .isCalendarVisible.value)
//                                   Container(
//                                     padding: const EdgeInsets.all(8),
//                                     decoration: BoxDecoration(
//                                       border: Border(
//                                           top: BorderSide(color: pinkColor)),
//                                     ),
//                                     child: Column(
//                                       crossAxisAlignment:
//                                           CrossAxisAlignment.start,
//                                       children: [
//                                         if (buildYourEventController
//                                             .isCalendarVisible.value)
//                                           Row(
//                                             mainAxisAlignment:
//                                                 MainAxisAlignment.start,
//                                             children: [
//                                               Transform.scale(
//                                                 scale: 1.4,
//                                                 child: Checkbox(
//                                                   shape: RoundedRectangleBorder(
//                                                       borderRadius:
//                                                           BorderRadius.circular(
//                                                               5)),
//                                                   visualDensity:
//                                                       VisualDensity.compact,
//                                                   side: BorderSide(
//                                                       color: pinkColor),
//                                                   activeColor: pinkColor,
//                                                   checkColor: whiteColor,
//                                                   value:
//                                                       buildYourEventController
//                                                           .addAllDatesofSession
//                                                           .value,
//                                                   onChanged: (value) {
//                                                     setState(() {
//                                                       buildYourEventController
//                                                           .addAllDatesofSession
//                                                           .value = value ?? false;
//                                                       if (value == true) {
//                                                         buildYourEventController
//                                                             .showRange = true;
//                                                         selectAllDatesInSession(
//                                                             DateTime.parse(
//                                                                 startDate),
//                                                             DateTime.parse(
//                                                                 endDates));
//                                                       } else {
//                                                         buildYourEventController
//                                                             .showRange = false;
//                                                         clearAllDates();
//                                                         clearFields();
//                                                       }
//                                                     });
//                                                   },
//                                                 ),
//                                               ),
//                                               CustomText(
//                                                 text:
//                                                     "Add positions for each date of the session.",
//                                                 textColor: whiteColor,
//                                                 textSize: 10,
//                                               ),
//                                             ],
//                                           ),
//                                         if (buildYourEventController
//                                             .selectedDates.isNotEmpty)
//                                           if (buildYourEventController
//                                               .isPickTimeEnable.value)
//                                             Row(
//                                               children: [
//                                                 Expanded(
//                                                   child: InkWell(
//                                                     onTap: () {
//                                                       selectTime(context, true,
//                                                           0, false,
//                                                           isFromCaledarPick:
//                                                               true);
//                                                     },
//                                                     child: CustomTextField(
//                                                       controller:
//                                                           timeInController,
//                                                       enabled: false,
//                                                       heading: "Time In",
//                                                       suffixHeadingWidget:
//                                                           TextButton(
//                                                         onPressed: () {
//                                                           buildYourEventController
//                                                               .isPickTimeEnable(
//                                                                   false);
//                                                           buildYourEventController
//                                                               .isTBDEnable(
//                                                                   true);
//                                                           timeInController
//                                                               .text = "";
//                                                           timeEndController
//                                                               .text = "";
//                                                           fieldsList
//                                                               .asMap()
//                                                               .forEach(
//                                                                   (index, _) {
//                                                             togglePickTimeTBD(
//                                                                 index,
//                                                                 isFromCaledarPick:
//                                                                     true);
//                                                           });
//                                                         },
//                                                         child: CustomText(
//                                                           text: "TBD?",
//                                                           textColor: pinkColor,
//                                                           fontWeight:
//                                                               FontWeight.w600,
//                                                           textSize: 11,
//                                                         ),
//                                                       ),
//                                                       hintText: "Select Time",
//                                                       suffixIcon:
//                                                           "assets/images/ic_white_clock.png",
//                                                     ),
//                                                   ),
//                                                 ),
//                                                 SizedBox(width: 3.w),
//                                                 Expanded(
//                                                   child: InkWell(
//                                                     onTap: () {
//                                                       selectTime(context, false,
//                                                           0, false,
//                                                           isFromCaledarPick:
//                                                               true);
//                                                     },
//                                                     child: CustomTextField(
//                                                       controller:
//                                                           timeEndController,
//                                                       heading: "Time End",
//                                                       suffixHeadingWidget:
//                                                           const TextButton(
//                                                         onPressed: null,
//                                                         child: CustomText(
//                                                             text: "",
//                                                             textSize: 11),
//                                                       ),
//                                                       enabled: false,
//                                                       hintText: "Select Time",
//                                                       suffixIcon:
//                                                           "assets/images/ic_white_clock.png",
//                                                     ),
//                                                   ),
//                                                 ),
//                                               ],
//                                             )
//                                           else if (buildYourEventController
//                                               .isTBDEnable.value)
//                                             Row(
//                                               children: [
//                                                 Expanded(
//                                                   child: CustomTextField(
//                                                     controller:
//                                                         numberOfHoursController,
//                                                     onChanged: (value) {
//                                                       for (var field
//                                                           in fieldsList) {
//                                                         field['numberOfHoursController']
//                                                             .text = value;
//                                                       }
//                                                       return value;
//                                                     },
//                                                     enabled: true,
//                                                     heading: "No of Hours",
//                                                     suffixHeadingWidget:
//                                                         TextButton(
//                                                       onPressed: () {
//                                                         buildYourEventController
//                                                             .isPickTimeEnable(
//                                                                 true);
//                                                         buildYourEventController
//                                                             .isTBDEnable(false);
//                                                         numberOfHoursController
//                                                             .text = "";
//                                                         fieldsList
//                                                             .asMap()
//                                                             .forEach(
//                                                                 (index, _) {
//                                                           togglePickTimeTBD(
//                                                               index,
//                                                               isFromCaledarPick:
//                                                                   true);
//                                                         });
//                                                       },
//                                                       child: CustomText(
//                                                         text: "PickTime?",
//                                                         textColor: pinkColor,
//                                                         fontWeight:
//                                                             FontWeight.w600,
//                                                         textSize: 11,
//                                                       ),
//                                                     ),
//                                                     hintText: "10",
//                                                     inputFormatters: [
//                                                       FilteringTextInputFormatter
//                                                           .digitsOnly
//                                                     ],
//                                                   ),
//                                                 ),
//                                                 SizedBox(width: 3.w),
//                                               ],
//                                             ),
//                                         if (buildYourEventController
//                                             .selectedDates.isNotEmpty)
//                                           IntrinsicHeight(
//                                             child: Row(
//                                               mainAxisAlignment:
//                                                   MainAxisAlignment
//                                                       .spaceBetween,
//                                               children: [
//                                                 Expanded(
//                                                   child: CustomTextField(
//                                                     controller:
//                                                         quantityController,
//                                                     heading: "Quantity",
//                                                     onChanged: (value) {
//                                                       for (var field
//                                                           in fieldsList) {
//                                                         field['quantityController']
//                                                             .text = value;
//                                                       }
//                                                       return value;
//                                                     },
//                                                     textInputType:
//                                                         TextInputType.number,
//                                                     hintText: "0",
//                                                   ),
//                                                 ),
//                                                 SizedBox(width: 3.w),
//                                                 Expanded(
//                                                   child: Padding(
//                                                     padding:
//                                                         const EdgeInsets.only(
//                                                             top: 12),
//                                                     child: Row(
//                                                       children: [
//                                                         Transform.scale(
//                                                           scale: 1.6,
//                                                           alignment:
//                                                               Alignment.center,
//                                                           child: Checkbox(
//                                                             materialTapTargetSize:
//                                                                 MaterialTapTargetSize
//                                                                     .padded,
//                                                             shape: RoundedRectangleBorder(
//                                                                 borderRadius:
//                                                                     BorderRadius
//                                                                         .circular(
//                                                                             5)),
//                                                             visualDensity:
//                                                                 VisualDensity
//                                                                     .compact,
//                                                             side: BorderSide(
//                                                                 color:
//                                                                     pinkColor),
//                                                             activeColor:
//                                                                 pinkColor,
//                                                             checkColor:
//                                                                 whiteColor,
//                                                             value:
//                                                                 buildYourEventController
//                                                                     .isOverNight
//                                                                     .value,
//                                                             onChanged: (value) {
//                                                               if (value !=
//                                                                   null) {
//                                                                 for (var field
//                                                                     in fieldsList) {
//                                                                   field['isOvernight']
//                                                                           .value =
//                                                                       value;
//                                                                 }
//                                                                 buildYourEventController
//                                                                     .isOverNight
//                                                                     .value = value;
//                                                                 setState(() {});
//                                                               }
//                                                             },
//                                                           ),
//                                                         ),
//                                                         CustomText(
//                                                           text: "OverNight",
//                                                           textSize: 12,
//                                                           textColor: whiteColor,
//                                                           textAlign:
//                                                               TextAlign.center,
//                                                         ),
//                                                       ],
//                                                     ),
//                                                   ),
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                       ],
//                                     ),
//                                   ),
//                               ],
//                             ),
//                           ),
//                         ),
//                         const SizedBox(height: 15),
//                         SizedBox(
//                           width: 100.w,
//                           child: ListView.builder(
//                             physics: const NeverScrollableScrollPhysics(),
//                             shrinkWrap: true,
//                             itemCount: fieldsList.length,
//                             itemBuilder: (context, index) => Padding(
//                               padding:
//                                   const EdgeInsets.symmetric(vertical: 8.0),
//                               child: AdminAddPositionDialog.buildField(
//                                 index: index,
//                                 context: context,
//                                 startDate: startDate,
//                                 endDates: endDates,
//                                 fieldsList: fieldsList,
//                                 positionStartDateController:
//                                     positionStartDateController,
//                                 startDateControllers: startDateControllers,
//                                 positionsList: positionsList,
//                                 setState: setState,
//                                 timeInController: timeInController,
//                                 timeEndController: timeEndController,
//                                 quantityController: quantityController,
//                                 numberOfHoursController:
//                                     numberOfHoursController,
//                                 additionalCommentController:
//                                     additionalCommentController,
//                                 deleteField: deleteField,
//                               ),
//                             ),
//                           ),
//                         ),
//                         SizedBox(height: 1.h),
//                         if (additionalEntriesList.isNotEmpty)
//                           Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               CustomText(
//                                 text: "Additional entries:",
//                                 textSize: 11,
//                                 textColor: whiteColor,
//                               ),
//                               SizedBox(height: 1.h),
//                               SizedBox(
//                                 width: 100.w,
//                                 height: additionalEntriesList.length * 30.h,
//                                 child: ListView.builder(
//                                   physics: const NeverScrollableScrollPhysics(),
//                                   shrinkWrap: true,
//                                   itemCount: additionalEntriesList.length,
//                                   itemBuilder: (context, index) =>
//                                       BuildAdditionalFieldWidget(
//                                     index: index,
//                                     additionalFieldList: additionalEntriesList,
//                                     selectTime: selectTime,
//                                     selectDatePosition: selectDatePosition,
//                                     addNewAdditionalField:
//                                         addNewAdditionalField,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         if (buildYourEventController
//                                 .selectedPositions.isNotEmpty &&
//                             fieldsList.isNotEmpty)
//                           Center(
//                             child: TextButton(
//                               onPressed: () {
//                                 showManagePositionsDialog(context);
//                               },
//                               child: const CustomText(
//                                 text: "Manage Positions In Depth",
//                                 underline: true,
//                                 textSize: 13,
//                                 textColor: pinkColor,
//                                 textAlign: TextAlign.center,
//                               ),
//                             ),
//                           ),
//                         SizedBox(height: 0.5.h),
//                         const CustomText(
//                           text: "Select An Option",
//                           textSize: 12,
//                           fontWeight: FontWeight.w300,
//                           textColor: whiteColor,
//                         ),
//                         SizedBox(height: 1.h),
//                         Row(
//                           children: [
//                             Expanded(
//                               child: InkWell(
//                                 onTap: () {
//                                   buildYourEventController.radioOption.value =
//                                       0;
//                                   fieldsList.asMap().forEach((index, field) {
//                                     field['mealOption'] =
//                                         buildYourEventController
//                                             .radioOption.value;
//                                   });
//                                 },
//                                 child: Row(
//                                   children: [
//                                     Container(
//                                       height: 2.2.h,
//                                       width: 2.2.h,
//                                       decoration: BoxDecoration(
//                                         shape: BoxShape.circle,
//                                         border: Border.all(
//                                             color: whiteColor, width: 1.5),
//                                       ),
//                                       child: Container(
//                                         height: 2.h,
//                                         width: 2.h,
//                                         decoration: BoxDecoration(
//                                           shape: BoxShape.circle,
//                                           color: buildYourEventController
//                                                       .radioOption.value ==
//                                                   0
//                                               ? pinkColor
//                                               : Colors.transparent,
//                                         ),
//                                       ),
//                                     ),
//                                     CustomText(
//                                       text: "  Meal Provided",
//                                       textSize: 12,
//                                       fontWeight: FontWeight.w300,
//                                       textColor: buildYourEventController
//                                                   .radioOption.value ==
//                                               0
//                                           ? pinkColor
//                                           : whiteColor,
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                             SizedBox(height: 1.h),
//                             Expanded(
//                               child: InkWell(
//                                 onTap: () {
//                                   buildYourEventController.radioOption.value =
//                                       1;
//                                   fieldsList.asMap().forEach((index, field) {
//                                     field['mealOption'] =
//                                         buildYourEventController
//                                             .radioOption.value;
//                                   });
//                                 },
//                                 child: Row(
//                                   children: [
//                                     Container(
//                                       height: 2.2.h,
//                                       width: 2.2.h,
//                                       decoration: BoxDecoration(
//                                         shape: BoxShape.circle,
//                                         border: Border.all(
//                                             color: whiteColor, width: 1.5),
//                                       ),
//                                       child: Container(
//                                         height: 2.h,
//                                         width: 2.h,
//                                         decoration: BoxDecoration(
//                                           shape: BoxShape.circle,
//                                           color: buildYourEventController
//                                                       .radioOption.value ==
//                                                   1
//                                               ? pinkColor
//                                               : Colors.transparent,
//                                         ),
//                                       ),
//                                     ),
//                                     CustomText(
//                                       text: "  1 Hour Walkaway",
//                                       textSize: 12,
//                                       fontWeight: FontWeight.w300,
//                                       textColor: buildYourEventController
//                                                   .radioOption.value ==
//                                               1
//                                           ? pinkColor
//                                           : whiteColor,
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                         SizedBox(height: 1.h),
//                         Obx(() {
//                           return Row(
//                             children: [
//                               Expanded(
//                                 child: CustomDropdownButton(
//                                   items: const [
//                                     "None",
//                                     "Low",
//                                     "Medium",
//                                     "High"
//                                   ],
//                                   onChanged: (value) {
//                                     buildYourEventController.complexity.value =
//                                         value ?? "";
//                                     fieldsList.asMap().forEach((index, field) {
//                                       field['complexity'] = value;
//                                     });
//                                   },
//                                   heading: "Complexity",
//                                   selectedValue:
//                                       buildYourEventController.complexity.value,
//                                 ),
//                               ),
//                             ],
//                           );
//                         }),
//                         SizedBox(height: 0.5.h),
//                         CustomDropdownButton(
//                           items: const [
//                             "Blacks (Shorts OK)",
//                             "Tech Blacks",
//                             "Dress Blacks",
//                             "Show Blacks"
//                           ],
//                           onChanged: (value) {
//                             buildYourEventController.attire.value = value ?? "";
//                             fieldsList.asMap().forEach((index, field) {
//                               field['attire'] = value;
//                             });
//                           },
//                           heading: "Attire",
//                           selectedValue: buildYourEventController.attire.value,
//                           suggestion: "Select Attire",
//                         ),
//                         SizedBox(height: 0.5.h),
//                         CustomTextField(
//                           controller: additionalCommentController,
//                           heading: "Additional Comment",
//                           hintText: "Type here...",
//                           textInputAction: TextInputAction.next,
//                           maxLength: 100,
//                           onChanged: (value) {
//                             fieldsList.asMap().forEach((index, field) {
//                               field['comments'] = value;
//                             });
//                             return value;
//                           },
//                         ),
//                         SizedBox(height: 1.5.h),
//                         Row(
//                           children: [
//                             Expanded(
//                               child: CustomButton(
//                                 onTap: () {
//                                   hitAddPositionApi(
//                                     startDate: startDate,
//                                     endDate: endDates,
//                                     additionalEntries: additionalEntriesList,
//                                     fieldsList: fieldsList,
//                                     eventId: eventId,
//                                     id: id,
//                                     buildYourEventController:
//                                         buildYourEventController,
//                                     adminController: adminController,
//                                     positionStartDateController:
//                                         positionStartDateController,
//                                     timeInController: timeInController,
//                                     timeEndController: timeEndController,
//                                     quantityController: quantityController,
//                                     attireController: attireController,
//                                     additionalCommentController:
//                                         additionalCommentController,
//                                     clearFields: clearFields,
//                                     clearAllDates: clearAllDates,
//                                   );
//                                 },
//                                 color: pinkColor,
//                                 title: "Add Position",
//                               ),
//                             ),
//                             SizedBox(width: 4.w),
//                             Expanded(
//                               child: CustomStrokeBtn(
//                                 onTap: () {
//                                   Get.back();
//                                   adminController.isTBDEnable(false);
//                                   adminController.isPickTimeEnable(true);
//                                   buildYourEventController.selectedPositions
//                                       .clear();
//                                   buildYourEventController
//                                       .addAllDatesofSession(false);
//                                   clearFields();
//                                   clearAllDates();
//                                   buildYourEventController.isTBDEnable(false);
//                                   buildYourEventController
//                                       .isPickTimeEnable(true);
//                                 },
//                                 title: "Cancel",
//                               ),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                   );
//                 }),
//               ),
//             ),
//           );
//         }),
//       ),
//     ).then((e) {
//       adminController.isTBDEnable(false);
//       adminController.isPickTimeEnable(true);
//       buildYourEventController.selectedPositions.clear();
//       buildYourEventController.addAllDatesofSession(false);
//       clearFields();
//       clearAllDates();
//       buildYourEventController.isTBDEnable(false);
//       buildYourEventController.isPickTimeEnable(true);
//     });
//   }

//   static Future<void> hitAddPositionApi({
//     required String startDate,
//     required String endDate,
//     required List<dynamic> additionalEntries,
//     required List<dynamic> fieldsList,
//     required String eventId,
//     required String id,
//     required BuildYourEventController buildYourEventController,
//     required AdminApprovedEventAndPositionsController adminController,
//     required TextEditingController positionStartDateController,
//     required TextEditingController timeInController,
//     required TextEditingController timeEndController,
//     required TextEditingController quantityController,
//     required TextEditingController attireController,
//     required TextEditingController additionalCommentController,
//     required Function() clearFields,
//     required Function() clearAllDates,
//   }) async {
//     String eventTimezone =
//         adminController.newRequestDetailModel.value.eventData?.eventTimeZone ??
//             "UTC";
//     if (buildYourEventController.selectedPositions.isEmpty) {
//       CustomWidgets.errorSnackBar(content: "Please select position");
//       return;
//     }
//     List positions = [];
//     List<String> sessionDates = [];

//     if (buildYourEventController.addAllDatesofSession.value) {
//       DateTime startDateNew = DateTime.parse(startDate);
//       DateTime endDateNew = DateTime.parse(endDate);
//       for (DateTime date = startDateNew;
//           date.isBefore(endDateNew) || date.isAtSameMomentAs(endDateNew);
//           date = date.add(const Duration(days: 1))) {
//         sessionDates.add(DateFormat('yyyy-MM-dd').format(date));
//       }
//     }

//     void processItems(
//         List<dynamic> items, List<bool> tbdList, bool isAdditional) {
//       for (int index = 0; index < items.length; index++) {
//         var item = items[index];
//         if (index >= tbdList.length) {
//           CustomWidgets.errorSnackBar(
//               content: "Internal error: TBD data mismatch");
//           return;
//         }

//         final isTBD = tbdList[index];

//         if (item["startDateController"].text.trim().isEmpty &&
//             sessionDates.isEmpty) {
//           CustomWidgets.errorSnackBar(content: "Please select start date");
//           return;
//         }

//         List<String> datesToProcess;
//         if (isAdditional) {
//           datesToProcess = [
//             DateFormat('yyyy-MM-dd').format(DateFormat('E MM/dd/yyyy')
//                 .parse(item['startDateController'].text))
//           ];
//         } else {
//           datesToProcess = sessionDates.isNotEmpty
//               ? sessionDates
//               : [
//                   DateFormat('yyyy-MM-dd').format(DateFormat('E MM/dd/yyyy')
//                       .parse(item['startDateController'].text))
//                 ];
//         }

//         if (item["quantityController"].text.trim().isEmpty) {
//           CustomWidgets.errorSnackBar(content: "Please enter quantity");
//           return;
//         }
//         for (var pos in buildYourEventController.selectedPositions) {
//           for (String startDate in datesToProcess) {
//             String timeIn = "";
//             String timeOut = "";

//             if (!isTBD) {
//               if (item['timeInController'].text.trim().isEmpty) {
//                 CustomWidgets.errorSnackBar(content: "Please select time in");
//                 return;
//               }
//               if (item['timeEndController'].text.trim().isEmpty) {
//                 CustomWidgets.errorSnackBar(content: "Please select time end");
//                 return;
//               }

//               timeIn = CustomWidgets.convertToUtc(item['timeInController'].text,
//                   DateTime.parse(startDate), eventTimezone);
//               timeOut = CustomWidgets.convertToUtc(
//                   item['timeEndController'].text,
//                   DateTime.parse(startDate),
//                   eventTimezone);

//               DateTime parsedTimeIn =
//                   DateFormat("hh:mm a").parse(item['timeInController'].text);
//               DateTime parsedTimeOut =
//                   DateFormat("hh:mm a").parse(item['timeEndController'].text);

//               bool isOverNightShift = item['isOvernight'].value;

//               if (!isOverNightShift && parsedTimeOut.isBefore(parsedTimeIn)) {
//                 CustomWidgets.errorSnackBar(
//                     content:
//                         "Time Out must be greater than or equal to Time In");
//                 return;
//               }
//             } else {
//               if (item["numberOfHoursController"].text.trim().isEmpty) {
//                 CustomWidgets.errorSnackBar(
//                     content: "Please enter number of hours");
//                 return;
//               }
//             }

//             positions.add({
//               "positionId": pos.sId ?? "",
//               "positionName": pos.positionName ?? "",
//               "startDate": startDate,
//               "timeIn": isTBD ? "TBD" : timeIn,
//               "timeOut": isTBD ? "TBD" : timeOut,
//               "numberOfHours":
//                   isTBD ? item['numberOfHoursController'].text : null,
//               "quantity": int.parse(item["quantityController"].text),
//               "complexity":
//                   buildYourEventController.complexity.value.toLowerCase(),
//               "selectOption": buildYourEventController.radioOption.value == -1
//                   ? "NA"
//                   : buildYourEventController.radioOption.value == 0
//                       ? "meal provided"
//                       : "1 hour walk away",
//               "additionalComments": additionalCommentController.text.trim(),
//               "attire": buildYourEventController.attire.value,
//               'overNightShift': item['isOvernight'].value,
//             });
//           }
//         }
//       }
//     }

//     if (fieldsList.isNotEmpty) {
//       processItems(fieldsList, buildYourEventController.isTBDEnables1, false);
//     }

//     if (additionalEntries.isNotEmpty) {
//       processItems(additionalEntries,
//           buildYourEventController.isAdditionalTBDEnables1, true);
//     }

//     var map = {"positions": positions};

//     CustomWidgets.showLoader();
//     adminController.eventId.value = eventId;
//     await DioClient()
//         .post("${ApiUrls.addMultiplePositions}/$id", map)
//         .then((value) async {
//       CustomWidgets.hideLoader();
//       if (value != null) {
//         var response = SingleResponse<PositionsInfoModel>.fromJson(
//           value.data,
//           (json) => PositionsInfoModel.fromJson(json),
//         );
//         if (response.success ?? false) {
//           UserModel userModel = Get.find<Storage>().restoreUserData();
//           await DioClient().put(
//             "${ApiUrls.addLog}/${adminController.eventId.value}",
//             {
//               "actionById": userModel.id,
//               "positionId": buildYourEventController.positionData.value.sId,
//               "description":
//                   "${buildYourEventController.positionData.value.positionName} position is added",
//             },
//           );

//           positionStartDateController.text = "";
//           timeInController.text = "";
//           timeEndController.text = "";
//           quantityController.text = "";
//           attireController.text = "";
//           additionalCommentController.text = "";
//           buildYourEventController.radioOption.value = -1;
//           buildYourEventController.radioOptionEdit.value = -1;
//           buildYourEventController.positionData.value =
//               Positions(positionName: "");
//           Get.back();
//           CustomWidgets.successSnackBar(content: "Position Added");
//           buildYourEventController.positionDataList.clear();
//           buildYourEventController.attire.value = "";
//           buildYourEventController.overnight.value = false;
//           clearFields();
//           clearAllDates();
//           buildYourEventController.complexity.value = "";
//           buildYourEventController.isTBDEnable(false);
//           buildYourEventController.isPickTimeEnable(true);
//           adminController.isTBDEnable(false);
//           adminController.isPickTimeEnable(true);
//           buildYourEventController.addAllDatesofSession(false);

//           Get.back();
//           adminController.hitGetSessionApprovedEstimatePositions(id);
//           adminController.fetchSessionPositions(eventIds: eventId);
//           adminController.filteredSessionPositions.refresh();
//           adminController.updateAppliedRateControllers(
//               id, adminController.filteredSessionPositions[id] ?? []);
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//           Get.back();
//         }
//       }
//     });
//   }
// }
