// import 'package:dropdown_button2/dropdown_button2.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:interval_time_picker/interval_time_picker.dart';
// import 'package:interval_time_picker/models/visible_step.dart';
// import 'package:intl/intl.dart';
// import 'package:showphaze/network/model/qr_event_data_model.dart';
// import 'package:showphaze/ui/home/scan_qr/controller/scan_qr_controller.dart';
// import 'package:showphaze/utils/timezone_constants.dart';
// import 'package:showphaze/widgets/colors.dart';
// import 'package:showphaze/widgets/custom_button.dart';
// import 'package:showphaze/widgets/custom_storke_btn.dart';
// import 'package:showphaze/widgets/custom_text.dart';
// import 'package:showphaze/widgets/custom_text_field.dart';
// import 'package:showphaze/widgets/custom_widgets.dart';
// import 'package:sizer/sizer.dart';

// class ScanQrDetailDialog extends StatefulWidget {
//   const ScanQrDetailDialog({super.key});

//   @override
//   State<ScanQrDetailDialog> createState() => _ScanQrDetailDialogState();
// }

// class _ScanQrDetailDialogState extends State<ScanQrDetailDialog>
//     with TickerProviderStateMixin {
//   String? selectedDate;
//   final TextEditingController checkInController = TextEditingController();
//   final TextEditingController checkOutController = TextEditingController();
//   final TextEditingController mealBreakInController = TextEditingController();
//   final TextEditingController mealBreakOutController = TextEditingController();
//   final TextEditingController secondBreakInController = TextEditingController();
//   final TextEditingController secondBreakOutController =
//       TextEditingController();

//   final ScanQrController scanQrController = Get.put(ScanQrController());

//   String? selectedField;
//   String? selectedPosition;
//   String? lastPrepopulatedPosition;
//   String qrCodeScanTime = DateFormat('hh:mm a').format(DateTime.now());
//   bool showSecondBreak = false;

//   Set<String> disabledFields = {};
//   @override
//   Widget build(BuildContext context) {
//     return Obx(() {
//       final eventData = scanQrController.eventData;
//       final List<String> uniqueDates = (eventData.value.positions
//               ?.map<String>((item) => item.startDate.toString())
//               .toSet()
//               .toList()
//             ?..sort()) ??
//           [];

//       if (selectedDate == null && scanQrController.givenDate.value.isNotEmpty) {
//         selectedDate = scanQrController.givenDate.value;

//         final List filtered = (eventData.value.positions != null
//             ? (eventData.value.positions
//                     ?.where((item) => item.startDate == selectedDate)
//                     .toList() ??
//                 [])
//             : []);

//         if (filtered.length == 1) {
//           if (filtered[0] is PositionModel) {
//             selectedPosition = filtered[0].id;
//           } else {
//             selectedPosition = filtered[0]["_id"];
//           }
//         }
//       } else if (selectedDate == null && uniqueDates.isNotEmpty) {
//         // Add this new condition
//         selectedDate = uniqueDates[0]; // Auto-select 0th index date

//         final List filtered = (eventData.value.positions != null
//             ? (eventData.value.positions
//                     ?.where((item) => item.startDate == selectedDate)
//                     .toList() ??
//                 [])
//             : []);

//         if (filtered.length == 1) {
//           if (filtered[0] is PositionModel) {
//             selectedPosition = filtered[0].id;
//           } else {
//             selectedPosition = filtered[0]["_id"];
//           }
//         }
//       }
//       // Filter positions based on the selected date
//       final List<PositionModel> filteredPositions = selectedDate != null
//           ? (eventData.value.positions ?? [])
//               .where((item) => item.startDate == selectedDate)
//               .toList()
//           : [];
//       print(filteredPositions);

//       if (selectedPosition != null &&
//           filteredPositions.isNotEmpty &&
//           lastPrepopulatedPosition != selectedPosition) {
//         final selectedPos = filteredPositions.firstWhere(
//           (pos) => pos.id == selectedPosition,
//           orElse: () => PositionModel(),
//         );

