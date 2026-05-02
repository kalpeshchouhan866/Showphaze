import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/network/model/reimbursement_category_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_and_positions_controller.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_sow_and_po_controller.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/home/schedule/controller/schedule_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class AdminReimbursement extends StatefulWidget {
  List<ReImbursement>? reimbursement;
  AdminReimbursement({super.key, this.reimbursement});

  @override
  _AdminReimbursementState createState() => _AdminReimbursementState();
}

class _AdminReimbursementState extends State<AdminReimbursement> {
  ScheduleController scheduleController = Get.put(ScheduleController());
  AdminSowAndPoController adminSowAndPoController =
      Get.put(AdminSowAndPoController());
  // final adminSowAndPoController = Get.put(adminSowAndPoController());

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

  // List<ReImbursement> _preExistingRecords = [];

  PositionsDetails positionsDetails = PositionsDetails();
  @override
  void initState() {
    adminSowAndPoController.preExistingRecords.value =
        Get.arguments['reimbursementData'];
    positionsDetails = Get.arguments['positionData'];
    adminSowAndPoController.sessionId.value = Get.arguments['sessionId'];
    adminSowAndPoController.eventId.value = Get.arguments['eventId'];
    // _preExistingRecords = Get.arguments['reReimbursement'];
    // scheduleDetailModel = Get.arguments['scheduleDetailModel'];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // adminSowAndPoController.getReimbursementCategory();
      // adminSowAndPoController.getReimbursementCategory();
      hitGetReimbursementCategoryApi();
    });
    categoryFocusNode.addListener(() => setState(() {}));

    super.initState();
  }

  final FocusNode categoryFocusNode = FocusNode();

  final List<ReimbursementCategoryModel> reimbursementCategoryList = [];

  hitGetReimbursementCategoryApi() async {
    CustomWidgets.showLoader();
    await DioClient()
        .get(ApiUrls.getReimbursementCategories)
        .then((value) async {
      CustomWidgets.hideLoader();

      if (value != null && value.statusCode == 200) {
        reimbursementCategoryList.clear();
        var response = ListResponse<ReimbursementCategoryModel>.fromJson(
            value.data, (json) => ReimbursementCategoryModel.fromJson(json));
        if (response.data != null) {
          reimbursementCategoryList.addAll(response.data ?? []);
        } else {
          CustomWidgets.errorSnackBar(
              content: response.message ?? "No logs found");
        }
      }
    });
  }

  @override
  void dispose() {
    for (var controller
        in adminSowAndPoController.reimbursementCategoryConrollers) {
      controller.clear();
    }
    super.dispose();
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
      body: GestureDetector(
        onTap: () {
          categoryFocusNode.unfocus();
        },
        child: SafeArea(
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
                        // adminSowAndPoController.hitGetScheduleDetailApi();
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
                text: positionsDetails.assignedContractor?.preferredName !=
                            null &&
                        positionsDetails
                            .assignedContractor!.preferredName!.isNotEmpty
                    ? positionsDetails.assignedContractor!.preferredName!
                    : positionsDetails.assignedContractor?.firstName != null &&
                            positionsDetails.assignedContractor?.lastName !=
                                null
                        ? "${positionsDetails.assignedContractor!.firstName} ${positionsDetails.assignedContractor!.lastName}"
                        : "N/A",
                style: const TextStyle(color: whiteColor, fontSize: 14))
          ])),
        ),
      ],
    );
  }

  Widget _buildReimbursementList() {
    adminSowAndPoController.allReimbursement = RxList<ReImbursement>([
      // ...List.generate(
      //   adminSowAndPoController.preExistingRecords.length,
      //   (index) => ReImbursement(
      //     reImbursementStatus: "draft",
      //     claimAmount: 0,
      //     notes: '',
      //     expanseDate: '',
      //     reImbursementType: 'draft',
      //   ),
      // ),
      ...adminSowAndPoController.preExistingRecords,
    ]);

    return Obx(
      () => ListView.builder(
        shrinkWrap: true,
        reverse: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: adminSowAndPoController.allReimbursement.length,
        itemBuilder: (context, index) {
          bool isPreExisting =
              index < adminSowAndPoController.preExistingRecords.length;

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
                //           if (adminSowAndPoController.formCount.value > 0) {
                //             adminSowAndPoController.formCount.value--;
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
        index < adminSowAndPoController.preExistingRecords.length;

    bool isAccpted =
        adminSowAndPoController.preExistingRecords[index].reImbursementStatus ==
            "Accepted";
    bool isRejected =
        adminSowAndPoController.preExistingRecords[index].reImbursementStatus ==
            "Rejected";

    String imageUrl = "";
    if (index >= adminSowAndPoController.amountControllers.length) {
      adminSowAndPoController.amountControllers.add(TextEditingController());
      adminSowAndPoController.reimbursementCategoryConrollers
          .add(TextEditingController());
      adminSowAndPoController.reImburseAddInClientInvoice.add(false);
      adminSowAndPoController.approvedAmountConrollers
          .add(TextEditingController());
      adminSowAndPoController.notesControllers.add(TextEditingController());
      adminSowAndPoController.dropDownTextControllers
          .add(TextEditingController());
      adminSowAndPoController.selectDateControllers
          .add(TextEditingController());
    }
    if (isPreExisting) {
      adminSowAndPoController.selectedTypes.add(
          adminSowAndPoController.preExistingRecords[index].reImbursementType!);
      adminSowAndPoController.amountControllers[index].text =
          adminSowAndPoController.preExistingRecords[index].claimAmount
              .toString();
      if (adminSowAndPoController
          .reimbursementCategoryConrollers[index].text.isEmpty) {
        adminSowAndPoController.reimbursementCategoryConrollers[index].text =
            adminSowAndPoController
                        .preExistingRecords[index].reImbursementCategoryType !=
                    null
                ? adminSowAndPoController
                    .preExistingRecords[index].reImbursementCategoryType
                    .toString()
                : "Other";
      }
      adminSowAndPoController.reImburseAddInClientInvoice[index] =
          adminSowAndPoController
                  .preExistingRecords[index].reImburseAddInClientInvoice ??
              false;
      adminSowAndPoController.notesControllers[index].text =
          adminSowAndPoController.preExistingRecords[index].notes ?? '';
      adminSowAndPoController.approvedAmountConrollers[index].text =
          adminSowAndPoController.preExistingRecords[index].approvedAmount == 0
              ? adminSowAndPoController.preExistingRecords[index].claimAmount
                  .toString()
              : adminSowAndPoController.preExistingRecords[index].approvedAmount
                  .toString();
      if (adminSowAndPoController.preExistingRecords[index].explanation !=
          null) {
        adminSowAndPoController.dropDownTextControllers[index].text =
            adminSowAndPoController.preExistingRecords[index].explanation ?? '';
      }
      if (adminSowAndPoController.preExistingRecords[index].gearDescription !=
          null) {
        adminSowAndPoController.dropDownTextControllers[index].text =
            adminSowAndPoController.preExistingRecords[index].gearDescription ??
                '';
      }
      adminSowAndPoController.selectDateControllers[index].text =
          CustomWidgets.formattedStringDate(
              adminSowAndPoController.preExistingRecords[index].expanseDate ??
                  '');
      imageUrl = adminSowAndPoController
          .preExistingRecords[index].parkingImage!.first.url!;
    } else {
      // adminSowAndPoController.selectedTypes.add('');
      // adminSowAndPoController.amountControllers[index].clear();
      // adminSowAndPoController.notesControllers[index].clear();
      // adminSowAndPoController.selectDateControllers[index].clear();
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
          Expanded(
            child: CustomText(
              text: isPreExisting
                  ? adminSowAndPoController
                          .preExistingRecords[index].reImbursementType ??
                      ''
                  : '',
              textColor: whiteColor,
              textSize: 11,
            ),
          ),
          SizedBox(
            width: 2.w,
          ),
          CustomText(
            text: isPreExisting
                ? CustomWidgets.formattedStringDate(adminSowAndPoController
                            .preExistingRecords[index].expanseDate ??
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
          //         ? adminSowAndPoController.preExistingRecords[index]['status']
          //         : 'draft',
          //     textColor: blackColor,
          //     textSize: 12,
          //   ),
          // ),
          getStatusWidget(isPreExisting
              ? adminSowAndPoController
                      .preExistingRecords[index].reImbursementStatus ??
                  ''
              : "")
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
                  " ${isPreExisting ? adminSowAndPoController.preExistingRecords[index].id ?? 'N/A' : 'N/A'}",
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
        _buildNotesField(index, isPreExisting),
        const SizedBox(height: 8),
        if (adminSowAndPoController
                .preExistingRecords[index].reImbursementStatus !=
            "Rejected")
          _buildApprovedAmountField(
            index,
            isAccpted,
          ),
        const SizedBox(height: 8),

        const SizedBox(height: 8),
        if (isPreExisting) _buildImageViewField(index, imageUrl),
        const SizedBox(height: 8),
        if (adminSowAndPoController
                .preExistingRecords[index].reImbursementStatus !=
            "Rejected")
          _buildReimbursementCategoryField(index, isAccpted),
        const SizedBox(height: 8),
        _buildReImburseAddInClientInvoiceField(index, isAccpted),
        // else
        //   _buildImageField(index),

        const SizedBox(height: 16),
        if (!isAccpted)
          if (!isRejected)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                CustomButton(
                    width: 40.w,
                    onTap: () async {
                      // if (adminSowAndPoController.selectedImages.isEmpty) {
                      //   CustomWidgets.errorSnackBar(
                      //       content: "Atleast one image is required");
                      // } else {
                      // adminSowAndPoController
                      //     .hitaddReimbursement(
                      //         index,
                      //         adminSowAndPoController.sessionId.value,
                      //         adminSowAndPoController.positionId.value)
                      //     .then((_) {
                      //   setState(() {});
                      // });
                      // }
                      _showAcceptDialog(index,
                          id: positionsDetails.sId,
                          sessionId: adminSowAndPoController.sessionId.value,
                          reimbursementId: adminSowAndPoController
                              .preExistingRecords[index].id);
                    },
                    color: greenColor,
                    title: "Accept"),
                SizedBox(
                  width: 1.w,
                ),
                CustomButton(
                    width: 40.w,
                    onTap: () async {
                      // if (adminSowAndPoController.selectedImages.isEmpty) {
                      //   CustomWidgets.errorSnackBar(
                      //       content: "Atleast one image is required");
                      // } else {
                      // adminSowAndPoController
                      //     .hitaddReimbursement(
                      //         index,
                      //         adminSowAndPoController.sessionId.value,
                      //         adminSowAndPoController.positionId.value)
                      //     .then((_) {
                      //   setState(() {});
                      // });
                      // }
                      _showReasonDialog(index,
                          sessionId: adminSowAndPoController.sessionId.value,
                          id: positionsDetails.sId,
                          reimbursementId: adminSowAndPoController
                              .preExistingRecords[index].id);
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
                  .preExistingRecords[index].reImbursementStatus ==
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

  Widget _buildReImburseAddInClientInvoiceField(int index, bool isPreExisting) {
    return InkWell(
      onTap: isPreExisting
          ? null
          : () {
              setState(() {
                adminSowAndPoController.preExistingRecords[index]
                    .reImburseAddInClientInvoice = !(adminSowAndPoController
                        .preExistingRecords[index]
                        .reImburseAddInClientInvoice ??
                    false);
              });
              // adminSowAndPoController.reImburseAddInClientInvoice[index] =
              //     !adminSowAndPoController.reImburseAddInClientInvoice[index];
            },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          adminSowAndPoController.reImburseAddInClientInvoice[index]
              ? Image(
                  image:
                      const AssetImage("assets/images/ic_pink_check_box.png"),
                  height: 2.5.h,
                )
              : Container(
                  height: 2.5.h,
                  width: 2.5.h,
                  decoration: BoxDecoration(
                      border: Border.all(color: pinkColor),
                      borderRadius: BorderRadius.circular(4)),
                ),
          SizedBox(width: 2.w),
          const CustomText(
            text: "Add this in client invoice",
            textColor: whiteColor,
            textSize: 12,
            fontWeight: FontWeight.w300,
          ),
        ],
      ),
    );
  }

  Widget _buildReimbursementCategoryField(int index, bool isPreExisting) {
    final filteredCategoryList = reimbursementCategoryList
        .where((cat) => cat.reImbursementCategoryType != null)
        .toList();
    return Column(
      children: [
        CustomTextField(
          readOnly: isPreExisting,
          controller:
              adminSowAndPoController.reimbursementCategoryConrollers[index],
          heading: 'Category',
          borderColor: pinkColor,
          focusNode: categoryFocusNode,
          hintText: 'Type here',
        ),
        if (categoryFocusNode.hasFocus)
          Container(
            constraints: const BoxConstraints(
              maxHeight: 200,
            ),
            decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: pinkColor),
            ),
            child: ListView.builder(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              itemCount: filteredCategoryList.length,
              itemBuilder: (context, subIndex) {
                final name =
                    filteredCategoryList[subIndex].reImbursementCategoryType;
                return GestureDetector(
                  onTap: () {
                    adminSowAndPoController.preExistingRecords[index]
                            .reImbursementCategoryType =
                        filteredCategoryList[subIndex]
                            .reImbursementCategoryType;
                    adminSowAndPoController
                        .reimbursementCategoryConrollers[index]
                        .text = filteredCategoryList[subIndex]
                            .reImbursementCategoryType ??
                        "";
                    categoryFocusNode.unfocus();
                  },
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Padding(
                      padding: const EdgeInsets.only(left: 12.0),
                      child: CustomText(
                        maxlines: 2,
                        overflow: TextOverflow.ellipsis,
                        text: name ?? "",
                        textSize: 11,
                        textColor: whiteColor,
                      ),
                    ),
                    trailing: IconButton(
                      onPressed: () {
                        CustomAlertDialog.showAlertDialog(
                            onTap: () {
                              Get.back();
                              CustomWidgets.showLoader();

                              DioClient()
                                  .delete(
                                      "${ApiUrls.deleteReimbursementCategory}?id=${filteredCategoryList[subIndex].id}")
                                  .then((value) {
                                Get.back();
                                if (value != null && value.statusCode == 200) {
                                  reimbursementCategoryList
                                      .remove(filteredCategoryList[subIndex]);
                                  CustomWidgets.successSnackBar(
                                      content: value.data['message'] ??
                                          "Category deleted successfully");
                                  // hitGetReimbursementCategoryApi();
                                } else {
                                  CustomWidgets.errorSnackBar(
                                      content: "Failed to delete category");
                                }
                              });
                            },
                            title: "Delete Category",
                            subTitle:
                                "Are you sure you want to delete this category?");
                      },
                      icon: const Icon(Icons.delete),
                      color: whiteColor,
                    ),
                  ),
                );
              },
            ),
          ),
      ],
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
  //             adminSowAndPoController.selectImage();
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
  //               await adminSowAndPoController.selectImage();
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
  //           children: adminSowAndPoController.selectedImages.map((image) {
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
  //                         adminSowAndPoController.selectedImages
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
              //     await adminSowAndPoController.selectImage();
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
  //     adminSowAndPoController.formCount.value++;
  //   });
  // }

  void _showReasonDialog(
    index, {
    id,
    sessionId,
    reimbursementId,
  }) {
    // TextEditingController controller = TextEditingController();

    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          height: 38.h,
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              const CustomText(
                text: "Reason for the changes",
                textColor: whiteColor,
              ),
              SizedBox(
                height: 2.h,
              ),
              CustomTextField(
                controller: adminSowAndPoController.reasonController,
                heading: "Please enter your reason:",
                hintText: "State your reason here, within 200 characters",
                maxLines: 4,
              ),
              SizedBox(
                height: 2.5.h,
              ),
              Row(
                children: [
                  Expanded(
                      child: CustomButton(
                          onTap: () {
                            if (adminSowAndPoController.reasonController.text
                                .trim()
                                .isEmpty) {
                              CustomWidgets.errorSnackBar(
                                  content: "Reason is Required");
                              return;
                            } else {
                              Get.back();
                              Get.back();
                              hitUpdateReimbursementRejectApi(index,
                                  sessionId: sessionId,
                                  id: id,
                                  reimbursementId: reimbursementId);
                              // hitAddLogHoursApi(model, isEdited);
                            }
                          },
                          color: pinkColor,
                          title: "Save")),
                  SizedBox(
                    width: 2.w,
                  ),
                  Expanded(
                      child: CustomStrokeBtn(
                          onTap: () {
                            Get.back();
                          },
                          title: "Cancel"))
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  void _showAcceptDialog(
    index, {
    id,
    sessionId,
    reimbursementId,
  }) {
    // TextEditingController controller = TextEditingController();

    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          height: 20.h,
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: const EdgeInsets.all(15),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CustomText(
                text: "Are you sure you want to approve the reimbursement?",
                textColor: whiteColor,
              ),
              SizedBox(
                height: 2.h,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  CustomButton(
                      width: 35.w,
                      onTap: () async {
                        // if (scheduleController.reasonController.text
                        //     .trim()
                        //     .isEmpty) {
                        //   CustomWidgets.errorSnackBar(
                        //       content: "Reason is Required");
                        //   return;
                        // } else {
                        //   Get.back();
                        //   Get.back();
                        //   // hitAddLogHoursApi(model, isEdited);
                        // }
                        await hitUpdateReimbursementApi(index,
                            id: id,
                            sessionId: sessionId,
                            reimbursementId: reimbursementId);
                      },
                      color: greenColor,
                      title: "Accept"),
                  CustomButton(
                      width: 35.w,
                      color: redColor,
                      onTap: () {
                        Get.back();
                      },
                      title: "Cancel")
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  hitUpdateReimbursementApi(
    index, {
    id,
    sessionId,
    reimbursementId,
  }) async {
    CustomWidgets.showLoader();
    await DioClient().put(
      "${ApiUrls.updateReimbursement}?sessionId=$sessionId&id=$id&reimbursementId=$reimbursementId",
      {
        "reImbursementStatus": "Accepted",
        "approvedAmount": int.parse(
            adminSowAndPoController.approvedAmountConrollers[index].text),
        "reImbursementCategoryType":
            adminSowAndPoController.reimbursementCategoryConrollers[index].text,
        "reImburseAddInClientInvoice":
            adminSowAndPoController.reImburseAddInClientInvoice[index],
      },
    ).then((value) async {
      Get.back();
      Get.back();

      CustomWidgets.successSnackBar(
          content: "Reimbursement request has been  Accepted successfully.");
      if (value != null && value.statusCode == 200) {
        // Add Delete Log
        UserModel userModel = Get.find<Storage>().restoreUserData();
        await DioClient()
            .put("${ApiUrls.addLog}/${adminSowAndPoController.eventId.value}", {
          "actionById": userModel.id,
          "description":
              "${userModel.userRole?.toUpperCase()} ${userModel.firstName?.toUpperCase()}, accepted the reimbursement request of ${positionsDetails.contractorName} on ${positionsDetails.positionName} position.",
          "positionId": positionsDetails.sId
        });
        Get.back();

        //  adminSowAndPoController.newRequestList.removeAt(index);
        // Optionally, refetch session data if needed
        await Get.find<AdminApprovedEventAndPositionsController>()
            .hitGetActionRequiredDetailApi(
                Get.find<AdminApprovedEventAndPositionsController>()
                    .eventId
                    .value,
                isEventsTab: true);
        await Get.find<AdminApprovedEventAndPositionsController>()
            .fetchSessionPositions(
                eventIds: Get.find<AdminApprovedEventAndPositionsController>()
                    .eventId
                    .value);

        // adminSowAndPoController.hitGetActionRequiredApi();
      }
    });
  }

  hitUpdateReimbursementRejectApi(
    index, {
    id,
    sessionId,
    reimbursementId,
  }) async {
    CustomWidgets.showLoader();
    await DioClient().put(
      "${ApiUrls.updateReimbursement}?sessionId=$sessionId&id=$id&reimbursementId=$reimbursementId",
      {
        "reImbursementStatus": "Rejected",
        "rejectReason": adminSowAndPoController.reasonController.text
      },
    ).then((value) async {
      Get.back();

      CustomWidgets.successSnackBar(
          content: "Reimbursement request has been rejected.");
      if (value != null && value.statusCode == 200) {
        // Add Delete Log
        adminSowAndPoController.reasonController.clear();
        UserModel userModel = Get.find<Storage>().restoreUserData();
        await DioClient()
            .put("${ApiUrls.addLog}/${adminSowAndPoController.eventId.value}", {
          "actionById": userModel.id,
          "description":
              "${userModel.name}, rejected  the reimbursement request of ${positionsDetails.contractorName} on ${positionsDetails.positionName} position.",
          "positionId": positionsDetails.sId
        });
        // Get.back();

        //  adminSowAndPoController.newRequestList.removeAt(index);
        // Optionally, refetch session data if needed
        await Get.find<AdminApprovedEventAndPositionsController>()
            .hitGetActionRequiredDetailApi(
                Get.find<AdminApprovedEventAndPositionsController>()
                    .eventId
                    .value,
                isEventsTab: true);
        await Get.find<AdminApprovedEventAndPositionsController>()
            .fetchSessionPositions(
                eventIds: Get.find<AdminApprovedEventAndPositionsController>()
                    .eventId
                    .value);
        // adminSowAndPoController.hitGetActionRequiredApi();
      }
    });
  }
}
