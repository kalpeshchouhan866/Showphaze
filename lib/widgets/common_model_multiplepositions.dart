import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:interval_time_picker/interval_time_picker.dart';
import 'package:interval_time_picker/models/visible_step.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/position_info_data_model.dart';
import 'package:showphaze/network/model/session_info_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_time_picker.dart';
import 'package:showphaze/widgets/custom_dropdown.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:sizer/sizer.dart';

import 'custom_button.dart';
import 'custom_storke_btn.dart';
import 'custom_text_field.dart';
import 'custom_widgets.dart';

class ManagePositions extends StatefulWidget {
  final List<PositionInfoDataModel> listOfPositions;
  final List<SessionInfoModel> listOfSessions;
  // final void Function() onTap;
  final String? eventId;
  final String? eventStartDate;
  final String? eventEndDate;
  final bool? isFromSavedDraft;
  final String? eventTimeZone;
  // final void Function(RxList<Map<String, dynamic>> positionsList) onTap;

  const ManagePositions(
      {super.key,
      required this.listOfPositions,
      required this.listOfSessions,
      // required this.onTap,
      this.eventId,
      this.isFromSavedDraft,
      this.eventStartDate,
      this.eventEndDate,
      this.eventTimeZone});

  @override
  State<ManagePositions> createState() => _ManagePositionsState();
}

class _ManagePositionsState extends State<ManagePositions> {
  // final RxList<Map<String, dynamic>> _fieldsList = <Map<String, dynamic>>[].obs;
  List<FocusNode> numberOfHoursFocusNodes = [];
  List<FocusNode> commentsFocusNodes = [];
  final RxList<Map<String, dynamic>> _positionsList =
      <Map<String, dynamic>>[].obs;

  final buildYourEventController = Get.put(BuildYourEventController());

  final List<TextEditingController> startDateControllers = [];
  final List<TextEditingController> timeInControllers = [];
  final List<TextEditingController> timeEndControllers = [];
  final List<TextEditingController> quantityControllers = [];
  final List<TextEditingController> additionalComment = [];

  final List<TextEditingController> numberOfHoursControllers = [];