//         _prepopulateFields(selectedPos);
//         lastPrepopulatedPosition = selectedPosition; // Update the flag
//       }
//       return Container(
//         width: double.infinity,
//         margin: const EdgeInsets.all(15),
//         decoration: BoxDecoration(
//             color: blackColor,
//             borderRadius: BorderRadius.circular(6),
//             border: Border.all(color: pinkColor, width: 1)),
//         padding: const EdgeInsets.all(15),
//         child: SingleChildScrollView(
//           child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 const Center(
//                   child: CustomText(
//                     text: 'Log Hours',
//                     textColor: whiteColor,
//                     fontWeight: FontWeight.bold,
//                     textSize: 16,
//                     textAlign: TextAlign.center,
//                   ),
//                 ),
//                 const SizedBox(height: 16),
//                 Container(
//                   width: double.infinity,
//                   padding: const EdgeInsets.all(8.0),
//                   decoration: BoxDecoration(
//                     color: blackColor,
//                     borderRadius: BorderRadius.circular(8),
//                     border: Border.all(color: pinkColor),
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Center(
//                         child: CustomText(
//                           text: "Event: ${eventData.value.eventName ?? "N/A"}",
//                           textColor: pinkColor,
//                           textSize: 12,
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                       const SizedBox(height: 4),
//                       Center(
//                         child: CustomText(
//                           text:
//                               "Session: ${eventData.value.sessionName ?? "N/A"}",
//                           textColor: whiteColor,
//                           textSize: 11,
//                         ),
//                       ),
//                       const SizedBox(height: 4),
//                       const CustomText(
//                         text: "Date:",
//                         textColor: whiteColor,
//                         textSize: 10,
//                       ),
//                       const SizedBox(height: 4),
//                       Container(
//                         width: double.infinity,
//                         padding: const EdgeInsets.symmetric(vertical: 8),
//                         decoration: BoxDecoration(
//                           borderRadius: BorderRadius.circular(8),
//                           border: Border.all(color: whiteColor),
//                         ),
//                         child: DropdownButtonHideUnderline(
//                           child: DropdownButton2<String>(
//                             isDense: true,
//                             dropdownStyleData: DropdownStyleData(
//                               decoration: BoxDecoration(
//                                 border: Border.all(color: whiteColor),
//                                 borderRadius: BorderRadius.circular(8),
//                                 color: Colors.black,
//                               ),
//                             ),
//                             items: uniqueDates.isEmpty
//                                 ? [
//                                     const DropdownMenuItem<String>(
//                                       value: null,
//                                       enabled: false,
//                                       child: CustomText(
//                                         text: "No dates available",
//                                         textSize: 10,
//                                         textColor: Colors.grey,
//                                       ),
//                                     )
//                                   ]
//                                 : uniqueDates
//                                     .map<DropdownMenuItem<String>>((date) {
//                                     String formattedDate =
//                                         DateFormat('EEE MM/dd/yyyy')
//                                             .format(DateTime.parse(date));
//                                     return DropdownMenuItem<String>(
//                                       value: date,
//                                       child: CustomText(
//                                         text: formattedDate,
//                                         textSize: 10,
//                                         textColor: whiteColor,
//                                       ),
//                                     );
//                                   }).toList(),
//                             value: selectedDate,
//                             onChanged: (value) {
//                               setState(() {
//                                 selectedDate = value;
//                                 lastPrepopulatedPosition = null;
//                                 _clearAllControllers();

//                                 final List<dynamic> newFiltered =
//                                     (eventData.value.positions ?? [])
//                                         .where((item) =>
//                                             item.startDate == selectedDate)
//                                         .toList();

//                                 if (newFiltered.length == 1) {
//                                   if (newFiltered[0] is PositionModel) {
//                                     selectedPosition = newFiltered[0].id;
//                                   } else {
//                                     selectedPosition = newFiltered[0]["_id"];
//                                   }
//                                 } else {
//                                   selectedPosition =
//                                       null; // Reset if multiple positions
//                                 }
//                               });
//                               // if (filteredPositions.length == 1) {
//                               //   scanQrController.retrieveQRGenerateTimeLogs(
//                               //       filteredPositions[0]["_id"]);
//                               // }
//                             },
//                             hint: const Text(
//                               "Select Date",
//                               style: TextStyle(color: Colors.grey),
//                             ),
//                             style: const TextStyle(color: Colors.black),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       if (selectedDate != null)
//                         filteredPositions.length > 1
//                             ? Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   const CustomText(
//                                     text: "Select Position:",
//                                     textColor: whiteColor,
//                                     textSize: 10,
//                                   ),
//                                   const SizedBox(height: 4),
//                                   Container(
//                                     width: double.infinity,
//                                     padding:
//                                         const EdgeInsets.symmetric(vertical: 8),
//                                     decoration: BoxDecoration(
//                                       borderRadius: BorderRadius.circular(8),
//                                       border: Border.all(color: whiteColor),
//                                     ),
//                                     child: DropdownButtonHideUnderline(
//                                       child: DropdownButton2<String>(
//                                         isExpanded: true,
//                                         isDense: true,
//                                         dropdownStyleData: DropdownStyleData(
//                                           decoration: BoxDecoration(
//                                             border:
//                                                 Border.all(color: whiteColor),
//                                             borderRadius:
//                                                 BorderRadius.circular(8),
//                                             color: Colors.black,
//                                           ),
//                                         ),
//                                         items: filteredPositions.isEmpty
//                                             ? [
//                                                 const DropdownMenuItem<String>(
//                                                   value: null,
//                                                   enabled: false,
//                                                   child: CustomText(
//                                                     text:
//                                                         "No positions available",
//                                                     textSize: 10,
//                                                     textColor: Colors.grey,
//                                                   ),
//                                                 )
//                                               ]
//                                             : filteredPositions
//                                                 .map<DropdownMenuItem<String>>(
//                                                     (position) {
//                                                 return DropdownMenuItem<String>(
//                                                   value: position.id,
//                                                   child: CustomText(
//                                                     text:
//                                                         position.positionName ??
//                                                             "Unknown",
//                                                     textSize: 10,
//                                                     textColor: whiteColor,
//                                                   ),
//                                                 );
//                                               }).toList(),
//                                         value: selectedPosition,
//                                         onChanged: (value) {
//                                           setState(() {
//                                             selectedPosition = value;
//                                             lastPrepopulatedPosition = null;
//                                           });
//                                           // scanQrController
//                                           //     .retrieveQRGenerateTimeLogs(
//                                           //         value ?? "");
//                                         },
//                                         hint: const Text(
//                                           "Select Position",
//                                           style: TextStyle(color: Colors.grey),
//                                         ),
//                                         style: const TextStyle(
//                                             color: Colors.black),
//                                       ),
//                                     ),
//                                   ),
//                                   // SizedBox(
//                                   //   height: 1.5.h,
//                                   // ),
//                                   // if (scanQrController
//                                   //         .lastQRGenerateTime.isNotEmpty &&
//                                   //     scanQrController
//                                   //             .lastQRGenerateTime.value !=
//                                   //         '')
//                                   //   CustomText(
//                                   //     text:
//                                   //         "Last QR Generated for this position on: ${CustomWidgets.formattedStringDateAndTime(scanQrController.lastQRGenerateTime.value, false)}",
//                                   //     textColor: whiteColor,
//                                   //     textSize: 9,
//                                   //   ),
//                                 ],
//                               )
//                             : Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Row(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       const CustomText(
//                                         text: "Selected Position:",
//                                         textColor: whiteColor,
//                                         textSize: 10,
//                                       ),
//                                       const SizedBox(width: 4),
//                                       Expanded(
//                                         child: CustomText(
//                                           text: filteredPositions[0]
//                                                   .positionName ??
//                                               "",
//                                           textSize: 10,
//                                           textColor: whiteColor,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                   SizedBox(
//                                     height: 1.5.h,
//                                   ),
//                                   // if (scanQrController
//                                   //         .lastQRGenerateTime.isNotEmpty &&
//                                   //     scanQrController
//                                   //             .lastQRGenerateTime.value !=
//                                   //         '')
//                                   //   CustomText(
//                                   //     text:
//                                   //         "Last QR Generated for this position on: ${CustomWidgets.formattedStringDateAndTime(scanQrController.lastQRGenerateTime.value, false)}",
//                                   //     textColor: whiteColor,
//                                   //     textSize: 9,
//                                   //   ),
//                                 ],
//                               )
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 16),
//                 Container(
//                   width: double.infinity,
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(8),
//                       border: Border.all(color: whiteColor)),
//                   child: Column(
//                     children: [
//                       Row(
//                         children: [
//                           Expanded(
//                             child: _buildTimeField(
//                               'Check In',
//                               checkInController,
//                               whiteColor,
//                               'checkIn',
//                             ),
//                           ),
//                           const SizedBox(width: 8),
//                           Expanded(
//                             child: _buildTimeField(
//                               'Check Out',
//                               checkOutController,
//                               whiteColor,
//                               'checkOut',
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 8),
//                       const Padding(
//                         padding: EdgeInsets.symmetric(horizontal: 70.0),
//                         child: Divider(
//                           color: pinkColor,
//                         ),
//                       ),
//                       // const SizedBox(height: 8),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: _buildTimeField(
//                               '1st Break Start',
//                               mealBreakOutController,
//                               whiteColor,
//                               'mealBreakOut',
//                             ),
//                           ),
//                           const SizedBox(width: 8),
//                           Expanded(
//                             child: _buildTimeField(
//                               '1st Break End',
//                               mealBreakInController,
//                               whiteColor,
//                               'mealBreakIn',
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 8),
//                       // GestureDetector(
//                       //   onTap: () {
//                       //     setState(() {
//                       //       showSecondBreak = !showSecondBreak;
//                       //     });
//                       //   },
//                       //   child: Container(
//                       //     decoration: BoxDecoration(
//                       //       color: Colors.black.withOpacity(0.05),
//                       //       borderRadius: BorderRadius.circular(6),
//                       //       border: Border.all(color: pinkColor),
//                       //     ),
//                       //     padding: const EdgeInsets.symmetric(
//                       //         vertical: 8, horizontal: 12),
//                       //     child: Row(
//                       //       children: [
//                       //         Icon(
//                       //           showSecondBreak
//                       //               ? Icons.keyboard_arrow_down
//                       //               : Icons.keyboard_arrow_right,
//                       //           color: pinkColor,
//                       //         ),
//                       //         const SizedBox(width: 8),
//                       //         CustomText(
//                       //           text: "2nd Break",
//                       //           textColor: pinkColor,
//                       //           textSize: 12,
//                       //           fontWeight: FontWeight.bold,
//                       //         ),
//                       //       ],
//                       //     ),
//                       //   ),
//                       // ),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: _buildTimeField(
//                               '2nd Break Start',
//                               secondBreakOutController,
//                               whiteColor,
//                               'secondBreakOut',
//                             ),
//                           ),
//                           const SizedBox(width: 8),
//                           Expanded(
//                             child: _buildTimeField(
//                               '2nd Break End',
//                               secondBreakInController,
//                               whiteColor,
//                               'secondBreakIn',
//                             ),
//                           ),
//                         ],
//                       )
//                     ],
//                   ),
//                 ),
//                 // SizedBox(
//                 //   height: 2.h,
//                 // ),
//                 // Row(
//                 //   children: [
//                 //     CustomText(
//                 //       text: "QR code scan time: ",
//                 //       textColor: whiteColor,
//                 //       textSize: 12,
//                 //     ),
//                 //     InkWell(
//                 //       onTap: () {
//                 //         _selectTime(context, null, isFromQrTime: true);
//                 //       },
//                 //       child: Row(
//                 //         children: [
//                 //           CustomText(
//                 //             text:
//                 //                 qrCodeScanTime, // Now this will update properly
//                 //             textColor: whiteColor,
//                 //             textSize: 12,
//                 //             underline: true,
//                 //           ),
//                 //           SizedBox(
//                 //             width: 2.w,
//                 //           ),
//                 //           const Icon(
//                 //             Icons.edit,
//                 //             color: whiteColor,
//                 //             size: 16,
//                 //           )
//                 //         ],
//                 //       ),
//                 //     ),
//                 //   ],
//                 // ),
//                 SizedBox(
//                   height: 2.h,
//                 ),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: CustomStrokeBtn(
//                           onTap: () {
//                             Get.back();
//                           },
//                           title: "Cancel"),
//                     ),
//                     SizedBox(
//                       width: 2.w,
//                     ),
//                     Expanded(
//                         child: CustomButton(
//                             onTap: () async {
//                               if (selectedDate == null) {
//                                 // Handle case where no date is selected
//                                 Get.snackbar("Error",
//                                     "Please select a date before submitting");
//                                 return;
//                               }

