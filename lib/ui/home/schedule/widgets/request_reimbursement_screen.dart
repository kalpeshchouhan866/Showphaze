import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/schedule_detail_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/home/schedule/controller/schedule_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class ReimbursementRecordsPage extends StatefulWidget {
  const ReimbursementRecordsPage({
    super.key,
  });

  @override
  _ReimbursementRecordsPageState createState() =>
      _ReimbursementRecordsPageState();
}

class _ReimbursementRecordsPageState extends State<ReimbursementRecordsPage> {
  ScheduleController scheduleController = Get.put(ScheduleController());

  // String _selectedType = '';
  // List<String> _selectedTypes =
  //     []; // List to store selected types for each form

  DateTime _selectedDate = DateTime.now();

  // final TextEditingController _amountController = TextEditingController();
  // final TextEditingController _notesController = TextEditingController();
  // final TextEditingController _dropDownTextController = TextEditingController();
  // final TextEditingController _selectDateController = TextEditingController();

  // Track the number of forms to dynamically add
  // int _formCount = 0;

  // Pre-existing records
  // final List<Map<String, dynamic>> scheduleController.preExistingRecords = [
  //   {
  //     'type': 'Parking',
  //     'amount': 5.0,
  //     'note': 'Per hour rent \$5',
  //     'status': 'Rejected',
  //     'date': '2024-11-20',
  //     "imageUrl":
  //         "https://showphaze-dev.s3.ca-central-1.amazonaws.com/media-files/673f3ab5b74638c34eee72ad1a619a00-211d-408c-957f-4915828e32a5.jpg"
  //   },
  //   {
  //     'type': 'Parking',
  //     'amount': 5.0,
  //     'note': 'Per hour rent \$5',
  //     'status': 'Pending',
  //     'date': '2024-11-20',
  //     'imageUrl':
  //         "https://showphaze-dev.s3.ca-central-1.amazonaws.com/media-files/673f3ab5b74638c34eee72ad3c8fa646-369c-453d-acb0-406b3d27c117.png"
  //   },
  //   {
  //     'type': 'Equipment',
  //     'amount': 50.0,
  //     'note': 'Equipment rent for a week',
  //     'status': 'Accepted',
  //     'date': '2024-11-19',
  //     "imageUrl":
  //         "https://showphaze-dev.s3.ca-central-1.amazonaws.com/media-files/673f3ab5b74638c34eee72ad3c8fa646-369c-453d-acb0-406b3d27c117.png"
  //   },
  // ];
  // List<ReImbursement> _preExistingRecords = [];
  ScheduleDetailModel scheduleDetailModel = ScheduleDetailModel();
  UserModel userModel = UserModel();
  @override
  void initState() {
    // _preExistingRecords = Get.arguments['reReimbursement'];
    scheduleDetailModel = Get.arguments['scheduleDetailModel'];
    userModel = Get.find<Storage>().restoreUserData();
    scheduleController.selectedImages.clear();
    scheduleController.formCount.value = 0;
    scheduleController.allRecords.clear();
    // scheduleController.preExistingRecords.clear();
    scheduleController.selectedTypes.clear();
    scheduleController.amountControllers.clear();
    scheduleController.notesControllers.clear();
    scheduleController.dropDownTextControllers.clear();
    scheduleController.selectDateControllers.clear();
    scheduleController.amountApproveControllers.clear();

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
        child: GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
          },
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
                        scheduleController.hitGetScheduleDetailApi();
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const CustomText(
                                  text: "Reimbursement Records",
                                  textColor: whiteColor,
                                  textAlign: TextAlign.center,
                                ),
                                IconButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: pinkColor,
                                  ),
                                  onPressed: () {
                                    _addReimbursementForm();
                                  },
                                  icon: const Icon(Icons.add_card),
                                ),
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
      ),
    );
  }

  Widget _buildHeaderInfo() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            const CustomText(
              text: "Position Name: ",
              textColor: nameColor,
              textSize: 9.5,
            ),
            Expanded(
              child: CustomText(
                text:
                    "${scheduleDetailModel.positionName ?? ""}${scheduleDetailModel.positionOrder != null && scheduleDetailModel.positionOrder != 0 ? " -${scheduleDetailModel.positionOrder}" : ""}",
                textColor: whiteColor,
                textSize: 9.5,
              ),
            )
          ],
        ),
        SizedBox(height: 1.h),
        Row(
          children: [
            const CustomText(
              text: "Contractor Name: ",
              textColor: nameColor,
              textSize: 9.5,
            ),
            Expanded(
              child: CustomText(
                text: (userModel.name != null && userModel.name!.isNotEmpty)
                    ? (userModel.profileId != null &&
                            userModel.profileId!.isNotEmpty
                        ? "${userModel.name} (${userModel.profileId})"
                        : userModel.name!)
                    : "",
                textColor: whiteColor,
                textSize: 9.5,
              ),
            )
          ],
        )
        // Expanded(
        //   child: Text.rich(TextSpan(children: [
        //     const TextSpan(
        //         text: "Position Name: ",
        //         style: TextStyle(color: nameColor, fontSize: 14)),
        //     TextSpan(
        //         text: scheduleDetailModel.positionName ?? '',
        //         style: const TextStyle(color: whiteColor, fontSize: 14))
        //   ])),
        // ),
        // Expanded(
        //   child: Text.rich(TextSpan(children: [
        //     const TextSpan(
        //         text: "Contractor Name: ",
        //         style: TextStyle(color: nameColor, fontSize: 14)),
        //     TextSpan(
        //         text: "${userModel.firstName} ${userModel.lastName}",
        //         style: const TextStyle(color: whiteColor, fontSize: 14))
        //   ])),
        // ),
      ],
    );
  }

  Widget _buildReimbursementList() {
    scheduleController.allRecords = [
      ...scheduleController
          .preExistingRecords, // Put pre-existing records first
      ...List.generate(
          scheduleController.formCount.value,
          (index) => ReImbursement(
              reImbursementStatus: "draft",
              claimAmount: 0,
              approvedAmount: 0,
              notes: '',
              expanseDate: '',
              reImbursementType: 'draft')),
    ].obs;

    return Obx(
      () => ListView.builder(
        shrinkWrap: true,
        reverse: false, // Changed from true to false
        physics: const NeverScrollableScrollPhysics(),
        itemCount: scheduleController.allRecords.length,
        itemBuilder: (context, index) {
          bool isPreExisting =
              index < scheduleController.preExistingRecords.length;

          return Padding(
            padding: const EdgeInsets.only(bottom: 20.0),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                _buildReimbursementForm(index,
                    isPreExisting: isPreExisting,
                    allRecords: scheduleController.allRecords),
                if (!isPreExisting)
                  Positioned(
                    top: -20,
                    right: -20,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 14.0),
                      child: IconButton(
                        style: IconButton.styleFrom(
                          padding: EdgeInsets.zero,
                          backgroundColor: pinkColor,
                          minimumSize: Size(8.w, 4.h),
                        ),
                        onPressed: () {
                          setState(() {
                            if (scheduleController.formCount.value > 0) {
                              int controllerIndexToRemove =
                                  scheduleController.preExistingRecords.length +
                                      scheduleController.formCount.value -
                                      1;

                              scheduleController.formCount.value--;

                              // Remove from the end
                              if (controllerIndexToRemove <
                                  scheduleController.amountControllers.length) {
                                scheduleController.amountControllers
                                    .removeAt(controllerIndexToRemove);
                                scheduleController.amountApproveControllers
                                    .removeAt(controllerIndexToRemove);
                                scheduleController.notesControllers
                                    .removeAt(controllerIndexToRemove);
                                scheduleController.dropDownTextControllers
                                    .removeAt(controllerIndexToRemove);
                                scheduleController.selectDateControllers
                                    .removeAt(controllerIndexToRemove);
                                scheduleController.selectedTypes
                                    .removeAt(controllerIndexToRemove);
                              }
                            }
                          });
                        },
                        icon: const Icon(
                          Icons.close,
                          color: whiteColor,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildReimbursementForm(int index,
      {required bool isPreExisting, required List<ReImbursement> allRecords}) {
    bool isPreExisting = index < scheduleController.preExistingRecords.length;
    String imageUrl = "";
    String? positionId;
    bool? isReimbursementAttachedToPosition;

    // Calculate the correct controller index
    // Pre-existing records are at the start of the list
    int controllerIndex = index;

    // 1. Initialize controllers and lists up to the current index
    while (controllerIndex >= scheduleController.amountControllers.length) {
      scheduleController.amountControllers.add(TextEditingController());
      scheduleController.amountApproveControllers.add(TextEditingController());
      scheduleController.notesControllers.add(TextEditingController());
      scheduleController.dropDownTextControllers.add(TextEditingController());
      scheduleController.selectDateControllers.add(TextEditingController());
      scheduleController.selectedTypes.add('');
    }

    // 2. For existing records: Assign values directly to the correct index
    if (isPreExisting) {
      // Use the index directly since pre-existing records are at the start
      int recordIndex = index;
      positionId =
          scheduleController.preExistingRecords[recordIndex].positionId;
      isReimbursementAttachedToPosition = scheduleController
          .preExistingRecords[recordIndex].isReimbursementAttachedToPosition;

      scheduleController.selectedTypes[controllerIndex] = scheduleController
              .preExistingRecords[recordIndex].reImbursementType ??
          '';
      scheduleController.amountControllers[controllerIndex].text =
          scheduleController.preExistingRecords[recordIndex].claimAmount
              .toString();
      scheduleController.amountApproveControllers[controllerIndex].text =
          scheduleController.preExistingRecords[recordIndex].approvedAmount
              .toString();
      scheduleController.notesControllers[controllerIndex].text =
          scheduleController.preExistingRecords[recordIndex].notes ?? '';

      // Handle optional fields - THIS IS THE KEY FIX
      if (scheduleController.preExistingRecords[recordIndex].explanation !=
              null &&
          scheduleController
              .preExistingRecords[recordIndex].explanation!.isNotEmpty) {
        scheduleController.dropDownTextControllers[controllerIndex].text =
            scheduleController.preExistingRecords[recordIndex].explanation!;
      }
      if (scheduleController.preExistingRecords[recordIndex].gearDescription !=
              null &&
          scheduleController
              .preExistingRecords[recordIndex].gearDescription!.isNotEmpty) {
        scheduleController.dropDownTextControllers[controllerIndex].text =
            scheduleController.preExistingRecords[recordIndex].gearDescription!;
      }

      scheduleController.selectDateControllers[controllerIndex].text =
          CustomWidgets.formattedStringDate(
              scheduleController.preExistingRecords[recordIndex].expanseDate ??
                  '');

      imageUrl =
          (scheduleController.preExistingRecords[recordIndex].parkingImage !=
                      null &&
                  scheduleController
                      .preExistingRecords[recordIndex].parkingImage!.isNotEmpty)
              ? scheduleController.preExistingRecords[recordIndex].parkingImage!
                      .first.url ??
                  ''
              : '';
    }
    // 3. For new forms: Reset fields (optional)
    else {
      // scheduleController.selectedTypes[index] = '';
      // scheduleController.amountControllers[index].clear();
      // scheduleController.notesControllers[index].clear();
      // scheduleController.selectDateControllers[index].clear();
      // scheduleController.dropDownTextControllers[index].clear();
      // scheduleController.selectedImages.clear();
    }
    return ExpansionTile(
      childrenPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(
          side: const BorderSide(color: pinkColor),
          borderRadius: BorderRadius.circular(8)),
      collapsedShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: pinkColor)),
      collapsedBackgroundColor: dimGray.withOpacity(0.7),
      backgroundColor: Colors.transparent,
      iconColor: pinkColor,
      tilePadding: const EdgeInsets.symmetric(horizontal: 8),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CustomText(
            text: isPreExisting
                ? (scheduleController.preExistingRecords[index]
                            .reImbursementCategoryType ==
                        ''
                    ? (scheduleController
                            .preExistingRecords[index].reImbursementType ??
                        '')
                    : (scheduleController.preExistingRecords[index]
                            .reImbursementCategoryType ??
                        ''))
                : '',
            textColor: whiteColor,
            textSize: 10,
          ),
          SizedBox(
            width: 2.w,
          ),
          CustomText(
            text: isPreExisting
                ? CustomWidgets.formattedStringDate(scheduleController
                            .preExistingRecords[index].expanseDate ??
                        '') ??
                    ''
                : '',
            textColor: whiteColor,
            textSize: 10,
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
          //         ? scheduleController.preExistingRecords[index]['status']
          //         : 'draft',
          //     textColor: blackColor,
          //     textSize: 12,
          //   ),
          // ),
          Expanded(
            child: getStatusWidget(isPreExisting
                ? scheduleController
                        .preExistingRecords[index].reImbursementStatus ??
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
              text: isPreExisting
                  ? scheduleController.preExistingRecords[index].id ?? 'N/A'
                  : 'N/A',
              textColor: whiteColor,
              textSize: 10,
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Add this new widget after Reimbursement ID

        _buildDropdownField(index, isPreExisting),
        const SizedBox(height: 8),
        _buildDatePicker(index, isPreExisting),
        const SizedBox(height: 8),
        _buildAmountField(index, isPreExisting),
        const SizedBox(height: 8),
        if (isPreExisting)
          if (scheduleController
                  .preExistingRecords[index].reImbursementStatus ==
              "Accepted")
            _buildApprovedAmountField(index, isPreExisting),
        const SizedBox(height: 8),
        _buildNotesField(index, isPreExisting),
        const SizedBox(height: 8),
        if (isPreExisting && imageUrl.isNotEmpty)
          _buildImageViewField(index, imageUrl)
        else if (!isPreExisting)
          _buildImageField(index),
        const SizedBox(height: 16),
        if (scheduleController.selectedTypes[index] == "Other" ||
            scheduleController.selectedTypes[index] == "Equipment")
          CustomText(
            text: "Note*: Attach a receipt if available, for quick processing",
            textColor: whiteColor,
            textSize: 10,
          ),
        const SizedBox(height: 16),
        if (!isPreExisting)
          CustomButton(
              width: 60.w,
              onTap: () async {
                if (scheduleController
                        .dropDownTextControllers[index].text.isEmpty &&
                    scheduleController.selectedTypes[index] == "Other") {
                  CustomWidgets.errorSnackBar(
                      content: "Explanation is required");
                  return;
                } else if (scheduleController
                        .dropDownTextControllers[index].text.isEmpty &&
                    scheduleController.selectedTypes[index] == "Equipment") {
                  CustomWidgets.errorSnackBar(
                      content: "Gear Description is required");
                  return;
                } else if (scheduleController
                    .selectDateControllers[index].text.isEmpty) {
                  CustomWidgets.errorSnackBar(
                      content: "Date of Expense is required");
                  return;
                } else if (scheduleController
                    .amountControllers[index].text.isEmpty) {
                  CustomWidgets.errorSnackBar(
                      content: "Amount should be greater than 0");
                  return;
                } else if (scheduleController.selectedImages.isEmpty &&
                    scheduleController.selectedTypes[index] != "Other" &&
                    scheduleController.selectedTypes[index] != "Equipment") {
                  CustomWidgets.errorSnackBar(
                      content: "Atleast one image is required");
                  return;
                } else {}
                final eventId = scheduleDetailModel.eventId?.toString() ?? '';
                final contractorId = userModel.id?.toString() ?? '';
                await scheduleController
                    .hitaddReimbursement(index, eventId, contractorId,
                        scheduleController.positionId.value)
                    .then((_) {
                  // setState(() {});
                });
              },
              color: pinkColor,
              title: "Request Reimbursement"),
        const SizedBox(height: 12),
        CustomText(
          text: isPreExisting
              ? isReimbursementAttachedToPosition!
                  ? "This reimbursement is linked to a position. If the contractor assigned to this position changes, the reimbursement will automatically transfer to the new contractor."
                  : "This reimbursement is linked directly to the contractor."
              : "This reimbursement is linked to a position. If the contractor assigned to this position changes, the reimbursement will automatically transfer to the new contractor.",
          textColor: nameColor,
          textAlign: TextAlign.center,
          textSize: 9,
        ),
        const SizedBox(height: 12),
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
          value: scheduleController.selectedTypes[index].isEmpty
              ? null
              : scheduleController.selectedTypes[index],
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
                    scheduleController.selectedTypes[index] = value ?? '';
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
        if (scheduleController.selectedTypes[index] == 'Equipment') ...[
          const SizedBox(height: 8),
          _buildDescriptionField(index, isPreExisting),
        ] else if (scheduleController.selectedTypes[index] == 'Other') ...[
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
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
      decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.rectangle,
          borderRadius: BorderRadius.circular(8)),
      child: CustomText(
        text: displayStatus,
        textColor: textColor,
        fontWeight: FontWeight.w600,
        textSize: 11,
      ),
    );
  }

  Widget _buildDatePicker(int index, bool isPreExisting) {
    return CustomTextField(
        controller: scheduleController.selectDateControllers[index],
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
    try {
      final DateTime? picked = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(1900),
          lastDate: DateTime(3000));
      if (picked != null) {
        //&& picked != _selectedDate
        _selectedDate = picked;
        scheduleController.selectDateControllers[index].text =
            CustomWidgets.formattedStringDate(_selectedDate.toIso8601String());
        scheduleController.update();
      }
    } catch (e) {}
  }

  Widget _buildAmountField(int index, bool isPreExisting) {
    return CustomTextField(
      readOnly: isPreExisting,
      controller: scheduleController.amountControllers[index],
      textInputType: TextInputType.number,
      heading: isPreExisting
          ? scheduleController.preExistingRecords[index].reImbursementStatus ==
                  "Accepted"
              ? 'Claimed Amount*'
              : 'Amount*'
          : 'Amount*',
      hintText: '\$0',
      borderColor: pinkColor,
    );
  }

  Widget _buildApprovedAmountField(int index, bool isPreExisting) {
    return CustomTextField(
      readOnly: isPreExisting,
      controller: scheduleController.amountApproveControllers[index],
      textInputType: TextInputType.number,
      heading: 'Approved Amount*',
      hintText: '\$0',
      borderColor: pinkColor,
    );
  }

  Widget _buildDescriptionField(int index, bool isPreExisting) {
    return CustomTextField(
      readOnly: isPreExisting,
      controller: scheduleController.dropDownTextControllers[index],
      heading: 'Descriptions of Gear*',
      borderColor: pinkColor,
      hintText: 'Descriptions of Gear',
    );
  }

  Widget _buildExplanationField(int index, bool isPreExisting) {
    return CustomTextField(
      readOnly: isPreExisting,
      controller: scheduleController.dropDownTextControllers[index],
      heading: 'Explanation*',
      borderColor: pinkColor,
      hintText: 'Explanation',
    );
  }

  Widget _buildNotesField(int index, bool isPreExisting) {
    return CustomTextField(
      readOnly: isPreExisting,
      controller: scheduleController.notesControllers[index],
      heading: 'Notes',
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
  //             scheduleController.selectImage();
  //           },
  //           icon: const Icon(
  //             Icons.add_photo_alternate,
  //             color: whiteColor,
  //           ))
  //     ],
  //   );
  // }
  Widget _buildImageField(int index) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CustomText(
              text: (scheduleController.selectedTypes[index] == "Other" ||
                      scheduleController.selectedTypes[index] == "Equipment")
                  ? "Images"
                  : "Images*",
              textColor: whiteColor,
              textSize: 12,
            ),
            SizedBox(width: 2.w),
            IconButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: pinkColor,
              ),
              onPressed: () async {
                await scheduleController.selectImage();
              },
              icon: const Icon(
                Icons.add_photo_alternate,
                color: whiteColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Obx(() {
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: scheduleController.selectedImages.map((image) {
              return GestureDetector(
                onTap: () {
                  _showImageDialog(image);
                },
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                          border: Border.all(color: pinkColor),
                          borderRadius: BorderRadius.circular(8)),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          image,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Positioned(
                      top: -20,
                      right: -20,
                      child: IconButton(
                        style: IconButton.styleFrom(
                          padding: EdgeInsets.zero,
                          backgroundColor: whiteColor,
                          minimumSize: Size(4.w, 2.h),
                        ),
                        icon: const Icon(
                          Icons.close,
                          color: darkGreyColor,
                        ),
                        onPressed: () {
                          scheduleController.selectedImages
                              .remove(image); // Remove image from RxList
                        },
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          );
        }),
      ],
    );
  }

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
              //     await scheduleController.selectImage();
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

  void _addReimbursementForm() {
    setState(() {
      scheduleController.formCount.value++;
    });
  }
}
