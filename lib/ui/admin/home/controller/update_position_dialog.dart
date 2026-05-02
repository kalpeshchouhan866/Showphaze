import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:interval_time_picker/interval_time_picker.dart';
import 'package:interval_time_picker/models/visible_step.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/network/model/opportunity_conflict_model.dart';
import 'package:showphaze/network/model/positions_model.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_and_positions_controller.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_time_picker.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_dropdown.dart';
import 'package:showphaze/widgets/custom_model_dropdown.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class UpdatePosition {
  final buildYourEventController = Get.put(BuildYourEventController());
  final onboardingController = Get.put(OnboardingController());
  // final submittedEventsController = Get.put(SubmittedEventsController());

  final positionStartDateEditController = TextEditingController();
  final timeInEditController = TextEditingController();
  final timeEndEditController = TextEditingController();
  final quantityEditController = TextEditingController();
  final attireEditController = TextEditingController();
  final additionalEditCommentController = TextEditingController();
  void showUpdatePositionDialog({
    required PositionsDetails model,
    required EventData event,
    required int index,
    required SessionData data,
    required BuildContext context,
    required Function setState,
    required RxBool isOverNightShift,
    required RxBool isEmailSentContClient,
    Function? refreshPositions, // Add refreshPositions parameter
  }) {
    positionStartDateEditController.text =
        CustomWidgets.formattedStringDateYy(model.startDate ?? "");

    // timeInEditController.text =
    //     CustomWidgets.formattedStringTime(model.timeIn ?? "");
    // timeEndEditController.text =
    //     CustomWidgets.formattedStringTime(model.timeOut ?? "");
    timeInEditController.text = CustomWidgets.utcToTimezone(
        model.timeIn ?? "", event.eventTimeZone ?? "");
    timeEndEditController.text = CustomWidgets.utcToTimezone(
        model.timeOut ?? "", event.eventTimeZone ?? "");
    quantityEditController.text = (model.quantity ?? 0).toString();
    buildYourEventController.complexityEdit.value = model.complexity ?? "";

    log(model.selectOption ?? "");

    if ((model.selectOption ?? "").contains("NA") ||
        (model.selectOption ?? "").contains("na")) {
      buildYourEventController.radioOptionEdit.value = -1;
    } else if ((model.selectOption ?? "").contains("meal") ||
        (model.selectOption ?? "").contains("Meal")) {
      buildYourEventController.radioOptionEdit.value = 0;
    } else {
      buildYourEventController.radioOptionEdit.value = 1;
    }

    buildYourEventController.attireEdit.value = model.attire ?? "";
    additionalEditCommentController.text = model.additionalComments ?? "";
    isOverNightShift.value = model.overNightShift ?? false;

    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Obx(() {
          return Container(
            width: double.infinity,
            height: 80.h,
            margin: const EdgeInsets.all(15),
            decoration: BoxDecoration(
                color: blackColor,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: pinkColor, width: 1)),
            padding: const EdgeInsets.all(15),
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: 0.5.h,
                    ),
                    const Center(
                      child: CustomText(
                        text: "Update Position",
                        fontWeight: FontWeight.w400,
                        textAlign: TextAlign.center,
                        textColor: whiteColor,
                        textSize: 14,
                      ),
                    ),
                    SizedBox(
                      height: 1.5.h,
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: AbsorbPointer(
                        absorbing: true,
                        child: CustomSearchableDropdown(
                          isFromEditPosition: true,
                          items: onboardingController.positionsList,
                          selectedPositionModel:
                              Positions(positionName: model.positionName ?? ""),
                          onChanged: (value) {
                            buildYourEventController.selectedPositions.value =
                                value;
                          },
                          isDisableText: true,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 0.5.h,
                    ),
                    InkWell(
                      onTap: () {
                        // _selectDatePositionEdit(context, true,setState);
                        _selectDatePositionEdit(context, true,
                            data.sessionStart!, data.sessionEnd!, setState);
                      },
                      child: CustomTextField(
                        heading: "Start Date  ",
                        controller: positionStartDateEditController,
                        hintText: "Type here...",
                        suffixIcon: 'assets/images/ic_calender.png',
                        textInputType: TextInputType.text,
                        textInputAction: TextInputAction.next,
                        enabled: false,
                      ),
                    ),
                    SizedBox(
                      height: 0.5.h,
                    ),
                    Row(
                      children: [
                        Expanded(
                            child: InkWell(
                          onTap: () {
                            _selectTimeEdit(context, true, setState);
                          },
                          child: CustomTextField(
                              controller: timeInEditController,
                              enabled: false,
                              heading: "Time In ",
                              hintText: "Select Time",
                              suffixIcon: "assets/images/ic_white_clock.png"),
                        )),
                        SizedBox(
                          width: 3.w,
                        ),
                        Expanded(
                            child: InkWell(
                          onTap: () {
                            _selectTimeEdit(context, false, setState);
                          },
                          child: CustomTextField(
                              controller: timeEndEditController,
                              heading: "Time End ",
                              enabled: false,
                              hintText: "Select Time",
                              suffixIcon: "assets/images/ic_white_clock.png"),
                        )),
                      ],
                    ),
                    SizedBox(
                      height: 0.5.h,
                    ),
                    Row(
                      children: [
                        Expanded(
                            child: CustomTextField(
                          controller: quantityEditController,
                          heading: "Quantity",
                          textInputType: TextInputType.number,
                          hintText: "0",
                          enabled: false,
                          isDisableText: true,
                        )),
                        SizedBox(
                          width: 3.w,
                        ),
                        Expanded(
                            child: CustomDropdownButton(
                          items: const ["None", "Low", "Medium", "High"],
                          onChanged: (value) {
                            buildYourEventController.complexityEdit.value =
                                value ?? "";
                          },
                          heading: "Complexity",
                          selectedValue:
                              buildYourEventController.complexityEdit.value,
                        )),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const CustomText(
                            text: "OverNight",
                            textSize: 12,
                            textColor: whiteColor),
                        Transform.scale(
                          scale: 1.2,
                          child: Obx(
                            () => Checkbox(
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5)),
                              visualDensity: VisualDensity.compact,
                              side: const BorderSide(color: pinkColor),
                              activeColor: pinkColor,
                              checkColor: whiteColor,
                              value: isOverNightShift.value,
                              onChanged: (value) {
                                isOverNightShift.value = value!;
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 0.5.h,
                    ),
                    const CustomText(
                      text: "Select An Option",
                      textSize: 12,
                      fontWeight: FontWeight.w300,
                      textColor: whiteColor,
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              buildYourEventController.radioOptionEdit.value =
                                  0;
                            },
                            child: Row(
                              children: [
                                Container(
                                    height: 2.2.h,
                                    width: 2.2.h,
                                    decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                            color: whiteColor, width: 1.5)),
                                    child: Container(
                                      height: 2.h,
                                      width: 2.h,
                                      decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: buildYourEventController
                                                      .radioOptionEdit.value ==
                                                  0
                                              ? pinkColor
                                              : Colors.transparent),
                                    )),
                                CustomText(
                                  text: "  Meal Provided",
                                  textSize: 12,
                                  fontWeight: FontWeight.w300,
                                  textColor: buildYourEventController
                                              .radioOptionEdit.value ==
                                          0
                                      ? pinkColor
                                      : whiteColor,
                                )
                              ],
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              buildYourEventController.radioOptionEdit.value =
                                  1;
                            },
                            child: Row(
                              children: [
                                Container(
                                    height: 2.2.h,
                                    width: 2.2.h,
                                    decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                            color: whiteColor, width: 1.5)),
                                    child: Container(
                                      height: 2.h,
                                      width: 2.h,
                                      decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: buildYourEventController
                                                      .radioOptionEdit.value ==
                                                  1
                                              ? pinkColor
                                              : Colors.transparent),
                                    )),
                                CustomText(
                                  text: "  1 Hour Walkaway",
                                  textSize: 12,
                                  fontWeight: FontWeight.w300,
                                  textColor: buildYourEventController
                                              .radioOptionEdit.value ==
                                          1
                                      ? pinkColor
                                      : whiteColor,
                                )
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 0.5.h,
                    ),
                    CustomDropdownButton(
                      items: const [
                        "Blacks (Shorts OK)",
                        "Tech Blacks",
                        "Dress Blacks",
                        "Show Blacks"
                      ],
                      onChanged: (value) {
                        buildYourEventController.attireEdit.value = value ?? "";
                      },
                      heading: "Attire",
                      selectedValue: buildYourEventController.attireEdit.value,
                      suggestion: 'Select Attire',
                    ),
                    SizedBox(
                      height: 0.5.h,
                    ),
                    CustomTextField(
                      controller: additionalEditCommentController,
                      heading: "Additional Comment",
                      hintText: "Type here...",
                      textInputAction: TextInputAction.next,
                      maxLength: 100,
                    ),
                    SizedBox(
                      height: 0.5.h,
                    ),
                    Row(
                      children: [
                        Transform.scale(
                          scale: 1.2,
                          child: Obx(
                            () => Checkbox(
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5)),
                              visualDensity: VisualDensity.compact,
                              side: const BorderSide(color: pinkColor),
                              activeColor: pinkColor,
                              checkColor: whiteColor,
                              value: isEmailSentContClient.value,
                              onChanged: (value) {
                                isEmailSentContClient.value = value!;
                              },
                            ),
                          ),
                        ),
                        const Expanded(
                          child: CustomText(
                            text:
                                "Notify client and assigned contractor as well",
                            textSize: 12,
                            fontWeight: FontWeight.w300,
                            textColor: whiteColor,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 1.5.h,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: CustomButton(
                              onTap: () {
                                // Get.back();
                                hitUpdatePositionApi(
                                    model,
                                    model.sId ?? "",
                                    model.positionName ?? "",
                                    index,
                                    data.sId!,
                                    event.sId ?? "",
                                    event.eventTimeZone ?? "UTC",
                                    isOverNightShift.value,
                                    isEmailSentContClient.value,
                                    refreshPositions); // Pass refreshPositions to hitUpdatePositionApi
                              },
                              color: pinkColor,
                              title: "Update Position"),
                        ),
                        SizedBox(
                          width: 2.w,
                        ),
                        Expanded(
                          child: CustomStrokeBtn(
                              onTap: () {
                                buildYourEventController.radioOptionEdit(-1);
                                isOverNightShift(false);

                                Get.back();
                              },
                              title: "Cancel"),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  DateTime selectedDatePositionEdit = DateTime.now();

  Future<void> _selectDatePositionEdit(BuildContext context, bool fromDate,
      String startDate, String endDate, Function setState) async {
    DateTime now = DateTime.now();
    // session start date
    DateTime sessionstart = DateTime.parse(startDate);
    DateTime sessionend = DateTime.parse(endDate);

    // Ensure initialDate is within the range of sessionstart and sessionend
    DateTime initialDate;
    if (now.isBefore(sessionstart)) {
      initialDate =
          sessionstart; // If now is before session start, use sessionstart
    } else if (now.isAfter(sessionend)) {
      initialDate = sessionend; // If now is after session end, use sessionend
    } else {
      initialDate = now; // Otherwise, use now
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: sessionstart,
      lastDate: sessionend,
    );

    if (picked != null && picked != selectedDatePositionEdit) {
      setState(() {
        selectedDatePositionEdit = picked;
        positionStartDateEditController.text =
            CustomWidgets.formattedStringDateYy(
                selectedDatePositionEdit.toIso8601String());
      });
    }
  }

  TimeOfDay selectedTimeEdit = TimeOfDay.now();

  Future<void> _selectTimeEdit(
      BuildContext context, bool isFromIn, Function setState) async {
    // final TimeOfDay? pickedTime = await showIntervalTimePicker(
    //   context: context,
    //   initialTime: selectedTimeEdit,
    //   interval: 30,
    //   visibleStep: VisibleStep.thirtieths,
    //   builder: (BuildContext? context, Widget? child) {
    //     return MediaQuery(
    //       data: MediaQuery.of(context!).copyWith(alwaysUse24HourFormat: false),
    //       child: child!,
    //     );
    //   },
    // );
    final TimeOfDay? pickedTime =
        await timePickerDialog(initialTime: selectedTimeEdit);

    if (pickedTime != null) {
      setState(() {
        selectedTimeEdit = pickedTime;

        if (isFromIn) {
          timeInEditController.text =
              _formatTimeOfDay(selectedTimeEdit, context);
        } else {
          timeEndEditController.text =
              _formatTimeOfDay(selectedTimeEdit, context);
        }
      });
    }
  }

  String _formatTimeOfDay(TimeOfDay time, BuildContext context) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    final format = MaterialLocalizations.of(context).formatTimeOfDay;
    return format(time);
  }

  hitUpdatePositionApi(
      PositionsDetails model,
      String positionId,
      String positionName,
      int index,
      String sid,
      String eventId,
      String eventTimeZone,
      bool isOverNightShift,
      bool isEmailSentContClient,
      [Function? refreshPositions]) async {
    // Add optional refreshPositions parameter
    /// On Update Time this should be not required.
    /* if ((buildYourEventController.positionData.value.sId ?? "").isEmpty) {
      log("Position id :: ${buildYourEventController.positionData.value.sId ?? ""}");
      CustomWidgets.errorSnackBar(content: "Please select position");
      return;
    }*/
    if (positionStartDateEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select start date");
      return;
    }
    if (timeInEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select time in");
      return;
    }
    if (timeEndEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select time end");
      return;
    }
    if (quantityEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter quantity");
      return;
    }
    // if (additionalEditCommentController.text.trim().isEmpty) {
    //   CustomWidgets.errorSnackBar(content: "Please enter additional comment");
    //   return;
    // }

    String startDate = DateFormat('yyyy-MM-dd').format(
        DateFormat('E MM/dd/yyyy')
            .parse(positionStartDateEditController.text.trim()));
    String timeIn = CustomWidgets.convertToUtc(timeInEditController.text.trim(),
        DateTime.parse(startDate), eventTimeZone);
    String timeOut = CustomWidgets.convertToUtc(
        timeEndEditController.text.trim(),
        DateTime.parse(startDate),
        eventTimeZone);

    var map = {
      "positions": [
        {
          "id": model.sId ?? "",
          "positionId": model.positionId ?? "",
          "positionName": model.positionName ?? "",
          "startDate": startDate,
          "timeIn": timeIn,
          "timeOut": timeOut,
          "quantity": int.parse(quantityEditController.text.trim()),
          "complexity":
              buildYourEventController.complexityEdit.value.toLowerCase(),
          "selectOption": buildYourEventController.radioOptionEdit.value == -1
              ? "NA"
              : buildYourEventController.radioOptionEdit.value == 0
                  ? "meal provided"
                  : "1 hour walk away",
          "additionalComments": additionalEditCommentController.text.trim(),
          "attire": buildYourEventController.attireEdit.value,
          "overNightShift": isOverNightShift,
          "numberOfHours": "",
          "isEmail_Sent_Cont_Client": isEmailSentContClient
        }
      ]
    };

    CustomWidgets.showLoader();
    await DioClient()
        .put("${ApiUrls.updateMultiplePositions}?sessionId=$sid", map)
        .then((value) async {
      Get.back();
      if (value != null) {
        CustomWidgets.hideLoader();

        CustomWidgets.successSnackBar(content: "Position updated");

        // Call refreshPositions callback if provided
        if (refreshPositions != null) {
          refreshPositions();
        }

        if (Get.isRegistered<AdminApprovedEventAndPositionsController>()) {
          // Get.find<
          //         AdminApprovedEventAndPositionsController>()
          //     .newRequestPositionDetailsList
          //     .removeAt(index);
          Get.find<AdminApprovedEventAndPositionsController>()
              .fetchSessionPositions(eventIds: eventId ?? '')
              .whenComplete(() {
            Get.find<AdminApprovedEventAndPositionsController>()
                .updateFilteredPositions(sid ?? '');

            Get.find<AdminApprovedEventAndPositionsController>()
                .updateFilteredPositions(sid ?? '');
          });
        }

        // model.positionName = model.positionName;
        // model.startDate = positionStartDateEditController.text.trim();
        // model.timeIn = timeInEditController.text.trim();
        // model.timeOut = timeEndEditController.text.trim();
        // model.quantity = int.parse(quantityEditController.text.trim());
        // model.complexity = buildYourEventController.complexityEdit.value;
        // model.selectOption = buildYourEventController.radioOptionEdit.value == 0
        //     ? "Lunch Provided"
        //     : "1 Hour Walkaway";
        // model.additionalComments = additionalEditCommentController.text.trim();
        // model.attire = buildYourEventController.attireEdit.value;
        // submittedEventsController.newRequestPositionDetailsList[index] = model;
        // // buildYourEventController.positionDataList.refresh();
        // buildYourEventController.attireEdit.value = "";
        // submittedEventsController.hitGetSessionPositions(id ?? '');
      }
    });
  }

  void showDeletePositionDialog({
    required PositionsDetails model,
    required int index,
    required SessionData data,
    required String id,
    required eventId,
    Function? refreshPositions,
  }) {
    CustomAlertDialog.showDelayedDeleteDialog(
      color: redColor,
      title: "Delete",
      subTitle: "Are you sure you want to delete this position?",
      onTap: () async {
        final controller = Get.put(AdminApprovedEventAndPositionsController());
        final DioClient dio = DioClient();

        Future<void> refreshData() async {
          if (refreshPositions != null) refreshPositions();
          if (Get.isRegistered<AdminApprovedEventAndPositionsController>()) {
            await controller.fetchSessionPositions(eventIds: eventId ?? '');
            controller.updateFilteredPositions(id ?? '');
          }
        }

        Future<void> deletePosition({required bool anyway}) async {
          final payload = {
            "positions": [
              {"sessionId": data.sId, "id": model.sId ?? ""}
            ],
            "anyway": anyway
          };

          CustomWidgets.showLoader();
          try {
            final response = await dio.put(
              "${ApiUrls.deleteMultiplePositions}?eventId=$eventId",
              payload,
            );
            CustomWidgets.hideLoader();

            if (response == null) return;

            final responseData = response.data;
            final hasConflict = responseData['reimbursementAttached'] == true &&
                responseData['reimbursementAttachedPositions'] != null;
            final hasContractorConflict =
                responseData['contractorReimbursementAttached'] == true &&
                    responseData['reimbursementAttachedToContractors'] != null;

            if (hasConflict || hasContractorConflict) {
              HoldDownAndScheduleBooking? conflict;
              HoldDownAndScheduleBooking? contractorConflict;

              if (responseData['reimbursementAttachedPositions'] != null) {
                conflict = HoldDownAndScheduleBooking.fromJson(
                  responseData['reimbursementAttachedPositions'],
                );
              }
              if (responseData['reimbursementAttachedToContractors'] != null) {
                contractorConflict = HoldDownAndScheduleBooking.fromJson(
                  responseData['reimbursementAttachedToContractors'],
                );
              }

              CustomAlertDialog.showDeleteConflictAlert(
                deletedConflict: conflict,
                contractorConflict: contractorConflict,
                onTap: () async {
                  Get.back();
                  await deletePosition(anyway: true);
                },
              );
              return;
            }

            await refreshData();
          } catch (e, stack) {
            CustomWidgets.hideLoader();
            debugPrint("Error deleting position: $e\n$stack");
          }
        }

        await deletePosition(anyway: false);
      },
    );
  }
}