//                               // Determine the correct position ID
//                               String? positionId;
//                               if (filteredPositions.length > 1) {
//                                 // If multiple positions exist, take the selected one
//                                 positionId = selectedPosition;
//                               } else if (filteredPositions.length == 1) {
//                                 // If only one position exists, take its ID automatically
//                                 positionId = filteredPositions[0].id;
//                               }

//                               if (positionId == null) {
//                                 // Handle case where no position is available
//                                 Get.snackbar("Error",
//                                     "No position available for the selected date");
//                                 return;
//                               }

//                               Map<String, dynamic> requestData = {
//                                 "sessionId": scanQrController.sessionId.value,
//                                 "id":
//                                     positionId, // Use dynamically assigned position ID
//                               };

//                               // Use the selected date instead of DateTime.now()
//                               DateTime submitDate = DateTime.now();
//                               if (selectedDate != null) {
//                                 try {
//                                   submitDate = DateTime.parse(selectedDate!);
//                                 } catch (e) {
//                                   log("Error parsing selectedDate: $e");
//                                 }
//                               }

//                               if (selectedField == 'checkIn') {
//                                 requestData["contractor_actualStart"] =
//                                     CustomWidgets.convertToUtc(
//                                         checkInController.text,
//                                         submitDate,
//                                         scanQrController.eventData.value
//                                                 .eventTimezone ??
//                                             "");
//                                 requestData["actualStart"] =
//                                     CustomWidgets.convertToUtc(
//                                         checkInController.text,
//                                         submitDate,
//                                         scanQrController.eventData.value
//                                                 .eventTimezone ??
//                                             "");
//                                 qrCodeScanTime = CustomWidgets.convertToUtc(
//                                     checkInController.text,
//                                     submitDate,
//                                     scanQrController
//                                             .eventData.value.eventTimezone ??
//                                         "");
//                               } else if (selectedField == 'checkOut') {
//                                 requestData["contractor_actualEnd"] =
//                                     CustomWidgets.convertToUtc(
//                                         checkOutController.text,
//                                         submitDate,
//                                         scanQrController.eventData.value
//                                                 .eventTimezone ??
//                                             "");
//                                 requestData["actualEnd"] =
//                                     CustomWidgets.convertToUtc(
//                                         checkOutController.text,
//                                         submitDate,
//                                         scanQrController.eventData.value
//                                                 .eventTimezone ??
//                                             "");
//                                 qrCodeScanTime = CustomWidgets.convertToUtc(
//                                     checkOutController.text,
//                                     submitDate,
//                                     scanQrController
//                                             .eventData.value.eventTimezone ??
//                                         "");
//                               } else if (selectedField == 'mealBreakOut') {
//                                 requestData["mealBreak"] =
//                                     CustomWidgets.convertToUtc(
//                                         mealBreakOutController.text,
//                                         submitDate,
//                                         scanQrController.eventData.value
//                                                 .eventTimezone ??
//                                             "");

