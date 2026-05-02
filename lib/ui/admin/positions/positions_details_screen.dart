import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/positions.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/positions/positions_controller.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class PositionsDetailsScreen extends StatefulWidget {
  const PositionsDetailsScreen({super.key});

  @override
  State<PositionsDetailsScreen> createState() => _PositionsDetailsScreenState();
}

class _PositionsDetailsScreenState extends State<PositionsDetailsScreen> {
  Position model = Position();
  UserModel? userModel;

  final submittedPositionsController = Get.put(SubmitPositions());
  @override
  void initState() {
    model = Get.arguments;
    userModel = Get.find<Storage>().restoreUserData();
    submittedPositionsController.hitGetPositionsById(id: model.id);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomWidgets.noAppBar(),
      body: Obx(() {
        Position positions =
            submittedPositionsController.getAllPositionsModel.value;
        return CustomBackgroundContainer(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Column(
                children: [
                  CommonToolBar(),
                  SizedBox(
                    height: 2.h,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              text: positions.positionName ?? "",
                              textAlign: TextAlign.center,
                              textColor: whiteColor,
                              fontWeight: FontWeight.w300,
                              textSize: 12,
                              maxlines: 1,
                            ),
                            // Added on
                            CustomText(
                              text:
                                  "Added on: ${CustomWidgets.formattedStringDateTimeWithFormatIOS(
                                positions.createdAt ?? "",
                                "E MM/dd/yyyy",
                              )}",
                              textAlign: TextAlign.center,
                              textColor: whiteColor,
                              fontWeight: FontWeight.w300,
                              textSize: 11,
                              maxlines: 1,
                            ),
                          ],
                        ),
                        if (userModel != null &&
                            (userModel!.userRole == 'superAdmin' ||
                                ((userModel!.userRole == 'admin' ||
                                        userModel!.userRole == 'coordinator') &&
                                    (userModel?.canPositionEdit ?? false))))
                          Row(
                            children: [
                              InkWell(
                                onTap: () {
                                  showEditDialog(positions);
                                },
                                child: Image(
                                  image: const AssetImage(
                                      "assets/images/ic_edit_admin.png"),
                                  height: 4.25.h,
                                ),
                              ),
                              SizedBox(
                                width: 4.w,
                              ),
                              InkWell(
                                onTap: () {
                                  CustomAlertDialog.showDelayedDeleteDialog(
                                      title: "Delete Position",
                                      subTitle:
                                          "Are you sure you want to delete this position?",
                                      onTap: () {
                                        submittedPositionsController
                                            .hitDeletePositionsInfoApi(
                                                id: positions.id);
                                      });
                                  // submittedPositionsController
                                  //     .hitDeletePositionsInfoApi(
                                  //         id: positions.id);
                                },
                                child: Image(
                                  image: const AssetImage(
                                      "assets/images/ic_delete_admin.png"),
                                  height: 4.2.h,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 2.h,
                  ),
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                        border: Border.all(color: pinkColor),
                        borderRadius: BorderRadius.circular(5)),
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  const CustomText(
                                    text: "Abbreviation: ",
                                    textColor: pinkColor,
                                    textSize: 11,
                                  ),
                                  CustomText(
                                    text: positions.abbreviation ?? "",
                                    textColor: whiteColor,
                                    textSize: 12,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 2.w),
                            Expanded(
                              child: Row(
                                children: [
                                  Expanded(
                                    child: const CustomText(
                                      text: "Order In Rate Sheet: ",
                                      textColor: pinkColor,
                                      textSize: 11,
                                    ),
                                  ),
                                  CustomText(
                                    text: positions.orderInRateSheet
                                            ?.toStringAsFixed(2) ??
                                        "",
                                    textColor: whiteColor,
                                    textSize: 12,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Divider(
                          color: pinkColor,
                          height: 20,
                        ),
                        Row(
                          children: [
                            const CustomText(
                              text: "Full Day Position",
                              fontWeight: FontWeight.w400,
                              textColor: whiteColor,
                              textSize: 12,
                            ),
                            SizedBox(width: 2.w),
                            Transform.scale(
                              scale: 0.70,
                              child: Switch(
                                value: positions.isFullDay ?? false,
                                onChanged: null,
                                activeColor: pinkColor,
                                activeTrackColor: pinkColor.withOpacity(0.5),
                                inactiveThumbColor: Colors.grey,
                                inactiveTrackColor:
                                    Colors.grey.withOpacity(0.3),
                              ),
                            ),
                          ],
                        ),
                        const CustomText(
                          text: "Equipment Provided:",
                          textColor: pinkColor,
                          textSize: 11,
                        ),
                        ((positions.tag?.isEmpty ?? true) ||
                                (positions.tag?.first == ""))
                            ? const CustomText(
                                text: "No Equipment Provided",
                                textColor: whiteColor,
                                textSize: 12,
                              )
                            : RolesChips(roles: positions.equipmentRequired),
                        Divider(
                          color: pinkColor,
                          height: 2.h,
                        ),
                        const CustomText(
                          text: "Category:",
                          textColor: pinkColor,
                          textSize: 11,
                        ),
                        CustomText(
                          text: positions.category ?? "",
                          textColor: whiteColor,
                          textSize: 12,
                        ),
                        Divider(
                          color: pinkColor,
                          height: 2.h,
                        ),
                        const CustomText(
                          text: "Short Description:",
                          textColor: pinkColor,
                          textSize: 11,
                        ),
                        CustomText(
                          text: positions.positionBrief ?? "",
                          textColor: whiteColor,
                          textSize: 12,
                        ),
                        Divider(
                          color: pinkColor,
                          height: 2.h,
                        ),
                        const CustomText(
                          text: "Tags: ",
                          textColor: pinkColor,
                          textSize: 11,
                        ),
                        ((positions.tag?.isEmpty ?? true) ||
                                (positions.tag?.first == ""))
                            ? const CustomText(
                                text: "No Tags",
                                textColor: whiteColor,
                                textSize: 12,
                              )
                            : RolesChips(roles: positions.tag),
                        Divider(
                          color: pinkColor,
                          height: 2.h,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  InkWell(
                                    onTap: () {
                                      CustomAlertDialog.showContractorListAlert(
                                          positions.contractorId, context);
                                    },
                                    child: const CustomText(
                                      underline: true,
                                      text: "Contractor Count: ",
                                      textColor: pinkColor,
                                      textSize: 11,
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () {
                                      CustomAlertDialog.showContractorListAlert(
                                          positions.contractorId, context);
                                    },
                                    child: CustomText(
                                      text: positions.contractorCount
                                              ?.toString() ??
                                          "",
                                      underline: true,
                                      textColor: whiteColor,
                                      textSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 2.w,
                            ),
                            Expanded(
                              child: Row(
                                children: [
                                  const CustomText(
                                    text: "Active: ",
                                    textColor: pinkColor,
                                    textSize: 11,
                                  ),
                                  Transform.scale(
                                    scale: 0.70,
                                    child: Switch(
                                      value: positions.isActive ?? false,
                                      onChanged: (value) {
                                        submittedPositionsController
                                            .hitupdateIsActiveStatus(
                                                id: positions.id,
                                                isActive: (positions.isActive ??
                                                        false)
                                                    ? false
                                                    : true);
                                      },
                                      activeColor: pinkColor,
                                      activeTrackColor: whiteColor,
                                      inactiveThumbColor: Colors.grey,
                                      inactiveTrackColor: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Divider(
                          color: pinkColor,
                          height: 2.h,
                        ),
                        const CustomText(
                          text: "Description:",
                          textColor: pinkColor,
                          textSize: 11,
                        ),
                        CustomText(
                          text: positions.positionDescription ?? "",
                          textColor: whiteColor,
                          textSize: 12,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  hitUpdateContractorsIsActiveApi({value}) async {
    CustomWidgets.showLoader();
    await DioClient().patch(
      "${ApiUrls.updateContractorIsActive}/${model.id}",
      {"isActive": value},
    ).then((value) {
      Get.back();
      submittedPositionsController.hitGetPositionsById(id: model.id);
    });
  }

  hitUpdateContractorsIsApproveApi({value}) async {
    CustomWidgets.showLoader();
    await DioClient().patch(
      "${ApiUrls.approveContractor}/$value",
      {},
    ).then((value) {
      Get.back();
      submittedPositionsController.hitGetPositionsById(id: model.id);
    });
  }

  showEditDialog(Position positions) {
    TextEditingController positionNameController = TextEditingController();
    // TextEditingController defaultRateController = TextEditingController();
    // TextEditingController contractorsRateController = TextEditingController();
    TextEditingController abbreviationController = TextEditingController();
    TextEditingController orderInRateSheetController = TextEditingController();
    TextEditingController equipmentController = TextEditingController();
    TextEditingController shortDescriptionController = TextEditingController();
    TextEditingController tagsController = TextEditingController();
    TextEditingController descriptionController = TextEditingController();
    final RxBool isFullDay = RxBool(positions.isFullDay ?? false);
    final RxBool showContractorNumberToClient =
        RxBool(positions.showContractorNumberToClient ?? false);
    TextEditingController categorySearchController = TextEditingController();
    // defaultRateController.text = positions.defaultRate.toString();
    // contractorsRateController.text = positions.contractorRate.toString();
    positionNameController.text = positions.positionName ?? "";
    equipmentController.text = positions.equipmentRequired?.join(";") ?? "";
    shortDescriptionController.text = positions.positionBrief ?? "";
    tagsController.text = positions.tag?.join(";") ?? "";
    descriptionController.text = positions.positionDescription ?? "";
    abbreviationController.text = positions.abbreviation ?? "";
    orderInRateSheetController.text =
        positions.orderInRateSheet?.toString() ?? "";
    final RxString selectedCategory = RxString('');
    final RxBool showCategoryDropdown = RxBool(false);
    selectedCategory.value = positions.category ?? '';

    // Category list from the API response
    final List<String> categories = [
      'GS Audio',
      'Lighting',
      'Video',
      'I/T',
      'Show Management Data',
      'Meeting Rooms/Breakouts',
      'Exhibits',
      'Scenic',
      'Rigging',
      'Equipment Operators',
      'General',
      'Technical',
      'Management',
    ];
    final RxList<String> filteredCategories = RxList<String>(categories);

    validator() {
      // Position Name, Default Rate, Contractors Rate, Short Description
      if (positionNameController.text.trim() == '') {
        CustomWidgets.errorSnackBar(content: "Please enter position name");
        return false;
      }
      // else if (defaultRateController.text.trim() == '') {
      //   CustomWidgets.errorSnackBar(content: "Please enter default rate");
      //   return false;
      // } else if (contractorsRateController.text.trim() == '') {
      //   CustomWidgets.errorSnackBar(content: "Please enter contractors rate");
      //   return false;
      // }
      else if (shortDescriptionController.text.trim() == '') {
        CustomWidgets.errorSnackBar(content: "Please enter short description");
        return false;
      } // Default rate must be higher than or equal to contractor rate
      // else if (double.parse(defaultRateController.text.trim()) <
      //     double.parse(contractorsRateController.text.trim())) {
      //   CustomWidgets.errorSnackBar(
      //       content:
      //           "Default rate must be higher than or equal to contractor rate");
      //   return false;
      // }
      else {
        return true;
      }
    }

    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.maxFinite,
          height: 80.h,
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
                text: "Edit Position",
                textColor: whiteColor,
                textSize: 16,
                fontWeight: FontWeight.bold,
              ),
              SizedBox(
                height: 1.h,
              ),
              Row(
                children: [
                  const CustomText(
                    text: "Full Day Position",
                    fontWeight: FontWeight.w400,
                    textColor: whiteColor,
                    textSize: 12,
                  ),
                  SizedBox(width: 2.w),
                  Obx(() => Switch(
                        value: isFullDay.value,
                        onChanged: (value) {
                          CustomAlertDialog.showAlertDialog(
                            title: "Confirmation",
                            subTitle:
                                "As this position is already in use, updating the 'Full Day Position' status will impact payout calculations for all ongoing and upcoming events. Are you sure you wish to proceed?",
                            btnText: "Yes",
                            cancelBtnText: "No",
                            onTap: () {
                              isFullDay.value = value;
                              Get.back();
                            },
                          );
                        },
                        activeColor: pinkColor,
                        inactiveThumbColor: whiteColor,
                        inactiveTrackColor: Colors.grey,
                      )),
                ],
              ),
              SizedBox(
                height: 1.h,
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      CustomTextField(
                        controller: positionNameController,
                        hintText: "Enter Name",
                        heading: "Position Name",
                      ),
                      SizedBox(
                        height: 1.h,
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const CustomText(
                            text: "Category",
                            textColor: whiteColor,
                            textSize: 12,
                            fontWeight: FontWeight.w400,
                          ),
                          SizedBox(height: 0.5.h),
                          Obx(() => GestureDetector(
                                onTap: () {
                                  showCategoryDropdown.value =
                                      !showCategoryDropdown.value;
                                  if (showCategoryDropdown.value) {
                                    categorySearchController.clear();
                                    filteredCategories.value = categories;
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 14),
                                  decoration: BoxDecoration(
                                    color: blackColor,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: selectedCategory.value.isEmpty
                                          ? whiteColor.withOpacity(0.3)
                                          : pinkColor,
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      CustomText(
                                        text: selectedCategory.value.isEmpty
                                            ? "Type Here"
                                            : selectedCategory.value,
                                        textColor:
                                            selectedCategory.value.isEmpty
                                                ? whiteColor.withOpacity(0.5)
                                                : whiteColor,
                                        textSize: 12,
                                      ),
                                      Icon(
                                        showCategoryDropdown.value
                                            ? Icons.keyboard_arrow_up
                                            : Icons.keyboard_arrow_down,
                                        color: whiteColor,
                                        size: 20,
                                      ),
                                    ],
                                  ),
                                ),
                              )),
                          Obx(() => showCategoryDropdown.value
                              ? Container(
                                  margin: const EdgeInsets.only(top: 4),
                                  decoration: BoxDecoration(
                                    color: blackColor,
                                    borderRadius: BorderRadius.circular(8),
                                    border:
                                        Border.all(color: pinkColor, width: 1),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Search field
                                      Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: TextField(
                                          controller: categorySearchController,
                                          style: const TextStyle(
                                            color: whiteColor,
                                            fontSize: 12,
                                          ),
                                          decoration: InputDecoration(
                                            hintText: "Search category...",
                                            hintStyle: TextStyle(
                                              color:
                                                  whiteColor.withOpacity(0.5),
                                              fontSize: 12,
                                            ),
                                            prefixIcon: const Icon(
                                              Icons.search,
                                              color: whiteColor,
                                              size: 18,
                                            ),
                                            filled: true,
                                            fillColor:
                                                whiteColor.withOpacity(0.1),
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              borderSide: BorderSide(
                                                color:
                                                    whiteColor.withOpacity(0.3),
                                              ),
                                            ),
                                            enabledBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              borderSide: BorderSide(
                                                color:
                                                    whiteColor.withOpacity(0.3),
                                              ),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              borderSide: const BorderSide(
                                                color: pinkColor,
                                              ),
                                            ),
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 10,
                                            ),
                                          ),
                                          onChanged: (value) {
                                            if (value.isEmpty) {
                                              filteredCategories.value =
                                                  categories;
                                            } else {
                                              filteredCategories.value =
                                                  categories
                                                      .where((category) =>
                                                          category
                                                              .toLowerCase()
                                                              .contains(value
                                                                  .toLowerCase()))
                                                      .toList();
                                            }
                                          },
                                        ),
                                      ),
                                      // Category list
                                      Container(
                                        constraints: BoxConstraints(
                                          maxHeight: 200,
                                        ),
                                        child: Obx(() => ListView.builder(
                                              shrinkWrap: true,
                                              padding: EdgeInsets.zero,
                                              itemCount:
                                                  filteredCategories.length,
                                              itemBuilder: (context, index) {
                                                final category =
                                                    filteredCategories[index];
                                                return InkWell(
                                                  onTap: () {
                                                    selectedCategory.value =
                                                        category;
                                                    showCategoryDropdown.value =
                                                        false;
                                                  },
                                                  child: Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 12,
                                                      vertical: 12,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: selectedCategory
                                                                  .value ==
                                                              category
                                                          ? pinkColor
                                                              .withOpacity(0.2)
                                                          : Colors.transparent,
                                                      border: Border(
                                                        bottom: BorderSide(
                                                          color: whiteColor
                                                              .withOpacity(0.1),
                                                          width: 0.5,
                                                        ),
                                                      ),
                                                    ),
                                                    child: CustomText(
                                                      text: category,
                                                      textColor: whiteColor,
                                                      textSize: 12,
                                                      textAlign:
                                                          TextAlign.start,
                                                    ),
                                                  ),
                                                );
                                              },
                                            )),
                                      ),
                                    ],
                                  ),
                                )
                              : const SizedBox.shrink()),
                        ],
                      ),
                      SizedBox(
                        height: 1.h,
                      ),
                      CustomTextField(
                        controller: abbreviationController,
                        hintText: "Enter Abbreviation",
                        heading: "Abbreviation",
                      ),
                      SizedBox(
                        height: 1.h,
                      ),
                      CustomTextField(
                        controller: orderInRateSheetController,
                        hintText: "Enter Order In Rate Sheet",
                        heading: "Order In Rate Sheet",
                      ),
                      // CustomTextField(
                      //   controller: defaultRateController,
                      //   hintText: "\$0.00",
                      //   heading: "Default Rate (per hour)",
                      //   textInputType: TextInputType.number,
                      // ),
                      // SizedBox(
                      //   height: 1.h,
                      // ),
                      // CustomTextField(
                      //   controller: contractorsRateController,
                      //   hintText: "\$0.00",
                      //   heading: "Contractors Rate (per hour)",
                      //   textInputType: TextInputType.number,
                      // ),
                      SizedBox(
                        height: 1.h,
                      ),
                      CustomTextField(
                        controller: equipmentController,
                        hintText: "Type Equipment with ; separated",
                        heading: "Equipment Provided",
                      ),
                      SizedBox(
                        height: 1.h,
                      ),
                      CustomTextField(
                        controller: shortDescriptionController,
                        hintText: "Enter Short Description",
                        heading: "Short Description",
                      ),
                      SizedBox(
                        height: 1.h,
                      ),
                      CustomTextField(
                        controller: tagsController,
                        hintText: "Type Tags with ; separated",
                        heading: "Tags",
                      ),
                      SizedBox(
                        height: 1.h,
                      ),
                      CustomTextField(
                        controller: descriptionController,
                        hintText: "Type Description",
                        heading: "Description",
                        isMultiline: true,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                height: 1.h,
              ),
              Row(
                children: [
                  Obx(() => Switch(
                        value: showContractorNumberToClient.value,
                        onChanged: (value) {
                          showContractorNumberToClient.value = value;
                        },
                        activeColor: pinkColor,
                        inactiveThumbColor: whiteColor,
                        inactiveTrackColor: Colors.grey,
                      )),
                  SizedBox(width: 2.w),
                  const Expanded(
                    child: CustomText(
                      text:
                          "Show Contractor Number On Contractor List Shared To Client",
                      fontWeight: FontWeight.w400,
                      textColor: whiteColor,
                      textSize: 12,
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 1.h,
              ),
              CustomButton(
                onTap: () async {
                  if (validator()) {
                    // Map map = {
                    //   "id": model.id,
                    //   "positionName": positionNameController.text.trim(),
                    //   // "defaultRate": defaultRateController.text.trim(),
                    //   // "contractorRate": contractorsRateController.text.trim(),
                    //   "equipmentRequired":
                    //       equipmentController.text.trim().split(";"),
                    //   "positionBrief": shortDescriptionController.text.trim(),
                    //   "tag": tagsController.text.trim().split(";"),
                    //   "positionDescription": descriptionController.text.trim(),
                    //   "isFullDay": isFullDay.value,
                    // };
                    Map map = {
                      "id": model.id,
                      "positionName": positionNameController.text.trim(),
                      "category": selectedCategory.value,
                      "abbreviation": abbreviationController.text.trim(),
                      "orderInRateSheet": orderInRateSheetController.text
                              .trim()
                              .isNotEmpty
                          ? int.tryParse(orderInRateSheetController.text.trim())
                          : null,
                      // "defaultRate": defaultRateController.text.trim(),
                      // "contractorRate": contractorsRateController.text.trim(),
                      "equipmentRequired":
                          equipmentController.text.trim().split(";"),
                      "positionBrief": shortDescriptionController.text.trim(),
                      "tag": tagsController.text.trim().split(";"),
                      "positionDescription": descriptionController.text.trim(),
                      "isFullDay": isFullDay.value,
                      "showContractorNumberToClient":
                          showContractorNumberToClient.value,
                    };
                    await submittedPositionsController.hitUpdatePositionApi(
                        model: map);
                    Get.back();
                  } else {
                    return;
                  }
                },
                color: pinkColor,
                title: "Update",
                textSize: 12,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RolesChips extends StatelessWidget {
  final List<String>? roles;

  const RolesChips({super.key, this.roles});

  @override
  Widget build(BuildContext context) {
    // Ensure roles is not null, and if it is, default to an empty list
    List<String> roleList = roles ?? [];

    return Wrap(
      spacing: 8.0,
      runSpacing: 4.0,
      children: roleList
          .map((role) => Chip(
                label: Text(
                  role,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
                backgroundColor: pinkColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                      50), // Adjust to make the chip cylindrical
                ),
              ))
          .toList(),
    );
  }
}