  void _initializeControllers(int index) {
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

  //Manage In Depth Positions UI Method
  List<RxBool> isEditingComments = [];
  List<RxBool> isEditingNumberOfHours = [];
  // Add these variables in your controller
  RxList<int> selectedPositions = <int>[].obs;
  RxBool allSelected = false.obs;
  // Add these in your controller
  final RxString selectedPositionFilter = ''.obs;
  final RxString selectedDateFilter = ''.obs;
  final searchQuery = RxString('');
  void loadPositions() {
    // Sort by date initially
    _sortPositionsByDate();
  }

  void _sortPositionsByDate() {
    final sorted = _positionsList.toList()
      ..sort((a, b) => a['date'].compareTo(b['date']));
    _positionsList.assignAll(sorted);
  }

  RxList<Map<String, dynamic>> copiedPositions = <Map<String, dynamic>>[].obs;

  List<Map<String, dynamic>> initialPositions = [];
  void saveInitialPositions() {
    initialPositions = _positionsList.map((position) {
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

  bool hasDataChanged() {
    // Check if positions were added/removed
    if (initialPositions.length != _positionsList.length) return true;

    // Check each position's fields
    for (int i = 0; i < _positionsList.length; i++) {
      final current = _positionsList[i];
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

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    // _positionsList.clear();
    // startDateControllers.clear();
    // timeInControllers.clear();
    // timeEndControllers.clear();
    // quantityControllers.clear();
    // numberOfHoursControllers.clear();

    // // for (var pos in buildYourEventController.selectedPositions) {
    // for (var i = 0; i < widget.listOfPositions.length; i++) {
    //   var item = widget.listOfPositions[i];
    //   _positionsList.add({
    //     "position": item.positionName,
    //     "sId": item.sId,
    //     "date": item.startDate,
    //     'quantity': item.quantity,
    //     'timeIn': item.timeIn,
    //     'timeOut': item.timeOut,
    //     'numberOfHours': item.numberOfHours ?? "",
    //     "mealOption":
    //         item.selectOption == null || item.selectOption!.contains("NA")
    //             ? (-1).obs
    //             : item.selectOption!.toLowerCase().contains("meal provided")
    //                 ? 0.obs
    //                 : 1.obs, // Separate Obs for each position
    //     "isOvernight": item.overNightShift == null
    //         ? false.obs
    //         : RxBool(item.overNightShift!), // Separate RxBool for each position
    //     "isTBD": RxBool(item.timeIn == "TBD" &&
    //         item.timeOut == "TBD"), // Get correct TBD value
    //     "isPickTime": RxBool(item.timeIn != "TBD" &&
    //         item.timeOut != "TBD"), // Get correct PickTime value
    //     "additionalComments": item.additionalComments,
    //   });
    //   buildYourEventController.isTBDEnables
    //       .add(item.timeIn == "TBD" && item.timeOut == "TBD");
    //   buildYourEventController.isPickTimeEnables
    //       .add(item.timeIn != "TBD" && item.timeOut != "TBD");
    // }
    // _initializeControllers();
  }

  void _showManagePositionsDialog(BuildContext context) {
    _positionsList.clear();
    startDateControllers.clear();
    timeInControllers.clear();
    timeEndControllers.clear();
    quantityControllers.clear();
    numberOfHoursControllers.clear();
    additionalComment.clear();
    selectedPositions.clear();
    allSelected(false);
    List<String> sessionDates = [];

    // if (buildYourEventController.addAllDatesofSession.value) {
    //   DateTime startDateNew = DateTime.parse(startDate!);
    //   DateTime endDateNew = DateTime.parse(endDates!);
    //   while (startDateNew.isBefore(endDateNew) ||
    //       startDateNew.isAtSameMomentAs(endDateNew)) {
    //     sessionDates.add(DateFormat('yyyy-MM-dd').format(startDateNew));
    //     startDateNew = startDateNew.add(const Duration(days: 1));
    //   }
    // }
    void processItems(
      List<dynamic> items,
      //  List<bool> tbdList, List<bool> pickTimeList
    ) {
      // Iterate over each selected position
      // for (var position in buildYourEventController.selectedPositions) {
      for (int index = 0; index < items.length; index++) {
        var item = items[index];

        // Validate TBD and PickTime lists
        // if (index >= tbdList.length) {
        //   CustomWidgets.errorSnackBar(
        //       content: "Internal error: TBD data mismatch");
        //   return;
        // }
        // if (index >= pickTimeList.length) {
        //   CustomWidgets.errorSnackBar(
        //       content: "Internal error: PickTime data mismatch");
        //   return;
        // }

        final isTBD = item.timeIn == "TBD" && item.timeOut == "TBD";
        final isPickTime = item.timeIn != "TBD" && item.timeOut != "TBD";

        // Get the date for this field
        // String startDate;
        // if (isAdditional) {
        //   startDate = DateFormat('yyyy-MM-dd').format(
        //       DateFormat('E MM/dd/yyyy')
        //           .parse(item['startDateController'].text));
        // } else {
        //   startDate = sessionDates.isNotEmpty
        //       ? sessionDates[index] // Use the date at the same index
        //       : DateFormat('yyyy-MM-dd').format(DateFormat('E MM/dd/yyyy')
        //           .parse(item['startDateController'].text));
        // }

        // Get the quantity for this item
        // int quantity = int.tryParse(item["quantityController"].text) ?? 1;

        // Add an entry for this position and field based on the quantity
        // for (int i = 0; i < quantity; i++) {

        _positionsList.add({
          "position": "${item?.positionName ?? ""}"
              "${item?.positionOrder != null && item?.positionOrder != 0 ? " -${item?.positionOrder}" : ""}",
          "sId": item.sId,
          "date": item.startDate,
          "quantity": item.quantity, //item["quantityController"].text,
          "timeIn": isTBD
              ? RxString("TBD")
              : RxString(CustomWidgets.utcToTimezone(
                  item.timeIn, widget.eventTimeZone ?? "")),
          "timeOut": isTBD
              ? RxString("TBD")
              : RxString(CustomWidgets.utcToTimezone(
                  item.timeOut, widget.eventTimeZone ?? "")),
          "numberOfHours": isTBD ? item.numberOfHours : "-",
          "mealOption": item.selectOption == null ||
                  item.selectOption.toString().contains("NA")
              ? (-1).obs
              : item.selectOption!.toLowerCase().contains("meal provided")
                  ? 0.obs
                  : 1.obs, // Separate Obs for each position
          "isOvernight": item.overNightShift == null
              ? false.obs
              : RxBool(
                  item.overNightShift!), // Separate RxBool for each position
          // "isOvernight": RxBool(item['isOvernight'].value),
          "isTBD": RxBool(isTBD),
          "isPickTime": RxBool(isPickTime),
          "complexity": RxString(item.complexity ?? "-"),
          "attire":
              RxString(item.attire.toString().isNotEmpty ? item.attire : "-"),
          "comments": item.additionalComments
        });

        buildYourEventController.isTBDEnables.add(isTBD);
        buildYourEventController.isPickTimeEnables.add(isPickTime);
        // }
        // }
      }
      _positionsList.refresh();
    }

    // Process fields with isTBDEnables1
    // if (_fieldsList.isNotEmpty) {
    processItems(
      widget.listOfPositions,
      // buildYourEventController.isTBDEnables1,
      // buildYourEventController.isPickTimeEnables1,
    );
    // }

    // Process additionalEntries if provided
    // if (_additionalEntriesList != null && _additionalEntriesList.isNotEmpty) {
    //   processItems(
    //     _additionalEntriesList,
    //     buildYourEventController.isAdditionalTBDEnables1 ?? [],
    //     buildYourEventController.isAdditionalPickTimeEnables1 ?? [],
    //     true,
    //   );
    // }
    final newIndex = _positionsList.length;

    _initializeControllers(newIndex);
    saveInitialPositions();
    loadPositions();
    String positionName;

    positionName =
        _positionsList.map((pos) => pos['position'] ?? "").join(', ');

    showDialog(
      context: context,
      builder: (context) => Dialog(
        insetPadding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: pinkColor),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Container(
          // width: double.infinity,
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
                  text: "Edit Positions (${_positionsList.length} positions)",
                  textColor: whiteColor,
                ),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                iscrossbtn: true,
                controller: TextEditingController(),
                hintText: 'Search by position name...',
                onChanged: (value) => searchQuery.value = value!,
                borderColor: pinkColor,
              ),
              const SizedBox(height: 10),
// Add filter row
              Row(
                children: [
                  Expanded(
                    child: Obx(() => CustomDropdownButton(
                          hasBorder: true,
                          customHeight: 5.h,
                          borderColor: pinkColor,
                          borderWidth: 1,
                          fontSize: 10,
                          items: [
                            // 'All',
                            ..._positionsList
                                .map((p) => p['position'].toString())
                                .toList()
                                .toSet()
                          ],
                          onChanged: (value) {
                            setState(() {
                              selectedPositionFilter.value = value!;
                            });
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
                            // 'All',
                            ..._positionsList
                                .map(
                                  (p) => isDateInFormat(p['date'].toString())
                                      ? DateFormat('E MM/dd/yyyy').format(
                                          DateFormat('yyyy-MM-dd')
                                              .parse(p['date'].toString()))
                                      : p['date'].toString(),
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
              ),

              // Add this new Row for buttons after the filter dropdowns
              SizedBox.fromSize(
                size: const Size.fromHeight(16),
              ),
              Obx(() {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (selectedPositionFilter.isNotEmpty ||
                        selectedDateFilter.isNotEmpty)
                      Expanded(
                        child: CustomStrokeBtn(
                          onTap: () {
                            // Clear filters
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

                            // Delete selected positions
                            final selectedIndices = selectedPositions.toList()
                              ..sort((a, b) => b.compareTo(
                                  a)); // Delete from highest index first

                            for (int index in selectedIndices) {
                              if (index < _positionsList.length) {
                                _positionsList.removeAt(index);
                              }
                            }

                            // Clear selection and refresh
                            selectedPositions.clear();
                            allSelected.value = false;
                            _positionsList.refresh();
                          },
                          color: pinkColor, // Use appropriate color
                          title:
                              "Delete Selected (${selectedPositions.length})",
                        ),
                      ),
                  ],
                );
              }),
              const SizedBox(height: 16),
              Expanded(
                child: _buildManagePositionsTable(context),
              ),
              Row(
                children: [
                  Expanded(
                    child: CustomStrokeBtn(
                        onTap: () {
                          // buildYourEventController.sessionIndex.value = 2;
                          // startDateControllers.clear();
                          // timeInControllers.clear();
                          // timeEndControllers.clear();
                          quantityControllers.clear();
                          // numberOfHoursControllers.clear();
                          selectedPositions.clear();
                          allSelected(false);
                          selectedPositionFilter.value = '';
                          selectedDateFilter.value = '';
                          searchQuery.value = '';

                          buildYourEventController.isTBDEnables.clear();
                          buildYourEventController.isPickTimeEnables.clear();
                          if (hasDataChanged()) {
                            CustomAlertDialog.showAlertDialog(
                                onTap: () {
                                  Get.back();
                                  Get.back();
                                },
                                title: "Warning",
                                btnText: "Popup Close",
                                subTitle:
                                    "Closing this modal will reset all changes.");
                          } else {
                            Get.back();
                          }
                        },
                        title: "Close"),
                  ),
                  SizedBox(
                    width: 2.w,
                  ),
                  Expanded(
                    child: CustomButton(
                        onTap: () {
                          hitUpdatePositionFromManagePositionApi(
                              _positionsList, positionName);
                        },
                        color: pinkColor,
                        title: "Edit Positions"),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  // Widget _buildFieldManagePositions(int index) {
  //   final field = _positionsList[index];
  //   startDateControllers[index].text =
  //       CustomWidgets.formattedStringDateYy(field['date']);
  //   quantityControllers[index].text = field['quantity'].toString();
  //   timeInControllers[index].text = isTimeInFormat(field['timeIn'])
  //       ? field['timeIn']
  //       : CustomWidgets.utcToTimezone(
  //           field['timeIn'], widget.eventTimeZone ?? "");
  //   timeEndControllers[index].text = isTimeInFormat(field['timeOut'])
  //       ? field['timeOut']
  //       : CustomWidgets.utcToTimezone(
  //           field['timeOut'], widget.eventTimeZone ?? "");

  //   numberOfHoursControllers[index].text =
  //       field['numberOfHours'].toString() ?? "";

  //   SessionInfoModel? sessionInfoModel = widget.listOfSessions.firstWhere(
  //     (session) =>
  //         session.position?.any(
  //           (sPos) => sPos.positionData.any((pos) => pos.sId == field['sId']),
  //         ) ??
  //         false,
  //     orElse: () => SessionInfoModel(),
  //   );

  //   return Obx(() {
  //     return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
  //       SizedBox(
  //         height: 1.h,
  //       ),
  //       Row(
  //         children: [
  //           CustomText(
  //             text: "Position: ",
  //             textColor: whiteColor,
  //             textSize: 14,
  //           ),
  //           CustomText(
  //             text: "${field["position"]} (${sessionInfoModel.sessionName})",
  //             textColor: whiteColor,
  //             textSize: 14,
  //           ),
  //         ],
  //       ),
  //       // Controllers for date, time, and quantity
  //       Row(
  //         children: [
  //           Expanded(
  //             child: InkWell(
  //               onTap: () {
  //                 _selectDatePosition(
  //                     context, true, index, true, sessionInfoModel);
  //               },
  //               child: CustomTextField(
  //                 heading: "Start Date",
  //                 controller: startDateControllers[index],
  //                 hintText: "Type here...",
  //                 suffixIcon: 'assets/images/ic_calender.png',
  //                 textInputType: TextInputType.text,
  //                 textInputAction: TextInputAction.next,
  //                 enabled: false,
  //               ),
  //             ),
  //           ),
  //           SizedBox(width: 3.w),
  //           // Expanded(
  //           //   child: CustomTextField(
  //           //     enabled: false,
  //           //     controller: quantityControllers[index],
  //           //     heading: "Quantity",
  //           //     textInputType: TextInputType.number,
  //           //     hintText: "0",
  //           //     onChanged: (value) {
  //           //       return field['quantity'] = value!;
  //           //     },
  //           //   ),
  //           // ),
  //         ],
  //       ),
  //       SizedBox(height: 0.8.h),
  //       // Correctly show either TBD or PickTime based on the field's specific value
  //       if (field['isPickTime'].value)
  //         TextButton(
  //           onPressed: () {
  //             toggleTBD(index);
  //             timeInControllers[index].text = "";
  //             timeEndControllers[index].text = "";
  //             field['timeIn'] = "TBD";
  //             field['timeOut'] = "TBD";
  //           },
  //           child: CustomText(
  //             text: "TBD?",
  //             textColor: pinkColor,
  //             fontWeight: FontWeight.w600,
  //           ),
  //         )
  //       else if (field['isTBD'].value)
  //         TextButton(
  //           onPressed: () {
  //             toggleTBD(index);
  //             field['timeIn'] = "";
  //             field['timeOut'] = "";
  //           },
  //           child: CustomText(
  //             text: "PickTime?",
  //             textColor: pinkColor,
  //             fontWeight: FontWeight.w600,
  //           ),
  //         ),

  //       if (field['isPickTime'].value)
  //         Row(
  //           children: [
  //             Expanded(
  //               child: InkWell(
  //                 onTap: () => _selectTime(context, true, index, true),
  //                 child: CustomTextField(
  //                   controller: timeInControllers[index],
  //                   enabled: false,
  //                   heading: "Time In",
  //                   hintText: "Select Time",
  //                   suffixIcon: "assets/images/ic_white_clock.png",
  //                 ),
  //               ),
  //             ),
  //             SizedBox(width: 3.w),
  //             Expanded(
  //               child: InkWell(
  //                 onTap: () => _selectTime(context, false, index, true),
  //                 child: CustomTextField(
  //                   controller: timeEndControllers[index],
  //                   heading: "Time End",
  //                   enabled: false,
  //                   hintText: "Select Time",
  //                   suffixIcon: "assets/images/ic_white_clock.png",
  //                 ),
  //               ),
  //             ),
  //           ],
  //         )
  //       else if (field['isTBD'].value)
  //         Row(
  //           children: [
  //             Expanded(
  //               child: CustomTextField(
  //                 controller: numberOfHoursControllers[index],
  //                 enabled: true,
  //                 heading: "No of Hours",
  //                 hintText: "10",
  //                 inputFormatters: [FilteringTextInputFormatter.digitsOnly],
  //                 onChanged: (value) {
  //                   field['numberOfHours'] = value!;
  //                 },
  //               ),
  //             ),
  //           ],
  //         ),

  //       SizedBox(height: 0.8.h),
  //       // Radio Button Options for Meal Provided and Walkaway
  //       Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           CustomText(
  //             text: "Select An Option",
  //             textSize: 12,
  //             fontWeight: FontWeight.w300,
  //             textColor: whiteColor,
  //           ),
  //           SizedBox(height: 1.h),
  //           Row(
  //             children: [
  //               Expanded(
  //                 child: Obx(() => InkWell(
  //                       onTap: () => field['mealOption'].value = 0,
  //                       child: Column(
  //                         children: [
  //                           Container(
  //                             height: 2.2.h,
  //                             width: 2.2.h,
  //                             decoration: BoxDecoration(
  //                               shape: BoxShape.circle,
  //                               border:
  //                                   Border.all(color: whiteColor, width: 1.5),
  //                             ),
  //                             child: Container(
  //                               height: 2.h,
  //                               width: 2.h,
  //                               decoration: BoxDecoration(
  //                                 shape: BoxShape.circle,
  //                                 color: field['mealOption'].value == 0
  //                                     ? pinkColor
  //                                     : Colors.transparent,
  //                               ),
  //                             ),
  //                           ),
  //                           CustomText(
  //                             text: "Meal Provided",
  //                             textSize: 12,
  //                             fontWeight: FontWeight.w300,
  //                             textColor: field['mealOption'].value == 0
  //                                 ? pinkColor
  //                                 : whiteColor,
  //                           ),
  //                         ],
  //                       ),
  //                     )),
  //               ),
  //               Expanded(
  //                 child: Obx(() => InkWell(
  //                       onTap: () => field['mealOption'].value = 1,
  //                       child: Column(
  //                         children: [
  //                           Container(
  //                             height: 2.2.h,
  //                             width: 2.2.h,
  //                             decoration: BoxDecoration(
  //                               shape: BoxShape.circle,
  //                               border:
  //                                   Border.all(color: whiteColor, width: 1.5),
  //                             ),
  //                             child: Container(
  //                               height: 2.h,
  //                               width: 2.h,
  //                               decoration: BoxDecoration(
  //                                 shape: BoxShape.circle,
  //                                 color: field['mealOption'].value == 1
  //                                     ? pinkColor
  //                                     : Colors.transparent,
  //                               ),
  //                             ),
  //                           ),
  //                           CustomText(
  //                             text: "1 Hour Walkaway",
  //                             textSize: 12,
  //                             fontWeight: FontWeight.w300,
  //                             textColor: field['mealOption'].value == 1
  //                                 ? pinkColor
  //                                 : whiteColor,
  //                           ),
  //                         ],
  //                       ),
  //                     )),
  //               ),
  //             ],
  //           ),
  //         ],
  //       ),
  //       SizedBox(height: 0.8.h),
  //       // Checkbox for OverNight

  //       Row(
  //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //         children: [
  //           Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               CustomText(
  //                 text: "OverNight",
  //                 textSize: 12,
  //                 textColor: whiteColor,
  //               ),
  //               Obx(() => Checkbox(
  //                     shape: RoundedRectangleBorder(
  //                       borderRadius: BorderRadius.circular(5),
  //                     ),
  //                     visualDensity: VisualDensity.compact,
  //                     side: BorderSide(color: pinkColor),
  //                     activeColor: pinkColor,
  //                     checkColor: whiteColor,
  //                     value: field['isOvernight'].value,
  //                     onChanged: (value) {
  //                       field['isOvernight'].value = value!;
  //                     },
  //                   )),
  //             ],
  //           ),
  //           if (_positionsList.length > 1)
  //             InkWell(
  //               onTap: () => _removePositionField(index),
  //               child: Image(
  //                 image: const AssetImage("assets/images/ic_delete_admin.png"),
  //                 height: 5.2.h,
  //               ),
  //             ),
  //         ],
  //       ),

  //       // Add the additional TextFormField here
  //       if (index == _positionsList.length - 1)
  //         Column(
  //           crossAxisAlignment: CrossAxisAlignment.start,
  //           children: [
  //             Row(
  //               children: [
  //                 Expanded(
  //                     child: CustomDropdownButton(
  //                   items: const ["None", "Low", "Medium", "High"],
  //                   onChanged: (value) {
  //                     buildYourEventController.complexityEdit.value =
  //                         value ?? "";
  //                   },
  //                   heading: "Complexity",
  //                   selectedValue:
  //                       buildYourEventController.complexityEdit.value,
  //                 )),
  //                 SizedBox(width: 2.w),
  //                 Expanded(
  //                   child: CustomDropdownButton(
  //                     items: const [
  //                       "Blacks (Shorts OK)",
  //                       "Tech Blacks",
  //                       "Dress Blacks",
  //                       "Show Blacks"
  //                     ],
  //                     onChanged: (value) {
  //                       buildYourEventController.attireEdit.value = value ?? "";
  //                     },
  //                     heading: "Attire",
  //                     selectedValue: buildYourEventController.attireEdit.value,
  //                     suggestion: 'Select Attire',
  //                   ),
  //                 ),
  //               ],
  //             ),
  //             SizedBox(height: 2.h),
  //             CustomText(
  //               text: "Additional Comments",
  //               textColor: whiteColor,
  //               textSize: 14,
  //             ),
  //             SizedBox(height: 1.h),
  //             CustomTextField(
  //               controller: additionalCommentController,
  //               // heading: "Additional Comment",
  //               hintText: "Type here...",
  //               textInputAction: TextInputAction.next,
  //               maxLength: 100,
  //               onChanged: (value) {
  //                 field['additionalComments'] = value!;
  //               },
  //             ),
  //           ],
  //         ),
  //       SizedBox(height: 2.h)
  //     ]);
  //   });
  // }
  Widget _buildManagePositionsTable(BuildContext context) {
    // If you have many columns, wrap the DataTable in a SingleChildScrollView
    // to allow horizontal scrolling as well.

    return Obx(() {
      // 1. Filter positions first
      final filteredList = _positionsList.where((position) {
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

      // 2. Create visual groups (List of group Maps)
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
      // Build columns
      List<DataColumn> columns = [
        DataColumn(
          label: Obx(
            () => SizedBox(
              width: 100, //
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
                              List.generate(_positionsList.length, (i) => i);
                        } else {
                          selectedPositions.clear();
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 8), // Space between checkbox and "Sr."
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
        ),
        // _buildHeadingCell("Sr."),
        _buildHeadingCell("Position Name"),
        _buildHeadingCell("Start Date"),
        _buildHeadingCell("Quantity"),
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
                  text: isDateInFormat(group['date'])
                      ? DateFormat('E MM/dd/yyyy')
                          .format(DateFormat('yyyy-MM-dd').parse(group['date']))
                      : group['date'],
                  //                 DateFormat('E MM/dd/yyyy')
                  // .format(DateFormat('yyyy-MM-dd').parse(group['date'])),
                  textColor: whiteColor,
                  textSize: 11,
                ),
              ),
              ...List.generate(
                  columns.length - 1, (_) => DataCell(Container())),
            ],
          ),
        );

        // Add position rows
        for (var position in group['positions']) {
          final originalIndex = _positionsList.indexOf(position);
          _initializeControllers(originalIndex);

          final row = _buildPositionRow(position, originalIndex, globalCounter);
          globalCounter++;
          allRows.add(row);
        }
      }
      return GestureDetector(
        onTap: () {
          // Check if any numberOfHours is being edited and exit edit mode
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
              // showCheckboxColumn: false,
              headingRowColor: WidgetStateProperty.all(pinkColor),
              columns: columns,
              rows: allRows,
            ),
          ),
        ),
      );
    });
  }

// Manage Dept Positions UI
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

  DataCell _buildCell(
    Widget child, {
    GestureTapCallback? onTap,
    String? fieldName,
    dynamic fieldValue,
    int? index,
    required int columnIndex, // Add this
    // bool expand = false,
    bool useInkWell = true,
  }) {
    return DataCell(
      onTap: onTap,
      onLongPress: null,
      Builder(
        builder: (context) => GestureDetector(
          onLongPress: null,
          onDoubleTap: () {
            if (index != null) {
              // Check if it's the checkbox column (index 0)
              if (columnIndex == 0) {
                // if (_arePositionsSequential()) {
                // _showCopyContextMenu(context, index); // For checkbox column
                // }
              } else {
                _showApplyContextMenu(context, fieldName!, fieldValue!,
                    index); // For other columns
              }
            }
          },
          child: useInkWell
              ? InkWell(onTap: onTap, child: Center(child: child))
              : Center(child: child),
        ),
      ),
    );
  }

  DataRow _buildPositionRow(Map<String, dynamic> field, int index,
      int srNumber // Receive sequence number
      ) {
    // Move your existing row building logic here
    // Initialize timeIn and timeOut as RxString in _positionsList
    // Ensure controllers exist for this index
    _initializeControllers(index);
    if (field['timeIn'] is! RxString) {
      field['timeIn'] = RxString(field['timeIn']);
    }
    if (field['timeOut'] is! RxString) {
      field['timeOut'] = RxString(field['timeOut']);
    }

    // Initialize FocusNode for this row if needed
    if (numberOfHoursFocusNodes.length <= index) {
      numberOfHoursFocusNodes.add(FocusNode());
    }
    final FocusNode hoursFocusNode = numberOfHoursFocusNodes[index];

    if (commentsFocusNodes.length <= index) {
      commentsFocusNodes.add(FocusNode());
    }
    final FocusNode commentsFocusNode = commentsFocusNodes[index];
    // Example mealOption text:
    String mealOptionText;
    switch (field['mealOption'].value) {
      case 0:
        mealOptionText = 'Meal Provided';
        break;
      case 1:
        mealOptionText = '1 Hour Walkaway';
        break;
      default:
        mealOptionText = 'N/A';
    }
    // Initialize RxBool if not already
    if (isEditingComments.length <= index) {
      isEditingComments.add(false.obs);
    }
    if (isEditingNumberOfHours.length <= index) {
      isEditingNumberOfHours.add(false.obs);
    }
    startDateControllers[index].text =
        CustomWidgets.formattedStringDateYy(field['date']);
    // Use Rx values in controllers
    timeInControllers[index].text = field['timeIn'].value;
    timeEndControllers[index].text = field['timeOut'].value;

    numberOfHoursControllers[index].text =
        field['numberOfHours'].toString() ?? "";
    additionalComment[index].text = field['comments'] ?? "N/A";
    final TextEditingController controller = additionalComment[index];

    final RxBool isEditing = isEditingComments[index];
    final RxBool isNumberOfHoursEdit = isEditingNumberOfHours[index];
    final isSelected = selectedPositions.contains(index);
    final rowColor = isSelected
        ? const Color(0xffb4659d)
        : (index % 2 == 0 ? rowColor1 : rowColor2);

    return DataRow(
      key: ValueKey(index),
      color: WidgetStatePropertyAll(rowColor),
      cells: [
        _buildCell(
          columnIndex: 0,
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            mainAxisSize: MainAxisSize.max,
            children: [
              Transform.scale(
                scale: 1.3,
                alignment: Alignment.centerLeft, // Left align checkbox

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
                        selectedPositions.length == _positionsList.length;
                  },
                ),
              ),
              const SizedBox(width: 8), // Adjust spacing
              CustomText(
                text: '$srNumber',
                textSize: 9,
                textColor: whiteColor,
              ),
            ],
          ),
          index: index,
        ),
        // Position Name
        _buildCell(
            CustomText(
              text: field["position"] ?? '',
              textColor: whiteColor,
              textSize: 9,
            ),
            columnIndex: 1),

        // Start Date cell (with your date text field, if you want it editable)
        _buildCell(
            CustomText(
              text: startDateControllers[index].text,
              textColor: whiteColor,
              textSize: 9,
            ),
            onTap: () => _selectDatePosition(
                context, true, index, true, widget.listOfSessions.first),
            fieldName: 'date',
            fieldValue: startDateControllers[index].text,
            index: index,
            columnIndex: 2),
        _buildCell(
            CustomText(
              text: field['quantity'].toString(),
              textColor: whiteColor,
              textSize: 9,
            ),
            fieldName: 'quantity',
            fieldValue: field['quantity'],
            index: index,
            columnIndex: 3),

        _buildCell(
          columnIndex: 3,
          StatefulBuilder(builder: (context, setState) {
            return PopupMenuButton<String>(
              tooltip: "",

              color: blackColor,
              onSelected: (value) {
                setState(() {
                  if (value == "TBD") {
                    timeInControllers[index].text = "TBD";
                    field['timeIn'].value = "TBD"; // Update RxString
                    field['isTBD'](true);
                    isNumberOfHoursEdit.value = true;

                    _positionsList[index]["isTBD"].value = true;
                  } else if (value == "OK") {
                    field['isTBD'](false);
                    numberOfHoursControllers[index].text = '-';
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
                          await _selectTime(context, true, index, true);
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
              // Make the child fill the entire DataCell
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
          useInkWell: false, // Skip wrapping in InkWell
          fieldName: 'timeIn',
          fieldValue: timeInControllers[index].text,
          index: index,
        ),
        // Time Out
        _buildCell(
          columnIndex: 4,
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
                    _positionsList[index]["isTBD"].value = true;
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
                            await _selectTime(context, false, index, true),
                        child: CustomTextField(
                            // CustomTextField for time input

                            controller: timeEndControllers[index],
                            hintText: "hh:mm aa",
                            enabled: false,
                            textColor: whiteColor),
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
              // Make the child fill the entire DataCell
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
          useInkWell: false, // Skip wrapping in InkWell
          fieldName: 'timeOut',
          fieldValue: timeEndControllers[index].text,
          index: index,
        ),

        // No. of Hours (only relevant if isTBD == true)
        _buildCell(
          columnIndex: 5,
          Obx(
            () {
              // Use RxString values to trigger rebuild
              final timeInText = field['timeIn'].value;
              final timeOutText = field['timeOut'].value;
              final hoursText = numberOfHoursControllers[index].text;

              bool isTBD = timeInText == "TBD" || timeOutText == "TBD";
              bool isEmptyHours = hoursText.isEmpty || hoursText == "-";
              bool highlight = isTBD && isEmptyHours;

              if (field['isTBD'].value) {
                // Request focus when the field becomes editable
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (hoursFocusNode.hasFocus == false) {
                    hoursFocusNode.requestFocus();
                  }
                });
              }
              return isNumberOfHoursEdit.value
                  ? AbsorbPointer(
                      absorbing: !isNumberOfHoursEdit.value,
                      child: CustomTextField(
                        height: MediaQuery.of(context).size.height * 0.04,
                        focusNode: hoursFocusNode,
                        underLine: true,
                        controller: numberOfHoursControllers[index],
                        hintText: "10",
                        onEditingComplete: () {
                          field['numberOfHours'] =
                              numberOfHoursControllers[index].text;
                          // field['isTBD'].value = false;
                          isNumberOfHoursEdit.value = false;

                          hoursFocusNode
                              .unfocus(); // Optional: Unfocus on submit
                        },
                      ),
                    )
                  : Container(
                      width: double.infinity,
                      height: 4.h,
                      alignment: Alignment.center,
                      color: highlight ? highlightRed : Colors.transparent,
                      child: CustomText(
                        text: numberOfHoursControllers[index].text.contains("-")
                            ? "-"
                            : "${numberOfHoursControllers[index].text} Hours",
                        textColor: whiteColor,
                        textSize: 9,
                      ),
                    );
            },
          ),
          onTap: () => WidgetsBinding.instance.addPostFrameCallback(
            (timeStamp) {
              // setState(() {
              isNumberOfHoursEdit.value = true;
              hoursFocusNode.requestFocus();
              // });
            },
          ),
          fieldName: 'numberOfHours',
          fieldValue: numberOfHoursControllers[index].text,
          index: index,
        ),

        // Overnight checkbox
        _buildCell(
          columnIndex: 6,
          Obx(
            () => Transform.scale(
              scale: 1.2,
              child: Checkbox(
                value: field['isOvernight'].value,
                onChanged: (value) {
                  field['isOvernight'].value = value!;
                },
                activeColor: pinkColor,
                checkColor: whiteColor,
                side: const BorderSide(
                    color: Colors.white), // Ensure border is white
              ),
            ),
          ),
          fieldName: 'isOvernight',
          fieldValue: RxBool(field['isOvernight'].value),
          index: index,
        ),

        // Meal Option
        _buildCell(
          columnIndex: 7,
          onTap: () {
            // Cycle through 0 -> 1 -> -1
            if (field['mealOption'].value == 0) {
              field['mealOption'].value = 1;
            } else if (field['mealOption'].value == 1) {
              field['mealOption'].value = -1;
            } else {
              field['mealOption'].value = 0;
            }
          },
          fieldName: 'mealOption',
          fieldValue: RxInt(field['mealOption'].value),
          index: index,
          Obx(
            () {
              // Update the mealOptionText based on the current value
              String mealOptionText;
              switch (field['mealOption'].value) {
                case 0:
                  mealOptionText = 'Meal Provided';
                  break;
                case 1:
                  mealOptionText = '1 Hour Walkaway';
                  break;
                default:
                  mealOptionText = 'N/A';
              }

              return CustomText(
                text: mealOptionText,
                textColor:
                    field['mealOption'].value != -1 ? whiteColor : Colors.white,
                textSize: 9,
              );
            },
          ),
        ),
        // Complexity
        _buildCell(
          columnIndex: 8,
          Obx(
            () => CustomInlineDropdown(
              items: const ["None", "Low", "Medium", "High"],
              selectedValue: field['complexity'].value.isNotEmpty
                  ? field['complexity'].value
                  : "None",
              onChanged: (value) => field['complexity'].value = value,
              customHeight: 5.5.h.clamp(40, 60),
              customWidth: 18.w,
              fontSize: 9,
              textColor: Colors.white,
            ),
          ),
          fieldName: 'complexity',
          fieldValue: RxString(field['complexity'].value),
          index: index,
        ),
        //Attire
        _buildCell(
          columnIndex: 9,
          Obx(
            () => CustomInlineDropdown(
              items: const [
                "Blacks (Shorts OK)",
                "Tech Blacks",
                "Dress Blacks",
                "Show Blacks"
              ],
              selectedValue: field['attire'].value.isNotEmpty
                  ? field['attire'].value
                  : "None",
              onChanged: (value) => field['attire'].value = value,
              customHeight: 5.5.h.clamp(40, 60),
              customWidth: 18.w,
              fontSize: 9,
              textColor: Colors.white,
            ),
          ),
          fieldName: 'attire',
          fieldValue: RxString(field['attire'].value),
          index: index,
        ),
        //Attire
        // _buildCell(
        //   columnIndex: 9,
        //   Obx(
        //     () => Center(
        //       child: CustomDropdownButton(
        //         hasBorder: false,
        //         setCenter: true,
        //         customHeight: 5.5.h.clamp(40, 60),
        //         customWidth: 18.w,
        //         fontSize: 9,
        //         showIcon: false,
        //         customPadding: EdgeInsets.zero,
        //         items: const [
        //           "Blacks (Shorts OK)",
        //           "Tech Blacks",
        //           "Dress Blacks",
        //           "Show Blacks"
        //         ],
        //         onChanged: (value) {
        //           field['attire'].value = value ?? "";
        //         },
        //         // heading: "Complexity",
        //         selectedValue: field['attire'].value,
        //       ),
        //     ),
        //   ),
        //   fieldName: 'attire',
        //   fieldValue: RxString(field['attire'].value),
        //   index: index,
        // ),

        // Additional Comment Field with Persistent Editing
        _buildCell(
          columnIndex: 10,
          onTap: () {
            isEditing.value = true;
            commentsFocusNode.requestFocus(); // Focus when tapped
          },
          fieldName: 'comments',
          fieldValue: additionalComment[index].text,
          index: index,
          Obx(
            () => isEditing.value
                ? CustomTextField(
                    height: MediaQuery.of(context).size.height * 0.04,
                    controller: controller,
                    focusNode: commentsFocusNode, // Use the dedicated FocusNode
                    underLine: true,
                    hintText: 'Additional Comment',
                    onChanged: (value) {
                      if (value!.isEmpty) {
                        additionalComment[index].text = field['comments'];
                      }
                      field['comments'] = value;
                      return null;
                    },
                    onEditingComplete: () {
                      isEditing.value = false;
                      commentsFocusNode
                          .unfocus(); // Optional: Unfocus on submit
                    },
                  )
                : CustomText(
                    text: controller.text.isEmpty ? 'N/A' : controller.text,
                    textColor: Colors.white,
                    textSize: 9,
                    textAlign: TextAlign.center,
                  ),
          ),
        ),
        // Actions (e.g. remove button)
        _buildCell(
          columnIndex: 11,
          _positionsList.length > 1
              ? InkWell(
                  onTap: () => _removePositionField(index),
                  child: Container(
                    alignment: Alignment.center,
                    transformAlignment: Alignment.center,
                    height: 3.4.h,
                    width: 7.w,
                    decoration: BoxDecoration(
                      color: pinkColor, // Background color
                      borderRadius:
                          BorderRadius.circular(10), // Rounded corners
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

//Methods
  bool _arePositionsSequential() {
    if (selectedPositions.isEmpty) return false;

    final sorted = List<int>.from(selectedPositions)..sort();

    for (int i = 1; i < sorted.length; i++) {
      if (sorted[i] != sorted[i - 1] + 1) {
        return false;
      }
    }
    return true;
  }

  void _showCopyContextMenu(BuildContext context, int index) {
    final RenderBox cellRenderBox = context.findRenderObject() as RenderBox;
    final Offset cellPosition = cellRenderBox.localToGlobal(Offset.zero);
    final cellSize = cellRenderBox.size;

    showMenu(
      context: context,
      position: RelativeRect.fromRect(
        Rect.fromLTWH(
          cellPosition.dx,
          cellPosition.dy + cellSize.height,
          cellSize.width,
          cellSize.height,
        ),
        Offset.zero & MediaQuery.of(context).size,
      ),
      items: [
        if (copiedPositions.isNotEmpty)
          PopupMenuItem(
            value: 'pasteRespectiveDates',
            child: const Text('Paste on respective dates'),
            onTap: () => _insertCopiedPositionsRespectiveDates(),
          )
        else
          PopupMenuItem(
            value: 'copy',
            child: const Text('Copy'),
            onTap: () =>
                _copySelectedPositions(singleIndex: index), // Always pass index
          ),
        if (copiedPositions.isNotEmpty)
          PopupMenuItem(
            value: 'insertAbove',
            child: const Text('Insert above this row'),
            onTap: () => _insertCopiedPositions(index, true),
          ),
        if (copiedPositions.isNotEmpty)
          PopupMenuItem(
            value: 'insertBelow',
            child: const Text('Insert below this row'),
            onTap: () => _insertCopiedPositions(index, false),
          ),
      ],
    );
  }

  void _showApplyContextMenu(
      BuildContext context, String fieldName, dynamic currentValue, int index) {
    final RenderBox cellRenderBox = context.findRenderObject() as RenderBox;
    final Offset cellPosition = cellRenderBox.localToGlobal(Offset.zero);
    final cellSize = cellRenderBox.size;

    showMenu(
      context: context,
      position: RelativeRect.fromRect(
        Rect.fromLTWH(
          cellPosition.dx,
          cellPosition.dy + cellSize.height,
          cellSize.width,
          cellSize.height,
        ),
        Offset.zero & MediaQuery.of(context).size,
      ),
      items: [
        PopupMenuItem(
          value: 'all',
          child: const Text('Apply to all'),
          onTap: () => _applyToAll(fieldName, currentValue),
        ),
        PopupMenuItem(
          value: 'selected',
          child: const Text('Apply to selected'),
          onTap: () => _applyToSelected(fieldName, currentValue, index),
        ),
      ],
    );
  }

  void _applyToAll(String fieldName, dynamic value) {
    for (var position in _positionsList) {
      if (position["timeIn"] == "TBD" || position["timeOut"] == "TBD") {
        position["isTBD"](true);
      } else {
        position["isTBD"](false);
      }
      if (fieldName == "date") {
        position[fieldName] = DateFormat('yyyy-MM-dd')
            .format(DateFormat('E MM/dd/yyyy').parse(value));
      } else {
        if (fieldName == "timeIn" || fieldName == "timeOut") {
          position["numberOfHours"] = "-";
        }
        position[fieldName] = value;
      }
    }
    _positionsList.refresh();
  }

  void _applyToSelected(String fieldName, dynamic value, int sourceIndex) {
    for (var index in selectedPositions) {
      if (index == sourceIndex) continue; // Skip source position
      if (_positionsList[index]["timeIn"] == "TBD" ||
          _positionsList[index]["timeOut"] == "TBD") {
        _positionsList[index]["isTBD"](true);
      } else {
        _positionsList[index]["isTBD"](false);
      }
      if (fieldName == "date") {
        _positionsList[index][fieldName] = DateFormat('yyyy-MM-dd')
            .format(DateFormat('E MM/dd/yyyy').parse(value));
      } else {
        _positionsList[index][fieldName] = value;
      }
    }
    _positionsList.refresh();
  }

  void _copySelectedPositions({int? singleIndex}) {
    copiedPositions.clear();

    // Copy selected positions if any
    if (selectedPositions.isNotEmpty) {
      for (int index in selectedPositions) {
        _copyPositionData(index);
      }
    }
    // Copy single position if no selection but index provided
    else if (singleIndex != null) {
      _copyPositionData(singleIndex);
    }
  }

  void _copyPositionData(int index) {
    final original = _positionsList[index];
    final copiedData = Map<String, dynamic>.from(original)
      ..updateAll((key, value) {
        if (value is RxString) return RxString(value.value);
        if (value is RxBool) return RxBool(value.value);
        if (value is RxInt) return RxInt(value.value);
        return value;
      });
    copiedPositions.add(copiedData);
  }

  void _insertCopiedPositions(int targetIndex, bool insertAbove) {
    int insertIndex = insertAbove ? targetIndex : targetIndex + 1;
    for (var copiedData in copiedPositions) {
      _positionsList.insert(insertIndex, Map<String, dynamic>.from(copiedData));
      insertIndex++;
    }
    _positionsList.refresh();
    copiedPositions.clear(); // Clear copied data after insertion
    selectedPositions.clear(); // Clear selection after insertion
  }

  void _insertCopiedPositionsRespectiveDates() {
    if (copiedPositions.isEmpty) return;

    // Process in original order to maintain relationships
    for (var copiedData in copiedPositions) {
      final date = copiedData['date'];
      int insertIndex = _findLastIndexForDate(date);

      _positionsList.insert(
        insertIndex,
        Map<String, dynamic>.from(copiedData),
      );
    }

    _positionsList.refresh();
    copiedPositions.clear();
    selectedPositions.clear();
  }

  int _findLastIndexForDate(String targetDate) {
    DateTime target = DateFormat('yyyy-MM-dd').parse(targetDate);

    // Find last occurrence in sorted list
    int lastMatchIndex = -1;
    for (int i = 0; i < _positionsList.length; i++) {
      DateTime current =
          DateFormat('yyyy-MM-dd').parse(_positionsList[i]['date']);
      if (current.isAtSameMomentAs(target)) {
        lastMatchIndex = i;
      } else if (current.isAfter(target)) {
        break;
      }
    }

    return lastMatchIndex == -1
        ? _positionsList.length // Append if not found
        : lastMatchIndex + 1; // Insert after last match
  }

  void toggleTBD(int index) {
    buildYourEventController.isTBDEnables[index] =
        !buildYourEventController.isTBDEnables[index];
    buildYourEventController.isPickTimeEnables[index] =
        !buildYourEventController.isPickTimeEnables[index];
    _positionsList[index]['isPickTime'].value =
        buildYourEventController.isPickTimeEnables[index];
    _positionsList[index]['isTBD'].value =
        buildYourEventController.isTBDEnables[index];
  }

  DateTime selectedDatePosition = DateTime.now();

  Future<void> _selectDatePosition(BuildContext context, bool fromDate,
      int index, isFromManage, SessionInfoModel sessionInfo) async {
    DateTime now = DateTime.now();

    // Get event dates
    final DateTime eventStart = DateTime.parse(widget.eventStartDate ?? "");
    final DateTime eventEnd = DateTime.parse(widget.eventEndDate ?? "");

    // Ensure event dates are ordered correctly
    final DateTime actualEventStart =
        eventStart.isBefore(eventEnd) ? eventStart : eventEnd;
    final DateTime actualEventEnd =
        eventStart.isBefore(eventEnd) ? eventEnd : eventStart;

    // session start date
    DateTime sessionstart = DateTime.parse(
        // buildYourEventController.sessionInfoModel.value.sessionStart ??
        sessionInfo.sessionStart ?? "");
    // session end date
    DateTime sessionend = DateTime.parse(
        // buildYourEventController.sessionInfoModel.value.sessionEnd ??
        sessionInfo.sessionEnd ?? "");
    // Clamp session dates to event boundaries
    DateTime validSessionStart = sessionstart.isBefore(actualEventStart)
        ? actualEventStart
        : (sessionstart.isAfter(actualEventEnd)
            ? actualEventEnd
            : sessionstart);
    DateTime validSessionEnd = sessionend.isAfter(actualEventEnd)
        ? actualEventEnd
        : (sessionend.isBefore(actualEventStart)
            ? actualEventStart
            : sessionend);

    // Check if session dates are valid
    if (validSessionStart.isAfter(validSessionEnd)) {
      CustomWidgets.errorSnackBar(
          content:
              "Session start should be between event start and event end dates");
      return;
    }

    DateTime initialDate = now.isBefore(validSessionStart)
        ? validSessionStart
        : (now.isAfter(validSessionEnd) ? validSessionEnd : now);

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: validSessionStart,
      lastDate: validSessionEnd,
    );

    if (picked != null) {
      setState(() {
        selectedDatePosition = picked;
        if (fromDate && isFromManage == true) {
          startDateControllers[index].text =
              CustomWidgets.formattedStringDateYy(
                  selectedDatePosition.toIso8601String());
          _positionsList[index]['date'] = startDateControllers[index].text;
        } else if (fromDate && isFromManage == true) {
          startDateControllers[index].text =
              CustomWidgets.formattedStringDateYy(
                  selectedDatePosition.toIso8601String());
          _positionsList[index]['date'] = startDateControllers[index].text;
        }

        if (fromDate && isFromManage == false) {
          // positionStartDateController.text =
          //     CustomWidgets.formattedStringDateYy(
          //         selectedDatePosition.toIso8601String());
          // _fieldsList[index]['startDateController'].text =
          //     CustomWidgets.formattedStringDateYy(
          //         selectedDatePosition.toIso8601String());
        } else if (fromDate && isFromManage == false) {
          // _fieldsList[index]['startDateController'].text =
          //     CustomWidgets.formattedStringDateYy(
          //         selectedDatePosition.toIso8601String());

          // positionStartDateController.text =
          //     CustomWidgets.formattedStringDateYy(
          //         selectedDatePosition.toIso8601String());
        }
      });
      _positionsList.refresh();
    }
  }

  TimeOfDay selectedTime = TimeOfDay.now();

  Future<void> _selectTime(
      BuildContext context, bool isFromIn, int index, bool isFromManage) async {
    // final TimeOfDay? pickedTime = await showIntervalTimePicker(
    //   context: context,
    //   initialTime: selectedTime,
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
        await timePickerDialog(initialTime: selectedTime);

    if (pickedTime != null) {
      setState(() {
        selectedTime = pickedTime;
        if (isFromIn == true && isFromManage == true) {
          timeInControllers[index].text = _formatTimeOfDay(selectedTime);
          _positionsList[index]['timeIn'] =
              RxString(timeInControllers[index].text);
          _positionsList[index]["numberOfHours"] = '-';
        } else if (isFromIn == false && isFromManage == true) {
          timeEndControllers[index].text = _formatTimeOfDay(selectedTime);
          _positionsList[index]['timeOut'] =
              RxString(timeEndControllers[index].text);
          _positionsList[index]["numberOfHours"] = '-';
        }

        if (isFromIn == true && isFromManage == false) {
          // _fieldsList[index]["timeInController"].text =
          //     _formatTimeOfDay(selectedTime);
          // timeInController.text = _formatTimeOfDay(selectedTime);
        } else if (isFromIn == false && isFromManage == false) {
          // _fieldsList[index]["timeEndController"].text =
          //     _formatTimeOfDay(selectedTime);
          // timeEndController.text = _formatTimeOfDay(selectedTime);
        }
      });
      _positionsList.refresh();
    }
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    final format = MaterialLocalizations.of(context).formatTimeOfDay;
    return format(time);
  }

  void _removePositionField(int index) {
    setState(() {
      _positionsList.removeAt(index);
      buildYourEventController.isTBDEnables.removeAt(index);
      buildYourEventController.isPickTimeEnables.removeAt(index);
      // if (_fieldsList.isEmpty) {
      //   _addNewField(); // Add a default field if the list is empty
      // }
    });
  }

  void updatePositionDataList(List<dynamic> apiResponse) {
    for (var responseItem in apiResponse) {
      // Extracting the ID and updated fields
      String updatedId = responseItem['id'];
      // Map<String, dynamic> updatedFields = responseItem['updatedFields'];
      final updatedFields = responseItem;

      // Find the index of the item in the existing list
      int index = buildYourEventController.positionDataList
          .indexWhere((item) => item.sId == updatedId);

      if (index != -1) {
        // Update the item fields in the list
        var updatedModel = buildYourEventController.positionDataList[index];

        updatedModel.positionName = updatedFields['positionName'];
        updatedModel.startDate = updatedFields['startDate'];
        updatedModel.timeIn = updatedFields['timeIn'];
        updatedModel.timeOut = updatedFields['timeOut'];
        updatedModel.quantity = updatedFields['quantity'];
        updatedModel.complexity = updatedFields['complexity'];
        updatedModel.selectOption = updatedFields['selectOption'];
        updatedModel.numberOfHours =
            double.tryParse(updatedFields['numberOfHours'] ?? 0.0) ?? 0.0;
        updatedModel.overNightShift = updatedFields['overNightShift'];
        updatedModel.additionalComments = updatedFields['additionalComments'];

        // updatedModel.firstBreak = updatedFields['firstBreak'];
        // updatedModel.secondBreak = updatedFields['secondBreak'];
        // updatedModel.afterFirstBreakIn = updatedFields['afterFirstBreakIn'];
        // updatedModel.afterSecondBreakIn = updatedFields['afterSecondBreakIn'];
        // updatedModel.PPE_Requirements = updatedFields['PPE_Requirements'];
        updatedModel.attire = updatedFields['attire'];
        updatedModel.isDeleted = updatedFields['isDeleted'];
        // updatedModel.isClientApproved = updatedFields['isClientApproved'];
        // updatedModel.isClientReApproved = updatedFields['isClientReApproved'];
        updatedModel.updatedAt = updatedFields['updatedAt'];

        // Update the list at the specific index
        buildYourEventController.positionDataList[index] = updatedModel;
      }
    }

    // Refresh the list to update UI
    buildYourEventController.positionDataList.refresh();
  }

  bool isDateInFormat(String date) {
    try {
      // Attempt to parse the date strictly in MM/dd/yyyy format
      DateFormat format = DateFormat('yyyy-MM-dd');
      DateTime parsedDate = format.parseStrict(date);

      // If no exception, return true (date is in correct format)
      return true;
    } catch (e) {
      return false; // Parsing failed, meaning format is incorrect
    }
  }

  bool isTimeInFormat(String date) {
    try {
      // Attempt to parse the date strictly in MM/dd/yyyy format
      DateFormat format = DateFormat('hh:mm a');
      DateTime parsedDate = format.parseStrict(date);

      // If no exception, return true (date is in correct format)
      return true;
    } catch (e) {
      return false; // Parsing failed, meaning format is incorrect
    }
  }

  hitUpdatePositionFromManagePositionApi(
      dynamic fileds, String positionNames) async {
    // String timeIn = CustomWidgets.combineDateAndTime(
    //     startDate, timeInController.text.toString());
    // String timeOut = CustomWidgets.combineDateAndTime(
    //     startDate, timeEndController.text.toString());
    List positions = [];
    List<dynamic> positionIds = [];

    for (int index = 0; index < fileds.length; index++) {
      final positionData = fileds[index];
      // final isTBD = buildYourEventController.isTBDEnables[index];
      // final isPickTime = buildYourEventController.isPickTimeEnables[index];
      String startDateInput = positionData['date'];

      String startDate = isDateInFormat(startDateInput)
          ? startDateInput // Keep as is if already in MM/dd/yyyy
          : DateFormat('yyyy-MM-dd')
              .format(DateFormat('E MM/dd/yyyy').parse(positionData['date']));
      String timeIn = "";
      String timeOut = "";

      if ((positionData["sId"] ?? "").isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please select position");
        return;
      }
      if (positionData["date"].isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please select start date");
        return;
      }
      if (positionData["isTBD"].value == false) {
        if (positionData['timeIn'].value.isEmpty) {
          CustomWidgets.errorSnackBar(content: "Please select time in");
          return;
        }
        if (positionData['timeOut'].value.isEmpty) {
          CustomWidgets.errorSnackBar(content: "Please select time end");
          return;
        }
      } else {
        if (positionData['numberOfHours'].toString().isEmpty) {
          CustomWidgets.errorSnackBar(content: "Please enter number of hours");
          return;
        }
      }

      // if (positionData["quantity"].toString().isEmpty) {
      //   CustomWidgets.errorSnackBar(content: "Please enter quantity");
      //   return;
      // }
      if (positionData["isTBD"].value == true) {
      } else {
        try {
          timeIn = positionData['timeIn'].value == null ||
                  positionData['timeIn'].value.toString().isEmpty
              ? "TBD"
              : CustomWidgets.convertToUtc(
                  positionData['timeIn'].value.toString().contains("T")
                      ? CustomWidgets.utcToTimezone(
                          positionData['timeIn'].value,
                          widget.eventTimeZone ?? "")
                      : positionData['timeIn'].value,
                  DateTime.parse(startDate),
                  widget.eventTimeZone ?? "");

          timeOut = positionData['timeOut'].value == null ||
                  positionData['timeOut'].value.toString().isEmpty
              ? "TBD"
              : CustomWidgets.convertToUtc(
                  positionData['timeOut'].value.toString().contains("T")
                      ? CustomWidgets.utcToTimezone(
                          positionData['timeOut'].value,
                          widget.eventTimeZone ?? "")
                      : positionData['timeOut'].value,
                  DateTime.parse(startDate),
                  widget.eventTimeZone ?? "");
        } catch (e) {
          CustomWidgets.errorSnackBar(
              content: "Error converting time, please try again.");
          return;
        }
      }

      // for (var item in widget.listOfPositions) {
      // ids.add({"id": item.sId, "sessionId": sid});
      positionIds.add(positionData['sId']);
      // }
      // String? sessionId;
      // for (var data in widget.listOfPositions) {
      // for (var session in buildYourEventController.sessionsList) {
      //   for (var position in session.position ?? []) {
      //     if (position.positionData?.any((p) => p.sId == positionData['sId']) ??
      //         false) {
      //       sessionId = session.sId;
      //       break;
      //     }
      //   }
      //   if (sessionId != null) break;
      // }
      String? sessionId = buildYourEventController.sessionsList
          .firstWhere(
            (session) =>
                session.position?.any(
                  (position) =>
                      position.positionData.any(
                        (p) => p.sId == positionData['sId'],
                      ) ??
                      false,
                ) ??
                false,
            orElse: () =>
                SessionInfoModel(), // Returns null if no match is found
          )
          .sId;

      // }

      positions.add(({
        "sessionId": sessionId,
        "id": positionData["sId"] ?? "",
        "positionName": positionData["position"] ?? "",
        "startDate": startDate,
        "numberOfHours": positionData["isTBD"].value == true
            ? positionData['numberOfHours']
            : "",
        "timeIn": positionData["isTBD"].value == true ? "TBD" : timeIn,
        "timeOut": positionData["isTBD"].value == true ? "TBD" : timeOut,
        "quantity": positionData["quantity"],
        "complexity":
            buildYourEventController.complexityEdit.value.toLowerCase(),
        "selectOption": positionData['mealOption'].value == -1
            ? "NA"
            : positionData['mealOption'].value == 0
                ? "meal provided"
                : "1 hour walk away",
        "overNightShift": positionData['isOvernight'].value,
        "additionalComments": positionData['comments'],
        "attire": positionData['attire'].value.toString().contains("-")
            ? ""
            : positionData['attire'].value
      }));
    }

    var map = {
      "positions": positions,
    };

    String url =
        "${ApiUrls.updateMulSessionMulPositions}?eventId=${widget.eventId}";

    CustomWidgets.showLoader();
    await DioClient().put(url, map).then((value) async {
      Get.back();
      if (value != null) {
        Navigator.of(Get.context!).pop();
        UserModel userModel = Get.find<Storage>().restoreUserData();

        await DioClient().put(
          "${ApiUrls.addEditLog}/${widget.eventId}",
          {
            "actionById": userModel.id,
            "description": "$positionNames position(s)  are  edited.",
            "extraValues": {"editingMultiplePositions": true},
            "positionIds": positionIds,
            "previousValues": {},
            "updatedValues": {}
          },
        );
        CustomWidgets.successSnackBar(content: "Position(s) updated");

        // Ensure modal closes after showing success message
        await Future.delayed(const Duration(milliseconds: 500));

        widget.isFromSavedDraft == true
            ? await buildYourEventController.hitGetSessionsApi(
                hideLoader: true, eventsId: widget.eventId)
            : WidgetsBinding.instance.addPostFrameCallback((_) {
                buildYourEventController.hitGetSessionsApi();
                Get.back();
              });

        if (buildYourEventController.isAllPositionEnable.value == true ||
            buildYourEventController.positionsSelectionCreatEvent.isNotEmpty) {
          buildYourEventController.isAllPositionEnable(false);
        }

        updatePositionDataList(value.data["updatedPositions"]);

        buildYourEventController.positionsSelection.clear();
        buildYourEventController.isAllPositionEnable(false);
        buildYourEventController.isAllSessionEnable(false);
        buildYourEventController.isOverNightShift(false);
        buildYourEventController.positionsSelectionCreatEvent.clear();
        buildYourEventController.complexityEdit.value = "None";
        buildYourEventController.attireEdit.value = "";
        buildYourEventController.radioOptionEdit.value = (-1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        _showManagePositionsDialog(context);
      },
      child: Image(
        image: const AssetImage("assets/images/ic_edit_admin.png"),
        height: 4.0.h,
      ),
    );
  }
}