//                                 requestData["contractor_firstBreak"] =
//                                     CustomWidgets.convertToUtc(
//                                         mealBreakOutController.text,
//                                         submitDate,
//                                         scanQrController.eventData.value
//                                                 .eventTimezone ??
//                                             "");
//                                 qrCodeScanTime = CustomWidgets.convertToUtc(
//                                     mealBreakOutController.text,
//                                     submitDate,
//                                     scanQrController
//                                             .eventData.value.eventTimezone ??
//                                         "");
//                               } else if (selectedField == 'mealBreakIn') {
//                                 requestData["mealBreakIn"] =
//                                     CustomWidgets.convertToUtc(
//                                         mealBreakInController.text,
//                                         submitDate,
//                                         scanQrController.eventData.value
//                                                 .eventTimezone ??
//                                             "");

//                                 requestData["contractor_afterFirstBreakIn"] =
//                                     CustomWidgets.convertToUtc(
//                                         mealBreakInController.text,
//                                         submitDate,
//                                         scanQrController.eventData.value
//                                                 .eventTimezone ??
//                                             "");
//                                 qrCodeScanTime = CustomWidgets.convertToUtc(
//                                     mealBreakInController.text,
//                                     submitDate,
//                                     scanQrController
//                                             .eventData.value.eventTimezone ??
//                                         "");
//                               } else if (selectedField == 'secondBreakIn') {
//                                 requestData["secondBreakIn"] =
//                                     CustomWidgets.convertToUtc(
//                                         secondBreakInController.text,
//                                         submitDate,
//                                         scanQrController.eventData.value
//                                                 .eventTimezone ??
//                                             "");

