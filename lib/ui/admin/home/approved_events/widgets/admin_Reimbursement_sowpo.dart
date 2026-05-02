import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/sow_detail_model.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_and_positions_controller.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_sow_and_po_controller.dart';
import 'package:showphaze/ui/home/schedule/controller/schedule_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class AdminReimbursementSOW extends StatefulWidget {
  const AdminReimbursementSOW({
    super.key,
  });

  @override
  _AdminReimbursementSOWState createState() => _AdminReimbursementSOWState();
}

class _AdminReimbursementSOWState extends State<AdminReimbursementSOW> {
  ScheduleController scheduleController = Get.put(ScheduleController());
  // final submittedEventsController = Get.put(SubmittedEventsController());
  AdminSowAndPoController adminSowAndPoController =
      Get.put(AdminSowAndPoController());

  DateTime _selectedDate = DateTime.now();

  PositionDataModel positionsDetails = PositionDataModel();
  ContractorDetails contractorDetails = ContractorDetails();

  @override
  void initState() {
    // Initialize the AdminApprovedEventAndPositionsController
    Get.put(AdminApprovedEventAndPositionsController());

    adminSowAndPoController.preExistingRecordsSow.value =
        Get.arguments['reimbursementData'];
    positionsDetails = Get.arguments['positionData'];
    contractorDetails = Get.arguments['ConractorData'];
    Get.find<AdminApprovedEventAndPositionsController>().sessionId.value =
        Get.arguments['sessionId'];
    Get.find<AdminApprovedEventAndPositionsController>().eventId.value =
        Get.arguments['eventId'];
    // _preExistingRecords = Get.arguments['reReimbursement'];
    // scheduleDetailModel = Get.arguments['scheduleDetailModel'];

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      // appBar: CustomWidgets.customAppBar(
      //   title: "Reimbursement Records",
      //   actions: [],
      //   color: Colors.transparent,
      // ),
      body: SafeArea(
        child: CustomBackgroundContainer(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  CommonToolBar(),
                  SizedBox(
                    height: 1.5.h,
                  ),
                  RefreshIndicator(
                    backgroundColor: pinkColor,
                    color: whiteColor,
                    onRefresh: () async {
                      // submittedEventsController.hitGetScheduleDetailApi();
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              CustomText(
                                text: "Reimbursement Records",
                                textColor: whiteColor,
                                textAlign: TextAlign.center,
                              ),
                              // IconButton(
                              //   style: ElevatedButton.styleFrom(
                              //     backgroundColor: pinkColor,
                              //   ),
                              //   onPressed: () {
                              //     _addReimbursementForm();
                              //   },
                              //   icon: const Icon(Icons.add_card),
                              // ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildHeaderInfo(),
                        SizedBox(height: 4.h),
                        Obx(() => _buildReimbursementList()),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderInfo() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text.rich(TextSpan(children: [
            const TextSpan(
                text: "Position Name: ",
                style: TextStyle(color: nameColor, fontSize: 14)),
            TextSpan(
                text: positionsDetails.positionName ?? '',
                style: const TextStyle(color: whiteColor, fontSize: 14))
          ])),
        ),
        Expanded(
          child: Text.rich(TextSpan(children: [
            const TextSpan(
                text: "Contractor Name: ",
                style: TextStyle(color: nameColor, fontSize: 14)),
            TextSpan(
                text: (contractorDetails.contractorName != null &&
                        contractorDetails.contractorName!.isNotEmpty)
                    ? (contractorDetails.profileId != null &&
                            contractorDetails.profileId!.isNotEmpty
                        ? "${contractorDetails.contractorName} (${contractorDetails.profileId})"
                        : contractorDetails.contractorName!)
                    : '',
                style: const TextStyle(color: whiteColor, fontSize: 14))
          ])),
        ),
      ],
    );
  }

  Widget _buildReimbursementList() {
    adminSowAndPoController.allRecords = RxList<ReimbursementModel>([
      // ...List.generate(
      //   adminSowAndPoController.preExistingRecordsSow.length,
      //   (index) => ReImbursement(
      //     reImbursementStatus: "draft",
      //     claimAmount: 0,
      //     notes: '',
      //     expanseDate: '',
      //     reImbursementType: 'draft',
      //   ),
      // ),
      ...adminSowAndPoController.preExistingRecordsSow,
    ]);

    return Obx(
      () => ListView.builder(
        shrinkWrap: true,
        reverse: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: adminSowAndPoController.allRecords.length,
        itemBuilder: (context, index) {
          bool isPreExisting =
              index < adminSowAndPoController.preExistingRecordsSow.length;

          return Padding(
            padding: const EdgeInsets.only(bottom: 20.0),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                _buildReimbursementForm(
                  index,
                  isPreExisting: isPreExisting,
                ),
                // if (!isPreExisting)
                //   Positioned(
                //     top: -20,
                //     right: -20,
                //     child: IconButton(
                //       style: IconButton.styleFrom(
                //         padding: EdgeInsets.zero,
                //         backgroundColor: pinkColor,
                //         minimumSize: Size(8.w, 4.h),
                //       ),
                //       onPressed: () {
                //         setState(() {
                //           if (submittedEventsController.formCount.value > 0) {
                //             submittedEventsController.formCount.value--;
                //           }
                //         });
                //       },
                //       icon: const Icon(
                //         Icons.close,
                //         color: whiteColor,
                //       ),
                //     ),
                //   ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildReimbursementForm(int index, {required bool isPreExisting}) {
    bool isPreExisting =
        index < adminSowAndPoController.preExistingRecordsSow.length;

    bool isAccpted = adminSowAndPoController
            .preExistingRecordsSow[index].reImbursementStatus ==
        "Accepted";
    bool isRejected = adminSowAndPoController
            .preExistingRecordsSow[index].reImbursementStatus ==
        "Rejected";

    String imageUrl = "";
    if (index >= adminSowAndPoController.amountControllers.length) {
      adminSowAndPoController.amountControllers.add(TextEditingController());
      adminSowAndPoController.reimbursementCategoryConrollers
          .add(TextEditingController());
      adminSowAndPoController.approvedAmountConrollers
          .add(TextEditingController());
      adminSowAndPoController.notesControllers.add(TextEditingController());
      adminSowAndPoController.dropDownTextControllers
          .add(TextEditingController());
      adminSowAndPoController.selectDateControllers
          .add(TextEditingController());
    }
    if (isPreExisting) {
      adminSowAndPoController.selectedTypes.add(adminSowAndPoController
          .preExistingRecordsSow[index].reImbursementType!);
      adminSowAndPoController.amountControllers[index].text =
          adminSowAndPoController.preExistingRecordsSow[index].claimAmount
              .toString();
      adminSowAndPoController.reimbursementCategoryConrollers[index].text =
          adminSowAndPoController
              .preExistingRecordsSow[index].reImbursementCategoryType
              .toString();
      adminSowAndPoController.notesControllers[index].text =
          adminSowAndPoController.preExistingRecordsSow[index].notes ?? '';
      adminSowAndPoController.approvedAmountConrollers[index].text =
          adminSowAndPoController.preExistingRecordsSow[index].approvedAmount ==
                  0
              ? adminSowAndPoController.preExistingRecordsSow[index].claimAmount
                  .toString()
              : adminSowAndPoController
                  .preExistingRecordsSow[index].approvedAmount
                  .toString();
      if (adminSowAndPoController.preExistingRecordsSow[index].explanation !=
          null) {
        adminSowAndPoController.dropDownTextControllers[index].text =
            adminSowAndPoController.preExistingRecordsSow[index].explanation ??
                '';
      }
      if (adminSowAndPoController
              .preExistingRecordsSow[index].gearDescription !=
          null) {
        adminSowAndPoController.dropDownTextControllers[index].text =
            adminSowAndPoController
                    .preExistingRecordsSow[index].gearDescription ??
                '';
      }
      adminSowAndPoController.selectDateControllers[index].text =
          CustomWidgets.formattedStringDate(adminSowAndPoController
                  .preExistingRecordsSow[index].expanseDate ??
              '');
      imageUrl = adminSowAndPoController
                  .preExistingRecordsSow[index].parkingImage?.isNotEmpty ==
              true
          ? adminSowAndPoController
                  .preExistingRecordsSow[index].parkingImage!.first.url ??
              ''
          : '';
    } else {
      // submittedEventsController.selectedTypes.add('');
      // submittedEventsController.amountControllers[index].clear();
      // submittedEventsController.notesControllers[index].clear();
      // submittedEventsController.selectDateControllers[index].clear();
    }

    return ExpansionTile(
      childrenPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      shape: RoundedRectangleBorder(
          side: const BorderSide(color: pinkColor),
          borderRadius: BorderRadius.circular(8)),
      collapsedShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: pinkColor)),
      collapsedBackgroundColor: dimGray.withOpacity(0.7),
      backgroundColor: Colors.transparent,
      iconColor: pinkColor,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            text: isPreExisting
                ? adminSowAndPoController.preExistingRecordsSow[index]
                        .reImbursementCategoryType ??
                    ''
                : '',
            textColor: whiteColor,
            textSize: 11,
          ),
          SizedBox(
            width: 2.w,
          ),
          CustomText(
            text: isPreExisting
                ? CustomWidgets.formattedStringDate(adminSowAndPoController
                            .preExistingRecordsSow[index].expanseDate ??
                        '') ??
                    ''
                : '',
            textColor: whiteColor,
            textSize: 11,
          ),
          SizedBox(
            width: 2.w,
          ),
          // Container(
          //   padding: const EdgeInsets.symmetric(horizontal: 15),
          //   decoration: BoxDecoration(
          //       color: whiteColor,
          //       shape: BoxShape.rectangle,
          //       borderRadius: BorderRadius.circular(8)),
          //   child: CustomText(
          //     text: isPreExisting
          //         ? adminSowAndPoController.preExistingRecordsSow[index]['status']
          //         : 'draft',
          //     textColor: blackColor,
          //     textSize: 12,
          //   ),
          // ),
          Expanded(
            child: getStatusWidget(isPreExisting
                ? adminSowAndPoController
                        .preExistingRecordsSow[index].reImbursementStatus ??
                    ''
                : ""),
          )
        ],
      ),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CustomText(
              text: "Reimbursement ID: ",
              textColor: whiteColor,
              // fontWeight: FontWeight.w500,
              textSize: 10,
            ),
            CustomText(
              text:
                  " ${isPreExisting ? adminSowAndPoController.preExistingRecordsSow[index].id ?? 'N/A' : 'N/A'}",
              textColor: whiteColor,
              textSize: 10,
            ),
          ],
        ),
        const SizedBox(height: 8),
        _buildDropdownField(index, isPreExisting),
        const SizedBox(height: 8),
        _buildDatePicker(index, isPreExisting),
        const SizedBox(height: 8),
        _buildAmountField(index, isPreExisting),
        const SizedBox(height: 8),
        if (adminSowAndPoController
                .preExistingRecordsSow[index].reImbursementStatus !=
            "Rejected")
          _buildApprovedAmountField(
            index,
            isAccpted,
          ),
        const SizedBox(height: 8),
        _buildNotesField(index, isPreExisting),
        const SizedBox(height: 8),
        if (imageUrl.isNotEmpty)
          if (isPreExisting) _buildImageViewField(index, imageUrl)
        // else
        //   _buildImageField(index),
        ,
        const SizedBox(height: 16),
        if (!isAccpted)
          if (!isRejected)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                CustomButton(
                    width: 40.w,
                    onTap: () async {
                      // if (submittedEventsController.selectedImages.isEmpty) {
                      //   CustomWidgets.errorSnackBar(
                      //       content: "Atleast one image is required");
                      // } else {
                      // submittedEventsController
                      //     .hitaddReimbursement(
                      //         index,
                      //         submittedEventsController.sessionId.value,
                      //         submittedEventsController.positionId.value)
                      //     .then((_) {
                      //   setState(() {});
                      // });
                      // }
                      // _showAcceptDialog(index,
                      //     id: positionsDetails.sId,
                      //     sessionId: submittedEventsController.sessionId.value,
                      //     reimbursementId: submittedEventsController
                      //         .preExistingRecords[index].id);
                    },
                    color: greenColor,
                    title: "Accept"),
                SizedBox(
                  width: 1.w,
                ),
                CustomButton(
                    width: 40.w,
                    onTap: () async {
                      // if (submittedEventsController.selectedImages.isEmpty) {
                      //   CustomWidgets.errorSnackBar(
                      //       content: "Atleast one image is required");
                      // } else {
                      // submittedEventsController
                      //     .hitaddReimbursement(
                      //         index,
                      //         submittedEventsController.sessionId.value,
                      //         submittedEventsController.positionId.value)
                      //     .then((_) {
                      //   setState(() {});
                      // });
                      // }
                      // _showReasonDialog(index,
                      //     sessionId: submittedEventsController.sessionId.value,
                      //     id: positionsDetails.sId,
                      //     reimbursementId: submittedEventsController
                      //         .preExistingRecords[index].id);
                    },
                    color: redColor,
                    title: "Reject")
              ],
            ),
      ],
    );
  }

  // Dropdown field for reimbursement type
  Widget _buildDropdownField(int index, bool isPreExisting) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CustomText(
          text: " Type*",
          textColor: whiteColor,
          textSize: 12,
          fontWeight: FontWeight.w200,
        ),
        SizedBox(
          height: 1.h,
        ),
        DropdownButtonFormField<String>(
          value: adminSowAndPoController.selectedTypes[index].isEmpty
              ? null
              : adminSowAndPoController.selectedTypes[index],
          style: const TextStyle(
            color: whiteColor, // Text color for the selected item
          ),
          dropdownColor: blackColor,
          items: const [
            DropdownMenuItem(
              value: 'Parking',
              child: Text(
                'Parking',
                style: TextStyle(color: whiteColor),
              ),
            ),
            DropdownMenuItem(
              value: 'Equipment',
              child: Text(
                'Equipment',
                style: TextStyle(color: whiteColor),
              ),
            ),
            DropdownMenuItem(
              value: 'Other',
              child: Text(
                'Other',
                style: TextStyle(color: whiteColor),
              ),
            ),
          ],
          onChanged: isPreExisting
              ? null // Disable dropdown if `isPreExisting` is true
              : (value) {
                  setState(() {
                    adminSowAndPoController.selectedTypes[index] = value ?? '';
                  });
                },
          decoration: InputDecoration(
            hintText: "Type*",
            hintStyle: TextStyle(
              color: whiteColor.withAlpha(90),
              fontWeight: FontWeight.w400,
              fontSize: isTab() ? 8.sp : 12.sp,
            ),
            enabledBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: pinkColor),
            ),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: pinkColor),
            ),
            border: const OutlineInputBorder(
                borderSide: BorderSide(color: pinkColor)),
          ),
        ),
        if (adminSowAndPoController.selectedTypes[index] == 'Equipment') ...[
          const SizedBox(height: 8),
          _buildDescriptionField(index, isPreExisting),
        ] else if (adminSowAndPoController.selectedTypes[index] == 'Other') ...[
          const SizedBox(height: 8),
          _buildExplanationField(index, isPreExisting),
        ],
      ],
    );
  }

  Widget getStatusWidget(String status) {
    Color backgroundColor = Colors.white;
    Color textColor = blackColor;
    String displayStatus = 'Draft';

    if (status.isNotEmpty) {
      displayStatus = status;

      switch (status) {
        case 'Pending':
          backgroundColor = const Color(0xff343539);
          textColor = whiteColor;
          break;
        case 'Accepted':
          backgroundColor = Colors.green.withOpacity(0.5);
          textColor = greenColor;
          break;
        case 'Rejected':
          backgroundColor = redColor.withOpacity(0.4);
          textColor = redColor;
          break;
        default:
          backgroundColor = Colors.grey;
          break;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.rectangle,
          borderRadius: BorderRadius.circular(8)),
      child: CustomText(
        text: displayStatus,
        textColor: textColor,
        fontWeight: FontWeight.w600,
        textSize: 11,
        maxlines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildDatePicker(int index, bool isPreExisting) {
    return CustomTextField(
        controller: adminSowAndPoController.selectDateControllers[index],
        readOnly: true,
        onTap: isPreExisting
            ? null
            : () {
                _selectDate(context, index);
                return null;
              },
        heading: "Date of Expense*",
        borderColor: pinkColor,
        hintText: 'MM/DD/YYYY');
  }

  _selectDate(BuildContext context, int index) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime.now(),
        lastDate: DateTime(3000));
    if (picked != null && picked != _selectedDate) {
      _selectedDate = picked;
      adminSowAndPoController.selectDateControllers[index].text =
          CustomWidgets.formattedStringDate(_selectedDate.toIso8601String());
      adminSowAndPoController.update();
    }
  }

  Widget _buildAmountField(int index, bool isPreExisting) {
    return CustomTextField(
      readOnly: isPreExisting,
      controller: adminSowAndPoController.amountControllers[index],
      textInputType: TextInputType.number,
      heading: adminSowAndPoController
                  .preExistingRecordsSow[index].reImbursementStatus ==
              "Accepted"
          ? 'Claimed Amount*'
          : 'Amount*',
      hintText: '\$0',
      borderColor: pinkColor,
    );
  }

  Widget _buildDescriptionField(int index, bool isPreExisting) {
    return CustomTextField(
      readOnly: isPreExisting,
      controller: adminSowAndPoController.dropDownTextControllers[index],
      heading: 'Descriptions of Gear*',
      borderColor: pinkColor,
      hintText: 'Descriptions of Gear',
    );
  }

  Widget _buildExplanationField(int index, bool isPreExisting) {
    return CustomTextField(
      readOnly: isPreExisting,
      controller: adminSowAndPoController.dropDownTextControllers[index],
      heading: 'Explanation*',
      borderColor: pinkColor,
      hintText: 'Explanation',
    );
  }

  Widget _buildNotesField(int index, bool isPreExisting) {
    return CustomTextField(
      readOnly: isPreExisting,
      controller: adminSowAndPoController.notesControllers[index],
      heading: 'Notes',
      borderColor: pinkColor,
      hintText: 'Add notes here',
    );
  }

  Widget _buildApprovedAmountField(int index, bool isPreExisting) {
    return CustomTextField(
      readOnly: isPreExisting,
      controller: adminSowAndPoController.approvedAmountConrollers[index],
      heading: 'Approved Amount',
      borderColor: pinkColor,
      hintText: 'Add notes here',
    );
  }

  // Widget _buildImageField(int index) {
  //   return Row(
  //     crossAxisAlignment: CrossAxisAlignment.center,
  //     children: [
  //       CustomText(
  //         text: "Images*",
  //         textColor: whiteColor,
  //         textSize: 12,
  //       ),
  //       SizedBox(
  //         width: 2.w,
  //       ),
  //       IconButton(
  //           style: ElevatedButton.styleFrom(
  //             backgroundColor: pinkColor,
  //           ),
  //           onPressed: () async {
  //             submittedEventsController.selectImage();
  //           },
  //           icon: const Icon(
  //             Icons.add_photo_alternate,
  //             color: whiteColor,
  //           ))
  //     ],
  //   );
  // }
  // Widget _buildImageField(int index) {
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       Row(
  //         crossAxisAlignment: CrossAxisAlignment.center,
  //         children: [
  //           CustomText(
  //             text: "Images*",
  //             textColor: whiteColor,
  //             textSize: 12,
  //           ),
  //           SizedBox(width: 2.w),
  //           IconButton(
  //             style: ElevatedButton.styleFrom(
  //               backgroundColor: pinkColor,
  //             ),
  //             onPressed: () async {
  //               await submittedEventsController.selectImage();
  //             },
  //             icon: const Icon(
  //               Icons.add_photo_alternate,
  //               color: whiteColor,
  //             ),
  //           ),
  //         ],
  //       ),
  //       const SizedBox(height: 12),
  //       Obx(() {
  //         return Wrap(
  //           spacing: 8,
  //           runSpacing: 8,
  //           children: submittedEventsController.selectedImages.map((image) {
  //             return GestureDetector(
  //               onTap: () {
  //                 _showImageDialog(image);
  //               },
  //               child: Stack(
  //                 clipBehavior: Clip.none,
  //                 children: [
  //                   Container(
  //                     decoration: BoxDecoration(
  //                         border: Border.all(color: pinkColor),
  //                         borderRadius: BorderRadius.circular(8)),
  //                     child: ClipRRect(
  //                       borderRadius: BorderRadius.circular(8),
  //                       child: Image.file(
  //                         image,
  //                         width: 60,
  //                         height: 60,
  //                         fit: BoxFit.cover,
  //                       ),
  //                     ),
  //                   ),
  //                   Positioned(
  //                     top: -20,
  //                     right: -20,
  //                     child: IconButton(
  //                       style: IconButton.styleFrom(
  //                         padding: EdgeInsets.zero,
  //                         backgroundColor: whiteColor,
  //                         minimumSize: Size(4.w, 2.h),
  //                       ),
  //                       icon: const Icon(
  //                         Icons.close,
  //                         color: darkGreyColor,
  //                       ),
  //                       onPressed: () {
  //                         submittedEventsController.selectedImages
  //                             .remove(image); // Remove image from RxList
  //                       },
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             );
  //           }).toList(),
  //         );
  //       }),
  //     ],
  //   );
  // }

  void _showImageDialog(File image) {
    Get.dialog(
      Dialog(
        backgroundColor: whiteColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  image,
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              ),
              // const SizedBox(height: 16),
              // ElevatedButton.icon(
              //   style: ElevatedButton.styleFrom(
              //     backgroundColor: pinkColor,
              //   ),
              //   onPressed: () async {
              //     await submittedEventsController.selectImage();
              //     Get.back(); // Close dialog after adding image
              //   },
              //   icon: const Icon(Icons.add_photo_alternate, color: whiteColor),
              //   label: const Text(
              //     "Add Another Image",
              //     style: TextStyle(color: whiteColor),
              //   ),
              // ),
              // const SizedBox(height: 8),
              // ElevatedButton.icon(
              //   style: ElevatedButton.styleFrom(
              //     backgroundColor: darkGreyColor,
              //   ),
              //   onPressed: () {
              //     Get.back(); // Close dialog
              //   },
              //   icon: const Icon(Icons.close, color: whiteColor),
              //   label: const Text(
              //     "Close",
              //     style: TextStyle(color: whiteColor),
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageViewField(int index, String imageUrl) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const CustomText(
          text: "Images*",
          textColor: whiteColor,
          textSize: 12,
        ),
        SizedBox(width: 2.w),
        GestureDetector(
          onTap: () {
            showDialog(
              context: context,
              builder: (context) => Dialog(
                backgroundColor: blackColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                  side: const BorderSide(color: pinkColor, width: 2),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          imageUrl,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Align(
                      //   alignment: Alignment.center,
                      //   child: TextButton(
                      //     onPressed: () => Navigator.of(context).pop(),
                      //     child: Text(
                      //       "Close",
                      //       style: TextStyle(
                      //         color: pinkColor,
                      //         fontWeight: FontWeight.bold,
                      //       ),
                      //     ),
                      //   ),
                      // ),
                    ],
                  ),
                ),
              ),
            );
          },
          child: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: pinkColor),
              image: DecorationImage(
                image: NetworkImage(imageUrl),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // void _addReimbursementForm() {
  //   setState(() {
  //     submittedEventsController.formCount.value++;
  //   });
  // }

  // void _showReasonDialog(
  //   index, {
  //   bool? isEdited,
  //   id,
  //   sessionId,
  //   reimbursementId,
  // }) {
  //   // TextEditingController controller = TextEditingController();

  //   showDialog(
  //     context: Get.context!,
  //     builder: (_) => AlertDialog(
  //       contentPadding: EdgeInsets.zero,
  //       insetPadding: EdgeInsets.zero,
  //       backgroundColor: Colors.black,
  //       content: Container(
  //         width: double.infinity,
  //         height: 38.h,
  //         margin: const EdgeInsets.all(15),
  //         decoration: BoxDecoration(
  //             color: blackColor,
  //             borderRadius: BorderRadius.circular(6),
  //             border: Border.all(color: pinkColor, width: 1)),
  //         padding: const EdgeInsets.all(15),
  //         child: Column(
  //           children: [
  //             CustomText(
  //               text: "Reason for the changes",
  //               textColor: whiteColor,
  //             ),
  //             SizedBox(
  //               height: 2.h,
  //             ),
  //             CustomTextField(
  //               controller: submittedEventsController.reasonController,
  //               heading: "Please enter your reason:",
  //               hintText: "State your reason here, within 200 characters",
  //               maxLines: 4,
  //             ),
  //             SizedBox(
  //               height: 2.5.h,
  //             ),
  //             Row(
  //               children: [
  //                 Expanded(
  //                     child: CustomButton(
  //                         onTap: () {
  //                           if (submittedEventsController.reasonController.text
  //                               .trim()
  //                               .isEmpty) {
  //                             CustomWidgets.errorSnackBar(
  //                                 content: "Reason is Required");
  //                             return;
  //                           } else {
  //                             Get.back();
  //                             Get.back();
  //                             // hitUpdateReimbursementRejectApi(index,
  //                             //     sessionId: sessionId,
  //                             //     id: id,
  //                             //     reimbursementId: reimbursementId);
  //                             // hitAddLogHoursApi(model, isEdited);
  //                           }
  //                         },
  //                         color: pinkColor,
  //                         title: "Save")),
  //                 SizedBox(
  //                   width: 2.w,
  //                 ),
  //                 Expanded(
  //                     child: CustomStrokeBtn(
  //                         onTap: () {
  //                           Get.back();
  //                         },
  //                         title: "Cancel"))
  //               ],
  //             )
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }

  // void _showAcceptDialog(
  //   index, {
  //   bool? isEdited,
  //   id,
  //   sessionId,
  //   reimbursementId,
  // }) {
  //   // TextEditingController controller = TextEditingController();

  //   showDialog(
  //     context: Get.context!,
  //     builder: (_) => AlertDialog(
  //       contentPadding: EdgeInsets.zero,
  //       insetPadding: EdgeInsets.zero,
  //       backgroundColor: Colors.black,
  //       content: Container(
  //         width: double.infinity,
  //         height: 20.h,
  //         margin: const EdgeInsets.all(15),
  //         decoration: BoxDecoration(
  //             color: blackColor,
  //             borderRadius: BorderRadius.circular(6),
  //             border: Border.all(color: pinkColor, width: 1)),
  //         padding: const EdgeInsets.all(15),
  //         child: Column(
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             CustomText(
  //               text: "Are you sure you want to approve the reimbursement?",
  //               textColor: whiteColor,
  //             ),
  //             SizedBox(
  //               height: 2.h,
  //             ),
  //             Row(
  //               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
  //               children: [
  //                 CustomButton(
  //                     width: 35.w,
  //                     onTap: () async {
  //                       // if (scheduleController.reasonController.text
  //                       //     .trim()
  //                       //     .isEmpty) {
  //                       //   CustomWidgets.errorSnackBar(
  //                       //       content: "Reason is Required");
  //                       //   return;
  //                       // } else {
  //                       //   Get.back();
  //                       //   Get.back();
  //                       //   // hitAddLogHoursApi(model, isEdited);
  //                       // }
  //                       await hitUpdateReimbursementApi(index,
  //                           id: id,
  //                           sessionId: sessionId,
  //                           reimbursementId: reimbursementId);
  //                     },
  //                     color: greenColor,
  //                     title: "Accept"),
  //                 CustomButton(
  //                     width: 35.w,
  //                     color: redColor,
  //                     onTap: () {
  //                       Get.back();
  //                     },
  //                     title: "Cancel")
  //               ],
  //             )
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }

  // hitUpdateReimbursementApi(
  //   index, {
  //   id,
  //   sessionId,
  //   reimbursementId,
  // }) async {
  //   CustomWidgets.showLoader();
  //   await DioClient().put(
  //     "${ApiUrls.updateReimbursement}?sessionId=$sessionId&id=$id&reimbursementId=$reimbursementId",
  //     {
  //       "reImbursementStatus": "Accepted",
  //       "approvedAmount": int.parse(
  //           submittedEventsController.approvedAmountConrollers[index].text)
  //     },
  //   ).then((value) async {
  //     Get.back();
  //     Get.back();

  //     CustomWidgets.successSnackBar(
  //         content: "Reimbursement request has been  Accepted successfully.");
  //     if (value != null && value.statusCode == 200) {
  //       // Add Delete Log
  //       UserModel userModel = Get.find<Storage>().restoreUserData();
  //       await DioClient().put(
  //           "${ApiUrls.addLog}/${submittedEventsController.eventId.value}", {
  //         "actionById": userModel.id,
  //         "description":
  //             "${userModel.userRole?.toUpperCase()} ${userModel.firstName?.toUpperCase()}, accepted the reimbursement request of ${positionsDetails.contractorName} on ${positionsDetails.positionName} position.",
  //         "positionId": positionsDetails.sId
  //       });
  //       Get.back();

  //       //  submittedEventsController.newRequestList.removeAt(index);
  //       // Optionally, refetch session data if needed
  //       await submittedEventsController.hitGetActionRequiredDetailApi(
  //           submittedEventsController.eventId.value);

  //       // submittedEventsController.hitGetActionRequiredApi();
  //     }
  //   });
  // }

  // hitUpdateReimbursementRejectApi(
  //   index, {
  //   id,
  //   sessionId,
  //   reimbursementId,
  // }) async {
  //   CustomWidgets.showLoader();
  //   await DioClient().put(
  //     "${ApiUrls.updateReimbursement}?sessionId=$sessionId&id=$id&reimbursementId=$reimbursementId",
  //     {
  //       "reImbursementStatus": "Rejected",
  //       "rejectReason": submittedEventsController.reasonController.text
  //     },
  //   ).then((value) async {
  //     Get.back();

  //     CustomWidgets.successSnackBar(
  //         content: "Reimbursement request has been rejected.");
  //     if (value != null && value.statusCode == 200) {
  //       // Add Delete Log
  //       submittedEventsController.reasonController.clear();
  //       UserModel userModel = Get.find<Storage>().restoreUserData();
  //       await DioClient().put(
  //           "${ApiUrls.addLog}/${submittedEventsController.eventId.value}", {
  //         "actionById": userModel.id,
  //         "description":
  //             "${userModel.name}, rejected  the reimbursement request of ${positionsDetails.contractorName} on ${positionsDetails.positionName} position.",
  //         "positionId": positionsDetails.sId
  //       });
  //       // Get.back();

  //       //  submittedEventsController.newRequestList.removeAt(index);
  //       // Optionally, refetch session data if needed
  //       await submittedEventsController.hitGetActionRequiredDetailApi(
  //           submittedEventsController.eventId.value);

  //       // submittedEventsController.hitGetActionRequiredApi();
  //     }
  //   });
  // }
}
