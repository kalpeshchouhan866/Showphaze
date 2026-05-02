// lib/ui/admin/home/approved_events/helpers/position_dialog_methods_helper.dart

import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/position_info_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_and_positions_controller.dart';
import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../../../../network/model/positions_model.dart';
import '../../../../../widgets/custom_button.dart';
import '../../../../../widgets/custom_dropdown.dart';
import '../../../../../widgets/custom_storke_btn.dart';
import '../../../widget/custom_alert_dialog.dart';
import '../../estimate/controller/estimateController.dart';
import '../../new_request/controllers/new_request_controller.dart';
import '../../new_request/controllers/new_request_positions.dart';

class PositionDialogMethodsHelper {
  final RxList<Map<String, dynamic>> positionsList =
      <Map<String, dynamic>>[].obs;
  final List<TextEditingController> startDateControllers = [];
  final List<TextEditingController> timeInControllers = [];
  final List<TextEditingController> timeEndControllers = [];
  final List<TextEditingController> quantityControllers = [];
  final List<TextEditingController> numberOfHoursControllers = [];
  final List<TextEditingController> additionalComment = [];
  final List<FocusNode> numberOfHoursFocusNodes = [];
  final List<FocusNode> commentsFocusNodes = [];
  List<RxBool> isEditingComments = [];
  List<RxBool> isEditingNumberOfHours = [];
  final RxList<int> selectedPositions = <int>[].obs;
  final RxBool allSelected = false.obs;
  final RxString searchQuery = ''.obs;
  final RxString selectedPositionFilter = ''.obs;
  final RxString selectedDateFilter = ''.obs;
  final RxList<Map<String, dynamic>> copiedPositions =
      <Map<String, dynamic>>[].obs;
  List<Map<String, dynamic>> initialPositions = [];
  // Controllers and state
  final BuildYourEventController buildYourEventController;
  final RxList<Map<String, dynamic>> fieldsList;
  final RxList<Map<String, dynamic>> additionalEntriesList;
  final String? sessionId;
  final String? eventId;
  final String? startDate;
  final String? endDate;
  final Function(Function()) setStateCallback;

  final bool? isFromEstimateTab;
  final bool? isFromApprovedTab;
  final bool? isFromNewRequestTab;

  // Time tracking
  TimeOfDay? selectedTimeIn;
  TimeOfDay? selectedTimeOut;
  TimeOfDay selectedTime = TimeOfDay.now();
  var isTimeValid = false.obs;

  PositionDialogMethodsHelper({
    required this.buildYourEventController,
    required this.fieldsList,
    required this.additionalEntriesList,
    required this.sessionId,
    required this.eventId,
    required this.startDate,
    required this.endDate,
    required this.setStateCallback,
    this.isFromEstimateTab = false,
    this.isFromApprovedTab = false,
    this.isFromNewRequestTab = false,
  });

  // =============================================================================
  // CALENDAR DATE HANDLING
  // =============================================================================

  // ✅ ADD HELPER METHOD TO GET APPROPRIATE CONTROLLER
  dynamic _getController() {
    try {
      if (isFromEstimateTab == true) {
        return Get.find<Estimatecontroller>();
      } else if (isFromApprovedTab == true) {
        return Get.find<AdminApprovedEventAndPositionsController>();
      } else if (isFromNewRequestTab == true) {
        return Get.find<NewRequestController>(); // ✅ NEW CONDITION
      }
      return null;
    } catch (e) {
      log('Controller not found: $e');
      return null;
    }
  }

  bool areAllSessionDatesSelected() {
    DateTime sessionStart = DateTime.parse(startDate ?? "");
    DateTime sessionEnd = DateTime.parse(endDate ?? "");

    final selectedDates = buildYourEventController.selectedDates;
    final sessionDates = <DateTime>[];
    DateTime currentDate = sessionStart;
    while (currentDate.isBefore(sessionEnd) ||
        currentDate.isAtSameMomentAs(sessionEnd)) {
      sessionDates.add(currentDate);
      currentDate = currentDate.add(const Duration(days: 1));
    }

    return sessionDates.every((sessionDate) => selectedDates.any(
        (selectedDate) =>
            selectedDate.year == sessionDate.year &&
            selectedDate.month == sessionDate.month &&
            selectedDate.day == sessionDate.day));
  }

  void handleCalendarDates(List<DateTime> dates) {
    final newDates = dates.toSet().toList();

    fieldsList.removeWhere((field) => !newDates.contains(field['date']));

    for (DateTime date in newDates) {
      if (!fieldsList.any((field) => field['date'] == date)) {
        addNewField(date: date);
      }
    }

    buildYourEventController.addAllDatesofSession.value =
        areAllSessionDatesSelected();

    buildYourEventController.selectedDates.refresh();
    setStateCallback(() {});
  }

  void selectAllDatesInSession(
      DateTime sessionStartDate, DateTime sessionEndDate) {
    buildYourEventController.selectedDates.clear();

    DateTime currentDate = sessionStartDate;
    while (currentDate.isBefore(sessionEndDate) ||
        currentDate.isAtSameMomentAs(sessionEndDate)) {
      buildYourEventController.selectedDates.add(currentDate);
      currentDate = currentDate.add(const Duration(days: 1));
    }
    handleCalendarDates(buildYourEventController.selectedDates);
    buildYourEventController.selectedDates.refresh();
  }

  void clearAllDates() {
    buildYourEventController.selectedDates.clear();
    handleCalendarDates(buildYourEventController.selectedDates);
    buildYourEventController.selectedDates.refresh();
  }

  // =============================================================================
  // FIELD MANAGEMENT
  // =============================================================================