//                                 requestData["contractor_afterSecondBreakIn"] =
//                                     CustomWidgets.convertToUtc(
//                                         secondBreakInController.text,
//                                         submitDate,
//                                         scanQrController.eventData.value
//                                                 .eventTimezone ??
//                                             "");
//                                 qrCodeScanTime = CustomWidgets.convertToUtc(
//                                     secondBreakInController.text,
//                                     submitDate,
//                                     scanQrController
//                                             .eventData.value.eventTimezone ??
//                                         "");
//                               } else if (selectedField == 'secondBreakOut') {
//                                 requestData["secondBreakOut"] =
//                                     CustomWidgets.convertToUtc(
//                                         secondBreakOutController.text,
//                                         submitDate,
//                                         scanQrController.eventData.value
//                                                 .eventTimezone ??
//                                             "");

//                                 requestData["contractor_secondBreak"] =
//                                     CustomWidgets.convertToUtc(
//                                         secondBreakOutController.text,
//                                         submitDate,
//                                         scanQrController.eventData.value
//                                                 .eventTimezone ??
//                                             "");
//                                 qrCodeScanTime = CustomWidgets.convertToUtc(
//                                     secondBreakOutController.text,
//                                     submitDate,
//                                     scanQrController
//                                             .eventData.value.eventTimezone ??
//                                         "");
//                               }

