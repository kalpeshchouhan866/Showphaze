import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:sizer/sizer.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class AdminAddPositionDialog {
  static final BuildYourEventController buildYourEventController =
      Get.find<BuildYourEventController>();

  static Widget buildField({
    required int index,
    required BuildContext context,
    required String startDate,
    required String endDates,
    required List<Map<String, dynamic>> fieldsList,
    required TextEditingController positionStartDateController,
    required List<TextEditingController> startDateControllers,
    required List<Map<String, dynamic>> positionsList,
    required void Function(VoidCallback fn) setState,
    required TextEditingController timeInController,
    required TextEditingController timeEndController,
    required TextEditingController quantityController,
    required TextEditingController numberOfHoursController,
    required TextEditingController additionalCommentController,
    bool overnight = false,
    required void Function(int) deleteField,
  }) {
    final field = fieldsList[index];
    return Obx(() {
      final showPickTime =
          buildYourEventController.isPickTimeEnables1.length > index &&
              buildYourEventController.isPickTimeEnables1[index];

      final showTBD = buildYourEventController.isTBDEnables1.length > index &&
          buildYourEventController.isTBDEnables1[index];

      return Container(
        decoration: BoxDecoration(
          border: Border.all(width: 1.5, color: pinkColor),
          borderRadius: BorderRadius.circular(8),
          color: blackColor,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      selectDatePosition(
                        setState: setState,
                        context: context,
                        fromDate: true,
                        startDate: startDate,
                        endDates: endDates,
                        index: index,
                        isFromManage: false,
                        fieldsList: fieldsList,
                        positionStartDateController:
                            positionStartDateController,
                        startDateControllers: startDateControllers,
                        positionsList: positionsList,
                      );
                    },
                    child: CustomTextField(
                      heading: "Start Date",
                      controller: field['startDateController'],
                      hintText: "Type here...",
                      suffixIcon: 'assets/images/ic_calender.png',
                      textInputType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      enabled: false,
                    ),
                  ),
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: CustomTextField(
                    controller: field['quantityController'],
                    heading: "Quantity",
                    textInputType: TextInputType.number,
                    hintText: "0",
                  ),
                ),
              ],
            ),
            SizedBox(height: 0.8.h),
            if (showPickTime)
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        selectTime(
                          context: context,
                          isTimeIn: true,
                          index: index,
                          isFromManage: false,
                          fieldsList: fieldsList,
                        );
                      },
                      child: CustomTextField(
                        controller: field['timeInController'],
                        enabled: false,
                        heading: "Time In",
                        suffixHeadingWidget: TextButton(
                          onPressed: () => togglePickTimeTBD(index, fieldsList),
                          child: const CustomText(
                            text: "TBD?",
                            textColor: pinkColor,
                            fontWeight: FontWeight.w600,
                            textSize: 11,
                          ),
                        ),
                        hintText: "Select Time",
                        suffixIcon: "assets/images/ic_white_clock.png",
                      ),
                    ),
                  ),
                  SizedBox(width: 3.w),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        selectTime(
                          context: context,
                          isTimeIn: false,
                          index: index,
                          isFromManage: false,
                          fieldsList: fieldsList,
                        );
                      },
                      child: CustomTextField(
                        controller: field['timeEndController'],
                        heading: "Time End",
                        suffixHeadingWidget: const TextButton(
                          onPressed: null,
                          child: CustomText(
                            text: "",
                            textSize: 11,
                          ),
                        ),
                        enabled: false,
                        hintText: "Select Time",
                        suffixIcon: "assets/images/ic_white_clock.png",
                      ),
                    ),
                  ),
                ],
              )
            else if (showTBD)
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: field['numberOfHoursController'],
                      enabled: true,
                      heading: "No of Hours ",
                      suffixHeadingWidget: TextButton(
                        onPressed: () => togglePickTimeTBD(index, fieldsList),
                        child: const CustomText(
                          text: "PickTime?",
                          textColor: pinkColor,
                          fontWeight: FontWeight.w600,
                          textSize: 11,
                        ),
                      ),
                      hintText: "10",
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                  ),
                  SizedBox(width: 3.w),
                ],
              ),
            SizedBox(height: 0.8.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CustomText(
                      text: "OverNight",
                      textSize: 12,
                      textColor: whiteColor,
                    ),
                    Transform.scale(
                      scale: 1.4,
                      child: Obx(
                        () => Checkbox(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                          visualDensity: VisualDensity.compact,
                          side: const BorderSide(color: pinkColor),
                          activeColor: pinkColor,
                          checkColor: whiteColor,
                          value: field["isOvernight"].value,
                          onChanged: (value) {
                            field['isOvernight'].value = value!;
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                !buildYourEventController.addAllDatesofSession.value
                    ? Row(
                        children: [
                          InkWell(
                            onTap: () {
                              _addNewField(
                                  fieldData: fieldsList[index],
                                  fieldsList: fieldsList,
                                  date: buildYourEventController
                                      .selectedDates[index],
                                  setState: setState,
                                  timeInController: timeInController,
                                  timeEndController: timeEndController,
                                  quantityController: quantityController,
                                  numberOfHoursController:
                                      numberOfHoursController,
                                  additionalCommentController:
                                      additionalCommentController,
                                  overnight: overnight);
                            },
                            child: Image(
                              image: const AssetImage(
                                "assets/images/ic_square.png",
                              ),
                              height: 5.2.h,
                            ),
                          ),
                          SizedBox(width: 3.w),
                          if (fieldsList.length > 1)
                            InkWell(
                              onTap: () {
                                deleteField(index);
                              },
                              child: Image(
                                image: const AssetImage(
                                  "assets/images/ic_delete_admin.png",
                                ),
                                height: 5.2.h,
                              ),
                            ),
                        ],
                      )
                    : Row(
                        children: [
                          if (index == fieldsList.length - 1)
                            InkWell(
                              onTap: () {
                                _addNewAdditionalField(fieldsList);
                              },
                              child: Container(
                                height: 5.2.h,
                                width: 11.w,
                                decoration: BoxDecoration(
                                  color: whiteColor,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.add,
                                    color: pinkColor,
                                    size: 30,
                                  ),
                                ),
                              ),
                            ),
                          SizedBox(width: 3.w),
                          if (fieldsList.length > 1)
                            InkWell(
                              onTap: () {
                                deleteField(index);
                              },
                              child: Image(
                                image: const AssetImage(
                                  "assets/images/ic_delete_admin.png",
                                ),
                                height: 5.2.h,
                              ),
                            ),
                        ],
                      ),
              ],
            ),
          ],
        ),
      );
    });
  }

  static Future<void> selectDatePosition({
    required BuildContext context,
    required bool fromDate,
    required String startDate,
    required String endDates,
    required int index,
    required bool isFromManage,
    required List<Map<String, dynamic>> fieldsList,
    required TextEditingController positionStartDateController,
    required List<TextEditingController> startDateControllers,
    required List<Map<String, dynamic>> positionsList,
    required void Function(VoidCallback fn) setState,
  }) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: parseDateTime(startDate) ?? DateTime.now(),
      firstDate: parseDateTime(startDate) ?? DateTime.now(),
      lastDate:
          parseDateTime(endDates) ?? DateTime.now().add(Duration(days: 365)),
    );

    if (picked != null) {
      setState(() {
        if (fromDate && isFromManage) {
          startDateControllers[index].text =
              CustomWidgets.formattedStringDateYy(picked.toIso8601String());
          positionsList[index]['date'] = DateFormat('yyyy-MM-dd').format(
            DateFormat('E MM/dd/yyyy').parse(startDateControllers[index].text),
          );
        } else {
          fieldsList[index]['date'] = picked;
          fieldsList[index]['startDateController'].text =
              CustomWidgets.formattedStringDateYy(picked.toIso8601String());
          buildYourEventController.selectedDates[index] = picked;
          buildYourEventController.selectedDates.refresh();
          positionStartDateController.text =
              CustomWidgets.formattedStringDateYy(picked.toIso8601String());
        }
      });
      // positionsList.refresh();
      // fieldsList.refresh();
    }
  }

  static Future<void> selectTime({
    required BuildContext context,
    required bool isTimeIn,
    required int index,
    required bool isFromManage,
    required List<Map<String, dynamic>> fieldsList,
  }) async {
    final now = TimeOfDay.now();
    final snappedMinute = (now.minute / 30).round() * 30 % 60;
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: now.hour, minute: snappedMinute),
    );

    if (picked != null) {
      final field = fieldsList[index];
      final controller =
          isTimeIn ? field['timeInController'] : field['timeEndController'];
      controller.text = picked.format(context);
    }
  }

  static void _addNewField({
    required Map<String, dynamic> fieldData,
    required List<Map<String, dynamic>> fieldsList,
    required DateTime? date,
    required void Function(VoidCallback fn) setState,
    required TextEditingController timeInController,
    required TextEditingController timeEndController,
    required TextEditingController quantityController,
    required TextEditingController numberOfHoursController,
    required TextEditingController additionalCommentController,
    bool overnight = false,
  }) {
    setState(() {
      DateTime fieldDate = date ?? DateTime.now();

      // Check if date is already in the list to avoid duplicates
      bool alreadyExists =
          fieldsList.any((field) => field['date'] == fieldDate);
      if (alreadyExists) return;
      // Capture current values from main controllers and state
      String currentTimeIn = timeInController.text;
      String currentTimeEnd = timeEndController.text;
      String currentQuantity = quantityController.text;
      String currentNumberOfHours = numberOfHoursController.text;
      bool currentOvernight = overnight; // Your main checkbox state

      fieldsList.add({
        'date': fieldDate,
        'startDateController': TextEditingController(
          text: fieldData['startDateController']?.text ??
              CustomWidgets.formattedStringDateYy(fieldDate.toIso8601String()),
        ),
        'quantityController': TextEditingController(
          text: fieldData['quantityController']?.text ?? currentQuantity,
        ),
        'timeInController': TextEditingController(
          text: fieldData['timeInController']?.text ?? currentTimeIn,
        ),
        'numberOfHoursController': TextEditingController(
          text: fieldData['numberOfHoursController']?.text ??
              currentNumberOfHours,
        ),
        'timeEndController': TextEditingController(
          text: fieldData['timeEndController']?.text ?? currentTimeEnd,
        ),
        'isOvernight':
            RxBool(fieldData['isOvernight']?.value ?? currentOvernight),
        "complexity": buildYourEventController.complexity.value,
        "attire": buildYourEventController.attire.value,
        "Comments": additionalCommentController.text,
        "mealOption": buildYourEventController.radioOption.value,
      });

      int currentIndex = fieldsList.length - 1;

      // Inherit time mode state from main UI
      if (fieldData == null) {
        buildYourEventController.isPickTimeEnables1
            .add(buildYourEventController.isPickTimeEnable.value);
        buildYourEventController.isTBDEnables1
            .add(buildYourEventController.isTBDEnable.value);
      } else {
        // Copy from previous field if duplicating
        bool previousPickTimeEnable =
            buildYourEventController.isPickTimeEnables1[currentIndex - 1];
        bool previousTBDEnable =
            buildYourEventController.isTBDEnables1[currentIndex - 1];

        buildYourEventController.isPickTimeEnables1.add(previousPickTimeEnable);
        buildYourEventController.isTBDEnables1.add(previousTBDEnable);
      }

      buildYourEventController.isPickTimeEnables1.refresh();
      buildYourEventController.isTBDEnables1.refresh();
    });
  }

  static void _addNewAdditionalField(List<Map<String, dynamic>> fieldsList) {
    final newField = {
      'startDateController': TextEditingController(),
      'quantityController': TextEditingController(),
      'timeInController': TextEditingController(),
      'timeEndController': TextEditingController(),
      'numberOfHoursController': TextEditingController(),
      'isOvernight': false.obs,
      'date': DateTime.now(),
    };
    fieldsList.add(newField);
    buildYourEventController.isPickTimeEnables1.add(false);
    buildYourEventController.isTBDEnables1.add(false);
    buildYourEventController.selectedDates.add(DateTime.now());
    // fieldsList.refresh();
  }

  static void togglePickTimeTBD(
      int index, List<Map<String, dynamic>> fieldsList) {
    if (buildYourEventController.isPickTimeEnables1[index]) {
      buildYourEventController.isPickTimeEnables1[index] = false;
      buildYourEventController.isTBDEnables1[index] = true;
    } else if (buildYourEventController.isTBDEnables1[index]) {
      buildYourEventController.isTBDEnables1[index] = false;
      buildYourEventController.isPickTimeEnables1[index] = true;
    }
    // fieldsList.refresh();
  }

  static DateTime? parseDateTime(String? dateTimeString) {
    if (dateTimeString == null || dateTimeString.isEmpty) {
      return null;
    }

    try {
      return DateTime.parse(dateTimeString);
    } catch (e) {
      log('Error parsing date: $e');
      return null;
    }
  }
}