  void addNewField({Map<String, dynamic>? fieldData, DateTime? date}) {
    setStateCallback(() {
      DateTime fieldDate = date ?? DateTime.now();

      bool alreadyExists =
          fieldsList.any((field) => field['date'] == fieldDate);
      if (alreadyExists) return;

      fieldsList.add({
        'date': fieldDate,
        'startDateController': TextEditingController(
          text: fieldData?['startDateController']?.text ??
              CustomWidgets.formattedStringDateYy(fieldDate.toIso8601String()),
        ),
        'quantityController': TextEditingController(
          text: fieldData?['quantityController']?.text ?? "",
        ),
        'timeInController': TextEditingController(
          text: fieldData?['timeInController']?.text ?? "",
        ),
        'numberOfHoursController': TextEditingController(
          text: fieldData?['numberOfHoursController']?.text ?? "",
        ),
        'timeEndController': TextEditingController(
          text: fieldData?['timeEndController']?.text ?? "",
        ),
        'isOvernight': RxBool(fieldData?['isOvernight']?.value ?? false),
        "complexity": buildYourEventController.complexity.value,
        "attire": buildYourEventController.attire.value,
        "Comments": "",
        "mealOption": buildYourEventController.radioOption.value,
      });

      int currentIndex = fieldsList.length - 1;

      if (fieldData == null) {
        buildYourEventController.isPickTimeEnables1
            .add(buildYourEventController.isPickTimeEnable.value);
        buildYourEventController.isTBDEnables1
            .add(buildYourEventController.isTBDEnable.value);
      } else {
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

  void deleteField(int index) {
    setStateCallback(() {
      fieldsList.removeAt(index);
      buildYourEventController.isPickTimeEnables1.removeAt(index);
      buildYourEventController.isTBDEnables1.removeAt(index);
      if (fieldsList.isEmpty) {
        addNewField();
      }
    });
  }

  void clearFields() {
    setStateCallback(() {
      for (var field in fieldsList) {
        field['startDateController']?.clear();
        field['quantityController']?.clear();
        field['numberOfHoursController']?.clear();
        field['timeInController']?.clear();
        field['timeEndController']?.clear();
      }
      fieldsList.clear();
      buildYourEventController.isPickTimeEnables1.clear();
      buildYourEventController.isTBDEnables1.clear();
      buildYourEventController.isAdditionalTBDEnables1.clear();
      buildYourEventController.isAdditionalPickTimeEnables1.clear();

      for (var field in additionalEntriesList) {
        field['startDateController']?.clear();
        field['quantityController']?.clear();
        field['numberOfHoursController']?.clear();
        field['timeInController']?.clear();
        field['timeEndController']?.clear();
      }
      additionalEntriesList.clear();
    });
  }

  // =============================================================================
  // ADDITIONAL ENTRIES
  // =============================================================================

  void addNewAdditionalField({Map<String, dynamic>? fieldData}) {
    setStateCallback(() {
      additionalEntriesList.add({
        'startDateController': TextEditingController(
            text: fieldData?['startDateController']?.text ?? ""),
        'quantityController': TextEditingController(
            text: fieldData?['quantityController']?.text ?? ""),
        'timeInController': TextEditingController(
            text: fieldData?['timeInController']?.text ?? ""),
        'numberOfHoursController': TextEditingController(
            text: fieldData?['numberOfHoursController']?.text ?? ""),
        'timeEndController': TextEditingController(
            text: fieldData?['timeEndController']?.text ?? ""),
        'isOvernight': RxBool(fieldData?['isOvernight']?.value ?? false),
        "mealOption": buildYourEventController.radioOption.value,
        "complexity": buildYourEventController.complexity.value,
        "attire": buildYourEventController.attire.value,
        "Comments": ""
      });

      int currentIndex = additionalEntriesList.length - 1;

      if (fieldData != null) {
        bool previousPickTimeEnable = buildYourEventController
            .isAdditionalPickTimeEnables1[currentIndex - 1];
        bool previousTBDEnable =
            buildYourEventController.isAdditionalTBDEnables1[currentIndex - 1];

        buildYourEventController.isAdditionalPickTimeEnables1
            .add(previousPickTimeEnable);
        buildYourEventController.isAdditionalTBDEnables1.add(previousTBDEnable);
      } else {
        buildYourEventController.isAdditionalPickTimeEnables1.add(true);
        buildYourEventController.isAdditionalTBDEnables1.add(false);
      }

      buildYourEventController.isAdditionalPickTimeEnables1.refresh();
      buildYourEventController.isAdditionalTBDEnables1.refresh();
    });
  }

  // =============================================================================
  // TOGGLE PICK TIME / TBD
  // =============================================================================

  void togglePickTimeTBD(int index, {bool isFromCaledarPick = false}) {
    buildYourEventController.isTBDEnables1[index] =
        !buildYourEventController.isTBDEnables1[index];
    buildYourEventController.isPickTimeEnables1[index] =
        !buildYourEventController.isPickTimeEnables1[index];

    if (isFromCaledarPick) {
      if (buildYourEventController.isTBDEnables1[index]) {
        for (var field in fieldsList) {
          field['timeInController'].clear();
          field['timeEndController'].clear();
        }
      } else {
        for (var field in fieldsList) {
          field['numberOfHoursController'].clear();
        }
      }
    }

    if (buildYourEventController.isTBDEnables1[index]) {
      fieldsList[index]['timeInController'].text = "";
      fieldsList[index]['timeEndController'].text = "";
    } else {
      fieldsList[index]['numberOfHoursController'].text = "";
    }
  }

  // =============================================================================
  // DATE SELECTION
  // =============================================================================

  parseDateTime(String? dateTimeString) {
    if (dateTimeString == null || dateTimeString.isEmpty) {
      return null; // Return null if the input is null or empty
    }

    try {
      return DateTime.parse(dateTimeString);
    } catch (e) {
      // Handle parsing errors, e.g., log the error or return null
      log('Error parsing date: $e');
      return null;
    }
  }

  Future<void> selectDatePosition(
      BuildContext context, bool fromDate, int index, bool isFromManage) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: parseDateTime(startDate.toString()),
        firstDate: parseDateTime(startDate.toString()),
        lastDate: parseDateTime(endDate.toString()));

    if (picked != null) {
      setStateCallback(() {
        if (fromDate && !isFromManage) {
          fieldsList[index]['date'] = picked;
          fieldsList[index]['startDateController'].text =
              CustomWidgets.formattedStringDateYy(picked.toIso8601String());
          buildYourEventController.selectedDates[index] = picked;
          buildYourEventController.selectedDates.refresh();
        }
      });
      fieldsList.refresh();
    }
  }

  Future<void> selectAdditionalDatePosition(
      BuildContext context, bool fromDate, int index, bool isFromManage) async {
    DateTime now = DateTime.now();
    DateTime sessionstart = DateTime.parse(startDate ?? "");
    DateTime sessionend = DateTime.parse(endDate ?? "");
    DateTime initialDate = now.isBefore(sessionstart) ? sessionstart : now;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: sessionstart,
      lastDate: sessionend,
    );

    if (picked != null) {
      setStateCallback(() {
        additionalEntriesList[index]['startDateController'].text =
            CustomWidgets.formattedStringDateYy(picked.toIso8601String());
      });
    }
  }

  // =============================================================================
  // TIME SELECTION
  // =============================================================================

  bool validateTime(bool isOvernightShift) {
    if (selectedTimeIn != null && selectedTimeOut != null) {
      int timeInMinutes = selectedTimeIn!.hour * 60 + selectedTimeIn!.minute;
      int timeOutMinutes = selectedTimeOut!.hour * 60 + selectedTimeOut!.minute;

      if (!isOvernightShift) {
        isTimeValid.value = timeOutMinutes >= timeInMinutes;
      } else {
        isTimeValid.value = false;
      }
    } else {
      isTimeValid.value = false;
    }
    return isTimeValid.value;
  }

  String formatTimeOfDay(BuildContext context, TimeOfDay time) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    final format = MaterialLocalizations.of(context).formatTimeOfDay;
    return format(time);
  }

  Future<void> selectTime(
      BuildContext context, bool isFromIn, int index, bool isFromManage,
      {bool isFromAdditional = false, bool isFromCaledarPick = false}) async {
    TimeOfDay initialTime;
    if (isFromIn) {
      initialTime = selectedTimeIn ?? const TimeOfDay(hour: 0, minute: 0);
    } else {
      initialTime = selectedTimeOut ?? const TimeOfDay(hour: 12, minute: 0);
    }
    final snappedMinute0 = (initialTime.minute / 30).round() * 30 % 60;
    initialTime = TimeOfDay(hour: initialTime.hour, minute: snappedMinute0);

    final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: initialTime,
        builder: (BuildContext? context, Widget? child) {
          return MediaQuery(
            data:
                MediaQuery.of(context!).copyWith(alwaysUse24HourFormat: false),
            child: child!,
          );
        });