//                               scanQrController.hitUpdateCheckInCheckOut({
//                                 "positions": [requestData]
//                               }, qrCodeScanTime).then((_) async {
//                                 var now = DateTime.parse(
//                                     filteredPositions.first.startDate ?? "");
//                                 // Don't use filteredPositions.first directly; use the selected position
//                                 PositionModel? selectedPos =
//                                     filteredPositions.firstWhere(
//                                   (pos) => pos.id == positionId,
//                                   orElse: () =>
//                                       PositionModel(), // Provide a default PositionModel or handle null
//                                 );
//                                 if (selectedPos.startDate != null) {
//                                   now = DateTime.parse(selectedPos.startDate!);
//                                 }
//                                 // UserModel userModel =
//                                 //     Get.find<Storage>().restoreUserData();
//                                 // Map previousValues = {
//                                 //   if (selectedField == 'checkIn')
//                                 //     "actualStart": selectedPos.actualStart,
//                                 //   if (selectedField == 'checkOut')
//                                 //     "actualEnd": selectedPos.actualEnd,
//                                 //   if (selectedField == 'mealBreakOut')
//                                 //     "mealBreak": selectedPos.firstBreak,
//                                 //   if (selectedField == 'mealBreakIn')
//                                 //     "mealBreakIn":
//                                 //         selectedPos.afterFirstBreakIn,
//                                 // };
//                                 // Map updatedValues = {
//                                 //   if (selectedField == 'checkIn')
//                                 //     "actualStart": CustomWidgets.convertToUtc(
//                                 //         checkInController.text.trim(),
//                                 //         now,
//                                 //         scanQrController.eventData.value
//                                 //                 .eventTimezone ??
//                                 //             ""),

//                                 //   if (selectedField == 'checkOut')
//                                 //     "actualEnd": CustomWidgets.convertToUtc(
//                                 //         checkOutController.text.trim(),
//                                 //         now,
//                                 //         scanQrController.eventData.value
//                                 //                 .eventTimezone ??
//                                 //             ""),

//                                 //   if (selectedField == 'mealBreakOut')
//                                 //     "mealBreak": CustomWidgets.convertToUtc(
//                                 //         mealBreakOutController.text.trim(),
//                                 //         now,
//                                 //         scanQrController.eventData.value
//                                 //                 .eventTimezone ??
//                                 //             ""),

