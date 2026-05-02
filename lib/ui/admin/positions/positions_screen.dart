import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/admin_model/positions.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/routes/Routes.dart';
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

class PositionsScreen extends StatefulWidget {
  const PositionsScreen({super.key});

  @override
  State<PositionsScreen> createState() => _PositionsScreenState();
}

class _PositionsScreenState extends State<PositionsScreen> {
  final submittedPositionsController = Get.put(SubmitPositions());
  final searchController = TextEditingController();
  Timer? _debounce;
  UserModel? userModel;
  bool openAddDialogue = false;

  @override
  void initState() {
    userModel = Get.find<Storage>().restoreUserData();
    if (Get.arguments != null && Get.arguments['openAddDialogue'] != null) {
      openAddDialogue = Get.arguments['openAddDialogue'];
    }

    _loadInitialData();
    submittedPositionsController.hitGetAllPositionsApi().then((value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (openAddDialogue == true) {
          showAddPositionDialog();
        }
      });
    });
    super.initState();
  }

  Future<void> _loadInitialData() async {
    try {
      // if (mounted) {
      //   setState(() {
      //     isLoading = true;
      //   });
      // }

      await submittedPositionsController.hitGetAllPositionsApi();

      if (mounted) {
        // setState(() {
        //   isLoading = false;
        // });

        // Show dialog after loading is complete
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (openAddDialogue == true) {
            showAddPositionDialog();
          }
        });
      }
    } catch (error) {
      if (mounted) {
        // setState(() {
        //   isLoading = false;
        // });
        CustomWidgets.errorSnackBar(
          content: "Failed to load positions. Please try again.",
        );
      }
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    searchController.dispose();
    submittedPositionsController.getAllPositionsListSearchEnable.value = false;
    super.dispose();
  }

  bool isCanEditPosition(String userRole, [bool isAddPosition = false]) {
    if (userRole == "superAdmin") {
      return true;
    } else if (userRole == "admin") {
      return isAddPosition;
    } else if (userRole == "coordinator") {
      return isAddPosition;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: CustomBackgroundContainer(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Column(
                  children: [
                    CommonToolBar(),
                    SizedBox(
                      height: 1.h,
                    ),
                    const CustomText(
                      text: "Positions",
                      textColor: whiteColor,
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: CustomTextField(
                            iscrossbtn: true,
                            controller: searchController,
                            onSumbit: (value) {
                              // Cancel any pending debounce timer
                              if (_debounce?.isActive ?? false) {
                                _debounce!.cancel();
                              }

                              if ((value ?? "").isNotEmpty) {
                                submittedPositionsController
                                    .currentSearchTerm.value = value ?? "";
                                submittedPositionsController
                                    .getAllPositionsListSearchEnable
                                    .value = true;
                                submittedPositionsController
                                    .hitGetAllPositionsApi(
                                        search: value ?? "", resetPage: true);
                              } else {
                                submittedPositionsController
                                    .currentSearchTerm.value = '';
                                submittedPositionsController
                                    .getAllPositionsListSearchEnable
                                    .value = false;
                                submittedPositionsController
                                    .hitGetAllPositionsApi(resetPage: true);
                              }
                              return null;
                            },
                            onChanged: (value) {
                              // Cancel the previous timer
                              if (_debounce?.isActive ?? false) {
                                _debounce!.cancel();
                              }

                              if ((value ?? "").isEmpty) {
                                submittedPositionsController
                                    .currentSearchTerm.value = '';
                                submittedPositionsController
                                    .getAllPositionsListSearchEnable
                                    .value = false;
                                submittedPositionsController
                                    .hitGetAllPositionsApi(resetPage: true);
                              } else {
                                // Start a new timer
                                _debounce = Timer(
                                    const Duration(milliseconds: 500), () {
                                  submittedPositionsController
                                      .currentSearchTerm.value = value ?? "";
                                  submittedPositionsController
                                      .getAllPositionsListSearchEnable
                                      .value = true;
                                  submittedPositionsController
                                      .hitGetAllPositionsApi(
                                          search: value ?? "", resetPage: true);
                                });
                              }
                              return null;
                            },
                            hintText: "Search here",
                            prefixIcon: "assets/images/ic_search.png",
                          ),
                        ),
                        SizedBox(
                          width: 2.w,
                        ),
                        if (userModel != null &&
                            (isCanEditPosition(userModel!.userRole!,
                                userModel!.canPositionEdit!)))
                          InkWell(
                            onTap: () {
                              showAddPositionDialog();
                            },
                            child: Container(
                              height: 48, // Fixed height in logical pixels
                              width: 48,
                              margin: const EdgeInsets.only(bottom: 5),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFFF00FF),
                                      Color(0xFF8F00FF),
                                    ],
                                    begin: FractionalOffset(0.0, 0.0),
                                    end: FractionalOffset(1.0, 0.0),
                                    stops: [0.0, 1.0],
                                    tileMode: TileMode.clamp),
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(color: whiteColor),
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.add,
                                  color: whiteColor,
                                  size: 25,
                                ),
                              ),
                            ),
                          )
                      ],
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    commonList(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  showAddPositionDialog() {
    TextEditingController positionNameController = TextEditingController();
    // TextEditingController defaultRateController = TextEditingController();
    // TextEditingController contractorsRateController = TextEditingController();
    TextEditingController abbreviationController = TextEditingController();
    TextEditingController orderInRateSheetController = TextEditingController();
    TextEditingController categorySearchController = TextEditingController();

    TextEditingController equipmentController = TextEditingController();
    TextEditingController shortDescriptionController = TextEditingController();
    TextEditingController tagsController = TextEditingController();
    TextEditingController descriptionController = TextEditingController();
    final RxBool isFullDay = RxBool(false);
    final RxBool showContractorNumberToClient = RxBool(false);
    final RxString selectedCategory = RxString('');
    final RxBool showCategoryDropdown = RxBool(false);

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

    // defaultRateController.text = "0.00";
    // contractorsRateController.text = "0.00";
    validator() {
      // Position Name, Default Rate, Contractors Rate, Short Description
      if (positionNameController.text.trim() == '') {
        CustomWidgets.errorSnackBar(content: "Please enter position name");
        return false;
      } else if (selectedCategory.value.isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please select a category");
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
      }
      // Default rate must be higher than or equal to contractor rate
      // else if (double.parse(defaultRateController.text.trim() <
      //     double.parse(contractorsRateController.text.trim())) {
      //   CustomWidgets.errorSnackBar(
      //       content:
      //           "Client rate must be higher than or equal to contractor rate");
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
                text: "Add Position",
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
                          isFullDay.value = value;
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
                      // Category Dropdown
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
                        // textInputType: TextInputType.number,
                      ),
                      SizedBox(
                        height: 1.h,
                      ),
                      CustomTextField(
                        controller: orderInRateSheetController,
                        hintText: "Enter Order In Rate Sheet",
                        heading: "Order In Rate Sheet",
                        // textInputType: TextInputType.number,
                      ),
                      // CustomTextField(
                      //   controller: defaultRateController,
                      //   hintText: "\$0.00",
                      //   heading: "Client rate (per hour)",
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
                    Map map = {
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
                    await submittedPositionsController.hitAddPositionApi(
                        model: map);
                    Get.back();
                  } else {
                    return;
                  }
                },
                color: pinkColor,
                title: "Add Position",
                textSize: 12,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Admin Common List
  commonList() {
    return Obx(() {
      List<Position> getAllAdminUserData =
          submittedPositionsController.getAllPositionsListSearchEnable.value
              ? submittedPositionsController.getAllPositionsSearchList
              : submittedPositionsController.getAllPositionsList;
      return Expanded(
          child: submittedPositionsController.isLoading.value
              ? CustomWidgets.cupertino()
              : RefreshIndicator(
                  backgroundColor: pinkColor,
                  color: whiteColor,
                  onRefresh: () async {
                    submittedPositionsController.page.value = 1;
                    await submittedPositionsController.hitGetAllPositionsApi(
                        resetPage: true);
                  },
                  child: ListView.builder(
                      controller: submittedPositionsController
                          .positionsScrollController,
                      shrinkWrap: true,
                      itemCount: getAllAdminUserData.length +
                          (submittedPositionsController.isLoadingMore.value
                              ? 1
                              : 0),
                      itemBuilder: (context, index) {
                        // Show loading indicator at the bottom
                        if (index == getAllAdminUserData.length) {
                          return Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Center(
                              child: CustomWidgets.cupertino(),
                            ),
                          );
                        }

                        Position model = getAllAdminUserData[index];
                        return InkWell(
                          onTap: () {
                            Get.toNamed(Routes.adminPositionsDetailsScreen,
                                arguments: model);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 15),
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                                color: index.isEven
                                    ? whiteColor.withAlpha(30)
                                    : Colors.transparent,
                                border: Border.all(
                                    color: whiteColor.withAlpha(30),
                                    width: 1.5),
                                borderRadius: BorderRadius.circular(5)),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                    child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CustomText(
                                      text: "${model.positionName}",
                                      textAlign: TextAlign.start,
                                      textColor: whiteColor,
                                      fontWeight: FontWeight.w300,
                                      textSize: isTab() ? 10 : 9,
                                      maxlines: 1,
                                    ),
                                    CustomText(
                                      text: "${model.category}",
                                      textAlign: TextAlign.start,
                                      textColor: whiteColor,
                                      fontWeight: FontWeight.w300,
                                      textSize: isTab() ? 10 : 9,
                                      maxlines: 1,
                                    ),
                                  ],
                                )),
                                Expanded(
                                    child: InkWell(
                                  onTap: () {
                                    CustomAlertDialog.showContractorListAlert(
                                        model.contractorId, context);
                                  },
                                  child: CustomText(
                                    text:
                                        "Contractors: ${model.contractorCount}",
                                    textAlign: TextAlign.center,
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w300,
                                    textSize: 10,
                                    maxlines: 1,
                                    underline: true,
                                  ),
                                )),
                                SizedBox(width: 2.w),
                                Expanded(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      CustomText(
                                        text: "Status:",
                                        textAlign: TextAlign.end,
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w300,
                                        textSize: isTab() ? 3.sp : 9,
                                      ),
                                      SizedBox(width: 1.w),
                                      // Spacer between label and value
                                      RichText(
                                        text: TextSpan(
                                          style: TextStyle(
                                            color: whiteColor,
                                            fontSize: isTab() ? 5.5.sp : 12,
                                            fontWeight: FontWeight.w300,
                                          ),
                                          children: [
                                            TextSpan(
                                              text: model.isActive ?? false
                                                  ? "Active"
                                                  : "Inactive",
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              ],
                            ),
                          ),
                        );
                      }),
                ));
    });
  }
}
