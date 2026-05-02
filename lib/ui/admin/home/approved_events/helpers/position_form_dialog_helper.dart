import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_and_positions_controller.dart';

import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';

import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';

import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_calendar_dropdown.dart';

import 'package:sizer/sizer.dart';

import '../../../../../widgets/custom_dropdown.dart';
import '../../../../../widgets/custom_model_dropdown.dart';
import '../../../../../widgets/custom_storke_btn.dart';
import '../../../../onboarding_contractor/controller/onboarding_controller.dart';
import '../../../create_event/widget/build_additional_field_widget.dart';
import '../../estimate/controller/estimateController.dart';
import '../../new_request/controllers/new_request_controller.dart';

class PositionFormDialogHelper {
  /// Show Add Position Dialog
  /// This is a common dialog used in both AdminApprovedEstimatePositionScreen
  /// and AdminAssignCoordinatorScreen
  static Future<void> showAddPositionDialog({
    required BuildContext context,
    required String startDate,
    required String endDate,
    required BuildYourEventController buildYourEventController,
    required OnboardingController onboardingController,
    required TextEditingController timeInController,
    required TextEditingController timeEndController,
    required TextEditingController numberOfHoursController,
    required TextEditingController quantityController,
    required TextEditingController additionalCommentController,
    required bool overnight,
    required Function(bool) setOvernight,
    required List<Map<String, dynamic>> fieldsList,
    required RxList<Map<String, dynamic>> additionalEntriesList,
    required Function(List<DateTime>) handleCalendarDates,
    required Function(BuildContext, int) buildField,
    required Future<void> Function(BuildContext, bool, int, bool,
            {bool isFromAdditional})
        selectTime,
    required Function(BuildContext) showManagePositionsDialog,
    required Function(int, {required bool isFromCaledarPick}) togglePickTimeTBD,
    required Function(DateTime, DateTime) selectAllDatesInSession,
    required Function() clearAllDates,
    required Function() clearFields,
    required Future<void> Function(BuildContext, bool, int, bool)
        selectAdditionalDatePosition,
    required Function({Map<String, dynamic>? fieldData}) addNewAdditionalField,
    // UPDATED SIGNATURE - Match the actual method
    required Function(
      dynamic fields, {
      String? startDate,
      String? endDate,
      List<dynamic>? additionalEntries,
    }) hitAddPositionApi,
    required Function(BuildContext) setState,
    bool? isFromEstimateTab,
    bool? isFromApprovedTab,
    bool? isFromNewRequestTab,
  }) {
    return showDialog(
      context: context,
      builder: (_) => Dialog(
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return GestureDetector(
              onTap: () {
                FocusScope.of(context).unfocus();
              },
              child: Container(
                width: double.infinity,
                height: constraints.maxHeight * 0.8,
                margin: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: blackColor,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: pinkColor, width: 1),
                ),
                padding: const EdgeInsets.all(15),
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom,
                  ),
                  child: Obx(() {
                    return SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 0.5.h),
                          const CustomText(
                            text: "Position",
                            fontWeight: FontWeight.w400,
                            textAlign: TextAlign.center,
                            textColor: whiteColor,
                            textSize: 14,
                          ),
                          SizedBox(height: 1.5.h),
                          SizedBox(
                            width: double.infinity,
                            child: CustomSearchableDropdown(
                              items: onboardingController.positionsList,
                              onChanged: (value) {
                                buildYourEventController
                                    .selectedPositions.value = value;
                              },
                            ),
                          ),
                          SizedBox(height: 1.h),
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(width: 1, color: pinkColor),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border.all(width: 1, color: pinkColor),
                                color: blackColor,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    color: blackColor,
                                    child: CustomCalendarDropdown(
                                      initialDate: DateTime.parse(startDate),
                                      showRange: buildYourEventController
                                          .addAllDatesofSession.value,
                                      sessionStartDate:
                                          DateTime.parse(startDate),
                                      sessionEndDate: DateTime.parse(endDate),
                                      onDatesSelected: handleCalendarDates,
                                      additionalWidget: Column(
                                        children: [
                                          if (buildYourEventController
                                              .isCalendarVisible.value)
                                            if (buildYourEventController
                                                .selectedDates.isNotEmpty)
                                              Obx(
                                                  () =>
                                                      buildYourEventController
                                                              .isCalendarVisible
                                                              .value
                                                          ? SizedBox(
                                                              width: double
                                                                  .infinity,
                                                              child: Wrap(
                                                                spacing: 2.0,
                                                                runSpacing: 8.0,
                                                                crossAxisAlignment:
                                                                    WrapCrossAlignment
                                                                        .start,
                                                                children: buildYourEventController
                                                                    .selectedDates
                                                                    .map(
                                                                        (date) {
                                                                  return Padding(
                                                                    padding: const EdgeInsets
                                                                        .symmetric(
                                                                        horizontal:
                                                                            4),
                                                                    child:
                                                                        Container(
                                                                      decoration:
                                                                          BoxDecoration(
                                                                        color: const Color(
                                                                            0xFFD175B6),
                                                                        borderRadius:
                                                                            BorderRadius.circular(15.5),
                                                                        border:
                                                                            Border.all(
                                                                          color:
                                                                              Colors.white,
                                                                          width:
                                                                              1,
                                                                        ),
                                                                      ),
                                                                      child:
                                                                          Padding(
                                                                        padding: const EdgeInsets
                                                                            .symmetric(
                                                                            horizontal:
                                                                                8,
                                                                            vertical:
                                                                                4),
                                                                        child:
                                                                            Row(
                                                                          mainAxisSize:
                                                                              MainAxisSize.min,
                                                                          children: [
                                                                            CustomText(
                                                                              text: buildYourEventController.getFormattedDate(date),
                                                                              textColor: Colors.white,
                                                                              textSize: 9.5,
                                                                            ),
                                                                            const SizedBox(width: 8),
                                                                            GestureDetector(
                                                                              onTap: () {
                                                                                buildYourEventController.removeDate(
                                                                                  date,
                                                                                  sessionStart: startDate,
                                                                                  sessionEnd: endDate,
                                                                                );
                                                                                if (buildYourEventController.selectedDates.isEmpty) {
                                                                                  quantityController.clear();
                                                                                }
                                                                                buildYourEventController.selectedDates.refresh();
                                                                                fieldsList.removeWhere((field) => field['date'] == date);
                                                                              },
                                                                              child: Container(
                                                                                decoration: BoxDecoration(
                                                                                  border: Border.all(color: whiteColor),
                                                                                  shape: BoxShape.circle,
                                                                                ),
                                                                                padding: const EdgeInsets.all(2),
                                                                                child: const Icon(
                                                                                  Icons.close_sharp,
                                                                                  color: Colors.white,
                                                                                  size: 12,
                                                                                  fill: 0.5,
                                                                                ),
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  );
                                                                }).toList(),
                                                              ),
                                                            )
                                                          : const SizedBox
                                                              .shrink()),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (buildYourEventController
                                      .isCalendarVisible.value)
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: const BoxDecoration(
                                        border: Border(
                                          top: BorderSide(color: pinkColor),
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          if (buildYourEventController
                                              .isCalendarVisible.value)
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              children: [
                                                Transform.scale(
                                                  scale: 1.4,
                                                  child: Checkbox(
                                                    shape:
                                                        RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              5),
                                                    ),
                                                    visualDensity:
                                                        VisualDensity.compact,
                                                    side: const BorderSide(
                                                        color: pinkColor),
                                                    activeColor: pinkColor,
                                                    checkColor: whiteColor,
                                                    value:
                                                        buildYourEventController
                                                            .addAllDatesofSession
                                                            .value,
                                                    onChanged: (value) {
                                                      setState(context);
                                                      buildYourEventController
                                                          .addAllDatesofSession
                                                          .value = value ?? false;
                                                      if (value == true) {
                                                        DateTime sessionstart =
                                                            DateTime.parse(
                                                                startDate);
                                                        DateTime sessionend =
                                                            DateTime.parse(
                                                                endDate);
                                                        buildYourEventController
                                                            .showRange = true;
                                                        selectAllDatesInSession(
                                                            sessionstart,
                                                            sessionend);
                                                      } else {
                                                        buildYourEventController
                                                            .showRange = false;
                                                        clearAllDates();
                                                        clearFields();
                                                      }
                                                    },
                                                  ),
                                                ),
                                                const CustomText(
                                                  text:
                                                      "Add positions for each date of the session.",
                                                  textColor: whiteColor,
                                                  textSize: 10,
                                                ),
                                              ],
                                            ),
                                          if (buildYourEventController
                                              .selectedDates.isNotEmpty)
                                            if (buildYourEventController
                                                .isPickTimeEnable.value)
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: InkWell(
                                                      onTap: () {
                                                        selectTime(context,
                                                            true, 0, false,
                                                            isFromAdditional:
                                                                false);
                                                      },
                                                      child: CustomTextField(
                                                        controller:
                                                            timeInController,
                                                        enabled: false,
                                                        heading: "Time In",
                                                        suffixHeadingWidget:
                                                            TextButton(
                                                          onPressed: () {
                                                            buildYourEventController
                                                                .isPickTimeEnable(
                                                                    false);
                                                            buildYourEventController
                                                                .isTBDEnable(
                                                                    true);
                                                            timeInController
                                                                .text = "";
                                                            timeEndController
                                                                .text = "";
                                                            fieldsList
                                                                .asMap()
                                                                .forEach(
                                                                    (index, _) {
                                                              togglePickTimeTBD(
                                                                  index,
                                                                  isFromCaledarPick:
                                                                      true);
                                                            });
                                                          },
                                                          child:
                                                              const CustomText(
                                                            text: "TBD?",
                                                            textColor:
                                                                pinkColor,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            textSize: 11,
                                                          ),
                                                        ),
                                                        hintText: "Select Time",
                                                        suffixIcon:
                                                            "assets/images/ic_white_clock.png",
                                                      ),
                                                    ),
                                                  ),
                                                  SizedBox(width: 3.w),
                                                  Expanded(
                                                    child: InkWell(
                                                      onTap: () {
                                                        selectTime(context,
                                                            false, 0, false,
                                                            isFromAdditional:
                                                                false);
                                                      },
                                                      child: CustomTextField(
                                                        controller:
                                                            timeEndController,
                                                        heading: "Time End",
                                                        suffixHeadingWidget:
                                                            const TextButton(
                                                          onPressed: null,
                                                          child: CustomText(
                                                            text: "",
                                                            textSize: 11,
                                                          ),
                                                        ),
                                                        enabled: false,
                                                        hintText: "Select Time",
                                                        suffixIcon:
                                                            "assets/images/ic_white_clock.png",
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              )
                                            else if (buildYourEventController
                                                .isTBDEnable.value)
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: CustomTextField(
                                                      controller:
                                                          numberOfHoursController,
                                                      onChanged: (value) {
                                                        for (var field
                                                            in fieldsList) {
                                                          field['numberOfHoursController']
                                                              .text = value;
                                                        }
                                                        return value;
                                                      },
                                                      enabled: true,
                                                      heading: "No of Hours ",
                                                      suffixHeadingWidget:
                                                          TextButton(
                                                        onPressed: () {
                                                          buildYourEventController
                                                              .isPickTimeEnable(
                                                                  true);
                                                          buildYourEventController
                                                              .isTBDEnable(
                                                                  false);
                                                          numberOfHoursController
                                                              .text = "";
                                                          fieldsList
                                                              .asMap()
                                                              .forEach(
                                                                  (index, _) {
                                                            togglePickTimeTBD(
                                                                index,
                                                                isFromCaledarPick:
                                                                    true);
                                                          });
                                                        },
                                                        child: const CustomText(
                                                          text: "PickTime?",
                                                          textColor: pinkColor,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          textSize: 11,
                                                        ),
                                                      ),
                                                      hintText: "10",
                                                      inputFormatters: [
                                                        FilteringTextInputFormatter
                                                            .digitsOnly
                                                      ],
                                                    ),
                                                  ),
                                                  SizedBox(width: 3.w),
                                                ],
                                              ),
                                          if (buildYourEventController
                                              .selectedDates.isNotEmpty)
                                            IntrinsicHeight(
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Expanded(
                                                    child: CustomTextField(
                                                      controller:
                                                          quantityController,
                                                      heading: "Quantity",
                                                      onChanged: (value) {
                                                        for (var field
                                                            in fieldsList) {
                                                          field['quantityController']
                                                              .text = value;
                                                        }
                                                        return value;
                                                      },
                                                      textInputType:
                                                          TextInputType.number,
                                                      hintText: "0",
                                                    ),
                                                  ),
                                                  SizedBox(width: 3.w),
                                                  Expanded(
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              top: 12),
                                                      child: Row(
                                                        children: [
                                                          Transform.scale(
                                                            scale: 1.6,
                                                            alignment: Alignment
                                                                .center,
                                                            child: Checkbox(
                                                              materialTapTargetSize:
                                                                  MaterialTapTargetSize
                                                                      .padded,
                                                              shape:
                                                                  RoundedRectangleBorder(
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            5),
                                                              ),
                                                              visualDensity:
                                                                  VisualDensity
                                                                      .compact,
                                                              side: const BorderSide(
                                                                  color:
                                                                      pinkColor),
                                                              activeColor:
                                                                  pinkColor,
                                                              checkColor:
                                                                  whiteColor,
                                                              value: overnight,
                                                              onChanged:
                                                                  (value) {
                                                                if (value !=
                                                                    null) {
                                                                  for (var field
                                                                      in fieldsList) {
                                                                    field['isOvernight']
                                                                            .value =
                                                                        value;
                                                                  }
                                                                  setOvernight(
                                                                      value);
                                                                  setState(
                                                                      context);
                                                                }
                                                              },
                                                            ),
                                                          ),
                                                          const CustomText(
                                                            text: "OverNight",
                                                            textSize: 12,
                                                            textColor:
                                                                whiteColor,
                                                            textAlign: TextAlign
                                                                .center,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 15),
                          SizedBox(
                            width: 100.w,
                            child: ListView.builder(
                              physics: const NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              itemCount: fieldsList.length,
                              itemBuilder: (context, index) => Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8.0),
                                child: buildField(context, index),
                              ),
                            ),
                          ),
                          SizedBox(height: 1.h),
                          if (additionalEntriesList.isNotEmpty)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const CustomText(
                                  text: "Additional entries:",
                                  textSize: 11,
                                  textColor: whiteColor,
                                ),
                                SizedBox(height: 1.h),
                                SizedBox(
                                  width: 100.w,
                                  child: ListView.builder(
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    shrinkWrap: true,
                                    itemCount: additionalEntriesList.length,
                                    itemBuilder: (context, index) =>
                                        BuildAdditionalFieldWidget(
                                      index: index,
                                      additionalFieldList:
                                          additionalEntriesList,
                                      selectTime: selectTime,
                                      selectDatePosition:
                                          selectAdditionalDatePosition,
                                      addNewAdditionalField:
                                          addNewAdditionalField,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          if (buildYourEventController
                                  .selectedPositions.isNotEmpty &&
                              fieldsList.isNotEmpty)
                            Center(
                              child: TextButton(
                                onPressed: () {
                                  showManagePositionsDialog(context);
                                },
                                child: const CustomText(
                                  text: "Manage Positions In Depth",
                                  underline: true,
                                  textSize: 13,
                                  textColor: pinkColor,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          SizedBox(height: 0.5.h),
                          const CustomText(
                            text: "Select An Option",
                            textSize: 12,
                            fontWeight: FontWeight.w300,
                            textColor: whiteColor,
                          ),
                          SizedBox(height: 1.h),
                          Row(
                            children: [
                              Expanded(
                                child: InkWell(
                                  onTap: () {
                                    buildYourEventController.radioOption.value =
                                        0;
                                    fieldsList.asMap().forEach((index, field) {
                                      field['mealOption'] =
                                          buildYourEventController
                                              .radioOption.value;
                                    });
                                  },
                                  child: Row(
                                    children: [
                                      Container(
                                        height: 2.2.h,
                                        width: 2.2.h,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                              color: whiteColor, width: 1.5),
                                        ),
                                        child: Container(
                                          height: 2.h,
                                          width: 2.h,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: buildYourEventController
                                                        .radioOption.value ==
                                                    0
                                                ? pinkColor
                                                : Colors.transparent,
                                          ),
                                        ),
                                      ),
                                      CustomText(
                                        text: "  Meal Provided",
                                        textSize: 12,
                                        fontWeight: FontWeight.w300,
                                        textColor: buildYourEventController
                                                    .radioOption.value ==
                                                0
                                            ? pinkColor
                                            : whiteColor,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: 1.h),
                              Expanded(
                                child: InkWell(
                                  onTap: () {
                                    buildYourEventController.radioOption.value =
                                        1;
                                    fieldsList.asMap().forEach((index, field) {
                                      field['mealOption'] =
                                          buildYourEventController
                                              .radioOption.value;
                                    });
                                  },
                                  child: Row(
                                    children: [
                                      Container(
                                        height: 2.2.h,
                                        width: 2.2.h,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                              color: whiteColor, width: 1.5),
                                        ),
                                        child: Container(
                                          height: 2.h,
                                          width: 2.h,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: buildYourEventController
                                                        .radioOption.value ==
                                                    1
                                                ? pinkColor
                                                : Colors.transparent,
                                          ),
                                        ),
                                      ),
                                      CustomText(
                                        text: "  1 Hour Walkaway",
                                        textSize: 12,
                                        fontWeight: FontWeight.w300,
                                        textColor: buildYourEventController
                                                    .radioOption.value ==
                                                1
                                            ? pinkColor
                                            : whiteColor,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 1.h),
                          Obx(() {
                            return Row(
                              children: [
                                Expanded(
                                  child: CustomDropdownButton(
                                    items: const [
                                      "None",
                                      "Low",
                                      "Medium",
                                      "High"
                                    ],
                                    onChanged: (value) {
                                      buildYourEventController
                                          .complexity.value = value ?? "";
                                      fieldsList
                                          .asMap()
                                          .forEach((index, field) {
                                        field['complexity'] = value;
                                      });
                                    },
                                    heading: "Complexity",
                                    selectedValue: buildYourEventController
                                        .complexity.value,
                                  ),
                                ),
                              ],
                            );
                          }),
                          SizedBox(height: 0.5.h),
                          CustomDropdownButton(
                            items: const [
                              "Blacks (Shorts OK)",
                              "Tech Blacks",
                              "Dress Blacks",
                              "Show Blacks",
                            ],
                            onChanged: (value) {
                              buildYourEventController.attire.value =
                                  value ?? "";
                              fieldsList.asMap().forEach((index, field) {
                                field['attire'] = value;
                              });
                            },
                            heading: "Attire",
                            selectedValue:
                                buildYourEventController.attire.value,
                            suggestion: "Select Attire",
                          ),
                          SizedBox(height: 0.5.h),
                          CustomTextField(
                            controller: additionalCommentController,
                            heading: "Additional Comment",
                            hintText: "Type here...",
                            textInputAction: TextInputAction.next,
                            maxLength: 100,
                            onChanged: (value) {
                              fieldsList.asMap().forEach((index, field) {
                                field['comments'] = value;
                              });
                              return value;
                            },
                          ),
                          SizedBox(height: 1.5.h),
                          Row(
                            children: [
                              Expanded(
                                child: CustomButton(
                                  onTap: () {
                                    hitAddPositionApi(
                                      fieldsList, // Pass as positional parameter
                                      startDate: startDate,
                                      endDate: endDate,
                                      additionalEntries:
                                          additionalEntriesList.toList(),
                                    );
                                  },
                                  color: pinkColor,
                                  title: "Add Position",
                                ),
                              ),
                              SizedBox(width: 4.w),
                              Expanded(
                                child: CustomStrokeBtn(
                                  onTap: () {
                                    Get.back();
                                    if (isFromEstimateTab == true) {
                                      try {
                                        Get.find<Estimatecontroller>()
                                            .isTBDEnable(false);
                                        Get.find<Estimatecontroller>()
                                            .isPickTimeEnable(true);
                                      } catch (e) {
                                        // Controller not found, ignore
                                      }
                                    } else if (isFromApprovedTab == true) {
                                      try {
                                        Get.find<
                                                AdminApprovedEventAndPositionsController>()
                                            .isTBDEnable(false);
                                        Get.find<
                                                AdminApprovedEventAndPositionsController>()
                                            .isPickTimeEnable(true);
                                      } catch (e) {
                                        // Controller not found, ignore
                                      }
                                    } else if (isFromNewRequestTab == true) {
                                      try {
                                        Get.find<NewRequestController>()
                                            .isTBDEnable(false);
                                        Get.find<NewRequestController>()
                                            .isPickTimeEnable(true);
                                      } catch (e) {}
                                    }
                                    buildYourEventController.selectedPositions
                                        .clear();
                                    buildYourEventController
                                        .addAllDatesofSession(false);
                                    clearFields();
                                    clearAllDates();
                                    buildYourEventController.isTBDEnable(false);
                                    buildYourEventController
                                        .isPickTimeEnable(true);
                                  },
                                  title: "Cancel",
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
            );
          },
        ),
      ),
    ).then((e) {
      if (isFromEstimateTab == true) {
        try {
          Get.find<Estimatecontroller>().isTBDEnable(false);
          Get.find<Estimatecontroller>().isPickTimeEnable(true);
        } catch (e) {
          // Controller not found, ignore
        }
      } else if (isFromApprovedTab == true) {
        try {
          Get.find<AdminApprovedEventAndPositionsController>()
              .isTBDEnable(false);
          Get.find<AdminApprovedEventAndPositionsController>()
              .isPickTimeEnable(true);
        } catch (e) {
          // Controller not found, ignore
        }
      } else if (isFromNewRequestTab == true) {
        try {
          Get.find<NewRequestController>().isTBDEnable(false);
          Get.find<NewRequestController>().isPickTimeEnable(true);
        } catch (e) {}
      }
      buildYourEventController.selectedPositions.clear();
      buildYourEventController.addAllDatesofSession(false);
      clearFields();
      clearAllDates();
      buildYourEventController.isTBDEnable(false);
      buildYourEventController.isPickTimeEnable(true);
    });
  }
}