//                                 //   // mealBreakOutController.text.trim(),
//                                 //   if (selectedField == 'mealBreakIn')
//                                 //     "mealBreakIn": CustomWidgets.convertToUtc(
//                                 //         mealBreakInController.text.trim(),
//                                 //         now,
//                                 //         scanQrController.eventData.value
//                                 //                 .eventTimezone ??
//                                 //             ""),
//                                 //   // mealBreakInController.text.trim(),
//                                 //   "QRGenerateTime": qrCodeScanTime,
//                                 //   "actionById": userModel.id,
//                                 //   "userId": userModel.id,
//                                 //   "sessionId": scanQrController.sessionId.value,
//                                 //   "description":
//                                 //       "$selectedField log updated by ${userModel.firstName} ${userModel.lastName}",
//                                 //   "eventId": scanQrController.eventId.value,
//                                 //   "positionId": positionId,
//                                 // };
//                                 // await DioClient().put(
//                                 //   "${ApiUrls.addEditLogV2}/${scanQrController.eventId.value}",
//                                 //   {
//                                 //     "logData": [
//                                 //       {
//                                 //         "actionById": userModel.id,
//                                 //         "description":
//                                 //             "$selectedField log updated by ${userModel.firstName} ${userModel.lastName}",
//                                 //         "userId": userModel.id,
//                                 //         "eventId":
//                                 //             scanQrController.eventId.value,
//                                 //         "positionId": positionId,
//                                 //         "sessionId":
//                                 //             scanQrController.sessionId.value,
//                                 //         "updatedValues": updatedValues,
//                                 //         "previousValues": previousValues,
//                                 //       }
//                                 //     ]
//                                 //   },
//                                 // );
//                               });
//                             },
//                             color: pinkColor,
//                             title: "Submit"))
//                   ],
//                 )
//               ]),
//         ),
//       );
//     });
//   }

//   void _clearAllControllers() {
//     checkInController.clear();
//     checkOutController.clear();
//     mealBreakInController.clear();
//     mealBreakOutController.clear();
//     secondBreakInController.clear();
//     secondBreakOutController.clear();
//   }

//   void _prepopulateFields(PositionModel position) {
//     _clearAllControllers();
//     disabledFields.clear();

//     // Check In
//     if (position.contractorActualStart != null &&
//         position.contractorActualStart!.isNotEmpty) {
//       checkInController.text = CustomWidgets.utcToTimezone(
//         position.contractorActualStart!,
//         scanQrController.eventData.value.eventTimezone ?? "",
//         // TimezoneConstants.getCurrentTimezone()
//       );
//       disabledFields.add('checkIn');
//     }

//     // Check Out
//     if (position.contractorActualEnd != null &&
//         position.contractorActualEnd!.isNotEmpty) {
//       checkOutController.text = CustomWidgets.utcToTimezone(
//         position.contractorActualEnd!,
//         scanQrController.eventData.value.eventTimezone ?? "",
//         // TimezoneConstants.getCurrentTimezone()
//       );
//       disabledFields.add('checkOut');
//     }

//     // 1st Break Start (mealBreakOut corresponds to firstBreak)
//     if (position.contractorFirstBreak != null &&
//         position.contractorFirstBreak!.isNotEmpty) {
//       mealBreakOutController.text = CustomWidgets.utcToTimezone(
//         position.contractorFirstBreak!,
//         scanQrController.eventData.value.eventTimezone ?? "",
//         // TimezoneConstants.getCurrentTimezone()
//       );
//       disabledFields.add('mealBreakOut');
//     }

//     // 1st Break End (mealBreakIn corresponds to afterFirstBreakIn)
//     if (position.contractorAfterFirstBreakIn != null &&
//         position.contractorAfterFirstBreakIn!.isNotEmpty) {
//       mealBreakInController.text = CustomWidgets.utcToTimezone(
//         position.contractorAfterFirstBreakIn!,
//         scanQrController.eventData.value.eventTimezone ?? "",
//         // TimezoneConstants.getCurrentTimezone()
//       );
//       disabledFields.add('mealBreakIn');
//     }

//     // 2nd Break Start (secondBreakOut corresponds to secondBreak)
//     if (position.contractorSecondBreak != null &&
//         position.contractorSecondBreak!.isNotEmpty) {
//       secondBreakOutController.text = CustomWidgets.utcToTimezone(
//         position.contractorSecondBreak!,
//         scanQrController.eventData.value.eventTimezone ?? "",
//         // TimezoneConstants.getCurrentTimezone()
//       );
//       disabledFields.add('secondBreakOut');
//     }