    if (pickedTime != null) {
      setStateCallback(() {
        selectedTime = pickedTime;
        final formattedTime = formatTimeOfDay(context, selectedTime);

        if (isFromCaledarPick) {
          if (isFromIn) {
            selectedTimeIn = pickedTime;
            bool isOverNightShift = fieldsList[index]["isOvernight"].value;
            validateTime(isOverNightShift);
            for (var field in fieldsList) {
              field['timeInController'].text = formattedTime;
            }
          } else {
            selectedTimeOut = pickedTime;
            bool isOverNightShift = fieldsList[index]["isOvernight"].value;
            validateTime(isOverNightShift);

            if (!isOverNightShift && !isTimeValid.value) {
              CustomWidgets.errorSnackBar(
                  content:
                      "Time out should be greater than or equal to time in");
              return;
            }
            for (var field in fieldsList) {
              field['timeEndController'].text = formattedTime;
            }
          }
        }

        if (isFromAdditional) {
          if (isFromIn) {
            selectedTimeIn = pickedTime;
            bool isOverNightShift =
                additionalEntriesList[index]["isOvernight"].value;
            validateTime(isOverNightShift);

            additionalEntriesList[index]["timeInController"].text =
                formattedTime;
          } else {
            selectedTimeOut = pickedTime;
            bool isOverNightShift =
                additionalEntriesList[index]["isOvernight"].value;
            validateTime(isOverNightShift);

            if (!isOverNightShift && !isTimeValid.value) {
              CustomWidgets.errorSnackBar(
                  content:
                      "Time out should be greater than or equal to time in");
              return;
            }
            additionalEntriesList[index]["timeEndController"].text =
                formattedTime;
          }
        } else {
          if (isFromIn) {
            selectedTimeIn = pickedTime;
            bool isOverNightShift = fieldsList[index]["isOvernight"].value;
            validateTime(isOverNightShift);
            fieldsList[index]["timeInController"].text = formattedTime;
          } else {
            selectedTimeOut = pickedTime;
            bool isOverNightShift = fieldsList[index]["isOvernight"].value;
            validateTime(isOverNightShift);

            if (!isOverNightShift && !isTimeValid.value) {
              CustomWidgets.errorSnackBar(
                  content:
                      "Time out should be greater than or equal to time in");
              return;
            }
            fieldsList[index]["timeEndController"].text = formattedTime;
          }
        }
      });
    }
  }

  // =============================================================================
  // BUILD FIELD WIDGET
  // =============================================================================

  Widget buildField(int index) {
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
            color: blackColor),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      selectDatePosition(Get.context!, true, index, false);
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
                        selectTime(Get.context!, true, index, false);
                      },
                      child: CustomTextField(
                        controller: field['timeInController'],
                        enabled: false,
                        heading: "Time In",
                        suffixHeadingWidget: TextButton(
                          onPressed: () => togglePickTimeTBD(index),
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
                        selectTime(Get.context!, false, index, false);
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
                      onPressed: () => togglePickTimeTBD(index),
                      child: const CustomText(
                        text: "PickTime?",
                        textColor: pinkColor,
                        fontWeight: FontWeight.w600,
                        textSize: 11,
                      ),
                    ),
                    hintText: "10",
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  )),
                  SizedBox(
                    width: 3.w,
                  ),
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
                        text: "OverNight", textSize: 12, textColor: whiteColor),
                    Transform.scale(
                      scale: 1.4,
                      child: Obx(
                        () => Checkbox(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5)),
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
                if (!buildYourEventController.addAllDatesofSession.value)
                  Row(
                    children: [
                      InkWell(
                        onTap: () {
                          addNewField(fieldData: fieldsList[index]);
                        },
                        child: Image(
                          image:
                              const AssetImage("assets/images/ic_square.png"),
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
                                "assets/images/ic_delete_admin.png"),
                            height: 5.2.h,
                          ),
                        ),
                    ],
                  )
                else
                  Row(
                    children: [
                      if (index == fieldsList.length - 1)
                        InkWell(
                          onTap: () {
                            addNewAdditionalField();
                          },
                          child: Container(
                              height: 5.2.h,
                              width: 11.w,
                              decoration: BoxDecoration(
                                  color: whiteColor,
                                  borderRadius: BorderRadius.circular(8)),
                              child: const Center(
                                  child: Icon(
                                Icons.add,
                                color: pinkColor,
                                size: 30,
                              ))),
                        ),
                      SizedBox(width: 3.w),
                      if (fieldsList.length > 1)
                        InkWell(
                          onTap: () {
                            deleteField(index);
                          },
                          child: Image(
                            image: const AssetImage(
                                "assets/images/ic_delete_admin.png"),
                            height: 5.2.h,
                          ),
                        ),
                    ],
                  )
              ],
            ),
          ],
        ),
      );
    });
  }

  // =============================================================================
  // MANAGE POSITIONS DIALOG (STUB)
  // =============================================================================

  void showManagePositionsDialog(BuildContext context) {
    _initializeManagePositions();
    _buildManagePositionsDialogUI(context);
  }

  void _initializeManagePositions() {
    positionsList.clear();
    startDateControllers.clear();
    timeInControllers.clear();
    timeEndControllers.clear();
    quantityControllers.clear();
    numberOfHoursControllers.clear();
    additionalComment.clear();
    selectedPositions.clear();
    allSelected(false);
    isEditingComments.clear();
    isEditingNumberOfHours.clear();

    List<String> sessionDates = [];
    if (buildYourEventController.addAllDatesofSession.value) {
      DateTime startDateNew = DateTime.parse(startDate!);
      DateTime endDateNew = DateTime.parse(endDate!);
      while (startDateNew.isBefore(endDateNew) ||
          startDateNew.isAtSameMomentAs(endDateNew)) {
        sessionDates.add(DateFormat('yyyy-MM-dd').format(startDateNew));
        startDateNew = startDateNew.add(const Duration(days: 1));
      }
    }

    _processFieldsForManageDialog(sessionDates);
    _loadPositions();
    _saveInitialPositions();
  }

  void _processFieldsForManageDialog(List<String> sessionDates) {
    void processItems(List<dynamic> items, List<bool> tbdList,
        List<bool> pickTimeList, bool isAdditional) {
      for (var position in buildYourEventController.selectedPositions) {
        for (int index = 0; index < items.length; index++) {
          var item = items[index];

          if (index >= tbdList.length || index >= pickTimeList.length) {
            CustomWidgets.errorSnackBar(
                content: "Internal error: TBD data mismatch");
            return;
          }

          final isTBD = tbdList[index];
          final isPickTime = pickTimeList[index];

          String startDate;
          if (isAdditional) {
            startDate = DateFormat('yyyy-MM-dd').format(
                DateFormat('E MM/dd/yyyy')
                    .parse(item['startDateController'].text));
          } else {
            startDate = sessionDates.isNotEmpty
                ? sessionDates[index]
                : DateFormat('yyyy-MM-dd').format(DateFormat('E MM/dd/yyyy')
                    .parse(item['startDateController'].text));
          }

          int quantity = int.tryParse(item["quantityController"].text) ?? 1;

          for (int i = 0; i < quantity; i++) {
            positionsList.add({
              "position": position.positionName,
              "isBackupPosition": position.isBackupPosition,
              "sId": position.sId,
              "date": startDate,
              "quantity": "1",
              "timeIn": isTBD
                  ? RxString("TBD")
                  : RxString(item['timeInController'].text),
              "timeOut": isTBD
                  ? RxString("TBD")
                  : RxString(item['timeEndController'].text),
              "numberOfHours":
                  isTBD ? item['numberOfHoursController'].text : null,
              "mealOption": RxInt(item['mealOption']),
              "isOvernight": RxBool(item['isOvernight'].value),
              "isTBD": RxBool(isTBD),
              "isPickTime": RxBool(isPickTime),
              "complexity": RxString(item['complexity'] ?? "-"),
              "attire": RxString(
                  item['attire'].toString().isNotEmpty ? item['attire'] : "-"),
              "comments": item['comments']
            });

            buildYourEventController.isTBDEnables.add(isTBD);
            buildYourEventController.isPickTimeEnables.add(isPickTime);
          }
        }
      }
      positionsList.refresh();
    }

    if (fieldsList.isNotEmpty) {
      processItems(fieldsList, buildYourEventController.isTBDEnables1,
          buildYourEventController.isPickTimeEnables1, false);
    }

    if (additionalEntriesList.isNotEmpty) {
      processItems(
        additionalEntriesList,
        buildYourEventController.isAdditionalTBDEnables1 ?? [],
        buildYourEventController.isAdditionalPickTimeEnables1 ?? [],
        true,
      );
    }
  }

  void _loadPositions() {
    _sortPositionsByDate();
  }

  void _sortPositionsByDate() {
    final sorted = positionsList.toList()
      ..sort((a, b) => a['date'].compareTo(b['date']));
    positionsList.assignAll(sorted);
  }

  void _saveInitialPositions() {
    initialPositions = positionsList.map((position) {
      return {
        'timeIn': position['timeIn'].value,
        'timeOut': position['timeOut'].value,
        'mealOption': position['mealOption'].value,
        'complexity': position['complexity'].value,
        'attire': position['attire'].value,
        'comments': position['comments'],
        'numberOfHours': position['numberOfHours'],
        'isOvernight': position['isOvernight'].value,
        'date': position['date'],
      };
    }).toList();
  }

  bool _hasDataChanged() {
    if (initialPositions.length != positionsList.length) return true;

    for (int i = 0; i < positionsList.length; i++) {
      final current = positionsList[i];
      final initial = initialPositions[i];

      if (current['timeIn'].value != initial['timeIn'] ||
          current['timeOut'].value != initial['timeOut'] ||
          current['mealOption'].value != initial['mealOption'] ||
          current['complexity'].value != initial['complexity'] ||
          current['attire'].value != initial['attire'] ||
          current['comments'] != initial['comments'] ||
          current['numberOfHours'] != initial['numberOfHours'] ||
          current['isOvernight'].value != initial['isOvernight'] ||
          current['date'] != initial['date']) {
        return true;
      }
    }
    return false;
  }

  void _buildManagePositionsDialogUI(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        insetPadding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: pinkColor),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: appColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: CustomText(
                  text: "Manage Positions (${positionsList.length} positions)",
                  textColor: whiteColor,
                ),
              ),
              const SizedBox(height: 16),
              _buildSearchField(),
              const SizedBox(height: 10),
              _buildFilterRow(),
              const SizedBox(height: 16),
              _buildActionButtons(),
              const SizedBox(height: 16),
              Expanded(
                child: _buildManagePositionsTable(context),
              ),
              _buildDialogButtons(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return CustomTextField(
      iscrossbtn: true,
      controller: TextEditingController(),
      hintText: 'Search by position name...',
      onChanged: (value) => searchQuery.value = value!,
      borderColor: pinkColor,
    );
  }

  Widget _buildFilterRow() {
    return Row(
      children: [
        Expanded(
          child: Obx(() => CustomDropdownButton(
                hasBorder: true,
                customHeight: 5.h,
                borderColor: pinkColor,
                borderWidth: 1,
                fontSize: 10,
                items: [
                  ...positionsList
                      .map((p) => p['position'].toString())
                      .toList()
                      .toSet()
                ],
                onChanged: (value) {
                  selectedPositionFilter.value = value!;
                },
                selectedValue: selectedPositionFilter.value,
                suggestion: 'Filter by Position',
              )),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Obx(() => CustomDropdownButton(
                hasBorder: true,
                borderColor: pinkColor,
                customHeight: 5.h,
                borderWidth: 1,
                fontSize: 10,
                items: [
                  ...positionsList
                      .map(
                        (p) => DateFormat('E MM/dd/yyyy').format(
                            DateFormat('yyyy-MM-dd')
                                .parse(p['date'].toString())),
                      )
                      .toList()
                      .toSet()
                ],
                onChanged: (value) {
                  selectedDateFilter.value = value!;
                },
                selectedValue: selectedDateFilter.value,
                suggestion: 'Filter by Date',
              )),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Obx(() {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (selectedPositionFilter.isNotEmpty ||
              selectedDateFilter.isNotEmpty)
            Expanded(
              child: CustomStrokeBtn(
                onTap: () {
                  selectedPositionFilter.value = '';
                  selectedDateFilter.value = '';
                  searchQuery.value = '';
                },
                title: "Clear Filters",
              ),
            ),
          if (selectedPositions.length > 1 &&
              (selectedPositionFilter.isNotEmpty ||
                  selectedDateFilter.isNotEmpty))
            SizedBox(width: 2.w),
          if (selectedPositions.length > 1)
            Expanded(
              child: CustomButton(
                onTap: () {
                  if (selectedPositions.isEmpty) {
                    CustomWidgets.errorSnackBar(
                        content: "No positions selected");
                    return;
                  }

                  final selectedIndices = selectedPositions.toList()
                    ..sort((a, b) => b.compareTo(a));

                  for (int index in selectedIndices) {
                    if (index < positionsList.length) {
                      positionsList.removeAt(index);
                    }
                  }

                  selectedPositions.clear();
                  allSelected.value = false;
                  positionsList.refresh();
                },
                color: pinkColor,
                title: "Delete Selected (${selectedPositions.length})",
              ),
            ),
        ],
      );
    });
  }

  Widget _buildManagePositionsTable(BuildContext context) {
    return Obx(() {
      // Trigger rebuild on any observable change
      final _ = positionsList.length;
      final __ = selectedPositionFilter.value;
      final ___ = selectedDateFilter.value;
      final ____ = searchQuery.value;
      final _____ = allSelected.value;
      final ______ = selectedPositions.length;

      // Force rebuild when any position property changes
      for (var position in positionsList) {
        if (position['timeIn'] is RxString) position['timeIn'].value;
        if (position['timeOut'] is RxString) position['timeOut'].value;
        if (position['isOvernight'] is RxBool) position['isOvernight'].value;
        if (position['mealOption'] is RxInt) position['mealOption'].value;
        if (position['complexity'] is RxString) position['complexity'].value;
        if (position['attire'] is RxString) position['attire'].value;
      }

      return _buildTableContent(context);
    });
  }

  Widget _buildTableContent(BuildContext context) {
    final filteredList = positionsList.where((position) {
      final positionMatch = selectedPositionFilter.value == '' ||
          position['position'] == selectedPositionFilter.value;
      final dateMatch = selectedDateFilter.value == '' ||
          DateFormat("E MM/dd/yyyy")
                  .format(DateFormat("yyyy-MM-dd").parse(position['date'])) ==
              selectedDateFilter.value;
      final matchesSearch = searchQuery.value.isEmpty ||
          position['position']
              .toLowerCase()
              .contains(searchQuery.value.toLowerCase());
      return positionMatch && dateMatch && matchesSearch;
    }).toList();

    // Create visual groups
    List<Map<String, dynamic>> visualGroups = [];
    Map<String, dynamic>? currentGroup;

    for (var position in filteredList) {
      if (currentGroup == null || position['date'] != currentGroup['date']) {
        currentGroup = {
          'date': position['date'],
          'positions': [],
          'isHeader': true
        };
        visualGroups.add(currentGroup);
      }
      currentGroup['positions'].add(position);
    }

    List<DataColumn> columns = [
      DataColumn(
        label: SizedBox(
          width: 100,
          child: Row(
            mainAxisSize: MainAxisSize.max,
            children: [
              Transform.scale(
                scale: 1.3,
                alignment: Alignment.centerLeft,
                child: Checkbox(
                  visualDensity: VisualDensity.compact,
                  side: const BorderSide(color: dimGray),
                  value: allSelected.value,
                  checkColor: pinkColor,
                  activeColor: whiteColor,
                  onChanged: (value) {
                    allSelected.value = value!;
                    if (allSelected.value) {
                      selectedPositions.value =
                          List.generate(positionsList.length, (i) => i);
                    } else {
                      selectedPositions.clear();
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              const CustomText(
                text: "Sr.",
                textColor: whiteColor,
                textSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ],
          ),
        ),
      ),
      _buildHeadingCell("Position Name"),
      _buildHeadingCell("Start Date"),
      _buildHeadingCell('Time In'),
      _buildHeadingCell("Time Out"),
      _buildHeadingCell("No. of Hours"),
      _buildHeadingCell("Overnight"),
      _buildHeadingCell("Meal Option"),
      _buildHeadingCell("Complexity"),
      _buildHeadingCell("Attire"),
      _buildHeadingCell("Comments"),
      _buildHeadingCell("Action")
    ];

    List<DataRow> allRows = [];
    int globalCounter = 1;

    for (var group in visualGroups) {
      // Add group header row
      allRows.add(
        DataRow(
          color: const WidgetStatePropertyAll(Color(0xFF4A4A4A)),
          cells: [
            DataCell(
              CustomText(
                text: DateFormat('E MM/dd/yyyy')
                    .format(DateFormat('yyyy-MM-dd').parse(group['date'])),
                textColor: whiteColor,
                textSize: 11,
              ),
            ),
            ...List.generate(columns.length - 1, (_) => DataCell(Container())),
          ],
        ),
      );

      // Add position rows
      for (var position in group['positions']) {
        final originalIndex = positionsList.indexOf(position);
        _initializeControllersForIndex(originalIndex);

        final row =
            _buildPositionRow(context, position, originalIndex, globalCounter);
        globalCounter++;
        allRows.add(row);
      }
    }

    return GestureDetector(
      onTap: () {
        bool anyEditing = false;
        for (int i = 0; i < isEditingNumberOfHours.length; i++) {
          if (isEditingNumberOfHours[i].value) {
            isEditingNumberOfHours[i].value = false;
            anyEditing = true;
          }
        }
        for (int i = 0; i < isEditingComments.length; i++) {
          if (isEditingComments[i].value) {
            isEditingComments[i].value = false;
            anyEditing = true;
          }
        }
        if (anyEditing) {
          FocusScope.of(context).unfocus();
        }
      },
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columnSpacing: 12,
            headingRowColor: WidgetStateProperty.all(pinkColor),
            columns: columns,
            rows: allRows,
          ),
        ),
      ),
    );
  }

  DataColumn _buildHeadingCell(String title) {
    return DataColumn(
      headingRowAlignment: MainAxisAlignment.center,
      label: CustomText(
        text: title,
        textColor: whiteColor,
        textSize: 12,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  void _initializeControllersForIndex(int index) {
    while (startDateControllers.length <= index) {
      startDateControllers.add(TextEditingController());
    }
    while (timeInControllers.length <= index) {
      timeInControllers.add(TextEditingController());
    }
    while (timeEndControllers.length <= index) {
      timeEndControllers.add(TextEditingController());
    }
    while (numberOfHoursControllers.length <= index) {
      numberOfHoursControllers.add(TextEditingController());
    }
    while (additionalComment.length <= index) {
      additionalComment.add(TextEditingController());
    }
    while (numberOfHoursFocusNodes.length <= index) {
      numberOfHoursFocusNodes.add(FocusNode());
    }
    while (commentsFocusNodes.length <= index) {
      commentsFocusNodes.add(FocusNode());
    }
    while (isEditingComments.length <= index) {
      isEditingComments.add(false.obs);
    }
    while (isEditingNumberOfHours.length <= index) {
      isEditingNumberOfHours.add(false.obs);
    }
  }

  DataRow _buildPositionRow(BuildContext context, Map<String, dynamic> field,
      int index, int srNumber) {
    _initializeControllersForIndex(index);

    if (field['timeIn'] is! RxString) {
      field['timeIn'] = RxString(field['timeIn']);
    }
    if (field['timeOut'] is! RxString) {
      field['timeOut'] = RxString(field['timeOut']);
    }

    final FocusNode hoursFocusNode = numberOfHoursFocusNodes[index];
    final FocusNode commentsFocusNode = commentsFocusNodes[index];

    startDateControllers[index].text =
        CustomWidgets.formattedStringDateYy(field['date']);
    timeInControllers[index].text = field['timeIn'].value;
    timeEndControllers[index].text = field['timeOut'].value;
    numberOfHoursControllers[index].text = field['numberOfHours'] ?? "";
    additionalComment[index].text = field['comments'] ?? "NA";

    final RxBool isEditing = isEditingComments[index];
    final RxBool isNumberOfHoursEdit = isEditingNumberOfHours[index];
    final isSelected = selectedPositions.contains(index);
    final rowColor = isSelected
        ? const Color(0xffb4659d)
        : (index % 2 == 0 ? rowColor1 : rowColor2);

    // Extract reactive values at the start
    final timeInValue = field['timeIn'].value;
    final timeOutValue = field['timeOut'].value;
    final isOvernightValue = field['isOvernight'].value;
    final mealOptionValue = field['mealOption'].value;
    final complexityValue = field['complexity'].value;
    final attireValue = field['attire'].value;
    final hoursText = numberOfHoursControllers[index].text;

    // Determine highlight conditions
    bool isTBD = timeInValue == "TBD" || timeOutValue == "TBD";
    bool isEmptyHours = hoursText.isEmpty || hoursText == "-";
    bool highlight = isTBD && isEmptyHours;

    // Meal option text
    String mealOptionText;
    switch (mealOptionValue) {
      case 0:
        mealOptionText = 'Meal Provided';
        break;
      case 1:
        mealOptionText = '1 Hour Walkaway';
        break;
      default:
        mealOptionText = 'NA';
    }

    return DataRow(
      key: ValueKey(index),
      color: WidgetStatePropertyAll(rowColor),
      cells: [
        // Checkbox + Sr No
        DataCell(
          Row(
            children: [
              Transform.scale(
                scale: 1.3,
                alignment: Alignment.centerLeft,
                child: Checkbox(
                  visualDensity: VisualDensity.compact,
                  value: isSelected,
                  side: const BorderSide(color: dimGray),
                  checkColor: const Color(0xffb4659d),
                  activeColor: pinkColor,
                  onChanged: (value) {
                    if (value!) {
                      selectedPositions.add(index);
                    } else {
                      selectedPositions.remove(index);
                    }
                    allSelected.value =
                        selectedPositions.length == positionsList.length;
                  },
                ),
              ),
              const SizedBox(width: 8),
              CustomText(
                text: '$srNumber',
                textSize: 9,
                textColor: whiteColor,
              ),
            ],
          ),
        ),
        // Position Name
        DataCell(CustomText(
          text: field["position"] ?? '',
          textColor: whiteColor,
          textSize: 9,
        )),
        // Start Date - EDITABLE
        DataCell(
          InkWell(
            onTap: () => selectDatePositionManage(context, index),
            child: CustomText(
              text: startDateControllers[index].text,
              textColor: whiteColor,
              textSize: 9,
            ),
          ),
        ),
        // Time In - EDITABLE
        DataCell(
          StatefulBuilder(builder: (context, setState) {
            return PopupMenuButton<String>(
              tooltip: "",
              color: blackColor,
              onSelected: (value) {
                setState(() {
                  if (value == "TBD") {
                    timeInControllers[index].text = "TBD";
                    field['timeIn'].value = "TBD";
                    field['isTBD'].value = true;
                    isNumberOfHoursEdit.value = true;
                    positionsList[index]["isTBD"].value = true;
                  } else if (value == "OK") {
                    field['isTBD'].value = false;
                    numberOfHoursControllers[index].text = '';
                    isNumberOfHoursEdit.value = false;
                  }
                });
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: "custom",
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: () async {
                          await selectTimeManage(context, true, index);
                        },
                        child: CustomTextField(
                          controller: timeInControllers[index],
                          hintText: "hh:mm aa",
                          enabled: false,
                          textColor: whiteColor,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context, "TBD");
                            },
                            child: const CustomText(
                              text: "TBD",
                              textColor: whiteColor,
                              textSize: 11,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context, "OK");
                            },
                            child: const CustomText(
                              text: "OK",
                              textColor: whiteColor,
                              textSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              offset: const Offset(-40, 40),
              child: SizedBox.expand(
                child: Container(
                  color: timeInControllers[index].text.isEmpty
                      ? highlightRed
                      : Colors.transparent,
                  child: Center(
                    child: CustomText(
                      text: timeInControllers[index].text.isEmpty
                          ? "-"
                          : timeInControllers[index].text,
                      textColor: whiteColor,
                      textSize: 9,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        // Time Out - EDITABLE
        DataCell(
          StatefulBuilder(builder: (context, setState) {
            return PopupMenuButton<String>(
              tooltip: "",
              color: blackColor,
              onSelected: (value) {
                setState(() {
                  if (value == "TBD") {
                    timeEndControllers[index].text = "TBD";
                    field['timeOut'].value = 'TBD';
                    field['isTBD'].value = true;
                    isNumberOfHoursEdit.value = true;
                    positionsList[index]["isTBD"].value = true;
                  } else if (value == "OK") {
                    field['isTBD'].value = false;
                    isNumberOfHoursEdit.value = false;
                  }
                });
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: "custom",
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: () async =>
                            await selectTimeManage(context, false, index),
                        child: CustomTextField(
                          controller: timeEndControllers[index],
                          hintText: "hh:mm aa",
                          enabled: false,
                          textColor: whiteColor,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context, "TBD");
                            },
                            child: const CustomText(
                              text: "TBD",
                              textColor: whiteColor,
                              textSize: 11,
                            ),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, "OK"),
                            child: const CustomText(
                              text: "OK",
                              textColor: whiteColor,
                              textSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              offset: const Offset(-40, 40),
              child: SizedBox.expand(
                child: Container(
                  color: timeEndControllers[index].text.isEmpty
                      ? highlightRed
                      : Colors.transparent,
                  child: Center(
                    child: CustomText(
                      text: timeEndControllers[index].text.isEmpty
                          ? "-"
                          : timeEndControllers[index].text,
                      textColor: whiteColor,
                      textSize: 9,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        // No. of Hours - EDITABLE
        DataCell(
          InkWell(
            onTap: () {
              isNumberOfHoursEdit.value = true;
              hoursFocusNode.requestFocus();
            },
            child: isNumberOfHoursEdit.value
                ? AbsorbPointer(
                    absorbing: !isNumberOfHoursEdit.value,
                    child: CustomTextField(
                      height: MediaQuery.of(context).size.height * 0.04,
                      focusNode: hoursFocusNode,
                      underLine: true,
                      controller: numberOfHoursControllers[index],
                      hintText: "10",
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onEditingComplete: () {
                        field['numberOfHours'] =
                            numberOfHoursControllers[index].text;
                        isNumberOfHoursEdit.value = false;
                        hoursFocusNode.unfocus();
                      },
                    ),
                  )
                : Container(
                    width: double.infinity,
                    height: 4.h,
                    alignment: Alignment.center,
                    color: highlight ? highlightRed : Colors.transparent,
                    child: CustomText(
                      text: numberOfHoursControllers[index].text.isEmpty
                          ? "-"
                          : "${numberOfHoursControllers[index].text} Hours",
                      textColor: whiteColor,
                      textSize: 9,
                    ),
                  ),
          ),
        ),
        // Overnight - EDITABLE
        DataCell(
          Transform.scale(
            scale: 1.2,
            child: Checkbox(
              value: isOvernightValue,
              onChanged: (value) {
                field['isOvernight'].value = value!;
                positionsList.refresh();
              },
              activeColor: pinkColor,
              checkColor: whiteColor,
              side: const BorderSide(color: Colors.white),
            ),
          ),
        ),
        // Meal Option - EDITABLE (Click to cycle)
        DataCell(
          InkWell(
            onTap: () {
              if (field['mealOption'].value == 0) {
                field['mealOption'].value = 1;
              } else if (field['mealOption'].value == 1) {
                field['mealOption'].value = -1;
              } else {
                field['mealOption'].value = 0;
              }
              positionsList.refresh();
            },
            child: CustomText(
              text: mealOptionText,
              textColor: mealOptionValue != -1 ? whiteColor : Colors.white,
              textSize: 9,
            ),
          ),
        ),
        // Complexity - EDITABLE
        DataCell(
          CustomInlineDropdown(
            items: const ["None", "Low", "Medium", "High"],
            selectedValue:
                complexityValue.isNotEmpty ? complexityValue : "None",
            onChanged: (value) {
              field['complexity'].value = value;
              positionsList.refresh();
            },
            customHeight: 5.5.h.clamp(40, 60),
            customWidth: 18.w,
            fontSize: 9,
            textColor: Colors.white,
          ),
        ),
        // Attire - EDITABLE
        DataCell(
          CustomInlineDropdown(
            items: const [
              "Blacks (Shorts OK)",
              "Tech Blacks",
              "Dress Blacks",
              "Show Blacks"
            ],
            selectedValue: attireValue.isNotEmpty ? attireValue : "None",
            onChanged: (value) {
              field['attire'].value = value;
              positionsList.refresh();
            },
            customHeight: 5.5.h.clamp(40, 60),
            customWidth: 18.w,
            fontSize: 9,
            textColor: Colors.white,
          ),
        ),
        // Comments - EDITABLE
        DataCell(
          InkWell(
            onTap: () {
              isEditing.value = true;
              commentsFocusNode.requestFocus();
            },
            child: isEditing.value
                ? CustomTextField(
                    height: MediaQuery.of(context).size.height * 0.04,
                    controller: additionalComment[index],
                    focusNode: commentsFocusNode,
                    underLine: true,
                    hintText: 'Additional Comment',
                    onChanged: (value) {
                      field['comments'] = value;
                      return null;
                    },
                    onEditingComplete: () {
                      isEditing.value = false;
                      commentsFocusNode.unfocus();
                    },
                  )
                : CustomText(
                    text: additionalComment[index].text.isEmpty
                        ? 'NA'
                        : additionalComment[index].text,
                    textColor: Colors.white,
                    textSize: 9,
                    textAlign: TextAlign.center,
                  ),
          ),
        ),
        // Actions (delete button)
        DataCell(
          positionsList.length > 1
              ? InkWell(
                  onTap: () => _removePositionField(index),
                  child: Container(
                    alignment: Alignment.center,
                    height: 3.4.h,
                    width: 7.w,
                    decoration: BoxDecoration(
                      color: pinkColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.delete_outline,
                      color: whiteColor,
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Future<void> selectDatePositionManage(BuildContext context, int index) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: parseDateTime(startDate.toString()),
        firstDate: parseDateTime(startDate.toString()),
        lastDate: parseDateTime(endDate.toString()));

    if (picked != null) {
      startDateControllers[index].text =
          CustomWidgets.formattedStringDateYy(picked.toIso8601String());
      positionsList[index]['date'] = DateFormat('yyyy-MM-dd').format(picked);
      positionsList.refresh();
    }
  }

  Future<void> selectTimeManage(
      BuildContext context, bool isFromIn, int index) async {
    TimeOfDay initialTime;
    if (isFromIn) {
      initialTime = selectedTimeIn ?? const TimeOfDay(hour: 0, minute: 0);
    } else {
      initialTime = selectedTimeOut ?? const TimeOfDay(hour: 12, minute: 0);
    }
    final snappedMinute1 = (initialTime.minute / 30).round() * 30 % 60;
    initialTime = TimeOfDay(hour: initialTime.hour, minute: snappedMinute1);

    final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: initialTime,
        builder: (BuildContext? context, Widget? child) {
          return MediaQuery(
            data:
                MediaQuery.of(context!).copyWith(alwaysUse24HourFormat: false),
            child: child!,
          );
        });

    if (pickedTime != null) {
      selectedTime = pickedTime;
      final formattedTime = formatTimeOfDay(context, selectedTime);

      if (isFromIn) {
        selectedTimeIn = pickedTime;
        bool isOverNightShift = positionsList[index]["isOvernight"].value;
        validateTime(isOverNightShift);
        timeInControllers[index].text = formattedTime;
        positionsList[index]['timeIn'].value = formattedTime;
        numberOfHoursControllers[index].text = '';
        positionsList[index]['numberOfHours'] = "";
      } else {
        selectedTimeOut = pickedTime;
        bool isOverNightShift = positionsList[index]["isOvernight"].value;
        validateTime(isOverNightShift);

        if (!isOverNightShift && !isTimeValid.value) {
          CustomWidgets.errorSnackBar(
              content: "Time out should be greater than or equal to time in");
          return;
        }

        timeEndControllers[index].text = formattedTime;
        positionsList[index]['timeOut'].value = formattedTime;
        positionsList[index]['isTBD'].value = false;
        numberOfHoursControllers[index].text = '';
        positionsList[index]['numberOfHours'] = "";
      }
      positionsList.refresh();
    }
  }

  void _removePositionField(int index) {
    positionsList.removeAt(index);
    buildYourEventController.isTBDEnables.removeAt(index);
    buildYourEventController.isPickTimeEnables.removeAt(index);
  }

  Widget _buildDialogButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: CustomStrokeBtn(
            onTap: () {
              quantityControllers.clear();
              selectedPositions.clear();
              allSelected(false);
              selectedPositionFilter.value = '';
              selectedDateFilter.value = '';
              searchQuery.value = '';

              buildYourEventController.isTBDEnables.clear();
              buildYourEventController.isPickTimeEnables.clear();

              if (_hasDataChanged()) {
                CustomAlertDialog.showAlertDialog(
                  onTap: () {
                    Get.back();
                    Get.back();
                  },
                  title: "Warning",
                  btnText: "Popup Close",
                  subTitle: "Closing this modal will reset all changes.",
                );
              } else {
                Get.back();
              }
            },
            title: "Close",
          ),
        ),
        SizedBox(width: 2.w),
        Expanded(
          child: CustomButton(
            onTap: () {
              _hitAddPositionFromManagePositionApi(positionsList);
            },
            color: pinkColor,
            title: "Add Position",
          ),
        ),
      ],
    );
  }

  // Add the API call for manage positions
  Future<void> _hitAddPositionFromManagePositionApi(dynamic fields) async {
    final controller = _getController();
    String eventTimeZone =
        controller.newRequestDetailModel.value.eventData?.eventTimeZone ??
            "UTC";
    List positions = [];

    for (int index = 0; index < positionsList.length; index++) {
      final position = positionsList[index];

      String startDateInput = position['date'];

      if ((position["sId"] ?? "").isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please select position");
        return;
      }
      if (position["date"].isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please select start date");
        return;
      }

      String startDate = DateFormat('yyyy-MM-dd')
          .format(DateFormat('yyyy-MM-dd').parse(startDateInput));

      if (position["isTBD"].value == false) {
        if (position['timeIn'].value.isEmpty) {
          CustomWidgets.errorSnackBar(content: "Please select time in");
          return;
        }
        if (position['timeOut'].value.isEmpty) {
          CustomWidgets.errorSnackBar(content: "Please select time end");
          return;
        }
      } else {
        if (position['numberOfHours'].isEmpty) {
          CustomWidgets.errorSnackBar(content: "Please enter number of hours");
          return;
        }
      }

      if (position["quantity"].isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter quantity");
        return;
      }

      String timeIn = "";
      String timeOut = "";

      if (position["isTBD"].value != true) {
        DateTime parsedTimeIn =
            DateFormat("hh:mm a").parse(position['timeIn'].value);
        DateTime parsedTimeOut =
            DateFormat("hh:mm a").parse(position['timeOut'].value);

        bool isOverNightShift = position['isOvernight'].value;

        if (!isOverNightShift && parsedTimeOut.isBefore(parsedTimeIn)) {
          CustomWidgets.errorSnackBar(
              content: "Time Out must be greater than or equal to Time In");
          return;
        }

        timeIn = CustomWidgets.convertToUtc(
            position['timeIn'].value, DateTime.parse(startDate), eventTimeZone);
        timeOut = CustomWidgets.convertToUtc(position['timeOut'].value,
            DateTime.parse(startDate), eventTimeZone);
      }

      positions.add({
        "positionId": position["sId"] ?? "",
        "positionName": position["position"] ?? "",
        "isBackupPosition": position["isBackupPosition"] ?? "",
        "startDate": startDate,
        "numberOfHours":
            position["isTBD"].value == true ? position['numberOfHours'] : null,
        "timeIn": position["isTBD"].value == true ? "TBD" : timeIn,
        "timeOut": position["isTBD"].value == true ? "TBD" : timeOut,
        "quantity": int.parse(position["quantity"]),
        "complexity": position['complexity'].value.toLowerCase(),
        "selectOption": position['mealOption'].value == -1
            ? "NA"
            : position['mealOption'].value == 0
                ? "meal provided"
                : "1 hour walk away",
        "overNightShift": position['isOvernight'].value,
        "additionalComments": position['comments'],
        "attire": position['attire'].value,
      });
    }

    var map = {
      "positions": positions,
    };

    CustomWidgets.showLoader();

    await DioClient()
        .post("${ApiUrls.addMultiplePositions}/$sessionId", map)
        .then((value) async {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = SingleResponse<PositionsInfoModel>.fromJson(
          value.data,
          (json) => PositionsInfoModel.fromJson(json),
        );
        if (response.success ?? false) {
          Get.back();
          buildYourEventController.radioOption.value = -1;
          buildYourEventController.radioOptionEdit.value = -1;
          buildYourEventController.positionData.value =
              Positions(positionName: "");

          CustomWidgets.successSnackBar(content: "Position Added");
          buildYourEventController.positionDataList.clear();
          buildYourEventController.attire.value = "";

          clearFields();
          clearAllDates();
          buildYourEventController.attire.value = "";
          buildYourEventController.complexity.value = "";
          buildYourEventController.isTBDEnable(false);
          buildYourEventController.isPickTimeEnable(true);
          buildYourEventController.addAllDatesofSession(false);

          if (isFromEstimateTab == true) {
            Get.find<Estimatecontroller>()
                .hitGetSessionsApi(eventIds: eventId ?? "");
            Get.find<Estimatecontroller>().sessionPositions.refresh();
            Get.find<Estimatecontroller>()
                .hitGetSessionPositions(sessionId ?? '');
            Get.find<Estimatecontroller>()
                .hitGetActionRequiredDetailApi(eventId ?? '');
          } else if (isFromApprovedTab == true) {
            Get.find<AdminApprovedEventAndPositionsController>()
                .fetchSessionPositions(eventIds: eventId ?? '');
            Get.find<AdminApprovedEventAndPositionsController>()
                .hitGetActionRequiredDetailApi(eventId ?? '',
                    isEventsTab: true);
          } else if (isFromNewRequestTab == true) {
            Get.find<NewRequestPositionsController>()
                .hitGetSessionPositions(sessionId ?? '');
            Get.find<NewRequestController>()
                .hitGetActionRequiredDetailApi(eventId ?? '');
          }
          buildYourEventController.selectedPositions.clear();

          Get.back();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  // =============================================================================
  // HIT ADD POSITION API
  // =============================================================================

  Future<void> hitAddPositionApi(dynamic fields,
      {String? startDate,
      String? endDate,
      List<dynamic>? additionalEntries}) async {
    final controller = _getController();
    String eventTimezone =
        controller.newRequestDetailModel.value.eventData?.eventTimeZone ??
            "UTC";

    if (buildYourEventController.selectedPositions.isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select position");
      return;
    }

    List positions = [];
    List<String> sessionDates = [];

    if (buildYourEventController.addAllDatesofSession.value) {
      DateTime startDateNew = DateTime.parse(startDate!);
      DateTime endDateNew = DateTime.parse(endDate!);

      for (DateTime date = startDateNew;
          date.isBefore(endDateNew) || date.isAtSameMomentAs(endDateNew);
          date = date.add(const Duration(days: 1))) {
        sessionDates.add(DateFormat('yyyy-MM-dd').format(date));
      }
    }

    void processItems(
        List<dynamic> items, List<bool> tbdList, bool isAdditional) {
      for (int index = 0; index < items.length; index++) {
        var item = items[index];

        if (index >= tbdList.length) {
          CustomWidgets.errorSnackBar(
              content: "Internal error: TBD data mismatch");
          return;
        }

        final isTBD = tbdList[index];

        if (item["startDateController"].text.trim().isEmpty &&
            sessionDates.isEmpty) {
          CustomWidgets.errorSnackBar(content: "Please select start date");
          return;
        }

        List<String> datesToProcess;
        if (isAdditional) {
          datesToProcess = [
            DateFormat('yyyy-MM-dd').format(DateFormat('E MM/dd/yyyy')
                .parse(item['startDateController'].text))
          ];
        } else {
          datesToProcess = sessionDates.isNotEmpty
              ? sessionDates
              : [
                  DateFormat('yyyy-MM-dd').format(DateFormat('E MM/dd/yyyy')
                      .parse(item['startDateController'].text))
                ];
        }

        if (item["quantityController"].text.trim().isEmpty) {
          CustomWidgets.errorSnackBar(content: "Please enter quantity");
          return;
        }

        for (var pos in buildYourEventController.selectedPositions) {
          for (String startDate in datesToProcess) {
            String timeIn = "";
            String timeOut = "";

            if (!isTBD) {
              if (item['timeInController'].text.trim().isEmpty) {
                CustomWidgets.errorSnackBar(content: "Please select time in");
                return;
              }
              if (item['timeEndController'].text.trim().isEmpty) {
                CustomWidgets.errorSnackBar(content: "Please select time end");
                return;
              }

              timeIn = CustomWidgets.convertToUtc(item['timeInController'].text,
                  DateTime.parse(startDate), eventTimezone ?? "");

              timeOut = CustomWidgets.convertToUtc(
                  item['timeEndController'].text,
                  DateTime.parse(startDate),
                  eventTimezone ?? "");

              DateTime parsedTimeIn =
                  DateFormat("hh:mm a").parse(item['timeInController'].text);
              DateTime parsedTimeOut =
                  DateFormat("hh:mm a").parse(item['timeEndController'].text);

              bool isOverNightShift = item['isOvernight'].value;

              if (!isOverNightShift && parsedTimeOut.isBefore(parsedTimeIn)) {
                CustomWidgets.errorSnackBar(
                    content:
                        "Time Out must be greater than or equal to Time In");
                return;
              }
            } else {
              if (item["numberOfHoursController"].text.trim().isEmpty) {
                CustomWidgets.errorSnackBar(
                    content: "Please enter number of hours");
                return;
              }
            }

            positions.add({
              "positionId": pos.sId ?? "",
              "positionName": pos.positionName ?? "",
              "isBackupPosition": pos.isBackupPosition ?? "",
              "startDate": startDate,
              "timeIn": isTBD ? "TBD" : timeIn,
              "timeOut": isTBD ? "TBD" : timeOut,
              "numberOfHours":
                  isTBD ? item['numberOfHoursController'].text : null,
              "quantity": int.parse(item["quantityController"].text),
              "complexity":
                  buildYourEventController.complexity.value.toLowerCase(),
              "selectOption": buildYourEventController.radioOption.value == -1
                  ? "NA"
                  : buildYourEventController.radioOption.value == 0
                      ? "meal provided"
                      : "1 hour walk away",
              "additionalComments": item['comments'] ?? "",
              "attire": buildYourEventController.attire.value,
              'overNightShift': item['isOvernight'].value
            });
          }
        }
      }
    }

    if (fields.isNotEmpty) {
      processItems(fields, buildYourEventController.isTBDEnables1, false);
    }

    if (additionalEntries != null && additionalEntries.isNotEmpty) {
      processItems(
        additionalEntries,
        buildYourEventController.isAdditionalTBDEnables1 ?? [],
        true,
      );
    }

    var map = {
      "positions": positions,
    };

    CustomWidgets.showLoader();
    if (isFromEstimateTab == true) {
      Get.find<Estimatecontroller>().eventIds.value = eventId!;
    } else if (isFromApprovedTab == true) {
      Get.find<AdminApprovedEventAndPositionsController>().eventId.value =
          eventId!;
    } else if (isFromNewRequestTab == true) {
      Get.find<NewRequestController>().eventId.value = eventId!;
    }
    await DioClient()
        .post("${ApiUrls.addMultiplePositions}/$sessionId", map)
        .then((value) async {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = SingleResponse<PositionsInfoModel>.fromJson(
          value.data,
          (json) => PositionsInfoModel.fromJson(json),
        );
        if (response.success ?? false) {
          UserModel userModel = Get.find<Storage>().restoreUserData();
          final logEventId = isFromEstimateTab == true
              ? Get.find<Estimatecontroller>().eventIds.value
              : isFromApprovedTab == true
                  ? Get.find<AdminApprovedEventAndPositionsController>()
                      .eventId
                      .value
                  : Get.find<NewRequestController>().eventId.value;
          await DioClient().put("${ApiUrls.addLog}/$logEventId", {
            "actionById": userModel.id,
            "positionId": buildYourEventController.positionData.value.sId,
            "description":
                "${buildYourEventController.positionData.value.positionName} position is added"
          });

          buildYourEventController.radioOption.value = -1;
          buildYourEventController.radioOptionEdit.value = -1;
          buildYourEventController.positionData.value =
              Positions(positionName: "");
          Get.back();
          CustomWidgets.successSnackBar(content: "Position Added");
          buildYourEventController.attire.value = "";
          clearFields();
          clearAllDates();
          buildYourEventController.attire.value = "";
          buildYourEventController.complexity.value = "";
          buildYourEventController.isTBDEnable(false);
          buildYourEventController.isPickTimeEnable(true);
          if (isFromEstimateTab == true) {
            Get.find<Estimatecontroller>().isTBDEnable(false);
            Get.find<Estimatecontroller>().isPickTimeEnable(true);
          } else if (isFromApprovedTab == true) {
            Get.find<AdminApprovedEventAndPositionsController>()
                .isTBDEnable(false);
            Get.find<AdminApprovedEventAndPositionsController>()
                .isPickTimeEnable(true);
          } else if (isFromNewRequestTab == true) {
            Get.find<NewRequestPositionsController>()
                .hitGetSessionPositions(sessionId ?? '');
            Get.find<NewRequestController>()
                .hitGetActionRequiredDetailApi(eventId ?? '');
          }
          buildYourEventController.addAllDatesofSession(false);

          Get.back();

          if (isFromEstimateTab == true) {
            Get.find<Estimatecontroller>()
                .hitGetSessionsApi(eventIds: eventId ?? "");
            Get.find<Estimatecontroller>().sessionPositions.refresh();
            Get.find<Estimatecontroller>()
                .hitGetSessionPositions(sessionId ?? '');
            Get.find<Estimatecontroller>()
                .hitGetActionRequiredDetailApi(eventId ?? '');
          } else if (isFromApprovedTab == true) {
            Get.find<AdminApprovedEventAndPositionsController>()
                .fetchSessionPositions(eventIds: eventId ?? '');
            Get.find<AdminApprovedEventAndPositionsController>()
                .hitGetActionRequiredDetailApi(eventId ?? '');
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
          Get.back();
        }
      }
    });
  }
}