//     // 2nd Break End (secondBreakIn corresponds to afterSecondBreakIn)
//     if (position.contractorAfterSecondBreakIn != null &&
//         position.contractorAfterSecondBreakIn!.isNotEmpty) {
//       secondBreakInController.text = CustomWidgets.utcToTimezone(
//         position.contractorAfterSecondBreakIn!,
//         scanQrController.eventData.value.eventTimezone ?? "",
//         // TimezoneConstants.getCurrentTimezone()
//       );
//       disabledFields.add('secondBreakIn');
//     }
//   }

//   Widget _buildTimeField(String label, TextEditingController controller,
//       Color color, String fieldKey) {
//     final bool isFieldDisabled = disabledFields.contains(fieldKey);

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           mainAxisAlignment: MainAxisAlignment.start,
//           children: [
//             Radio<String>(
//               materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
//               fillColor: WidgetStatePropertyAll(
//                   isFieldDisabled ? Colors.grey : whiteColor),
//               value: fieldKey,
//               groupValue: selectedField,
//               onChanged: isFieldDisabled
//                   ? null
//                   : (String? value) {
//                       setState(() {
//                         // Clear previously selected field's text
//                         if (selectedField != null) {
//                           _clearPreviousField(selectedField!);
//                         }
//                         selectedField = value;
//                       });

//                       if (value != null) {
//                         controller.text = qrCodeScanTime;
//                       }
//                     },
//             ),
//             Expanded(
//               child: CustomText(
//                 text: label,
//                 textSize: 10,
//                 textColor: isFieldDisabled ? Colors.grey : color,
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 4),
//         CustomTextField(
//           controller: controller,
//           hintText: 'hh:mm aa',
//           borderColor: isFieldDisabled ? Colors.grey : pinkColor,
//           maxLines: 1,
//           readOnly: true,
//           enabled: !isFieldDisabled && selectedField == fieldKey,
//           onTap: () {
//             if (!isFieldDisabled && selectedField == fieldKey) {
//               _selectTime(context, controller);
//             }
//             return null;
//           },
//         ),
//       ],
//     );
//   }

//   void _clearPreviousField(String field) {
//     // Don't clear disabled fields
//     if (disabledFields.contains(field)) {
//       return;
//     }

//     switch (field) {
//       case 'checkIn':
//         checkInController.clear();
//         break;
//       case 'checkOut':
//         checkOutController.clear();
//         break;
//       case 'mealBreakIn':
//         mealBreakInController.clear();
//         break;
//       case 'mealBreakOut':
//         mealBreakOutController.clear();
//         break;
//       case 'secondBreakIn':
//         secondBreakInController.clear();
//         break;
//       case 'secondBreakOut':
//         secondBreakOutController.clear();
//         break;
//     }
//   }

//   Future<void> _selectTime(
//       BuildContext context, TextEditingController? timeController,
//       {bool isFromQrTime = false}) async {
//     TimeOfDay? pickedTime = await showIntervalTimePicker(
//       // interval: 30,
//       context: context,
//       initialTime: TimeOfDay.now(),
//       visibleStep: VisibleStep.thirtieths,
//     );

//     if (pickedTime != null) {
//       final now = DateTime.now();
//       final dt = DateTime(
//           now.year, now.month, now.day, pickedTime.hour, pickedTime.minute);
//       final format = DateFormat("hh:mm a");

//       setState(() {
//         if (isFromQrTime) {
//           qrCodeScanTime = format.format(dt);
//         } else if (timeController != null) {
//           timeController.text = format.format(dt);
//         }
//       });
//     }
//   }
// }

// void showScannerDetailDialog() {
//   final context = Get.context;
//   if (context == null || !context.mounted) {
//     // Retry after delay
//     Future.delayed(const Duration(milliseconds: 300), showScannerDetailDialog);
//     return;
//   }

//   if (Get.isDialogOpen == true) {
//     Get.back(); // Close any existing dialog
//   }
//   showDialog(
//       context: context,
//       barrierDismissible: true,
//       useRootNavigator: false,
//       builder: (builder) {
//         return const Dialog(
//           insetPadding: EdgeInsets.zero,
//           backgroundColor: Colors.black,
//           child: ScanQrDetailDialog(),
//         );
//       });
// }
