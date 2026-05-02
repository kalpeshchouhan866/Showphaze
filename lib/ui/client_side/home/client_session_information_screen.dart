import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:get/get.dart';
import 'package:interval_time_picker/interval_time_picker.dart';
import 'package:interval_time_picker/models/visible_step.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
// import 'package:showphaze/network/model/get_specific_position.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/network/model/opportunity_conflict_model.dart';
import 'package:showphaze/network/model/position_info_model.dart';
import 'package:showphaze/network/model/positions_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/create_event/multiple_positions_update.dart';
import 'package:showphaze/ui/admin/create_event/widget/build_additional_field_widget.dart';
import 'package:showphaze/ui/admin/home/controller/update_position_dialog.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/admin/widget/over_night_icon.dart';
import 'package:showphaze/ui/client_side/home/client_travel_day_screen.dart';
import 'package:showphaze/ui/client_side/home/controller/client_config_controller.dart';
import 'package:showphaze/ui/client_side/home/controller/submitted_event_controller.dart';
import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_time_picker.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_calendar_dropdown.dart';
import 'package:showphaze/widgets/custom_model_dropdown.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../../../widgets/custom_dropdown.dart';
import '../../../../widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_background_container.dart';

import '../../../routes/Routes.dart';
import '../../../services/js_calculator_service.dart';
import '../../admin/home/approved_events/controller/admin_approved_event_controller.dart';
import '../../admin/home/approved_events/controller/travel_day_controller.dart';
import '../../admin/home/approved_events/helpers/position_header_helper.dart';
import '../../admin/home/approved_events/helpers/position_widget_helper.dart';
import '../../admin/home/approved_events/helpers/session_info_widget_helper.dart';
import '../../admin/home/approved_events/widgets/admin_terms_popup_widget.dart';
import '../../admin/home/approved_events/widgets/client_terms_popup_widget.dart';
import '../../admin/home/helper/get_terms_short_string_client.dart';
import 'controller/client_estimate_controller.dart';

class ClientSessionInfoScreen extends StatefulWidget {
  const ClientSessionInfoScreen({super.key});

  @override
  State<ClientSessionInfoScreen> createState() =>
      _ClientSessionInfoScreenState();
}

class _ClientSessionInfoScreenState extends State<ClientSessionInfoScreen> {
  Map<DateTime, bool> dateExpansionStates = {};
  final submittedEventsController = Get.put(SubmittedEventsController());
  int? number;

  final buildYourEventController = Get.put(BuildYourEventController());
  final clientConfigController = Get.put(ClientConfigController());
  final clientEstimateController = Get.put(ClientEstimateController());

  final onboardingController = Get.put(OnboardingController());

  /// Position TextController
  final positionStartDateController = TextEditingController();
  final timeInController = TextEditingController();
  final timeEndController = TextEditingController();
  final numberOfHoursController = TextEditingController();

  final quantityController = TextEditingController();
  final attireController = TextEditingController();
  final additionalCommentController = TextEditingController();

  /// Position EditTextController
  final positionStartDateEditController = TextEditingController();
  final timeInEditController = TextEditingController();
  final timeEndEditController = TextEditingController();
  final quantityEditController = TextEditingController();
  final attireEditController = TextEditingController();
  final additionalEditCommentController = TextEditingController();

  String? startDate;
  String? endDates;
  String? sessionId;
  bool? isFromAllSession;
  String? eventId;
  dynamic selectedPositions = <dynamic>[].obs;

  //_buildField
  final RxList<Map<String, dynamic>> _fieldsList = <Map<String, dynamic>>[].obs;
  //_ManagePositionInDepth
  final RxList<Map<String, dynamic>> _positionsList =
      <Map<String, dynamic>>[].obs;
  //addition entries
  final RxList<Map<String, dynamic>> _additionalEntriesList =
      <Map<String, dynamic>>[].obs;
  List<FocusNode> numberOfHoursFocusNodes = [];
  List<FocusNode> commentsFocusNodes = [];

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

  @override
  void initState() {
    isFromAllSession = Get.arguments['isFromAllSession'];
    eventId = Get.arguments['eventId'];
    number = Get.arguments['number'];
    final arguments = Get.arguments;
    number = arguments['number'] as int?;
    if (number == 3 || number == 0 || number == 4) {
      // Use ever to keep it synced
      ever(submittedEventsController.newRequestPositionDetailsList, (_) {
        selectedPositions.value =
            submittedEventsController.newRequestPositionDetailsList;
      });
    }
    if (isFromAllSession == true) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        submittedEventsController
            .hitGetAllSessionPositions(submittedEventsController.eventId.value);
      });
    } else {
      log('Number: $number');
      // Retrieve and parse arguments
      startDate = arguments['startDate'] as String?;
      endDates = arguments['endDate'] as String?;
      sessionId = arguments['sessionId'] as String?;

      submittedEventsController.hitGetSpecificEventApi();
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        submittedEventsController
            .hitGetSessionPositions(submittedEventsController.sessionId.value);
      });
    }
    super.initState();

    onboardingController.hitGetPositionsApi();

    // _addNewField();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _clearAllDates();
      _clearFields();
    });
    quantityController.clear();
    numberOfHoursController.clear();
    overnight = false;
    buildYourEventController.isPickTimeEnable(true);
    buildYourEventController.isTBDEnable(false);
    timeInController.clear();
    timeEndController.clear();
    buildYourEventController.isAllPositionEnable.value = false;
  }

  @override
  void dispose() {
    buildYourEventController.isAllPositionEnable(false);
    for (final node in numberOfHoursFocusNodes) {
      node.dispose();
    }
    for (final node in commentsFocusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  bool overnight = false;

// Add this method to check if all session dates are selected
  bool _areAllSessionDatesSelected() {
    // session start date
    DateTime sessionStart = DateTime.parse(startDate ?? "");
    // session end date
    DateTime sessionEnd = DateTime.parse(endDates ?? "");

    final selectedDates = buildYourEventController.selectedDates;
    // Generate all dates in the session range
    final sessionDates = <DateTime>[];
    DateTime currentDate = sessionStart;
    while (currentDate.isBefore(sessionEnd) ||
        currentDate.isAtSameMomentAs(sessionEnd)) {
      sessionDates.add(currentDate);
      currentDate = currentDate.add(const Duration(days: 1));
    }

    // Check if every session date exists in selectedDates
    return sessionDates.every((sessionDate) => selectedDates.any(
        (selectedDate) =>
            selectedDate.year == sessionDate.year &&
            selectedDate.month == sessionDate.month &&
            selectedDate.day == sessionDate.day));
  }

  void _handleCalendarDates(List<DateTime> dates) {
    final newDates = dates.toSet().toList();

    // Remove fields that are no longer selected
    _fieldsList.removeWhere((field) => !newDates.contains(field['date']));

    // Add new fields for selected dates
    for (DateTime date in newDates) {
      if (!_fieldsList.any((field) => field['date'] == date)) {
        _addNewField(date: date);
      }
    }
    // Update the checkbox state based on selection
    if (isFromAllSession != true) {
      buildYourEventController.addAllDatesofSession.value =
          _areAllSessionDatesSelected();
    }

    buildYourEventController.selectedDates.refresh();

    setState(() {});
  }

  void _selectAllDatesInSession(
      DateTime sessionStartDate, DateTime sessionEndDate) {
    // Clear existing selected dates
    buildYourEventController.selectedDates.clear();

    // Add all dates in the session range to selectedDates
    DateTime currentDate = sessionStartDate;
    while (currentDate.isBefore(sessionEndDate) ||
        currentDate.isAtSameMomentAs(sessionEndDate)) {
      buildYourEventController.selectedDates.add(currentDate);
      currentDate = currentDate.add(const Duration(days: 1));
    }
    _handleCalendarDates(buildYourEventController.selectedDates);

    // Trigger UI update
    buildYourEventController.selectedDates.refresh();
  }

  void _clearAllDates() {
    // Clear all selected dates
    buildYourEventController.selectedDates.clear();
    _handleCalendarDates(buildYourEventController.selectedDates);
    // Trigger UI update
    buildYourEventController.selectedDates.refresh();
  }

  @override
  Widget build(BuildContext context) {
    SessionData sessionData = SessionData();
    if (isFromAllSession != true) {
      sessionData = submittedEventsController
              .newRequestDetailModel.value.sessionData
              ?.firstWhere((element) => element.sId == sessionId,
                  orElse: () => SessionData()) ??
          SessionData();
    }
    final latestConfigEstimate =
        clientConfigController.getSubmittedLatestConfigEstimate;
    final estimate = (latestConfigEstimate.isNotEmpty &&
            clientEstimateController.selectedConfigIndex.value <=
                latestConfigEstimate.length)
        ? latestConfigEstimate[
                clientEstimateController.selectedConfigIndex.value]
            .estimate
        : null;
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: CustomBackgroundContainer(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: Column(
            children: [
              CommonToolBar(),
              SizedBox(
                height: 2.h,
              ),
              Obx(
                () => SessionInfoWidgetHelper.buildCompleteSessionInfo(
                    eventName: submittedEventsController.eventName.value ?? "",
                    sessionName: sessionData.sessionName ?? "",
                    positionsCount: sessionData.positionsCount ?? 0,
                    shiftCount: sessionData.shiftCount ?? 0,
                    startDate: startDate ?? "",
                    endDate: endDates ?? "",
                    eventVenue:
                        submittedEventsController.eventVenue.value ?? "",
                    venueCity: submittedEventsController.venueCity.value ?? "",
                    venueState:
                        submittedEventsController.venueState.value ?? ""),
                // Column(
                //       mainAxisAlignment: MainAxisAlignment.center,
                //       children: [
                //         CustomText(
                //           text: _truncateText(
                //               submittedEventsController.eventName.value, 40),
                //           textColor: whiteColor,
                //           overflow: TextOverflow.ellipsis,
                //           textSize: isTab() ? 5.sp : 12.sp,
                //         ),
                //         SizedBox(width: 2.w),
                //         CustomText(
                //           text:
                //               "(${_truncateText(submittedEventsController.sessionName.value, 40)})",
                //           fontWeight: FontWeight.w300,
                //           textColor: greenColor,
                //           textAlign: TextAlign.center,
                //           // overflow: TextOverflow.ellipsis,
                //           textSize: isTab() ? 5.sp : 10.sp,
                //         ),
                //       ],
                //     )
              ),
              SizedBox(
                height: 1.h,
              ),
              // (number != 2 && number != 3 && number != 4)
              //     ? Row(
              //         mainAxisAlignment: MainAxisAlignment.center,
              //         children: [
              //           CustomText(
              //             text: "Session Estimate: ",
              //             textColor: whiteColor,
              //             textSize: isTab() ? 5.sp : 12.sp,
              //           ),
              //           Obx(() {
              //             if (isFromAllSession == true) {
              //               double totalEstimate = submittedEventsController
              //                   .newRequestPositionDetailsList
              //                   .map((position) {
              //                 // double timeDiff =
              //                 //     e.timeIn != null && e.timeOut != null
              //                 //         ? calculateTimeDiff(
              //                 //             e.timeIn ?? "", e.timeOut ?? "")
              //                 //         : 0;

              //                 String timeIn = "";
              //                 String timeOut = "";
              //                 if (position.timeIn != null &&
              //                     position.timeOut != null) {
              //                   timeIn = CustomWidgets.utcToTimezoneDateAndTime(
              //                       position.timeIn!,
              //                       submittedEventsController
              //                               .newRequestDetailModel
              //                               .value
              //                               .eventData!
              //                               .eventTimeZone ??
              //                           "");

              //                   timeOut =
              //                       CustomWidgets.utcToTimezoneDateAndTime(
              //                           position.timeOut!,
              //                           submittedEventsController
              //                                   .newRequestDetailModel
              //                                   .value
              //                                   .eventData!
              //                                   .eventTimeZone ??
              //                               "");
              //                 }
              //                 final timeDiffData = (position.timeIn != null &&
              //                         position.timeOut != null)
              //                     ? calculateTimeDiff(
              //                         timeIn ?? "",
              //                         timeOut ?? "",
              //                         position.selectOption ?? "",
              //                         terms: submittedEventsController
              //                             .newRequestDetailModel
              //                             .value
              //                             .eventData
              //                             ?.terms,
              //                       )
              //                     : {};
              //                 double timeDiff;

              //                 if (position.timeIn == "TBD" &&
              //                     position.timeOut == "TBD") {
              //                   timeDiff = position.numberOfHours!.toDouble();
              //                 } else {
              //                   timeDiff = timeDiffData['timeDiff'];
              //                 }
              //                 bool afterFullTime =
              //                     timeDiffData['afterFullTime'];
              //                 double overT = timeDiffData['overtime'];
              //                 double overF = timeDiffData['overtimeHalfDay'];

              //                 double estimate = calcEstimate(
              //                   submittedEventsController.newRequestDetailModel
              //                       .value.eventData!.terms!,
              //                   position.estimateAppliedRate != null &&
              //                           position.estimateAppliedRate != 0
              //                       ? position.estimateAppliedRate
              //                       : 0,
              //                   timeDiff,
              //                   afterFullTime: afterFullTime,
              //                   overT: overT,
              //                   overtimeForHalfDay: overF,
              //                   position: position,
              //                 );
              //                 return estimate;
              //               }).fold(
              //                       0,
              //                       (previousValue, element) =>
              //                           previousValue + element);
              //               return CustomText(
              //                 text: "\$${totalEstimate.toStringAsFixed(2)}",
              //                 textColor: whiteColor,
              //                 textSize: isTab() ? 5.sp : 12.sp,
              //               );
              //             } else {
              //               dynamic model;
              //               if ((number == 0 || number == 3)) {
              //                 model = selectedPositions;
              //               } else {
              //                 model =
              //                     submittedEventsController.specificPosition;
              //               }
              //               double totalEstimate = model.map((position) {
              //                 // double timeDiff =
              //                 //     e.timeIn != null && e.timeOut != null
              //                 //         ? calculateTimeDiff(
              //                 //             e.timeIn ?? "", e.timeOut ?? "")
              //                 //         : 0;

              //                 String timeIn = "";
              //                 String timeOut = "";
              //                 if (position.timeIn != null &&
              //                     position.timeOut != null) {
              //                   timeIn = CustomWidgets.utcToTimezoneDateAndTime(
              //                       position.timeIn!,
              //                       submittedEventsController
              //                               .newRequestDetailModel
              //                               .value
              //                               .eventData!
              //                               .eventTimeZone ??
              //                           "");

              //                   timeOut =
              //                       CustomWidgets.utcToTimezoneDateAndTime(
              //                           position.timeOut!,
              //                           submittedEventsController
              //                                   .newRequestDetailModel
              //                                   .value
              //                                   .eventData!
              //                                   .eventTimeZone ??
              //                               "");
              //                 }
              //                 final timeDiffData = (position.timeIn != null &&
              //                         position.timeOut != null)
              //                     ? calculateTimeDiff(
              //                         timeIn ?? "",
              //                         timeOut ?? "",
              //                         position.selectOption ?? "",
              //                         terms: submittedEventsController
              //                             .newRequestDetailModel
              //                             .value
              //                             .eventData
              //                             ?.terms,
              //                       )
              //                     : {};
              //                 double timeDiff;

              //                 if (position.timeIn == "TBD" &&
              //                     position.timeOut == "TBD") {
              //                   timeDiff = position.numberOfHours!.toDouble();
              //                 } else {
              //                   timeDiff = timeDiffData['timeDiff'];
              //                 }
              //                 bool afterFullTime =
              //                     timeDiffData['afterFullTime'];
              //                 double overT = timeDiffData['overtime'];
              //                 double overF = timeDiffData['overtimeHalfDay'];

              //                 double estimate = calcEstimate(
              //                     submittedEventsController
              //                         .newRequestDetailModel
              //                         .value
              //                         .eventData!
              //                         .terms!,
              //                     position.estimateAppliedRate != null &&
              //                             position.estimateAppliedRate != 0
              //                         ? position.estimateAppliedRate
              //                         : 0,
              //                     timeDiff,
              //                     afterFullTime: afterFullTime,
              //                     overT: overT,
              //                     overtimeForHalfDay: overF,
              //                     position: position);
              //                 return estimate;
              //               }).fold(
              //                   0,
              //                   (previousValue, element) =>
              //                       previousValue + element);

              //               return CustomText(
              //                 text: "\$${totalEstimate.toStringAsFixed(2)}",
              //                 textColor: whiteColor,
              //                 textSize: isTab() ? 5.sp : 12.sp,
              //               );
              //             }
              //           })
              //         ],
              //       )
              //     : const SizedBox.shrink(),
              (submittedEventsController.specificPosition.isNotEmpty ||
                      number == 2)
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (number == 2)
                          InkWell(
                            onTap: () {
                              setState(() {
                                // buildYourEventController.isAllPositionEnable.value =
                                //     !buildYourEventController
                                //         .isAllPositionEnable.value;
                                bool newValue = !buildYourEventController
                                    .isAllPositionEnable.value;
                                buildYourEventController
                                    .isAllPositionEnable.value = newValue;

                                // Update all positions
                                if (newValue) {
                                  buildYourEventController.positionsSelection
                                      .addAll(submittedEventsController
                                          .newRequestPositionDetailsList
                                          .where((e) =>
                                              !buildYourEventController
                                                  .positionsSelection
                                                  .contains(e)));
                                } else {
                                  buildYourEventController.positionsSelection
                                      .clear();
                                }
                              });
                            },
                            child: Center(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // sortedPositionsDetailsList
                                  //             .where((e) => buildYourEventController
                                  //                 .positionsSelection
                                  //                 .contains(e))
                                  //             .isNotEmpty
                                  Obx(
                                    () => (buildYourEventController
                                            .isAllPositionEnable.value)
                                        ? Image(
                                            image: const AssetImage(
                                                "assets/images/ic_pink_check_box.png"),
                                            height: 3.0.h,
                                          )
                                        : Container(
                                            height: 2.5.h,
                                            width: 2.5.h,
                                            decoration: BoxDecoration(
                                                border: Border.all(
                                                    color: pinkColor),
                                                borderRadius:
                                                    BorderRadius.circular(4)),
                                          ),
                                  ),

                                  SizedBox(
                                    width: 2.w,
                                  ),
                                  // CustomText(
                                  //   text: "Positions",
                                  //   textColor: whiteColor,
                                  //   textSize: 12,
                                  //   fontWeight: FontWeight.w300,
                                  // ),
                                ],
                              ),
                            ),
                          ),
                        const CustomText(
                          text: "Positions",
                          textColor: whiteColor,
                          textSize: 15,
                        ),
                        const Spacer(),
                        if (number == 2)
                          Obx(() => (buildYourEventController
                                      .isAllPositionEnable.value ||
                                  submittedEventsController
                                      .newRequestPositionDetailsList
                                      .where((e) => buildYourEventController
                                          .positionsSelection
                                          .contains(e))
                                      .isNotEmpty)
                              ? Row(
                                  children: [
                                    SizedBox(
                                      width: 3.w,
                                    ),
                                    // InkWell(
                                    //   onTap: () {
                                    //     buildYourEventController
                                    //         .radioOptionEdit(-1);
                                    //     isOverNightShift.value = false;
                                    //     buildYourEventController
                                    //         .attireEdit.value = "";
                                    //     _showEditMultiplePositionDialog(
                                    //         buildYourEventController
                                    //                 .positionsSelection
                                    //             as List<PositionsDetails>);
                                    //   },
                                    //   child: Image(
                                    //     image: const AssetImage(
                                    //         "assets/images/ic_edit_admin.png"),
                                    //     height: 5.h,
                                    //   ),
                                    // ),
                                    AdminManagePositions(
                                        listOfPositions:
                                            buildYourEventController
                                                    .positionsSelection
                                                as List<dynamic>,
                                        listOfSessions: [sessionData],
                                        // onTap: () {},
                                        isFromNewReuest: false,
                                        isFromEstimate: false,
                                        isFromEvents: false,
                                        isFromClient: true,
                                        eventId: eventId,
                                        eventStartDate:
                                            submittedEventsController
                                                    .newRequestDetailModel
                                                    .value
                                                    .eventData
                                                    ?.eventStart ??
                                                "",
                                        eventEndDate: submittedEventsController
                                                .newRequestDetailModel
                                                .value
                                                .eventData
                                                ?.eventEnd ??
                                            "",
                                        eventTimeZone: submittedEventsController
                                                .newRequestDetailModel
                                                .value
                                                .eventData
                                                ?.eventTimeZone ??
                                            ""),
                                    SizedBox(
                                      width: 2.w,
                                    ),
                                    InkWell(
                                      onTap: () async {
                                        CustomAlertDialog
                                            .showDelayedDeleteDialog(
                                                onTap: () {
                                                  hitDeletePositionApi(
                                                      buildYourEventController
                                                          .positionsSelection);
                                                },
                                                title: "Warning",
                                                subTitle:
                                                    "Are you sure, you want to delete these selected positions?");
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(5),
                                            color: whiteColor),
                                        child: Image(
                                          image: const AssetImage(
                                            "assets/images/ic_delete_admin.png",
                                          ),
                                          height: 4.0.h,
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : const SizedBox.shrink()),
                        SizedBox(
                          width: 2.w,
                        ),
                        (number == 3 || number == 4 || number == 0)
                            ? const SizedBox()
                            : InkWell(
                                onTap: () {
                                  _addPositionDialog(startDate, endDates);
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 3),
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
                                    child: Center(
                                      child: CustomText(
                                        text: "Add New",
                                        textColor: whiteColor,
                                        textSize: 12,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                      ],
                    )
                  : const SizedBox.shrink(),
              SizedBox(
                height: 1.h,
              ),
              Expanded(
                child: Obx(() {
                  // Group positions by date
                  Map<DateTime, List<dynamic>> groupedPositions = {};

                  List<dynamic> allPositions = number == 3 || number == 4
                      ? selectedPositions
                          .where((pos) => pos.isBackupPosition != true)
                          .toList()
                      : number == 0
                          ? (estimate?.sessions
                                  ?.where((s) =>
                                      s.id ==
                                      submittedEventsController.sessionId.value)
                                  .firstOrNull
                                  ?.positions
                                  ?.where((pos) => pos.isBackupPosition != true)
                                  .toList() ??
                              <dynamic>[])
                          : submittedEventsController
                              .newRequestPositionDetailsList
                              .where((pos) => pos.isBackupPosition != true)
                              .toList();

                  for (var position in allPositions) {
                    DateTime date = DateTime.parse(position.startDate!);
                    if (!groupedPositions.containsKey(date)) {
                      groupedPositions[date] = [];
                    }
                    groupedPositions[date]!.add(position);
                  }

                  groupedPositions.forEach((date, positions) {
                    positions.sort((a, b) {
                      int nameComp = (a.positionName ?? '')
                          .compareTo(b.positionName ?? '');
                      if (nameComp != 0) return nameComp;

                      return (a.positionOrder ?? 0)
                          .compareTo(b.positionOrder ?? 0);
                    });
                  });

                  List<DateTime> sortedDates = groupedPositions.keys.toList()
                    ..sort();

                  return ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: sortedDates.length,
                    itemBuilder: (context, dateIndex) {
                      DateTime date = sortedDates[dateIndex];
                      List<dynamic> positionsForDate = groupedPositions[date]!;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          PositionHeaderHelper.buildDateExpansionHeader(
                            date: date.toString(),
                            isExpanded: dateExpansionStates[date] ?? true,
                            onTap: () {
                              setState(() {
                                dateExpansionStates[date] =
                                    !(dateExpansionStates[date] ?? true);
                              });
                            },
                          ),
                          SizedBox(height: 1.5.h),
                          if (dateExpansionStates[date] ?? true)
                            ListView.builder(
                              physics: const NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              itemCount: positionsForDate.length,
                              itemBuilder: (context, index) {
                                dynamic model = positionsForDate[index];

                                PositionsDetails allSession =
                                    PositionsDetails();
                                final List<PositionsDetails> estimatePosition =
                                    estimate
                                                ?.sessions
                                                ?.where((s) =>
                                                    s.id ==
                                                    submittedEventsController
                                                        .sessionId.value)
                                                .firstOrNull
                                                ?.positions
                                            as List<PositionsDetails>? ??
                                        [];

                                bool isSelected = false;
                                String info = "";

                                if (number == 3 || number == 4) {
                                  if (model.selectOption
                                      .toString()
                                      .toLowerCase()
                                      .contains("NA")) {
                                    info = model.selectOption;
                                  } else if (model.selectOption
                                      .toString()
                                      .toLowerCase()
                                      .contains("1 hour walk away")) {
                                    info = "WA";
                                  } else {
                                    info = "MP";
                                  }
                                } else if (number == 0) {
                                  if (model.selectOption
                                      .toString()
                                      .toLowerCase()
                                      .contains("NA")) {
                                    info = model.selectOption;
                                  } else if (model.selectOption
                                      .toString()
                                      .toLowerCase()
                                      .contains("1 hour walk away")) {
                                    info = "WA";
                                  } else {
                                    info = "MP";
                                  }
                                } else {
                                  allSession = model;
                                  isSelected = buildYourEventController
                                      .positionsSelection
                                      .contains(model);
                                }

                                double regularEstimate = 0;
                                double overtimeEstimate = 0;
                                double doubleTimeEstimate = 0;

                                dynamic appliedRate = model
                                                .estimateAppliedRate !=
                                            0 &&
                                        model.estimateAppliedRate != 0.0 &&
                                        model.estimateAppliedRate != null
                                    ? model.estimateAppliedRate
                                    : (model.positionData is Map
                                        ? model.positionData['defaultRate'] ?? 0
                                        : model.positionData?.defaultRate ?? 0);

                                String timeIn = "";
                                String timeOut = "";
                                if (model.timeIn != null &&
                                    model.timeOut != null) {
                                  timeIn = model.timeIn!;
                                  timeOut = model.timeOut!;
                                }

                                double hoursDifferenceBreak1 = 0.0;
                                DateTime? break1 =
                                    DateTime.tryParse(model.firstBreak ?? "");

                                DateTime? break1In = DateTime.tryParse(
                                    model.afterFirstBreakIn ?? "");
                                if (break1 != null && break1In != null) {
                                  int differencebreak1 = break1In
                                      .difference(break1)
                                      .inMilliseconds;
                                  int absoluteDifference1 =
                                      differencebreak1.abs();
                                  if (model.selectOption != "meal provided" &&
                                      model.selectOption != "NA") {
                                    hoursDifferenceBreak1 =
                                        absoluteDifference1 / (1000 * 60 * 60);
                                  }
                                }

                                if (model.timeIn == "TBD" ||
                                    model.timeOut == "TBD") {
                                  if (model.numberOfHours! > 5) {
                                    if (model.selectOption != "meal provided" &&
                                        model.selectOption != "NA") {
                                      hoursDifferenceBreak1 = 1;
                                    }
                                  }
                                }

                                bool isFullDay =
                                    model.positionData.isFullDay ?? false;
                                bool isHalfDay = (model.isHalfdayHours?.value ??
                                        false)
                                    ? (model.positionTerms?.clientHalfDayInc ??
                                        submittedEventsController
                                            .newRequestDetailModel
                                            .value
                                            .eventData
                                            ?.terms
                                            ?.clientHalfDayInc ??
                                        false)
                                    : false;
                                bool isHourlyRate =
                                    model.positionTerms?.clientHourlyRate ??
                                        submittedEventsController
                                            .newRequestDetailModel
                                            .value
                                            .eventData
                                            ?.terms
                                            ?.clientHourlyRate ??
                                        false;

                                Map<String, double> estimates = JsCalculatorService
                                    .instance
                                    .calcFullAndOtEstimateJs(
                                        halfDayHours: (isFullDay &&
                                                !isHourlyRate &&
                                                !isHalfDay)
                                            ? 0
                                            : (model.positionTerms?.termsForClient ??
                                                    false)
                                                ? model
                                                    .positionTerms?.halfDayHours
                                                : submittedEventsController
                                                    .newRequestDetailModel
                                                    .value
                                                    .eventData
                                                    ?.terms
                                                    ?.halfDayHours,
                                        halfDayHoursData: (model.positionTerms?.termsForClient ?? false)
                                            ? model.positionTerms?.halfDayHours
                                            : submittedEventsController
                                                .newRequestDetailModel
                                                .value
                                                .eventData
                                                ?.terms
                                                ?.halfDayHours,
                                        fullDayHours: (model.positionTerms?.termsForClient ?? false)
                                            ? model.positionTerms?.fullDayHours
                                            : submittedEventsController
                                                .newRequestDetailModel
                                                .value
                                                .eventData
                                                ?.terms
                                                ?.fullDayHours,
                                        overTimeHours: (model.positionTerms?.termsForClient ?? false)
                                            ? model.positionTerms?.overTimeHours
                                            : submittedEventsController.newRequestDetailModel.value.eventData?.terms?.overTimeHours,
                                        appliedRate: appliedRate.toDouble(),
                                        travelDays: model.traveldayDetails,
                                        isClient: true,
                                        timeIn: timeIn,
                                        timeOut: timeOut,
                                        eventTimezone: submittedEventsController.newRequestDetailModel.value.eventData?.eventTimeZone,
                                        numberOfHours: model.numberOfHours?.toDouble(),
                                        isHalfDay: isHalfDay,
                                        isHourlyRate: isHourlyRate,
                                        firstBreak: hoursDifferenceBreak1.toInt());

                                double fullTimeEstimate =
                                    estimates["fullTimeEstimate"] ?? 0;
                                double overTimeEstimate =
                                    estimates["overTimeEstimate"] ?? 0;
                                double travelCharges =
                                    estimates["travelAmount"] ?? 0;
                                double totalEstimate =
                                    estimates["totalEstimate"] ?? 0;
                                regularEstimate += fullTimeEstimate;
                                overtimeEstimate += overTimeEstimate;
                                doubleTimeEstimate +=
                                    estimates["doubleTimeEstimate"] ?? 0;

                                String termsString = GetTermsShortStringClient()
                                    .getShortTermsStringClient(model,
                                        eventTerms: submittedEventsController
                                                .newRequestDetailModel
                                                .value
                                                .eventData
                                                ?.terms ??
                                            Terms(),
                                        disableContractor: true,
                                        eventTimeZone: submittedEventsController
                                                .newRequestDetailModel
                                                .value
                                                .eventData
                                                ?.eventTimeZone ??
                                            "UTC");

                                return Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(10),
                                  margin: const EdgeInsets.only(bottom: 8),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: whiteColor),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: Column(
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          if (number == 2)
                                            Obx(
                                              () => Padding(
                                                padding: const EdgeInsets.only(
                                                    top: 30),
                                                child: InkWell(
                                                  onTap: () {
                                                    if (buildYourEventController
                                                        .positionsSelection
                                                        .contains(model)) {
                                                      buildYourEventController
                                                          .positionsSelection
                                                          .remove(model);
                                                    } else {
                                                      buildYourEventController
                                                          .positionsSelection
                                                          .add(model);
                                                    }
                                                    buildYourEventController
                                                        .isAllPositionEnable(
                                                            buildYourEventController
                                                                    .positionsSelection
                                                                    .length ==
                                                                submittedEventsController
                                                                    .newRequestPositionDetailsList
                                                                    .length);
                                                  },
                                                  child: Row(
                                                    children: [
                                                      buildYourEventController
                                                              .positionsSelection
                                                              .contains(model)
                                                          ? Image(
                                                              image: const AssetImage(
                                                                  "assets/images/ic_pink_check_box.png"),
                                                              height: 3.h,
                                                            )
                                                          : Container(
                                                              height: 2.5.h,
                                                              width: 2.5.h,
                                                              decoration: BoxDecoration(
                                                                  border: Border
                                                                      .all(
                                                                          color:
                                                                              pinkColor),
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              4)),
                                                            ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          if (number == 2)
                                            SizedBox(
                                              width: 2.w,
                                            ),
                                          Expanded(
                                            flex: 4,
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Flexible(
                                                      child: CustomText(
                                                        text:
                                                            "${model?.positionName ?? ""}"
                                                            "${model?.positionOrder != null && model?.positionOrder != 0 ? " -${model?.positionOrder}" : ""}",
                                                        textColor: whiteColor,
                                                        textSize: 10,
                                                      ),
                                                    ),
                                                    if (model.traveldayDetails != null &&
                                                        model.traveldayDetails!
                                                                .travelDetails !=
                                                            null &&
                                                        model.traveldayDetails!
                                                            .travelDetails!
                                                            .any((e) =>
                                                                e.chargesAppliesTo
                                                                        ?.toLowerCase() ==
                                                                    'both' ||
                                                                e.chargesAppliesTo
                                                                        ?.toLowerCase() ==
                                                                    'customer'))
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .only(
                                                                right: 4,
                                                                bottom: 4),
                                                        child: InkWell(
                                                          onTap: () async {
                                                            showTravelDayViewDialog(
                                                              context: context,
                                                              isClient: true,
                                                              positionName: model
                                                                  .positionName,
                                                              eventId: eventId,
                                                              positionId:
                                                                  model.sId,
                                                              positionStartDate:
                                                                  DateTime.tryParse(
                                                                      model.startDate ??
                                                                          ''),
                                                              traveldayDetails: {
                                                                'travelDayType': model
                                                                    .traveldayDetails!
                                                                    .travelDayType,
                                                                'numberOfDays': model
                                                                    .traveldayDetails!
                                                                    .numberOfDays,
                                                                'note': model
                                                                    .traveldayDetails!
                                                                    .note,
                                                                'travelDetails': model
                                                                    .traveldayDetails!
                                                                    .travelDetails
                                                                    ?.map(
                                                                        (e) => {
                                                                              'date': e.date,
                                                                              'rate': e.rate,
                                                                              'customRateValue': e.customRateValue,
                                                                              'chargesAppliesTo': e.chargesAppliesTo,
                                                                              'customRateType': e.customRateType,
                                                                            })
                                                                    .toList(),
                                                              },
                                                            );
                                                          },
                                                          child: Image(
                                                              image: const AssetImage(
                                                                  "assets/images/calendar_aeroplane.png"),
                                                              height: 3.h,
                                                              color:
                                                                  whiteColor),
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                                PositionWidgetHelper
                                                    .buildPositionTimeRow(
                                                  positionsDetails: model,
                                                  eventData:
                                                      submittedEventsController
                                                              .newRequestDetailModel
                                                              .value
                                                              .eventData ??
                                                          EventData(),
                                                ),
                                                if (number != 2)
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    children: [
                                                      const CustomText(
                                                          text: 'Terms: ',
                                                          textColor: pinkColor,
                                                          textSize: 10),
                                                      InkWell(
                                                        onTapDown: (details) {
                                                          final estimate = clientConfigController
                                                                  .getSubmittedLatestConfigEstimate
                                                                  .isNotEmpty
                                                              ? clientConfigController
                                                                  .getSubmittedLatestConfigEstimate[
                                                                      clientEstimateController
                                                                          .selectedConfigIndex
                                                                          .value]
                                                                  .estimate
                                                              : null;

                                                          bool isPositionHourlyRate = model
                                                                  .positionTerms
                                                                  ?.clientHourlyRate ??
                                                              estimate?.terms
                                                                  ?.clientHourlyRate ??
                                                              false;
                                                          bool isPositionHalfDay = (model
                                                                      .isHalfdayHours
                                                                      ?.value ??
                                                                  false)
                                                              ? (model.positionTerms
                                                                      ?.clientHalfDayInc ??
                                                                  estimate
                                                                      ?.terms
                                                                      ?.clientHalfDayInc ??
                                                                  false)
                                                              : false;

                                                          bool
                                                              isGlobalHourlyRate =
                                                              estimate?.terms
                                                                      ?.clientHourlyRate ??
                                                                  false;
                                                          bool isGlobalHalfDay =
                                                              estimate?.terms
                                                                      ?.clientHalfDayInc ??
                                                                  false;

                                                          bool
                                                              showHourlyRateToggle =
                                                              isGlobalHourlyRate ||
                                                                  isPositionHourlyRate;
                                                          bool
                                                              showHalfDayToggle =
                                                              isGlobalHalfDay ||
                                                                  isPositionHalfDay;

                                                          bool
                                                              noTogglesAllowed =
                                                              !(showHourlyRateToggle ||
                                                                  showHalfDayToggle);

                                                          int? halfDayHours =
                                                              model
                                                                  .positionTerms
                                                                  ?.halfDayHours;
                                                          int? fullDayHours =
                                                              model
                                                                  .positionTerms
                                                                  ?.fullDayHours;
                                                          int? overTimeHours =
                                                              model
                                                                  .positionTerms
                                                                  ?.overTimeHours;
                                                          bool areDefaultValues = (halfDayHours ==
                                                                      5 ||
                                                                  halfDayHours ==
                                                                      null) &&
                                                              (fullDayHours ==
                                                                      10 ||
                                                                  fullDayHours ==
                                                                      null) &&
                                                              (overTimeHours ==
                                                                      2 ||
                                                                  overTimeHours ==
                                                                      null);
                                                          bool showTerms = model
                                                                  .positionTerms
                                                                  ?.termsForClient ??
                                                              false;

                                                          if (!noTogglesAllowed ||
                                                              (!areDefaultValues &&
                                                                  showTerms)) {
                                                            ClientTermsPopupWidget
                                                                .showSessionTermsDialog(
                                                                    model,
                                                                    eventId ??
                                                                        "",
                                                                    model
                                                                        .estimateAppliedRate,
                                                                    terms: submittedEventsController
                                                                        .newRequestDetailModel
                                                                        .value
                                                                        .eventData
                                                                        ?.terms,
                                                                    isReadOnly:
                                                                        true);
                                                          }
                                                        },
                                                        child: CustomText(
                                                          text: termsString,
                                                          textColor: whiteColor,
                                                          textSize: 10,
                                                          underline: true,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                SizedBox(
                                                  height: 0.5.h,
                                                ),
                                                if (number == 2 ||
                                                    number == 3 ||
                                                    number == 0)
                                                  Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      const CustomText(
                                                        text: "Breaks: " ?? "",
                                                        textColor: whiteColor,
                                                        textSize: 9,
                                                      ),
                                                      Column(
                                                        children: [
                                                          if ((model.timeIn ==
                                                                      "TBD" &&
                                                                  model.timeOut ==
                                                                      "TBD") &&
                                                              (model.numberOfHours
                                                                      ?.toInt())! >
                                                                  5 &&
                                                              model.selectOption
                                                                  .toString()
                                                                  .toLowerCase()
                                                                  .contains(
                                                                      "1 hour walk away"))
                                                            CustomText(
                                                              text:
                                                                  "1 Hour Break" ??
                                                                      "",
                                                              textColor:
                                                                  whiteColor,
                                                              textSize: isTab()
                                                                  ? 10
                                                                  : 9,
                                                            )
                                                          else
                                                            CustomText(
                                                              text:
                                                                  "${CustomWidgets.utcToTimezone(model.firstBreak ?? "", submittedEventsController.eventTimeZone.value ?? "UTC")} - ${CustomWidgets.utcToTimezone(model.afterFirstBreakIn ?? "", submittedEventsController.eventTimeZone.value ?? "UTC")}" ??
                                                                      "",
                                                              textColor:
                                                                  whiteColor,
                                                              textSize: isTab()
                                                                  ? 10
                                                                  : 8,
                                                            ),
                                                        ],
                                                      )
                                                    ],
                                                  ),
                                                if (number == 3 || number == 0)
                                                  Row(
                                                    children: [
                                                      CustomText(
                                                        text: "MP/WP: ",
                                                        textColor: whiteColor,
                                                        textSize:
                                                            isTab() ? 10 : 8,
                                                      ),
                                                      CustomText(
                                                        text: info ?? "",
                                                        textColor: whiteColor,
                                                        textSize:
                                                            isTab() ? 10 : 8,
                                                      ),
                                                    ],
                                                  ),
                                                if (number == 4)
                                                  CustomText(
                                                    text:
                                                        'Assigned Contractor: ${model.contractorName ?? ''}' ??
                                                            "N/A",
                                                    textColor: whiteColor,
                                                    textSize: 10,
                                                  ),
                                              ],
                                            ),
                                          ),
                                          Expanded(
                                            flex: 3,
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.end,
                                              children: [
                                                (number == 2 ||
                                                        number == 3 ||
                                                        number == 4)
                                                    ? Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .end,
                                                        children: [
                                                          if (number == 4)
                                                            Row(
                                                              children: [
                                                                CustomText(
                                                                  text:
                                                                      "Complexity: ",
                                                                  textColor:
                                                                      whiteColor
                                                                          .withAlpha(
                                                                              90),
                                                                  textSize:
                                                                      isTab()
                                                                          ? 10
                                                                          : 8,
                                                                ),
                                                                CustomText(
                                                                  text: model
                                                                          .complexity
                                                                          .toString()
                                                                          .capitalizeFirst ??
                                                                      "",
                                                                  textColor:
                                                                      whiteColor,
                                                                  textSize:
                                                                      isTab()
                                                                          ? 10
                                                                          : 8,
                                                                ),
                                                              ],
                                                            ),
                                                          if (number == 4)
                                                            Row(
                                                              children: [
                                                                CustomText(
                                                                  text:
                                                                      "Attire: ",
                                                                  textColor:
                                                                      whiteColor
                                                                          .withAlpha(
                                                                              90),
                                                                  textSize:
                                                                      isTab()
                                                                          ? 10
                                                                          : 8,
                                                                ),
                                                                CustomText(
                                                                  text: model
                                                                          .attire
                                                                          .toString()
                                                                          .capitalizeFirst ??
                                                                      "",
                                                                  textColor:
                                                                      whiteColor,
                                                                  textSize:
                                                                      isTab()
                                                                          ? 10
                                                                          : 8,
                                                                ),
                                                              ],
                                                            ),
                                                          if (number != 3)
                                                            Row(
                                                              children: [
                                                                CustomText(
                                                                  text:
                                                                      "MP/WA: ",
                                                                  textColor:
                                                                      whiteColor
                                                                          .withAlpha(
                                                                              90),
                                                                  textSize:
                                                                      isTab()
                                                                          ? 10
                                                                          : 8,
                                                                ),
                                                                CustomText(
                                                                  text: model.selectOption ==
                                                                          "meal provided"
                                                                      ? "MP"
                                                                      : model.selectOption ==
                                                                              "1 hour walk away"
                                                                          ? "WA"
                                                                          : "NA",
                                                                  textColor:
                                                                      whiteColor,
                                                                  textSize:
                                                                      isTab()
                                                                          ? 10
                                                                          : 8,
                                                                ),
                                                              ],
                                                            )
                                                          else if (number == 3)
                                                            Row(
                                                              children: [
                                                                CustomText(
                                                                  text:
                                                                      "Info: ",
                                                                  textColor:
                                                                      whiteColor
                                                                          .withAlpha(
                                                                              90),
                                                                  textSize:
                                                                      isTab()
                                                                          ? 10
                                                                          : 8,
                                                                ),
                                                                CustomText(
                                                                  text: info ??
                                                                      "",
                                                                  textColor:
                                                                      whiteColor,
                                                                  textSize:
                                                                      isTab()
                                                                          ? 10
                                                                          : 8,
                                                                ),
                                                              ],
                                                            ),
                                                          if (number != 4)
                                                            Row(
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .end,
                                                              children: [
                                                                CustomText(
                                                                  text:
                                                                      "Quantity: ",
                                                                  textColor:
                                                                      whiteColor
                                                                          .withAlpha(
                                                                              90),
                                                                  textSize:
                                                                      isTab()
                                                                          ? 10
                                                                          : 8,
                                                                ),
                                                                CustomText(
                                                                  text: model
                                                                      .quantity
                                                                      .toString(),
                                                                  textColor:
                                                                      whiteColor,
                                                                  textSize:
                                                                      isTab()
                                                                          ? 10
                                                                          : 8,
                                                                ),
                                                              ],
                                                            ),
                                                        ],
                                                      )
                                                    : Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .end,
                                                        children: [
                                                          Row(
                                                            children: [
                                                              CustomText(
                                                                text:
                                                                    "Complexity: ",
                                                                textColor:
                                                                    whiteColor
                                                                        .withAlpha(
                                                                            90),
                                                                textSize:
                                                                    isTab()
                                                                        ? 10
                                                                        : 8,
                                                              ),
                                                              CustomText(
                                                                text: model
                                                                        .complexity
                                                                        .toString()
                                                                        .capitalizeFirst ??
                                                                    "",
                                                                textColor:
                                                                    whiteColor,
                                                                textSize:
                                                                    isTab()
                                                                        ? 10
                                                                        : 8,
                                                              ),
                                                            ],
                                                          ),
                                                          Row(
                                                            children: [
                                                              CustomText(
                                                                text:
                                                                    "Attire: ",
                                                                textColor:
                                                                    whiteColor
                                                                        .withAlpha(
                                                                            90),
                                                                textSize:
                                                                    isTab()
                                                                        ? 10
                                                                        : 8,
                                                              ),
                                                              CustomText(
                                                                text: model
                                                                        .attire ??
                                                                    "",
                                                                textColor:
                                                                    whiteColor,
                                                                textSize:
                                                                    isTab()
                                                                        ? 10
                                                                        : 8,
                                                              ),
                                                            ],
                                                          ),
                                                          Row(
                                                            children: [
                                                              CustomText(
                                                                text: "Info: ",
                                                                textColor:
                                                                    whiteColor
                                                                        .withAlpha(
                                                                            90),
                                                                textSize:
                                                                    isTab()
                                                                        ? 10
                                                                        : 8,
                                                              ),
                                                              CustomText(
                                                                text: model
                                                                        .selectOption
                                                                        .toString()
                                                                        .capitalizeFirst ??
                                                                    "",
                                                                textColor:
                                                                    whiteColor,
                                                                textSize:
                                                                    isTab()
                                                                        ? 10
                                                                        : 8,
                                                              ),
                                                            ],
                                                          ),
                                                          Row(
                                                            children: [
                                                              CustomText(
                                                                text:
                                                                    "Travel Charges: ",
                                                                textColor:
                                                                    whiteColor
                                                                        .withAlpha(
                                                                            90),
                                                                textSize:
                                                                    isTab()
                                                                        ? 10
                                                                        : 8,
                                                              ),
                                                              CustomText(
                                                                text:
                                                                    "\$${travelCharges.toStringAsFixed(2)}",
                                                                textColor:
                                                                    whiteColor,
                                                                textSize:
                                                                    isTab()
                                                                        ? 10
                                                                        : 8,
                                                              )
                                                            ],
                                                          ),
                                                        ],
                                                      ),
                                              ],
                                            ),
                                          ),
                                          if (number != 3 && number != 4)
                                            SizedBox(
                                              width: 4.w,
                                            ),
                                          if (number != 3 &&
                                              number != 4 &&
                                              number != 0)
                                            Row(
                                              children: [
                                                InkWell(
                                                  onTap: () {
                                                    _showUpdatePositionDialog(
                                                        model, index);
                                                  },
                                                  child: Image(
                                                    image: const AssetImage(
                                                        "assets/images/ic_edit_admin.png"),
                                                    height: 4.25.h,
                                                  ),
                                                ),
                                                SizedBox(
                                                  width: 2.w,
                                                ),
                                                InkWell(
                                                  onTap: () async {
                                                    UpdatePosition()
                                                        .showDeletePositionDialog(
                                                            model: model,
                                                            index: index,
                                                            data: sessionData,
                                                            id: model.sId ?? "",
                                                            eventId: eventId,
                                                            refreshPositions:
                                                                () async {
                                                              UserModel
                                                                  userModel =
                                                                  Get.find<
                                                                          Storage>()
                                                                      .restoreUserData();
                                                              await DioClient().put(
                                                                  "${ApiUrls.addLog}/${submittedEventsController.eventId.value}",
                                                                  {
                                                                    "actionById":
                                                                        userModel
                                                                            .id,
                                                                    "positionId":
                                                                        model
                                                                            .sId,
                                                                    "description":
                                                                        "${model.positionName} position is deleted"
                                                                  });
                                                              WidgetsBinding
                                                                  .instance
                                                                  .addPostFrameCallback(
                                                                      (_) async {
                                                                submittedEventsController.hitGetSessionPositions(
                                                                    submittedEventsController
                                                                        .sessionId
                                                                        .value);
                                                              });
                                                              CustomWidgets
                                                                  .hideLoader();

                                                              var map = {
                                                                "isEventEditedAfterEstimate":
                                                                    true,
                                                              };
                                                              await DioClient()
                                                                  .patch(
                                                                      "${ApiUrls.isEventEditedAfterEstimate}/${submittedEventsController.eventId.value}",
                                                                      map)
                                                                  .then(
                                                                      (value) {});

                                                              submittedEventsController
                                                                  .specificPosition
                                                                  .removeAt(
                                                                      index);
                                                              submittedEventsController
                                                                  .specificPosition
                                                                  .refresh();
                                                              clientConfigController
                                                                  .hitGetSessionsApi(
                                                                      eventIds:
                                                                          eventId ??
                                                                              "");
                                                              submittedEventsController
                                                                  .hitGetSpecificEventApi2(
                                                                      hideLoader:
                                                                          true);
                                                            });
                                                  },
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(5),
                                                        color: whiteColor),
                                                    child: Image(
                                                      image: const AssetImage(
                                                        "assets/images/ic_delete_admin.png",
                                                      ),
                                                      height: 4.0.h,
                                                    ),
                                                  ),
                                                )
                                              ],
                                            ),
                                        ],
                                      ),
                                      (number != 2 && number != 4)
                                          ? Column(
                                              children: [
                                                Divider(
                                                  color: pinkColor,
                                                  height: 2.h,
                                                ),
                                                if (!clientEstimateController
                                                    .showOTDTSeparately.value)
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      RichText(
                                                        text: TextSpan(
                                                          children: [
                                                            TextSpan(
                                                              text: 'Rate: ',
                                                              style: TextStyle(
                                                                color:
                                                                    pinkColor,
                                                                fontSize:
                                                                    isTab()
                                                                        ? 6.sp
                                                                        : 10,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                              ),
                                                            ),
                                                            TextSpan(
                                                              text:
                                                                  "${model.estimateAppliedRate != null && model.estimateAppliedRate != 0.0 && model.estimateAppliedRate != 0 ? model.estimateAppliedRate : (model.positionData?.defaultRate ?? "0")}",
                                                              style: TextStyle(
                                                                color:
                                                                    whiteColor,
                                                                fontSize:
                                                                    isTab()
                                                                        ? 6.sp
                                                                        : 10,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                        maxLines: 5,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                      RichText(
                                                        text: TextSpan(
                                                          children: [
                                                            TextSpan(
                                                              text:
                                                                  'Estimate: ',
                                                              style: TextStyle(
                                                                color:
                                                                    pinkColor,
                                                                fontSize:
                                                                    isTab()
                                                                        ? 6.sp
                                                                        : 10,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                              ),
                                                            ),
                                                            TextSpan(
                                                              text:
                                                                  "\$${totalEstimate.toStringAsFixed(2)}",
                                                              style: TextStyle(
                                                                color:
                                                                    whiteColor,
                                                                fontSize:
                                                                    isTab()
                                                                        ? 6.sp
                                                                        : 10,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                        maxLines: 5,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ],
                                                  )
                                                else
                                                  Column(
                                                    children: [
                                                      Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .spaceBetween,
                                                        children: [
                                                          RichText(
                                                            text: TextSpan(
                                                              children: [
                                                                TextSpan(
                                                                  text:
                                                                      'Rate: ',
                                                                  style:
                                                                      TextStyle(
                                                                    color:
                                                                        pinkColor,
                                                                    fontSize:
                                                                        isTab()
                                                                            ? 6.sp
                                                                            : 10,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w400,
                                                                  ),
                                                                ),
                                                                TextSpan(
                                                                  text:
                                                                      "\$${model.estimateAppliedRate != null && model.estimateAppliedRate != 0 ? model.estimateAppliedRate : "0"}",
                                                                  style:
                                                                      TextStyle(
                                                                    color:
                                                                        whiteColor,
                                                                    fontSize:
                                                                        isTab()
                                                                            ? 6.sp
                                                                            : 10,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w400,
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                            maxLines: 5,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                          ),
                                                          RichText(
                                                            text: TextSpan(
                                                              children: [
                                                                TextSpan(
                                                                  text:
                                                                      'OT/DT: ',
                                                                  style:
                                                                      TextStyle(
                                                                    color:
                                                                        pinkColor,
                                                                    fontSize:
                                                                        isTab()
                                                                            ? 6.sp
                                                                            : 10,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w400,
                                                                  ),
                                                                ),
                                                                TextSpan(
                                                                  text:
                                                                      "\$${(overtimeEstimate + doubleTimeEstimate).toStringAsFixed(2)}",
                                                                  style:
                                                                      TextStyle(
                                                                    color:
                                                                        whiteColor,
                                                                    fontSize:
                                                                        isTab()
                                                                            ? 6.sp
                                                                            : 10,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w400,
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                            maxLines: 5,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                          ),
                                                        ],
                                                      ),
                                                      Divider(
                                                        color: pinkColor,
                                                        height: 2.h,
                                                      ),
                                                      Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .spaceBetween,
                                                        children: [
                                                          Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              const CustomText(
                                                                text:
                                                                    "Estimate(exc. OT/DT): ",
                                                                textColor:
                                                                    pinkColor,
                                                                textSize: 9,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                              ),
                                                              CustomText(
                                                                text:
                                                                    "\$${regularEstimate.toStringAsFixed(2)}",
                                                                textColor:
                                                                    greenColor,
                                                                textSize: 9.5,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                              ),
                                                            ],
                                                          ),
                                                          Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              const CustomText(
                                                                text:
                                                                    "Estimate(inc. OT/DT): ",
                                                                textColor:
                                                                    pinkColor,
                                                                textSize: 9,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                              ),
                                                              CustomText(
                                                                text:
                                                                    "\$${totalEstimate.toStringAsFixed(2)}",
                                                                textColor:
                                                                    greenColor,
                                                                textSize: 9.5,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                              ),
                                                            ],
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                              ],
                                            )
                                          : number == 2 || number == 4
                                              ? const SizedBox.shrink()
                                              : Column(
                                                  children: [
                                                    Divider(
                                                      color: pinkColor,
                                                      height: 2.h,
                                                    ),
                                                    Row(
                                                      children: [
                                                        Expanded(
                                                          child: RichText(
                                                            text: TextSpan(
                                                              children: [
                                                                TextSpan(
                                                                  text:
                                                                      'Comments: ',
                                                                  style:
                                                                      TextStyle(
                                                                    color:
                                                                        pinkColor,
                                                                    fontSize:
                                                                        isTab()
                                                                            ? 6.sp
                                                                            : 10,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w400,
                                                                  ),
                                                                ),
                                                                TextSpan(
                                                                  text: model
                                                                          .additionalComments ??
                                                                      "N/A",
                                                                  style:
                                                                      TextStyle(
                                                                    color:
                                                                        whiteColor,
                                                                    fontSize:
                                                                        isTab()
                                                                            ? 6.sp
                                                                            : 10,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w400,
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                            maxLines: 5,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                          ),
                                                        ),
                                                      ],
                                                    )
                                                  ],
                                                ),
                                      (number == 4)
                                          ? Column(
                                              children: [
                                                Divider(
                                                  color: pinkColor,
                                                  height: 3.h,
                                                ),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: Row(
                                                        children: [
                                                          const CustomText(
                                                            text:
                                                                "Actual Start: ",
                                                            textColor:
                                                                greenColor,
                                                            textSize: 11,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                          CustomText(
                                                            text: model.contractorName !=
                                                                    null
                                                                ? model.actualStart ==
                                                                        null
                                                                    ? CustomWidgets.utcToTimezone(
                                                                        model.timeIn ??
                                                                            "",
                                                                        submittedEventsController
                                                                            .eventTimeZone
                                                                            .value)
                                                                    : model.actualStart !=
                                                                            null
                                                                        ? CustomWidgets.utcToTimezone(
                                                                            model.actualStart ??
                                                                                "",
                                                                            submittedEventsController.eventTimeZone.value)
                                                                        : "N/A"
                                                                : "N/A",
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 11,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    Expanded(
                                                      child: Row(
                                                        children: [
                                                          const CustomText(
                                                            text:
                                                                "Actual End: ",
                                                            textColor:
                                                                greenColor,
                                                            textSize: 11,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                          CustomText(
                                                            text: model.contractorName !=
                                                                    null
                                                                ? model.actualEnd ==
                                                                        null
                                                                    ? CustomWidgets.utcToTimezone(
                                                                        model.timeOut ??
                                                                            "",
                                                                        submittedEventsController
                                                                            .eventTimeZone
                                                                            .value)
                                                                    : model.actualEnd !=
                                                                            null
                                                                        ? CustomWidgets.utcToTimezone(
                                                                            model.actualEnd ??
                                                                                "",
                                                                            submittedEventsController.eventTimeZone.value)
                                                                        : "N/A"
                                                                : "N/A",
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 11,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                Divider(
                                                  color: pinkColor,
                                                  height: 3.h,
                                                ),
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        const CustomText(
                                                          text: "OT: ",
                                                          textColor: pinkColor,
                                                          textSize: 11,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                        ),
                                                        CustomText(
                                                          text:
                                                              "${model.oT ?? "N/A"} Hours",
                                                          textColor: whiteColor,
                                                          textSize: 11,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                        ),
                                                      ],
                                                    ),
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment.end,
                                                      children: [
                                                        const CustomText(
                                                          text: "DT: ",
                                                          textColor: pinkColor,
                                                          textSize: 11,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                        ),
                                                        CustomText(
                                                          text:
                                                              "${model.dT ?? "N/A"} Hours",
                                                          textColor: whiteColor,
                                                          textSize: 11,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                        ),
                                                      ],
                                                    ),
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment.end,
                                                      children: [
                                                        const CustomText(
                                                          text:
                                                              "Meal Penalty: ",
                                                          textColor: pinkColor,
                                                          textSize: 11,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                        ),
                                                        CustomText(
                                                          text: model
                                                                  .mealPenalty
                                                                  .toString()
                                                                  .toLowerCase()
                                                                  .contains(
                                                                      "yes")
                                                              ? "${model.mealPenaltyHours} Hours"
                                                              : "N/A",
                                                          textColor: whiteColor,
                                                          textSize: 11,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                                Divider(
                                                  color: pinkColor,
                                                  height: 3.h,
                                                ),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: Row(
                                                        children: [
                                                          const CustomText(
                                                            text: "1st Break: ",
                                                            textColor:
                                                                pinkColor,
                                                            textSize: 11,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                          CustomText(
                                                            text: CustomWidgets
                                                                .utcToTimezone(
                                                                    model.firstBreak ??
                                                                        "",
                                                                    submittedEventsController
                                                                        .eventTimeZone
                                                                        .value),
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 11,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    Expanded(
                                                      child: Row(
                                                        children: [
                                                          const CustomText(
                                                            text: "In: ",
                                                            textColor:
                                                                pinkColor,
                                                            textSize: 11,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                          CustomText(
                                                            text: CustomWidgets
                                                                .utcToTimezone(
                                                                    model.afterFirstBreakIn ??
                                                                        "",
                                                                    submittedEventsController
                                                                        .eventTimeZone
                                                                        .value),
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 11,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                Divider(
                                                  color: pinkColor,
                                                  height: 3.h,
                                                ),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: Row(
                                                        children: [
                                                          const CustomText(
                                                            text: "2nd Break: ",
                                                            textColor:
                                                                pinkColor,
                                                            textSize: 11,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                          CustomText(
                                                            text: CustomWidgets
                                                                .utcToTimezone(
                                                                    model.secondBreak ??
                                                                        "",
                                                                    submittedEventsController
                                                                        .eventTimeZone
                                                                        .value),
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 11,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    Expanded(
                                                      child: Row(
                                                        children: [
                                                          const CustomText(
                                                            text: "In: ",
                                                            textColor:
                                                                pinkColor,
                                                            textSize: 11,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                          CustomText(
                                                            text: CustomWidgets
                                                                .utcToTimezone(
                                                                    model.afterSecondBreakIn ??
                                                                        "",
                                                                    submittedEventsController
                                                                        .eventTimeZone
                                                                        .value),
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 11,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                Divider(
                                                  color: pinkColor,
                                                  height: 3.h,
                                                ),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: Row(
                                                        children: [
                                                          const CustomText(
                                                            text: "Notes: ",
                                                            textColor:
                                                                greenColor,
                                                            textSize: 11,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                          CustomText(
                                                            text: model.notes ??
                                                                "N/A",
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 11,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                SizedBox(
                                                  height: 2.h,
                                                ),
                                                Obx(() => CustomButton(
                                                      isEnabled: CustomWidgets.isPoEnable(
                                                              model.timeIn ??
                                                                  '',
                                                              model.timeOut ??
                                                                  '',
                                                              submittedEventsController
                                                                      .eventTimeZone
                                                                      .value ??
                                                                  '') &&
                                                          ((model.actualStart !=
                                                                  null &&
                                                              model.actualEnd !=
                                                                  null)),
                                                      onTap: () async {
                                                        onboardingController
                                                            .onApproveButtonClick(
                                                                model.sId!,
                                                                submittedEventsController
                                                                    .sessionId
                                                                    .value);
                                                      },
                                                      color: CustomWidgets.isPoEnable(
                                                                  model.timeIn ??
                                                                      '',
                                                                  model.timeOut ??
                                                                      '',
                                                                  submittedEventsController
                                                                          .eventTimeZone
                                                                          .value ??
                                                                      '') &&
                                                              ((model.actualStart !=
                                                                      null &&
                                                                  model.actualEnd !=
                                                                      null))
                                                          ? greenColor
                                                          : Colors.grey,
                                                      title: model.isClientApproved ==
                                                                  true &&
                                                              model.isClientReApproved ==
                                                                  true
                                                          ? "Approved"
                                                          : (model.isClientApproved ==
                                                                      true &&
                                                                  model.isClientReApproved ==
                                                                      false)
                                                              ? "Re-Approve Hours"
                                                              : "Approve Hours",
                                                    )),
                                              ],
                                            )
                                          : const SizedBox(),
                                    ],
                                  ),
                                );
                              },
                            ),
                        ],
                      );
                    },
                  );
                }),
              ),
              SizedBox(
                height: 2.h,
              ),
              // CustomButton(
              //     onTap: () {
              //       _showAddPositionDialog();
              //     },
              //     color: pinkColor,
              //     title: "Add Position")
            ],
          ),
        ),
      ),
    );
  }

  hitDeletePositionApi(dynamic selectedPositions,
      {String? startDate,
      String? endDate,
      List<dynamic>? additionalEntries}) async {
    List positions = [];
    List positionsId = [];

    // Helper function to process a list of items
    void processItems(List<dynamic> items) {
      for (int index = 0; index < items.length; index++) {
        var item = items[index];

        positions.add({
          "id": item.sId ?? "",
          "sessionId": submittedEventsController.sessionId.value ?? "",
        });
        positionsId.add(item.sId ?? "");
      }
    }

    // Process fields with isTBDEnables1
    if (selectedPositions.isNotEmpty) {
      processItems(
        selectedPositions,
      );
    }

    final positionCounts = <String, int>{};
    for (final pos in selectedPositions) {
      final name =
          pos.positionName; // Ensure your Position object has this property
      positionCounts[name] = (positionCounts[name] ?? 0) + 1;
    }

// New: Create formatted description string
    final descriptionParts =
        positionCounts.entries.map((e) => '${e.key} * ${e.value}').toList();

    String description;
    if (descriptionParts.isNotEmpty) {
      description =
          "${descriptionParts.join(', ')} position${descriptionParts.length == 1 ? ' is' : 's are'} deleted.";
    } else {
      description = "Positions deleted";
    }

    var map = {"positions": positions, "anyway": false};
    log(description);

    // final prettyJson =
    //     const JsonEncoder.withIndent('  ').convert(map); // Pretty log

    // log("API Response:\n$prettyJson");
    CustomWidgets.showLoader();
    submittedEventsController.eventId.value = eventId!;
    await DioClient()
        .put("${ApiUrls.deleteMultiplePositions}?eventId=$eventId", map)
        .then((value) async {
      Get.back();
      if (value != null) {
        final data = value.data;
        final hasConflict = data['reimbursementAttached'] == true &&
            data['reimbursementAttachedPositions'] != null;
        final hasContractorConflict =
            data['contractorReimbursementAttached'] == true &&
                data['reimbursementAttachedToContractors'] != null;

        if (hasConflict || hasContractorConflict) {
          HoldDownAndScheduleBooking? conflict;
          HoldDownAndScheduleBooking? contractorConflict;

          if (data['reimbursementAttachedPositions'] != null) {
            conflict = HoldDownAndScheduleBooking.fromJson(
              data['reimbursementAttachedPositions'],
            );
          }
          if (data['reimbursementAttachedToContractors'] != null) {
            contractorConflict = HoldDownAndScheduleBooking.fromJson(
              data['reimbursementAttachedToContractors'],
            );
          }

          CustomAlertDialog.showDeleteConflictAlert(
            deletedConflict: conflict,
            contractorConflict: contractorConflict,
            onTap: () async {
              Get.back();
              var response = SingleResponse<PositionsInfoModel>.fromJson(
                value.data,
                (json) => PositionsInfoModel.fromJson(json),
              );
              if (response.success ?? false) {
                UserModel userModel = Get.find<Storage>().restoreUserData();
                await DioClient().put(
                    "${ApiUrls.addLog}/${submittedEventsController.eventId.value}",
                    {
                      "actionById": userModel.id,
                      "description": description,
                      "positionIds": positionsId
                    });

                Get.back();
                CustomWidgets.successSnackBar(content: "Position Deleted");
                buildYourEventController.positionsSelection.clear();
                buildYourEventController.isAllPositionEnable(false);

                Get.back();
                if (isFromAllSession == true) {
                  WidgetsBinding.instance.addPostFrameCallback((_) async {
                    submittedEventsController.hitGetAllSessionPositions(
                        submittedEventsController.eventId.value);
                  });
                } else {
                  submittedEventsController.hitGetSpecificEventApi();
                  WidgetsBinding.instance.addPostFrameCallback((_) async {
                    submittedEventsController.hitGetSessionPositions(
                        submittedEventsController.sessionId.value);
                  });
                }
                // submittedEventsController.hitGetSessionsApi();
                clientConfigController.hitGetSessionsApi(
                    eventIds: eventId ?? "");

                // for (var i in positions) {
                //   buildYourEventController.positionDataList.removeWhere((e) {
                //     return e.sId == i["id"];
                //   });
                //   submittedEventsController.sessionsList.removeWhere((e) {
                //     return e.sId == i["id"];
                //   });
                // }
                // submittedEventsController.hitGetSpecificEventApi2(hideLoader: true);
// buildYourEvent.positionsSelection
                // submittedEventsController.hitGetSessionPositions(id ?? '');
                // submittedEventsController.newRequestPositionDetailsList.refresh();
              } else {
                CustomWidgets.errorSnackBar(
                    content: response.message.toString());
                Get.back();
              }
            },
          );
          return;
        }

        var response = SingleResponse<PositionsInfoModel>.fromJson(
          value.data,
          (json) => PositionsInfoModel.fromJson(json),
        );
        if (response.success ?? false) {
          UserModel userModel = Get.find<Storage>().restoreUserData();
          await DioClient().put(
              "${ApiUrls.addLog}/${submittedEventsController.eventId.value}", {
            "actionById": userModel.id,
            "description": description,
            "positionIds": positionsId
          });

          Get.back();
          CustomWidgets.successSnackBar(content: "Position Deleted");
          buildYourEventController.positionsSelection.clear();
          buildYourEventController.isAllPositionEnable(false);

          Get.back();
          if (isFromAllSession == true) {
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              submittedEventsController.hitGetAllSessionPositions(
                  submittedEventsController.eventId.value);
            });
          } else {
            submittedEventsController.hitGetSpecificEventApi();
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              submittedEventsController.hitGetSessionPositions(
                  submittedEventsController.sessionId.value);
            });
          }
          // submittedEventsController.hitGetSessionsApi();
          clientConfigController.hitGetSessionsApi(eventIds: eventId ?? "");

          // for (var i in positions) {
          //   buildYourEventController.positionDataList.removeWhere((e) {
          //     return e.sId == i["id"];
          //   });
          //   submittedEventsController.sessionsList.removeWhere((e) {
          //     return e.sId == i["id"];
          //   });
          // }
          // submittedEventsController.hitGetSpecificEventApi2(hideLoader: true);
// buildYourEvent.positionsSelection
          // submittedEventsController.hitGetSessionPositions(id ?? '');
          // submittedEventsController.newRequestPositionDetailsList.refresh();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
          Get.back();
        }
      }
    });
  }

  void _showAddPositionDialog() {
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          height: 85.h,
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: const EdgeInsets.all(15),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 0.5.h,
                  ),
                  const Center(
                    child: CustomText(
                      text: "Add Position",
                      fontWeight: FontWeight.w400,
                      textAlign: TextAlign.center,
                      textColor: whiteColor,
                      textSize: 14,
                    ),
                  ),
                  SizedBox(
                    height: 1.5.h,
                  ),
                  CustomTextField(
                    controller: TextEditingController(),
                    hintText: "Type here to search position...",
                    borderColor: pinkColor,
                    prefixIcon: "assets/images/ic_search.png",
                    surfixIconColor: pinkColor,
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  CustomDropdownButton(
                    items: const [],
                    onChanged: (onChanged) {},
                    selectedValue: "Select date",
                    heading: "Start Date",
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  Row(
                    children: [
                      Expanded(
                          child: CustomTextField(
                              controller: TextEditingController(),
                              heading: "Time In ",
                              hintText: "Select Time",
                              suffixIcon: "assets/images/ic_white_clock.png")),
                      SizedBox(
                        width: 3.w,
                      ),
                      Expanded(
                          child: CustomTextField(
                              controller: TextEditingController(),
                              heading: "Time End ",
                              hintText: "Select Time",
                              suffixIcon: "assets/images/ic_white_clock.png")),
                    ],
                  ),
                  SizedBox(
                    height: 1.5.h,
                  ),
                  Row(
                    children: [
                      Expanded(
                          child: CustomDropdownButton(
                        items: const [],
                        onChanged: (value) {},
                        heading: "Quantity",
                        selectedValue: "0",
                      )),
                      SizedBox(
                        width: 3.w,
                      ),
                      Expanded(
                          child: CustomDropdownButton(
                        items: const [],
                        onChanged: (value) {},
                        heading: "Complexity",
                        selectedValue: "None",
                      )),
                    ],
                  ),
                  SizedBox(
                    height: 1.5.h,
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
                            submittedEventsController.radioOption.value = 0;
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
                                        color: submittedEventsController
                                                    .radioOption.value ==
                                                0
                                            ? pinkColor
                                            : Colors.transparent),
                                  )),
                              CustomText(
                                text: "  Launch Provided",
                                textSize: 12,
                                fontWeight: FontWeight.w300,
                                textColor: submittedEventsController
                                            .radioOption.value ==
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
                            submittedEventsController.radioOption.value = 1;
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
                                        color: submittedEventsController
                                                    .radioOption.value ==
                                                1
                                            ? pinkColor
                                            : Colors.transparent),
                                  )),
                              CustomText(
                                text: "  1 Hour Walkaway",
                                textSize: 12,
                                fontWeight: FontWeight.w300,
                                textColor: submittedEventsController
                                            .radioOption.value ==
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
                  CustomTextField(
                    controller: TextEditingController(),
                    heading: "Attire",
                    hintText: "Type here...",
                    textInputAction: TextInputAction.next,
                    maxLength: 10,
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  CustomTextField(
                    controller: TextEditingController(),
                    heading: "Additional Comment",
                    hintText: "Type here...",
                    textInputAction: TextInputAction.next,
                    maxLength: 10,
                  ),
                  SizedBox(
                    height: 1.5.h,
                  ),
                  Row(
                    children: [
                      Expanded(
                          child: CustomButton(
                              onTap: () {},
                              color: pinkColor,
                              title: "Add Position")),
                      SizedBox(
                        width: 4.w,
                      ),
                      Expanded(
                          child: CustomStrokeBtn(onTap: () {}, title: "Cancel"))
                    ],
                  ),
                  SizedBox(
                    height: 1.5.h,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Position Logic
  RxBool isOverNightShift = false.obs;

  void _addPositionDialog(startDate, endDates) {
    showDialog(
      context: Get.context!,
      builder: (_) => Dialog(
          insetPadding: EdgeInsets.zero,
          backgroundColor: Colors.black,
          child: LayoutBuilder(builder: (context, constraints) {
            return GestureDetector(
              onTap: () {
                FocusScope.of(context).unfocus();
              },
              child: Container(
                width: double.infinity,
                height:
                    constraints.maxHeight * 0.8, // Adjust this factor as needed
                margin: const EdgeInsets.all(15),

                decoration: BoxDecoration(
                    color: blackColor,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: pinkColor, width: 1)),
                padding: const EdgeInsets.all(15),

                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom,
                  ),
                  child: Obx(() {
                    return SingleChildScrollView(
                      // keyboardDismissBehavior:
                      //     ScrollViewKeyboardDismissBehavior.onDrag,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: 0.5.h,
                          ),
                          const CustomText(
                            text: "Position",
                            fontWeight: FontWeight.w400,
                            textAlign: TextAlign.center,
                            textColor: whiteColor,
                            textSize: 14,
                          ),
                          SizedBox(
                            height: 1.5.h,
                          ),
                          SizedBox(
                            width: double.infinity,
                            child: CustomSearchableDropdown(
                              items: onboardingController.positionsList
                                  .where((position) =>
                                      position.isBackupPosition != true)
                                  .toList(),
                              onChanged: (value) {
                                buildYourEventController
                                    .selectedPositions.value = value;
                              },
                            ),
                          ),
                          SizedBox(
                            height: 1.h,
                          ),
                          /* old code
                          Obx(() {
                            return Row(
                              children: [
                                Transform.scale(
                                  scale: 1.2,
                                  child: Checkbox(
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(5)),
                                      visualDensity: VisualDensity.compact,
                                      side: BorderSide(color: pinkColor),
                                      activeColor: pinkColor,
                                      checkColor: whiteColor,
                                      value: buildYourEventController
                                          .addAllDatesofSession.value,
                                      onChanged: (value) {
                                        buildYourEventController
                                            .addAllDatesofSession
                                            .value = value ?? false;
                                        if (value != true) {
                                          _clearFields();
                                        } else {
                                          _clearFields();
                                        }
                                      }),
                                ),
                                CustomText(
                                  text:
                                      "Add positions for each date of the session.",
                                  textColor: whiteColor,
                                  textSize: 10,
                                )
                              ],
                            );
                          }),
                          SizedBox(
                            height: 1.h,
                          ),
                          Obx(() {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (buildYourEventController
                                    .addAllDatesofSession.value)
                                  CustomText(
                                    text: "All session dates:",
                                    textSize: 11,
                                    textColor: whiteColor,
                                  ),
                                if (buildYourEventController
                                    .addAllDatesofSession.value)
                                  CustomText(
                                    text:
                                        "Date ${CustomWidgets.formattedStringDateYy(startDate ?? "")} - ${CustomWidgets.formattedStringDateYy(endDates ?? "")}",
                                    textSize: 11,
                                    textColor: whiteColor,
                                  ),
                                if (buildYourEventController
                                    .addAllDatesofSession.value)
                                  SizedBox(
                                    height: 1.h,
                                  ),
                              ],
                            );
                          }),
                          */
                          /* old code
                              SizedBox(
                                height: 0.5.h,
                              ),
                              if (!buildYourEventController.addAllDatesofSession.value)
                                InkWell(
                                  onTap: () {
                                    _selectDatePosition(context, true, startDate, endDates);
                                  },
                                  child: CustomTextField(
                                    heading: "Start Date  ",
                                    controller: positionStartDateController,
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
                              if (submittedEventsController.isPickTimeEnable.value == true)
                                TextButton(
                                  onPressed: () {
                                    submittedEventsController.isTBDEnable(true);
                                    submittedEventsController.isPickTimeEnable(false);
                                    timeInController.text = "";
                                    timeEndController.text = "";
                                  },
                                  child: CustomText(
                                    text: "TBD?",
                                    textColor: pinkColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                )
                              else if (submittedEventsController.isTBDEnable.value == true)
                                TextButton(
                                    onPressed: () {
                                      submittedEventsController.isTBDEnable(false);
                                      submittedEventsController.isPickTimeEnable(true);
                                      numberOfHoursController.text = "";
                                    },
                                    child: CustomText(
                                      text: "PickTime?",
                                      textColor: pinkColor,
                                      fontWeight: FontWeight.w600,
                                    )),
                              if (submittedEventsController.isPickTimeEnable.value == true)
                                Row(
                                  children: [
                                    Expanded(
                                        child: InkWell(
                                      onTap: () {
                                        _selectTime(context, true);
                                      },
                                      child: CustomTextField(
                                          controller: timeInController,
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
                                        _selectTime(context, false);
                                      },
                                      child: CustomTextField(
                                          controller: timeEndController,
                                          heading: "Time End ",
                                          enabled: false,
                                          hintText: "Select Time",
                                          suffixIcon: "assets/images/ic_white_clock.png"),
                                    )),
                                  ],
                                )
                              else if (submittedEventsController.isTBDEnable.value == true)
                                Row(
                                  children: [
                                    Expanded(
                                        child: CustomTextField(
                                      controller: numberOfHoursController,
                                      enabled: true,
                                      heading: "No of Hours ",
                                      hintText: "10",
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly
                                      ],
                                      // suffixIcon: "assets/images/ic_white_clock.png",
                                    )),
                                    SizedBox(
                                      width: 3.w,
                                    ),
                                    // Expanded(
                                    //     child: InkWell(
                                    //   onTap: () {
                                    //     _selectTime(context, false);
                                    //   },
                                    //   child: CustomTextField(
                                    //       controller: timeEndController,
                                    //       heading: "Time End ",
                                    //       enabled: false,
                                    //       hintText: "Select Time",
                                    //       suffixIcon: "assets/images/ic_white_clock.png"),
                                    // )),
                                  ],
                                ),
                              SizedBox(
                                height: 0.5.h,
                              ),
                              Row(
                                children: [
                                  Expanded(
                                      child: CustomTextField(
                                    controller: quantityController,
                                    heading: "Quantity",
                                    textInputType: TextInputType.number,
                                    hintText: "0",
                                  )),
                                  SizedBox(
                                    width: 3.w,
                                  ),
                                  Expanded(
                                      child: CustomDropdownButton(
                                    items: const ["None", "Low", "Medium", "High"],
                                    onChanged: (value) {
                                      buildYourEventController.complexity.value =
                                          value ?? "";
                                    },
                                    heading: "Complexity",
                                    selectedValue:
                                        buildYourEventController.complexity.value,
                                  )),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CustomText(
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
                              */
                          Container(
                            decoration: BoxDecoration(
                                border: Border.all(width: 1, color: pinkColor),
                                // color: whiteColor.withOpacity(0.8),
                                borderRadius: BorderRadius.circular(8)),
                            child: Container(
                              decoration: BoxDecoration(
                                  border:
                                      Border.all(width: 1, color: pinkColor),
                                  color: blackColor,
                                  borderRadius: BorderRadius.circular(8)),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    color: blackColor,
                                    child: CustomCalendarDropdown(
                                      initialDate: DateTime.parse(startDate),
                                      showRange: buildYourEventController
                                          .addAllDatesofSession.value,
                                      sessionStartDate: DateTime.parse(
                                          startDate), // Pass session start date
                                      sessionEndDate: DateTime.parse(
                                          endDates), // Pass session end date
                                      onDatesSelected: _handleCalendarDates,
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
                                                                            0xFFD175B6), // Pink background (#D175B6)
                                                                        borderRadius:
                                                                            BorderRadius.circular(15.5), // Rounded corners
                                                                        border:
                                                                            Border.all(
                                                                          color:
                                                                              Colors.white, // White border
                                                                          width:
                                                                              1, // Border width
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
                                                                              textColor: Colors.white, // White text
                                                                              textSize: 9.5,
                                                                            ),
                                                                            const SizedBox(width: 8), // Space between text and icon
                                                                            GestureDetector(
                                                                              onTap: () {
                                                                                buildYourEventController.removeDate(date, sessionStart: startDate, sessionEnd: endDates);
                                                                                if (buildYourEventController.selectedDates.isEmpty) {
                                                                                  quantityController.clear();
                                                                                }
                                                                                buildYourEventController.selectedDates.refresh();
                                                                                _fieldsList.removeWhere((field) => field['date'] == date);
                                                                              },
                                                                              child: Container(
                                                                                decoration: BoxDecoration(border: Border.all(color: whiteColor), shape: BoxShape.circle),
                                                                                padding: const EdgeInsets.all(2),
                                                                                child: const Icon(
                                                                                  fill: 0.5,

                                                                                  Icons.close_sharp, // Close icon
                                                                                  color: Colors.white, // White icon
                                                                                  size: 12, // Icon size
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
                                    // if (buildYourEventController
                                    //     .selectedDates.isNotEmpty)
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: const BoxDecoration(
                                          border: Border(
                                        top: BorderSide(color: pinkColor),
                                      )),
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
                                                                  BorderRadius
                                                                      .circular(
                                                                          5)),
                                                      visualDensity:
                                                          VisualDensity.compact,
                                                      side: const BorderSide(
                                                          color: pinkColor),
                                                      activeColor: pinkColor,
                                                      checkColor: whiteColor,
                                                      value: buildYourEventController
                                                          .addAllDatesofSession
                                                          .value,
                                                      onChanged: (value) {
                                                        setState(() {
                                                          // Update the checkbox state
                                                          buildYourEventController
                                                                  .addAllDatesofSession
                                                                  .value =
                                                              value ?? false;

                                                          if (value == true) {
                                                            // Set showRange to true and select all dates in the session range
                                                            // session start date
                                                            DateTime
                                                                sessionstart =
                                                                DateTime.parse(
                                                                    startDate);
                                                            // session end date
                                                            DateTime
                                                                sessionend =
                                                                DateTime.parse(
                                                                    endDates);
                                                            buildYourEventController
                                                                    .showRange =
                                                                true;
                                                            _selectAllDatesInSession(
                                                                sessionstart,
                                                                sessionend);
                                                            // timeEndController
                                                            //     .clear();
                                                            // timeInController
                                                            //     .clear();
                                                            // quantityController
                                                            //     .clear();
                                                            // numberOfHoursController
                                                            //     .clear();
                                                            // overnight = false;

                                                            // _clearFields();
                                                          } else {
                                                            // Set showRange to false and clear all selected dates
                                                            buildYourEventController
                                                                    .showRange =
                                                                false;
                                                            _clearAllDates();
                                                            _clearFields();
                                                          }
                                                        });
                                                        // if (value != true) {
                                                        //   _clearFields();
                                                        // } else {
                                                        //   _clearFields();
                                                        // }
                                                      }),
                                                ),
                                                const CustomText(
                                                  text:
                                                      "Add positions for each date of the session.",
                                                  textColor: whiteColor,
                                                  textSize: 10,
                                                )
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
                                                        // Handle Time Picker
                                                        _selectTime(context,
                                                            true, 0, false,
                                                            isFromCaledarPick:
                                                                true);
                                                      },
                                                      child: CustomTextField(
                                                        controller:
                                                            timeInController, //field['timeInController'],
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
                                                            _fieldsList
                                                                .asMap()
                                                                .forEach(
                                                                    (index, _) {
                                                              togglePickTimeTBD(
                                                                  index,
                                                                  isFromCaledarPick:
                                                                      true);
                                                            });
                                                          },
                                                          //togglePickTimeTBD(index),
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
                                                        // Handle Time Picker
                                                        _selectTime(context,
                                                            false, 0, false,
                                                            isFromCaledarPick:
                                                                true);
                                                      },
                                                      child: CustomTextField(
                                                        controller:
                                                            timeEndController, //field['timeEndController'],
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
                                                .isTBDEnable.value) //showTBD
                                              Row(
                                                children: [
                                                  Expanded(
                                                      child: CustomTextField(
                                                    controller:
                                                        numberOfHoursController, //field['numberOfHoursController'],
                                                    onChanged: (value) {
                                                      for (var field
                                                          in _fieldsList) {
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
                                                            .isTBDEnable(false);
                                                        numberOfHoursController
                                                            .text = "";

                                                        _fieldsList
                                                            .asMap()
                                                            .forEach(
                                                                (index, _) {
                                                          togglePickTimeTBD(
                                                              index,
                                                              isFromCaledarPick:
                                                                  true);
                                                        });
                                                      },
                                                      // togglePickTimeTBD(index),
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
                                                    // suffixIcon: "assets/images/ic_white_clock.png",
                                                  )),
                                                  SizedBox(
                                                    width: 3.w,
                                                  ),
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
                                                            in _fieldsList) {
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
                                                  SizedBox(
                                                    width: 3.w,
                                                  ),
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
                                                              value:
                                                                  overnight, // Use observable value if needed
                                                              onChanged:
                                                                  (value) {
                                                                if (value !=
                                                                    null) {
                                                                  for (var field
                                                                      in _fieldsList) {
                                                                    field['isOvernight']
                                                                            .value =
                                                                        value;
                                                                  }
                                                                  overnight =
                                                                      value;
                                                                  setState(
                                                                      () {});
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
                                    )
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(
                            height: 15,
                          ),
                          SizedBox(
                            width: 100.w,
                            // height: _fieldsList.length * 30.h,
                            child: ListView.builder(
                              physics: const NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              itemCount: _fieldsList.length,
                              itemBuilder: (context, index) => Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8.0),
                                child: _buildField(index),
                              ),
                            ),
                          ),

                          SizedBox(
                            height: 1.h,
                          ),
                          if (_additionalEntriesList.isNotEmpty)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const CustomText(
                                  text: "Additional entries:",
                                  textSize: 11,
                                  textColor: whiteColor,
                                ),
                                SizedBox(
                                  height: 1.h,
                                ),
                                SizedBox(
                                  width: 100.w,
                                  // height: _additionalEntriesList.length * 30.h,
                                  child: ListView.builder(
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    shrinkWrap: true,
                                    itemCount: _additionalEntriesList.length,
                                    itemBuilder: (context, index) =>
                                        BuildAdditionalFieldWidget(
                                      index: index,
                                      additionalFieldList:
                                          _additionalEntriesList,
                                      selectTime: _selectTime,
                                      selectDatePosition:
                                          _selectAdditionalDatePosition,
                                      addNewAdditionalField:
                                          _addNewAdditionalField,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                          if (buildYourEventController
                                  .selectedPositions.isNotEmpty &&
                              _fieldsList.isNotEmpty)
                            Center(
                              child: TextButton(
                                onPressed: () {
                                  // if (buildYourEventController
                                  //         .addAllDatesofSession.value ==
                                  //     false) {
                                  //   for (int index = 0;
                                  //       index < _fieldsList.length;
                                  //       index++) {
                                  //     var item = _fieldsList[index];
                                  //     if (item['startDateController']
                                  //         .text
                                  //         .toString()
                                  //         .isNotEmpty) {
                                  //       _showManagePositionsDialog(context);
                                  //     }
                                  //   }
                                  // } else {
                                  _showManagePositionsDialog(context);
                                  // }
                                },
                                child: const CustomText(
                                  text:
                                      "Manage Positions In Depth", // Manage Positions in Depth                                  textColor: pinkColor,
                                  underline: true,
                                  textSize: 13,
                                  textColor: pinkColor,
                                  textAlign: TextAlign.center,
                                ),
                              ),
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
                                    buildYourEventController.radioOption.value =
                                        0;
                                    _fieldsList.asMap().forEach((index, field) {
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
                                                  color: whiteColor,
                                                  width: 1.5)),
                                          child: Container(
                                            height: 2.h,
                                            width: 2.h,
                                            decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: buildYourEventController
                                                            .radioOption
                                                            .value ==
                                                        0
                                                    ? pinkColor
                                                    : Colors.transparent),
                                          )),
                                      CustomText(
                                        text: "  Meal Provided",
                                        textSize: 12,
                                        fontWeight: FontWeight.w300,
                                        textColor: buildYourEventController
                                                    .radioOption.value ==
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
                                    buildYourEventController.radioOption.value =
                                        1;
                                    _fieldsList.asMap().forEach((index, field) {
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
                                                  color: whiteColor,
                                                  width: 1.5)),
                                          child: Container(
                                            height: 2.h,
                                            width: 2.h,
                                            decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: buildYourEventController
                                                            .radioOption
                                                            .value ==
                                                        1
                                                    ? pinkColor
                                                    : Colors.transparent),
                                          )),
                                      CustomText(
                                        text: "  1 Hour Walkaway",
                                        textSize: 12,
                                        fontWeight: FontWeight.w300,
                                        textColor: buildYourEventController
                                                    .radioOption.value ==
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
                            height: 1.h,
                          ),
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
                                    buildYourEventController.complexity.value =
                                        value ?? "";
                                    _fieldsList.asMap().forEach((index, field) {
                                      field['complexity'] = value;
                                    });
                                  },
                                  heading: "Complexity",
                                  selectedValue:
                                      buildYourEventController.complexity.value,
                                )),
                              ],
                            );
                          }),
                          // CustomDropdownButton(
                          //   items: const ["None", "Low", "Medium", "High"],
                          //   onChanged: (value) {
                          //     buildYourEventController.complexity.value = value ?? "";
                          //   },
                          //   heading: "Complexity",
                          //   selectedValue: buildYourEventController.complexity.value,
                          // ),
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
                              buildYourEventController.attire.value =
                                  value ?? "";
                              _fieldsList.asMap().forEach((index, field) {
                                field['attire'] = value;
                              });
                            },
                            heading: "Attire",
                            selectedValue:
                                buildYourEventController.attire.value,
                            suggestion: "Select Attire",
                          ),
                          SizedBox(
                            height: 0.5.h,
                          ),
                          CustomTextField(
                            controller: additionalCommentController,
                            heading: "Additional Comment",
                            hintText: "Type here...",
                            textInputAction: TextInputAction.next,
                            maxLength: 100,
                            onChanged: (value) {
                              _fieldsList.asMap().forEach((index, field) {
                                field['comments'] = value;
                              });
                              return value;
                            },
                          ),
                          SizedBox(
                            height: 1.5.h,
                          ),
                          Row(
                            children: [
                              Expanded(
                                  child: CustomButton(
                                      onTap: () {
                                        hitAddPositionApi(
                                            startDate: startDate,
                                            endDate: endDates,
                                            additionalEntries:
                                                _additionalEntriesList,
                                            _fieldsList);
                                        // Get.back();
                                      },
                                      color: pinkColor,
                                      title: "Add Position")),
                              SizedBox(
                                width: 4.w,
                              ),
                              Expanded(
                                  child: CustomStrokeBtn(
                                      onTap: () {
                                        submittedEventsController
                                            .isTBDEnable(false);
                                        submittedEventsController
                                            .isPickTimeEnable(true);
                                        buildYourEventController
                                            .selectedPositions
                                            .clear();
                                        buildYourEventController
                                            .addAllDatesofSession(false);
                                        _clearFields();
                                        _clearAllDates();
                                        buildYourEventController
                                            .isTBDEnable(false);
                                        buildYourEventController
                                            .isPickTimeEnable(true);
                                        Get.back();
                                      },
                                      title: "Cancel"))
                            ],
                          )
                        ],
                      ),
                    );
                  }),
                ),
              ),
            );
          })),
    ).then((e) {
      submittedEventsController.isTBDEnable(false);
      submittedEventsController.isPickTimeEnable(true);
      buildYourEventController.selectedPositions.clear();
      buildYourEventController.addAllDatesofSession(false);
      _clearFields();
      _clearAllDates();
      buildYourEventController.isTBDEnable(false);
      buildYourEventController.isPickTimeEnable(true);
    });
  }

  DateTime selectedDate = DateTime.now();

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

  DateTime selectedDatePosition = DateTime.now();

  // Future<void> _selectDatePosition(
  //     BuildContext context, bool fromDate, startDate, endDates) async {
  //   final DateTime? picked = await showDatePicker(
  //       context: context,
  //       initialDate: parseDateTime(startDate.toString()),
  //       firstDate: parseDateTime(startDate.toString()),
  //       lastDate: parseDateTime(endDates.toString()));
  //   if (picked != null) {
  //     setState(() {
  //       selectedDatePosition = picked;
  //       if (fromDate) {
  //         positionStartDateController.text =
  //             CustomWidgets.formattedStringDateYy(
  //                 selectedDatePosition.toIso8601String());
  //       } else {
  //         positionStartDateController.text =
  //             CustomWidgets.formattedStringDateYy(
  //                 selectedDatePosition.toIso8601String());
  //       }
  //     });
  //   }
  // }
  Future<void> _selectAdditionalDatePosition(
      BuildContext context, bool fromDate, int index, bool isFromManage) async {
    DateTime now = DateTime.now();
    // session start date
    DateTime sessionstart = DateTime.parse(startDate ?? "");
    // session end date
    DateTime sessionend = DateTime.parse(endDates ?? "");
    DateTime initialDate = now.isBefore(sessionstart) ? sessionstart : now;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: sessionstart,
      lastDate: sessionend,
    );

    if (picked != null) {
      setState(() {
        selectedDatePosition = picked;
        positionStartDateController.text = CustomWidgets.formattedStringDateYy(
            selectedDatePosition.toIso8601String());
        _additionalEntriesList[index]['startDateController'].text =
            CustomWidgets.formattedStringDateYy(
                selectedDatePosition.toIso8601String());
      });
    }
  }

  Future<void> _selectDatePosition(BuildContext context, bool fromDate,
      startDate, endDates, int index, bool isFromManage) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: parseDateTime(startDate.toString()),
        firstDate: parseDateTime(startDate.toString()),
        lastDate: parseDateTime(endDates.toString()));

    if (picked != null) {
      setState(() {
        selectedDatePosition = picked;
        if (fromDate && isFromManage == true) {
          startDateControllers[index].text =
              CustomWidgets.formattedStringDateYy(
                  selectedDatePosition.toIso8601String());
          _positionsList[index]['date'] = DateFormat('yyyy-MM-dd').format(
              DateFormat('E MM/dd/yyyy')
                  .parse(startDateControllers[index].text));
        } else if (fromDate && isFromManage == true) {
          startDateControllers[index].text =
              CustomWidgets.formattedStringDateYy(
                  selectedDatePosition.toIso8601String());
          _positionsList[index]['date'] = DateFormat('yyyy-MM-dd').format(
              DateFormat('E MM/dd/yyyy')
                  .parse(startDateControllers[index].text));
        }

        if (fromDate && isFromManage == false) {
          positionStartDateController.text =
              CustomWidgets.formattedStringDateYy(
                  selectedDatePosition.toIso8601String());

          // Update fieldsList for the selected index
          _fieldsList[index]['date'] = picked;
          _fieldsList[index]['startDateController'].text =
              CustomWidgets.formattedStringDateYy(picked.toIso8601String());
          buildYourEventController.selectedDates[index] = picked;
          buildYourEventController.selectedDates.refresh();
        } else if (fromDate && isFromManage == false) {
          // Update fieldsList for the selected index
          _fieldsList[index]['date'] = picked;
          _fieldsList[index]['startDateController'].text =
              CustomWidgets.formattedStringDateYy(picked.toIso8601String());
          buildYourEventController.selectedDates[index] = picked;
          buildYourEventController.selectedDates.refresh();

          positionStartDateController.text =
              CustomWidgets.formattedStringDateYy(
                  selectedDatePosition.toIso8601String());
        }
      });
      _positionsList.refresh();
      _fieldsList.refresh();
    }
  }

  DateTime selectedDatePositionEdit = DateTime.now();

  Future<void> _selectDatePositionEdit(
      BuildContext context, bool fromDate, startDate, endDates) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: parseDateTime(startDate.toString()),
        firstDate: parseDateTime(startDate.toString()),
        lastDate: parseDateTime(endDates.toString()));
    if (picked != null && picked != selectedDatePositionEdit) {
      setState(() {
        selectedDatePositionEdit = picked;
        if (fromDate) {
          positionStartDateEditController.text =
              CustomWidgets.formattedStringDateYy(
                  selectedDatePositionEdit.toIso8601String());
        } else {
          positionStartDateEditController.text =
              CustomWidgets.formattedStringDateYy(
                  selectedDatePositionEdit.toIso8601String());
        }
      });
    }
  }

  var isTimeValid = false.obs; // Boolean for validation status

  TimeOfDay? selectedTimeIn;
  TimeOfDay? selectedTimeOut;

  void validateTime(bool isOvernightShift) {
    if (selectedTimeIn != null && selectedTimeOut != null) {
      int timeInMinutes = selectedTimeIn!.hour * 60 + selectedTimeIn!.minute;
      int timeOutMinutes = selectedTimeOut!.hour * 60 + selectedTimeOut!.minute;

      // isOvernightShift = timeOutMinutes < timeInMinutes;

      if (!isOvernightShift) {
        isTimeValid.value = timeOutMinutes >= timeInMinutes;
      } else {
        isTimeValid.value = false; // Invalid if timeout is before time in
      }
    } else {
      isTimeValid.value = false;
    }
  }

  TimeOfDay selectedTime = TimeOfDay.now();
/* old code(used in add position dialog)
    Future<void> _selectTime(
      BuildContext context, bool isFromIn, int index, bool isFromManage) async {
    final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: selectedTime,
        builder: (BuildContext? context, Widget? child) {
          return MediaQuery(
            data:
                MediaQuery.of(context!).copyWith(alwaysUse24HourFormat: false),
            child: child!,
          );
        });

    if (pickedTime != null) {
      setState(() {
        selectedTime = pickedTime;
        if (isFromIn == true && isFromManage == true) {
          timeInControllers[index].text = _formatTimeOfDay(selectedTime);
          _positionsList[index]['timeIn'] = timeInControllers[index].text;
        } else if (isFromIn == false && isFromManage == true) {
          timeEndControllers[index].text = _formatTimeOfDay(selectedTime);
          _positionsList[index]['timeOut'] = timeEndControllers[index].text;
        }

        if (isFromIn == true && isFromManage == false) {
          _fieldsList[index]["timeInController"].text =
              _formatTimeOfDay(selectedTime);
          timeInController.text = _formatTimeOfDay(selectedTime);
        } else if (isFromIn == false && isFromManage == false) {
          _fieldsList[index]["timeEndController"].text =
              _formatTimeOfDay(selectedTime);
          timeEndController.text = _formatTimeOfDay(selectedTime);
        }
      });
    }
  }
*/
  Future<void> _selectTime(
      BuildContext context, bool isFromIn, int index, bool isFromManage,
      {bool isFromAdditional = false, bool isFromCaledarPick = false}) async {
    TimeOfDay initialTime;
    if (isFromIn) {
      initialTime = selectedTimeIn ?? const TimeOfDay(hour: 0, minute: 0);
    } else {
      initialTime = selectedTimeOut ?? const TimeOfDay(hour: 12, minute: 0);
    }

    // final TimeOfDay? pickedTime = await showIntervalTimePicker(
    //   context: context,
    //   initialTime: initialTime,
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
        await timePickerDialog(initialTime: initialTime);

    if (pickedTime != null) {
      setState(() {
        selectedTime = pickedTime;
        final formattedTime = _formatTimeOfDay(selectedTime);
        if (isFromCaledarPick) {
          if (isFromIn) {
            // Apply Time In to all fields
            selectedTimeIn = pickedTime;
            bool isOverNightShift = _fieldsList[index]["isOvernight"].value;
            validateTime(isOverNightShift);
            for (var field in _fieldsList) {
              field['timeInController'].text = formattedTime;
            }
          } else {
            // Apply Time End to all fields
            selectedTimeOut = pickedTime;
            bool isOverNightShift = _fieldsList[index]["isOvernight"].value;
            validateTime(isOverNightShift);

            if (!isOverNightShift && !isTimeValid.value) {
              CustomWidgets.errorSnackBar(
                  content:
                      "Time out should be greater than or equal to  time in");
              return;
            }
            for (var field in _fieldsList) {
              field['timeEndController'].text = formattedTime;
            }
          }
        }

        if (isFromIn == true && isFromManage == true) {
          selectedTimeIn = pickedTime;
          bool isOverNightShift = _positionsList[index]["isOvernight"].value;
          validateTime(isOverNightShift);
          timeInControllers[index].text = _formatTimeOfDay(selectedTime);
          _positionsList[index]['timeIn'].value = timeInControllers[index].text;
          numberOfHoursControllers[index].text = '';
          _positionsList[index]['numberOfHours'] = "";
        } else if (isFromIn == false && isFromManage == true) {
          selectedTimeOut = pickedTime;
          bool isOverNightShift = _positionsList[index]["isOvernight"].value;
          validateTime(isOverNightShift);

          if (!isOverNightShift && isTimeValid.value == false) {
            CustomWidgets.errorSnackBar(
                content:
                    "Time out should be greater than or equal to  time in");
            return;
          }

          timeEndControllers[index].text = _formatTimeOfDay(selectedTime);
          _positionsList[index]['timeOut'].value =
              timeEndControllers[index].text;
          _positionsList[index]['isTBD'].value = false; // Clear TBD flag
          numberOfHoursControllers[index].text = '';
          _positionsList[index]['numberOfHours'] = "";
        }
        if (isFromAdditional) {
          if (isFromIn == true && isFromManage == false) {
            selectedTimeIn = pickedTime;
            bool isOverNightShift =
                _additionalEntriesList[index]["isOvernight"].value;
            validateTime(isOverNightShift);

            _additionalEntriesList[index]["timeInController"].text =
                _formatTimeOfDay(selectedTime);
            timeInController.text = _formatTimeOfDay(selectedTime);
          } else if (isFromIn == false && isFromManage == false) {
            selectedTimeOut = pickedTime;
            bool isOverNightShift =
                _additionalEntriesList[index]["isOvernight"].value;
            validateTime(isOverNightShift);

            if (!isOverNightShift && isTimeValid.value == false) {
              CustomWidgets.errorSnackBar(
                  content:
                      "Time out should be greater than or equal to  time in");
              return;
            }
            _additionalEntriesList[index]["timeEndController"].text =
                _formatTimeOfDay(selectedTime);
            timeEndController.text = _formatTimeOfDay(selectedTime);
          }
        } else {
          if (isFromIn == true && isFromManage == false) {
            selectedTimeIn = pickedTime;
            bool isOverNightShift = _fieldsList[index]["isOvernight"].value;
            validateTime(isOverNightShift);
            _fieldsList[index]["timeInController"].text =
                _formatTimeOfDay(selectedTime);
            timeInController.text = _formatTimeOfDay(selectedTime);
          } else if (isFromIn == false && isFromManage == false) {
            selectedTimeOut = pickedTime;

            bool isOverNightShift = _fieldsList[index]["isOvernight"].value;
            validateTime(isOverNightShift);

            if (!isOverNightShift && !isTimeValid.value) {
              CustomWidgets.errorSnackBar(
                  content:
                      "Time out should be greater than or equal to  time in");
              return;
            }

            _fieldsList[index]["timeEndController"].text =
                _formatTimeOfDay(selectedTime);
            timeEndController.text = _formatTimeOfDay(selectedTime);
          }
        }
      });
    }
  }

  TimeOfDay selectedTimeEdit = TimeOfDay.now();

  Future<void> _selectTimeEdit(BuildContext context, bool isFromIn) async {
    // final TimeOfDay? pickedTime = await showIntervalTimePicker(
    //     context: context,
    //     interval: 30,
    //     initialTime: selectedTimeEdit,
    //     visibleStep: VisibleStep.thirtieths,
    //     builder: (BuildContext? context, Widget? child) {
    //       return MediaQuery(
    //         data:
    //             MediaQuery.of(context!).copyWith(alwaysUse24HourFormat: false),
    //         child: child!,
    //       );
    //     });
    final TimeOfDay? pickedTime =
        await timePickerDialog(initialTime: selectedTimeEdit);

    if (pickedTime != null) {
      setState(() {
        selectedTimeEdit = pickedTime;

        if (isFromIn) {
          timeInEditController.text = _formatTimeOfDay(selectedTimeEdit);
        } else {
          timeEndEditController.text = _formatTimeOfDay(selectedTimeEdit);
        }
      });
    }
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    final format = MaterialLocalizations.of(context).formatTimeOfDay;
    return format(time);
  }

  // hitAddPositionApi() async {
  //   if ((buildYourEventController.positionData.value.sId ?? "").isEmpty) {
  //     CustomWidgets.errorSnackBar(content: "Please select position");
  //     return;
  //   }
  //   if (positionStartDateController.text.trim().isEmpty) {
  //     CustomWidgets.errorSnackBar(content: "Please select start date");
  //     return;
  //   }
  //   if (timeInController.text.trim().isEmpty) {
  //     CustomWidgets.errorSnackBar(content: "Please select time in");
  //     return;
  //   }
  //   if (timeEndController.text.trim().isEmpty) {
  //     CustomWidgets.errorSnackBar(content: "Please select time end");
  //     return;
  //   }
  //   if (quantityController.text.trim().isEmpty) {
  //     CustomWidgets.errorSnackBar(content: "Please enter quantity");
  //     return;
  //   }
  //   // if (additionalCommentController.text.trim().isEmpty) {
  //   //   CustomWidgets.errorSnackBar(content: "Please enter additional comment");
  //   //   return;
  //   // }
  //   String startDate = DateFormat('yyyy-MM-dd').format(DateFormat('E MM/dd/yyyy')
  //       .parse(positionStartDateController.text.trim()));
  //   String timeIn = CustomWidgets.convertToUtc(
  //       timeInController.text.trim(),
  //       DateTime.parse(startDate),
  //       submittedEventsController.eventTimeZone.value);
  //   String timeOut = CustomWidgets.convertToUtc(
  //       timeEndController.text.trim(),
  //       DateTime.parse(startDate),
  //       submittedEventsController.eventTimeZone.value);
  //   // String timeIn = CustomWidgets.combineDateAndTime(
  //   //     startDate, timeInController.text.toString());
  //   // String timeOut = CustomWidgets.combineDateAndTime(
  //   //     startDate, timeEndController.text.toString());

  //   var map = {
  //     "positionId": buildYourEventController.positionData.value.sId ?? "",
  //     "positionName":
  //         buildYourEventController.positionData.value.positionName ?? "",
  //     "startDate": startDate,
  //     "numberOfHours": submittedEventsController.isTBDEnable.value == true
  //         ? numberOfHoursController.text.trim()
  //         : null,
  //     "timeIn":
  //         submittedEventsController.isTBDEnable.value == true ? "TBD" : timeIn,
  //     "timeOut":
  //         submittedEventsController.isTBDEnable.value == true ? "TBD" : timeOut,
  //     "quantity": int.parse(quantityController.text.trim()),
  //     "complexity": buildYourEventController.complexity.value.toLowerCase(),
  //     "selectOption": buildYourEventController.radioOption.value == 0
  //         ? "meal provided"
  //         : "1 hour walk away",
  //     "additionalComments": additionalCommentController.text.trim(),
  //     "attire": buildYourEventController.attire.value
  //   };

  //   CustomWidgets.showLoader();

  //   await DioClient()
  //       .put(
  //           "${ApiUrls.addPositionV3}/${submittedEventsController.sessionsList.first.sId ?? ""}",
  //           map)
  //       .then((value) async {
  //     Get.back();
  //     if (value != null) {
  //       var response = SingleResponse<PositionsInfoModel>.fromJson(
  //         value.data,
  //         (json) => PositionsInfoModel.fromJson(json),
  //       );
  //       if ((response.message ?? "") == "Positions added successfully") {
  //         UserModel userModel = Get.find<Storage>().restoreUserData();
  //         await DioClient().put(
  //             "${ApiUrls.addLog}/${submittedEventsController.eventId.value}", {
  //           "actionById": userModel.id,
  //           "positionId": buildYourEventController.positionData.value.sId,
  //           "description":
  //               "${buildYourEventController.positionData.value.positionName} position is added"
  //         });
  //         Get.back();
  //         positionStartDateController.text = "";
  //         timeInController.text = "";
  //         timeEndController.text = "";
  //         quantityController.text = "";
  //         attireController.text = "";
  //         additionalCommentController.text = "";
  //         buildYourEventController.positionData.value =
  //             Positions(positionName: "");

  //         CustomWidgets.successSnackBar(content: "Position Added");
  //         buildYourEventController.positionDataList.clear();
  //         buildYourEventController.attire.value = "";
  //         numberOfHoursController.text = "";
  //         submittedEventsController.isTBDEnable(false);
  //         submittedEventsController.isPickTimeEnable(true);
  //         for (Position positionData
  //             in (response.data?.session?.position ?? [])) {
  //           buildYourEventController.positionDataList
  //               .addAll(positionData.positionData ?? []);
  //         }
  //         submittedEventsController.hitGetSessionsApi();
  //         submittedEventsController.specificPosition.refresh();
  //       } else {
  //         CustomWidgets.errorSnackBar(content: response.message.toString());
  //       }
  //     }
  //   });
  // }

  hitAddPositionApi(dynamic fields,
      {String? startDate,
      String? endDate,
      List<dynamic>? additionalEntries}) async {
    String eventTimeZone = submittedEventsController
            .newRequestDetailModel.value.eventData?.eventTimeZone ??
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
    // Helper function to process a list of items
    void processItems(
        List<dynamic> items, List<bool> tbdList, bool isAdditional) {
      for (int index = 0; index < items.length; index++) {
        var item = items[index];
        log("${isAdditional ? 'additionalEntries' : 'fields'} length: ${items.length}");
        log("${isAdditional ? 'isAdditionalTBDEnables1' : 'isTBDEnables1'} length: ${tbdList.length}");

        if (index >= tbdList.length) {
          log("Error: TBD list too short for index $index in ${isAdditional ? 'additionalEntries' : 'fields'}");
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
          // Use only the specific startDate from additionalEntries
          datesToProcess = [
            DateFormat('yyyy-MM-dd').format(DateFormat('E MM/dd/yyyy')
                .parse(item['startDateController'].text))
          ];
        } else {
          // Use all session dates for fields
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
                  DateTime.parse(startDate), eventTimeZone ?? "");

              timeOut = CustomWidgets.convertToUtc(
                  item['timeEndController'].text,
                  DateTime.parse(startDate),
                  eventTimeZone ?? "");

              // Convert time strings to DateTime objects for comparison
              DateTime parsedTimeIn =
                  DateFormat("hh:mm a").parse(item['timeInController'].text);
              DateTime parsedTimeOut =
                  DateFormat("hh:mm a").parse(item['timeEndController'].text);

// Get overnight shift value
              bool isOverNightShift = item['isOvernight'].value;

// Validation: TimeOut should be greater than or equal to TimeIn if NOT an overnight shift
              if (!isOverNightShift && parsedTimeOut.isBefore(parsedTimeIn)) {
                CustomWidgets.errorSnackBar(
                    content:
                        "Time Out must be greater than or equal to Time In");
                return;
              }
            } else {
              if (item["numberOfHoursController"].text.trim().isEmpty) {
                CustomWidgets.errorSnackBar(content: "Please enter quantity");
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
              "additionalComments": additionalCommentController.text.trim(),
              "attire": buildYourEventController.attire.value,
              'overNightShift': item['isOvernight'].value
            });
          }
        }
      }
    }

    // Process fields with isTBDEnables1
    if (fields.isNotEmpty) {
      processItems(fields, buildYourEventController.isTBDEnables1, false);
    }

    // Process additionalEntries with isAdditionalTBDEnables1 (if provided)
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

    // log("Map $map");
    CustomWidgets.showLoader();
    await DioClient()
        .post(
            "${ApiUrls.addMultiplePositions}/${submittedEventsController.sessionId.value}",
            map)
        .then((value) async {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = SingleResponse<PositionsInfoModel>.fromJson(
          value.data,
          (json) => PositionsInfoModel.fromJson(json),
        );
        if (response.success ?? false) {
          UserModel userModel = Get.find<Storage>().restoreUserData();
          await DioClient().put(
              "${ApiUrls.addLog}/${submittedEventsController.eventId.value}", {
            "actionById": userModel.id,
            "positionId": buildYourEventController.positionData.value.sId,
            "description":
                "${buildYourEventController.positionData.value.positionName} position is added"
          });

          positionStartDateController.text = "";
          timeInController.text = "";
          timeEndController.text = "";
          quantityController.text = "";
          attireController.text = "";
          additionalCommentController.text = "";
          buildYourEventController.positionData.value =
              Positions(positionName: "");
          Get.back();
          CustomWidgets.successSnackBar(content: "Position Added");
          buildYourEventController.positionDataList.clear();
          buildYourEventController.attire.value = "";
          isOverNightShift(false);
          numberOfHoursController.text = "";
          buildYourEventController.isTBDEnable(false);
          buildYourEventController.isPickTimeEnable(true);
          submittedEventsController.isTBDEnable(false);
          submittedEventsController.isPickTimeEnable(true);
          buildYourEventController.addAllDatesofSession(false);
          _clearFields();
          _clearAllDates();
          timeEndController.clear();
          timeInController.clear();
          quantityController.clear();
          numberOfHoursController.clear();
          overnight = false;
          buildYourEventController.attire.value = "";
          buildYourEventController.complexity.value = "";

          Get.back();
          submittedEventsController.hitGetSessionPositions(
              submittedEventsController.sessionId.value);
          submittedEventsController.specificPosition.refresh();
          submittedEventsController.hitGetActionRequiredDetailApi(eventId,
              hideLoader: false);
          clientConfigController.hitGetSessionsApi(eventIds: eventId ?? "");

          clientConfigController.sessionsList.refresh();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
          Get.back();
        }
      }
    }).catchError((e) {
      CustomWidgets.hideLoader();
      CustomWidgets.errorSnackBar(content: e.toString());
    });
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

  hitAddPositionFromManagePositionApi(dynamic fileds) async {
    String eventTimeZone = submittedEventsController
            .newRequestDetailModel.value.eventData?.eventTimeZone ??
        "UTC";
    List positions = [];

    for (int index = 0; index < _positionsList.length; index++) {
      final position = _positionsList[index];

      // String startDate = DateFormat('yyyy-MM-dd')
      //     .format(DateFormat('E MM/dd/yyyy').parse(position['date']));

      String startDateInput = position['date'];

      log('Time In : ${position['numberOfHours']}');

      String timeIn = "";
      String timeOut = "";

      if ((position["sId"] ?? "").isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please select position");
        return;
      }
      if (position["date"].isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please select start date");
        return;
      }
      String startDate = isDateInFormat(startDateInput)
          ? startDateInput // Keep as is if already in MM/dd/yyyy
          : DateFormat('yyyy-MM-dd')
              .format(DateFormat('E MM/dd/yyyy').parse(startDateInput));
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
        log(position['numberOfHours']);
        if (position['numberOfHours'].isEmpty) {
          CustomWidgets.errorSnackBar(content: "Please enter number of hours");
          return;
        }
      }

      if (position["quantity"].isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter quantity");
        return;
      }
      if (position["isTBD"].value == true) {
      } else {
        // Convert time strings to DateTime objects for comparison
        DateTime parsedTimeIn =
            DateFormat("hh:mm a").parse(position['timeIn'].value);
        DateTime parsedTimeOut =
            DateFormat("hh:mm a").parse(position['timeOut'].value);

// Get overnight shift value
        bool isOverNightShift = position['isOvernight'].value;

// Validation: TimeOut should be greater than or equal to TimeIn if NOT an overnight shift
        if (!isOverNightShift && parsedTimeOut.isBefore(parsedTimeIn)) {
          CustomWidgets.errorSnackBar(
              content: "Time Out must be greater than or equal to Time In");
          return;
        }
        timeIn = CustomWidgets.convertToUtc(position['timeIn'].value,
            DateTime.parse(startDate), eventTimeZone ?? "");
        timeOut = CustomWidgets.convertToUtc(position['timeOut'].value,
            DateTime.parse(startDate), eventTimeZone ?? "");
      }

      positions.add(({
        "positionId": position["sId"] ?? "",
        "positionName": position["position"] ?? "",
        "isBackupPosition": position["isBackupPosition"],
        "startDate": startDate,
        "numberOfHours":
            position["isTBD"].value == true ? position['numberOfHours'] : null,
        "timeIn": position["isTBD"].value == true ? "TBD" : timeIn,
        "timeOut": position["isTBD"].value == true ? "TBD" : timeOut,
        // "timeIn": timeIn,
        // "timeOut": timeOut,
        "quantity": int.parse(position["quantity"]),
        "complexity": position['complexity']
            .value
            .toLowerCase(), //buildYourEventController.complexity.value.toLowerCase(),
        "selectOption": position['mealOption'].value == -1
            ? "NA"
            : position['mealOption'].value == 0
                ? "meal provided"
                : "1 hour walk away",
        "overNightShift": position['isOvernight'].value,
        "additionalComments":
            position['comments'], //additionalCommentController.text.trim(),
        "attire":
            position['attire'].value, //buildYourEventController.attire.value
      }));
    }

    var map = {
      "positions": positions,
    };

    // log(map);

    CustomWidgets.showLoader();

    await DioClient()
        .post(
            "${ApiUrls.addMultiplePositions}/${submittedEventsController.sessionId.value}",
            map)
        .then((value) async {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = SingleResponse<PositionsInfoModel>.fromJson(
          value.data,
          (json) => PositionsInfoModel.fromJson(json),
        );
        if (response.success ?? false) {
          Get.back();

          positionStartDateController.text = "";
          timeInController.text = "";
          timeEndController.text = "";
          quantityController.text = "";
          attireController.text = "";
          additionalCommentController.text = "";
          buildYourEventController.positionData.value =
              Positions(positionName: "");

          CustomWidgets.successSnackBar(content: "Position Added");
          buildYourEventController.positionDataList.clear();
          buildYourEventController.attire.value = "";

          _clearFields();
          _clearAllDates();

          timeEndController.clear();
          timeInController.clear();
          quantityController.clear();
          numberOfHoursController.clear();
          overnight = false;
          buildYourEventController.attire.value = "";
          buildYourEventController.complexity.value = "";
          buildYourEventController.isTBDEnable(false);
          buildYourEventController.isPickTimeEnable(true);
          buildYourEventController.addAllDatesofSession(false);
          submittedEventsController.hitGetSessionPositions(
              submittedEventsController.sessionId.value);
          submittedEventsController.specificPosition.refresh();
          submittedEventsController.hitGetActionRequiredDetailApi(eventId,
              hideLoader: false);
          clientConfigController.hitGetSessionsApi(eventIds: eventId ?? "");

          clientConfigController.sessionsList.refresh();
          buildYourEventController.selectedPositions.clear();
          Get.back();
          submittedEventsController.newRequestPositionDetailsList.refresh();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    }).catchError((e) {
      CustomWidgets.hideLoader();
      CustomWidgets.errorSnackBar(content: e.toString());
    });
  }

/* old code
  void _showEditMultiplePositionDialog(List<PositionsDetails> model) {
    // positionStartDateEditController.text =
    //     CustomWidgets.formattedStringDateYy(startDate ?? "");
    // timeInEditController.text =
    //     CustomWidgets.utcToTimezone(model.timeIn ?? "");
    // timeEndEditController.text =
    //     CustomWidgets.utcToTimezone(model.timeOut ?? "");
    // quantityEditController.text = (model.quantity ?? 0).toString();
    // buildYourEventController.complexityEdit.value = model.complexity ?? "";

    // log(model.selectOption ?? "");

    // if ((model.selectOption ?? "").contains("meal") ||
    //     (model.selectOption ?? "").contains("Meal")) {
    //   buildYourEventController.radioOptionEdit.value = 0;
    // } else {
    //   buildYourEventController.radioOptionEdit.value = 1;
    // }
    // buildYourEventController.attireEdit.value = model.attire ?? "";
    // additionalEditCommentController.text = model.additionalComments ?? "";

    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Obx(() {
          String positionNames;
          String positionName;
          if (model.length > 2) {
            positionNames =
                model.take(2).map((pos) => pos.positionName ?? "").join(', ') +
                    ' and other ${model.length - 2}';
          } else {
            positionNames =
                model.map((pos) => pos.positionName ?? "").join(', ');
          }
          positionName = model.map((pos) => pos.positionName ?? "").join(', ');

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
                    Center(
                      child: CustomText(
                        text: "Edit Multiple Position",
                        fontWeight: FontWeight.w400,
                        textAlign: TextAlign.center,
                        textColor: whiteColor,
                        textSize: 14,
                      ),
                    ),
                    SizedBox(
                      height: 1.5.h,
                    ),
                    // SizedBox(
                    //   width: double.infinity,
                    //   child: AbsorbPointer(
                    //     absorbing: true,
                    //     child: CustomSearchableDropdown(
                    //       items: onboardingController.positionsList,
                    //       selectedPositionModel:
                    //           Positions(positionName: model.positionName ?? ""),
                    //       onChanged: (value) {
                    //         buildYourEventController.selectedPositions.value =
                    //             value;
                    //       },
                    //       isDisableText: true,
                    //     ),
                    //   ),
                    // ),

                    Center(
                      child: CustomText(
                        text: "(${positionNames})" ?? "",
                        fontWeight: FontWeight.w400,
                        textAlign: TextAlign.center,
                        textColor: whiteColor,
                        textSize: 12,
                      ),
                    ),
                    SizedBox(
                      height: 0.5.h,
                    ),
                    InkWell(
                      onTap: () {
                        _selectDatePositionEdit(
                            context, true, startDate, endDates);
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
                            _selectTimeEdit(context, true);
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
                            _selectTimeEdit(context, false);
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
                        // Expanded(
                        //     child: CustomTextField(
                        //   controller: quantityEditController,
                        //   heading: "Quantity",
                        //   textInputType: TextInputType.number,
                        //   hintText: "0",
                        //   enabled: false,
                        //   isDisableText: true,
                        // )),
                        // SizedBox(
                        //   width: 3.w,
                        // ),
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
                        CustomText(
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
                    CustomText(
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
                      height: 1.5.h,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: CustomButton(
                              onTap: () {
                                // Get.back();
                                // hitUpdatePositionApi(model, model.sId ?? "",
                                //     model.positionName ?? "", index, data.sId!);
                                for (var pos in model) {
                                  if (timeEndEditController.text
                                          .trim()
                                          .isNotEmpty &&
                                      timeInEditController.text
                                          .trim()
                                          .isNotEmpty) {
                                  } else if (pos.timeIn!.contains("TBD") ||
                                      pos.timeOut!.contains("TBD")) {
                                    CustomWidgets.errorSnackBar(
                                        content:
                                            "Time in and time out are required with a TBD position!");
                                    return;
                                  }
                                }

                                hitUpdateMultiplePositionApi(
                                    model,
                                    "",
                                    positionName,
                                    submittedEventsController.sessionId.value);
                              },
                              color: pinkColor,
                              title: "Save"),
                        ),
                        SizedBox(
                          width: 2.w,
                        ),
                        Expanded(
                          child: CustomStrokeBtn(
                              onTap: () {
                                positionStartDateEditController.clear();
                                timeInEditController.clear();
                                timeEndEditController.clear();
                                buildYourEventController.complexityEdit.value =
                                    "None";
                                buildYourEventController.radioOptionEdit(-1);
                                isOverNightShift.value = false;
                                buildYourEventController.attireEdit.value = "";
                                buildYourEventController
                                    .isAllPositionEnable(false);

                                buildYourEventController.positionsSelection
                                    .clear();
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
*/
  RxBool isEmailSentContClient = false.obs;

  /// Edit position
  void _showUpdatePositionDialog(dynamic model, int index) {
    positionStartDateEditController.text =
        CustomWidgets.formattedStringDateYy(model.startDate ?? "");
    timeInEditController.text = CustomWidgets.utcToTimezone(
        model.timeIn ?? "", submittedEventsController.eventTimeZone.value);
    timeEndEditController.text = CustomWidgets.utcToTimezone(
        model.timeOut ?? "", submittedEventsController.eventTimeZone.value);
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
              // height: 68.h,
              margin: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                  color: blackColor,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: pinkColor, width: 1)),
              padding: const EdgeInsets.all(15),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 0.5.h,
                    ),
                    Center(
                      child: CustomText(
                        text: "Edit Position (${model.positionName ?? ""})",
                        fontWeight: FontWeight.w400,
                        textAlign: TextAlign.center,
                        textColor: whiteColor,
                        textSize: 14,
                      ),
                    ),
                    SizedBox(
                      height: 1.5.h,
                    ),
                    /*
                SizedBox(
                  width: double.infinity,
                  child: CustomSearchableDropdown(
                    items: onboardingController.positionsList,
                    onChanged: (value) {
                      buildYourEventController.positionData.value = value;
                    },
                  ),
                ),*/
                    SizedBox(
                      height: 0.5.h,
                    ),
                    InkWell(
                      onTap: () {
                        _selectDatePositionEdit(
                            context, true, startDate, endDates);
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
                            _selectTimeEdit(context, true);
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
                            _selectTimeEdit(context, false);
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
                        /* Expanded(
                        child: CustomTextField(
                          controller: quantityEditController,
                          heading: "Quantity",
                          textInputType: TextInputType.number,
                          hintText: "0",
                        )),
                    SizedBox(
                      width: 3.w,
                    ),*/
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
                        log("$value");
                        buildYourEventController.attireEdit.value = value ?? "";
                      },
                      heading: "Attire",
                      selectedValue: buildYourEventController.attireEdit.value,
                      suggestion: "Select Attire",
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
                            hitUpdatePositionApi(
                                model, model.positionName ?? "", index);
                          },
                          color: pinkColor,
                          title: "Update",
                          textSize: 12,
                        )),
                        SizedBox(
                          width: 4.w,
                        ),
                        Expanded(
                            child: CustomStrokeBtn(
                                onTap: () {
                                  isOverNightShift(false);
                                  buildYourEventController.radioOptionEdit(-1);
                                  Get.back();
                                },
                                title: "Cancel"))
                      ],
                    ),
                    // SizedBox(
                    //   height: 1.5.h,
                    // ),
                    // Divider(
                    //   color: pinkColor,
                    //   height: 2.h,
                    // ),
                    // SizedBox(
                    //   height: 1.5.h,
                    // ),
                    // CustomButton(
                    //     onTap: () {
                    //       Get.back();
                    //       _showDeletePositionDialog(model, index);
                    //     },
                    //     color: pinkColor,
                    //     title: "Delete")
                  ],
                ),
              ),
            );
          })),
    );
  }

/*
  hitUpdateMultiplePositionApi(List<PositionsDetails> model, String positionId,
      String positionName, String sid) async {
    /// On Update Time this should be not required.
    /* if ((buildYourEventController.positionData.value.sId ?? "").isEmpty) {
      log("Position id :: ${buildYourEventController.positionData.value.sId ?? ""}");
      CustomWidgets.errorSnackBar(content: "Please select position");
      return;
    }*/
    // if (positionStartDateEditController.text.trim().isEmpty) {
    //   CustomWidgets.errorSnackBar(content: "Please select start date");
    //   return;
    // }
    // if (timeInEditController.text.trim().isEmpty) {
    //   CustomWidgets.errorSnackBar(content: "Please select time in");
    //   return;
    // }
    // if (timeEndEditController.text.trim().isEmpty) {
    //   CustomWidgets.errorSnackBar(content: "Please select time end");
    //   return;
    // }
    // if (quantityEditController.text.trim().isEmpty) {
    //   CustomWidgets.errorSnackBar(content: "Please enter quantity");
    //   return;
    // }
    // if (additionalEditCommentController.text.trim().isEmpty) {
    //   CustomWidgets.errorSnackBar(content: "Please enter additional comment");
    //   return;
    // }

    String eventTimezone = submittedEventsController
            .newRequestDetailModel.value.eventData?.eventTimeZone ??
        submittedEventsController.eventTimezone.value;

    String? startDate;

    if (positionStartDateEditController.text.isNotEmpty) {
      startDate = DateFormat('yyyy-MM-dd').format(DateFormat('E MM/dd/yyyy')
          .parse(positionStartDateEditController.text.trim()));
    }
    String? timeIn;
    String? timeOut;
    if (timeInEditController.text.isNotEmpty) {
      timeIn = CustomWidgets.convertToUtc(
          timeInEditController.text.trim(),
          DateTime.parse(startDate ?? DateTime.now().toString()),
          eventTimezone);
    }
    if (timeEndEditController.text.isNotEmpty) {
      timeOut = CustomWidgets.convertToUtc(
          timeEndEditController.text.trim(),
          DateTime.parse(startDate ?? DateTime.now().toString()),
          eventTimezone);
    }

    // String timeIn = CustomWidgets.combineDateAndTime(
    //     startDate, timeInEditController.text.toString());
    // String timeOut = CustomWidgets.combineDateAndTime(
    //     startDate, timeEndEditController.text.toString());

    // var map = {
    //   "id": model.sId ?? "",
    //   "positionId": model.positionId ?? "",
    //   "positionName": model.positionName ?? "",
    //   "startDate": startDate,
    //   "timeIn": timeIn,
    //   "timeOut": timeOut,
    //   "quantity": int.parse(quantityEditController.text.trim()),
    //   "complexity": buildYourEventController.complexityEdit.value.toLowerCase(),
    //   "selectOption": buildYourEventController.radioOptionEdit.value == 0
    //       ? "meal provided"
    //       : "1 hour walk away",
    //   "additionalComments": additionalEditCommentController.text.trim(),
    //   "attire": buildYourEventController.attireEdit.value
    // };
    // List<dynamic> fieldToUpdate = [];
    // List<dynamic> ids = [];
    List<dynamic> positionIds = [];
    List positions = [];

    for (var item in model) {
      // ids.add({"id": item.sId, "sessionId": sid});
      positionIds.add(item.positionId);
    }

    // fieldToUpdate.add({"fieldToUpdate": "startDate", "newValue": startDate});
    // if (timeIn != null) {
    //   fieldToUpdate.add({"fieldToUpdate": "timeIn", "newValue": timeIn});
    // }
    // if (timeOut != null) {
    //   fieldToUpdate.add({"fieldToUpdate": "timeOut", "newValue": timeOut});
    // }
    // fieldToUpdate.add({
    //   "fieldToUpdate": "complexity",
    //   "newValue": buildYourEventController.complexityEdit.value.toLowerCase()
    // });
    // fieldToUpdate.add({
    //   "fieldToUpdate": "selectOption",
    //   "newValue": buildYourEventController.radioOptionEdit.value == 0
    //       ? "meal provided"
    //       : "1 hour walk away"
    // });
    for (var data in model) {
      positions.add(({
        "id": data.sId ?? "",
        "positionName": data.positionName ?? "",
        "startDate": startDate ?? data.startDate,
        // "numberOfHours": submittedEventsController.isTBDEnable.value == true
        //     ? numberOfHoursController.text.trim()
        //     : null,
        "timeIn": timeIn ?? data.timeIn,
        "timeOut": timeOut ?? data.timeOut,
        "complexity": buildYourEventController.complexity.isEmpty
            ? data.complexity
            : buildYourEventController.complexity.value.toLowerCase(),
        "selectOption": buildYourEventController.radioOption.value == -1
            ? data.selectOption
            : buildYourEventController.radioOption.value == 0
                ? "meal provided"
                : "1 hour walk away",
        "additionalComments": additionalCommentController.text.isEmpty
            ? ""
            : additionalCommentController.text.trim(),
        "attire": buildYourEventController.attireEdit.value.isEmpty
            ? data.attire
            : buildYourEventController.attireEdit.value,
        "overNightShift": isOverNightShift.value == false
            ? data.overNightShift
            : isOverNightShift.value,
      }));
      // log(data);
    }
    var map = {
      // "fieldsToUpdate": fieldToUpdate,
      // "ids": ids,
      "positions": positions,
    };
    log(map);

    CustomWidgets.showLoader();
    await DioClient()
        .put("${ApiUrls.updateMultiplePositions}?sessionId=$sid", map)
        .then((value) async {
      Get.back();
      if (value != null) {
        UserModel userModel = Get.find<Storage>().restoreUserData();

        await DioClient().put(
          "${ApiUrls.addEditLog}/${submittedEventsController.eventId.value}",
          {
            "actionById": userModel.id,
            "description": "$positionName position(s)  are  edited.",
            "extraValues": {"editingMultiplePositions": true},
            "positionIds": positionIds,
            "previousValues": {},
            "updatedValues": {}
          },
        );

        WidgetsBinding.instance.addPostFrameCallback((_) async {
          submittedEventsController.hitGetSessionPositions(
              submittedEventsController.sessionId.value);
          Get.back();
        });
        Get.back();
        buildYourEventController.isAllPositionEnable(false);
        timeInEditController.clear();
        timeEndEditController.clear();
        positionStartDateEditController.clear();
        buildYourEventController.attireEdit.value = "";
        buildYourEventController.radioOptionEdit.value = -1;
        isOverNightShift(false);

        buildYourEventController.positionsSelection.clear();

        await Future.delayed(const Duration(milliseconds: 400));
        CustomWidgets.successSnackBar(content: "Position's updated");

        // model.positionName = model.positionName;
        // model.startDate = positionStartDateEditController.text.trim();
        // final timeIn = CustomWidgets.utcToTimezone(timeInEditController.text.trim(), eventTimezone);
        // model.timeIn = timeIn;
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
*/

  hitUpdatePositionApi(dynamic model, String positionName, int index) async {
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

    String startDate = positionStartDateEditController.text.trim();
    log(startDate);
    // String timeIn = CustomWidgets.combineDateAndTime(
    //     startDate, timeInEditController.text.toString());
    // String timeOut = CustomWidgets.combineDateAndTime(
    //     startDate, timeEndEditController.text.toString());
    startDate = DateFormat('yyyy-MM-dd')
        .format(DateFormat('E MM/dd/yyyy').parse(startDate));
    String timeIn = CustomWidgets.convertToUtc(
        timeInEditController.text.trim(),
        DateTime.parse(startDate),
        submittedEventsController.eventTimeZone.value);
    String timeOut = CustomWidgets.convertToUtc(
        timeEndEditController.text.trim(),
        DateTime.parse(startDate),
        submittedEventsController.eventTimeZone.value);

    List positions = [];
    positions.add({
      "id": number == 3 || number == 0 ? model.Id ?? "" : model.sId ?? "",
      "positionId": model.positionId ?? "",
      "positionName": model.positionName ?? "",
      "startDate": startDate,
      "timeIn": timeIn,
      "timeOut": timeOut,
      "quantity": int.parse(quantityEditController.text.trim()),
      "complexity": buildYourEventController.complexityEdit.value.toLowerCase(),
      "selectOption": buildYourEventController.radioOptionEdit.value == -1
          ? "NA"
          : buildYourEventController.radioOptionEdit.value == 0
              ? "meal provided"
              : "1 hour walk away",
      "additionalComments": additionalEditCommentController.text.trim(),
      "attire": buildYourEventController.attireEdit.value,
      "overNightShift": isOverNightShift.value,
      "numberOfHours": "",
    });

    var map = {
      // "id": model.sId ?? "",
      // "positionId": model.positionId ?? "",
      // "positionName": model.positionName ?? "",
      // "startDate": startDate,
      // "timeIn": timeIn,
      // "timeOut": timeOut,
      // "quantity": int.parse(quantityEditController.text.trim()),
      // "complexity": buildYourEventController.complexityEdit.value.toLowerCase(),
      // "selectOption": buildYourEventController.radioOptionEdit.value == 0
      //     ? "meal provided"
      //     : "1 hour walk away",
      // "additionalComments": additionalEditCommentController.text.trim(),
      // "attire": buildYourEventController.attireEdit.value,
      // "overNightShift": isOverNightShift.value
      "positions": positions,
      "isEmail_Sent_Cont_Client": isEmailSentContClient.value
    };

    CustomWidgets.showLoader();
    await DioClient()
        .put(
            "${ApiUrls.updateMultiplePositions}/?sessionId=${submittedEventsController.sessionId.value}",
            map)
        .then((value) async {
      CustomWidgets.hideLoader();
      if (value != null) {
        Get.back();

        UserModel userModel = Get.find<Storage>().restoreUserData();
        Map previousValues = {};
        Map updatedValues = {};

        if (model.startDate != startDate) {
          previousValues["startDate"] = model.startDate;
          updatedValues["startDate"] = startDate;
        }
        if (model.timeIn != timeIn) {
          previousValues["timeIn"] = model.timeIn;
          updatedValues["timeIn"] = timeIn;
        }
        if (model.timeOut != timeOut) {
          previousValues["timeOut"] = model.timeOut;
          updatedValues["timeOut"] = timeOut;
        }
        if (model.quantity != int.parse(quantityEditController.text.trim())) {
          previousValues["quantity"] = model.quantity;
          updatedValues["quantity"] =
              int.parse(quantityEditController.text.trim());
        }
        if (model.complexity !=
            buildYourEventController.complexityEdit.value.toLowerCase()) {
          previousValues["complexity"] = model.complexity;
          updatedValues["complexity"] =
              buildYourEventController.complexityEdit.value.toLowerCase();
        }
        if (model.selectOption !=
            (buildYourEventController.radioOptionEdit.value == 0
                ? "meal provided"
                : "1 hour walk away")) {
          previousValues["selectOption"] = model.selectOption;
          updatedValues["selectOption"] =
              buildYourEventController.radioOptionEdit.value == 0
                  ? "meal provided"
                  : "1 hour walk away";
        }
        if (model.additionalComments !=
            additionalEditCommentController.text.trim()) {
          previousValues["additionalComments"] = model.additionalComments;
          updatedValues["additionalComments"] =
              additionalEditCommentController.text.trim();
        }
        if (model.attire != buildYourEventController.attireEdit.value) {
          previousValues["attire"] = model.attire;
          updatedValues["attire"] = buildYourEventController.attireEdit.value;
        }

        log("previousValues: $previousValues");
        log("updatedValues: $updatedValues");
        if (previousValues.isNotEmpty && updatedValues.isNotEmpty) {
          await DioClient().put(
              "${ApiUrls.addLog}/${submittedEventsController.eventId.value}", {
            "actionById": userModel.id,
            "sessionId": submittedEventsController.sessionId.value,
            "positionId": number == 3 || number == 0 ? model.Id : model.sId,
            "description": "${model.positionName} position is edited",
            "previousValues": previousValues,
            "updatedValues": updatedValues,
          });
        }
        var map = {
          "isEventEditedAfterEstimate": true,
        };
        await DioClient()
            .patch(
                "${ApiUrls.isEventEditedAfterEstimate}/${submittedEventsController.eventId.value}",
                map)
            .then((value) {});
        buildYourEventController.attireEdit.value = "";
        CustomWidgets.successSnackBar(content: "Position updated");
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          submittedEventsController.hitGetSessionPositions(
              submittedEventsController.sessionId.value);
          Get.back();
        });
        submittedEventsController.specificPosition.refresh();
        submittedEventsController.hitGetSpecificEventApi2(hideLoader: true);
      }
    });
  }

  void _showDeletePositionDialog(PositionsDetails model, int index) {
    CustomAlertDialog.showDelayedDeleteDialog(
      color: redColor,
      title: "Delete",
      subTitle: "Are you sure you want to delete this position?",
      onTap: () async {
        var map = {
          "positions": [
            {
              "sessionId": "${submittedEventsController.sessionId.value}",
              "id": "${model.sId ?? ""}"
            }
          ],
          "anyway": false
        };
        Get.back();
        CustomWidgets.showLoader();
        await DioClient()
            .put(
                "${ApiUrls.deleteMultiplePositions}?eventId=$eventId",
                // "${ApiUrls.deletePosition}/?sessionId=${submittedEventsController.sessionId.value}&id=${model.sId ?? ""}",
                map)
            .then((value) async {
          // Delete log
          UserModel userModel = Get.find<Storage>().restoreUserData();
          await DioClient().put(
              "${ApiUrls.addLog}/${submittedEventsController.eventId.value}", {
            "actionById": userModel.id,
            "positionId": model.sId,
            "description": "${model.positionName} position is deleted"
          });
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            submittedEventsController.hitGetSessionPositions(
                submittedEventsController.sessionId.value);
            // Get.back();
          });
          CustomWidgets.hideLoader();
          if (value != null) {
            if (value.statusCode == 200) {
              var map = {
                "isEventEditedAfterEstimate": true,
              };
              await DioClient()
                  .patch(
                      "${ApiUrls.isEventEditedAfterEstimate}/${submittedEventsController.eventId.value}",
                      map)
                  .then((value) {});

              submittedEventsController.specificPosition.removeAt(index);
              submittedEventsController.specificPosition.refresh();
              clientConfigController.hitGetSessionsApi(eventIds: eventId ?? "");
              submittedEventsController.hitGetSpecificEventApi2(
                  hideLoader: true);
            }
          }
        });
      },
    );
  }

  /// add Additional Entry
  void _addNewAdditionalField({Map<String, dynamic>? fieldData}) {
    setState(() {
      // Add a new entry to the list with fresh/default values
      _additionalEntriesList.add({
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
        "Comments": additionalCommentController.text
      });
      int currentIndex = _additionalEntriesList.length - 1;

      if (fieldData != null) {
        // Copy previous field values for PickTime and TBD
        bool previousPickTimeEnable = buildYourEventController
            .isAdditionalPickTimeEnables1[currentIndex - 1];
        bool previousTBDEnable =
            buildYourEventController.isAdditionalTBDEnables1[currentIndex - 1];

        buildYourEventController.isAdditionalPickTimeEnables1
            .add(previousPickTimeEnable);
        buildYourEventController.isAdditionalTBDEnables1.add(previousTBDEnable);
      } else {
        // Default values when adding a new field
        buildYourEventController.isAdditionalPickTimeEnables1.add(true);
        buildYourEventController.isAdditionalTBDEnables1.add(false);
      }

      buildYourEventController.isAdditionalPickTimeEnables1.refresh();
      buildYourEventController.isAdditionalTBDEnables1.refresh();
    });
  }

  /// Add Position New Change.
  Widget _buildField(int index) {
    final field = _fieldsList[index];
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
                // if (!buildYourEventController.addAllDatesofSession.value)
                Expanded(
                  child: InkWell(
                    onTap: () {
                      // Handle Date Picker
                      _selectDatePosition(
                          context, true, startDate, endDates, index, false);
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
                // if (!buildYourEventController.addAllDatesofSession.value)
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
            // if (showPickTime)
            //   TextButton(
            //     onPressed: () => togglePickTimeTBD(index),
            //     child: CustomText(
            //       text: "TBD?",
            //       textColor: pinkColor,
            //       fontWeight: FontWeight.w600,
            //     ),
            //   )
            // else if (showTBD)
            //   TextButton(
            //       onPressed: () => togglePickTimeTBD(index),
            //       child: CustomText(
            //         text: "PickTime?",
            //         textColor: pinkColor,
            //         fontWeight: FontWeight.w600,
            //       )),
            if (showPickTime)
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        // Handle Time Picker
                        _selectTime(context, true, index, false);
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
                        // Handle Time Picker
                        _selectTime(context, false, index, false);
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
                    // suffixIcon: "assets/images/ic_white_clock.png",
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
                !buildYourEventController.addAllDatesofSession.value
                    ? Row(
                        children: [
                          //Copy Button
                          InkWell(
                            onTap: () {
                              // _showDeleteSessionDialog(model, index);
                              // _addNewField();
                              _addNewField(fieldData: _fieldsList[index]);
                            },
                            child: Image(
                              image: const AssetImage(
                                  "assets/images/ic_square.png"),
                              height: 5.2.h,
                            ),
                          ),
                          SizedBox(
                            width: 3.w,
                          ),
                          if (_fieldsList.length > 1)
                            InkWell(
                              onTap: () {
                                // _showDeleteSessionDialog(model, index);
                                _deleteField(index);
                              },
                              child: Image(
                                image: const AssetImage(
                                    "assets/images/ic_delete_admin.png"),
                                height: 5.2.h,
                              ),
                            ),
                        ],
                      )
                    : Row(
                        children: [
                          //Copy Button
                          if (index == _fieldsList.length - 1)
                            InkWell(
                              onTap: () {
                                // _showDeleteSessionDialog(model, index);
                                // _addNewField();
                                _addNewAdditionalField();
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
                          SizedBox(
                            width: 3.w,
                          ),
                          if (_fieldsList.length > 1)
                            InkWell(
                              onTap: () {
                                // _showDeleteSessionDialog(model, index);
                                _deleteField(index);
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

  // delete Method for _buildField
  void _deleteField(int index) {
    setState(() {
      _fieldsList.removeAt(index);
      buildYourEventController.isPickTimeEnables1.removeAt(index);
      buildYourEventController.isTBDEnables1.removeAt(index);
      if (_fieldsList.isEmpty) {
        _addNewField(); // Add a default field if the list is empty
      }
    });
  }

  // add Method ofr _buildField

  void _addNewField({Map<String, dynamic>? fieldData, DateTime? date}) {
    setState(() {
      DateTime fieldDate = date ?? DateTime.now();

      // Check if date is already in the list to avoid duplicates
      bool alreadyExists =
          _fieldsList.any((field) => field['date'] == fieldDate);
      if (alreadyExists) return;
      // Capture current values from main controllers and state
      String currentTimeIn = timeInController.text;
      String currentTimeEnd = timeEndController.text;
      String currentQuantity = quantityController.text;
      String currentNumberOfHours = numberOfHoursController.text;
      bool currentOvernight = overnight; // Your main checkbox state

      _fieldsList.add({
        'date': fieldDate,
        'startDateController': TextEditingController(
          text: fieldData?['startDateController']?.text ??
              CustomWidgets.formattedStringDateYy(fieldDate.toIso8601String()),
        ),
        'quantityController': TextEditingController(
          text: fieldData?['quantityController']?.text ?? currentQuantity,
        ),
        'timeInController': TextEditingController(
          text: fieldData?['timeInController']?.text ?? currentTimeIn,
        ),
        'numberOfHoursController': TextEditingController(
          text: fieldData?['numberOfHoursController']?.text ??
              currentNumberOfHours,
        ),
        'timeEndController': TextEditingController(
          text: fieldData?['timeEndController']?.text ?? currentTimeEnd,
        ),
        'isOvernight':
            RxBool(fieldData?['isOvernight']?.value ?? currentOvernight),
        "complexity": buildYourEventController.complexity.value,
        "attire": buildYourEventController.attire.value,
        "Comments": additionalCommentController.text,
        "mealOption": buildYourEventController.radioOption.value,
      });

      int currentIndex = _fieldsList.length - 1;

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

  //Clear Method for _buildField
  void _clearFields() {
    setState(() {
      for (var field in _fieldsList) {
        field['startDateController']?.clear();
        field['quantityController']?.clear();
        field['numberOfHoursController']?.clear();
        field['timeInController']?.clear();
        field['timeEndController']?.clear();
      }
      _fieldsList.clear(); // Optionally clear the entire list if needed
      buildYourEventController.isPickTimeEnables1.clear();
      buildYourEventController.isTBDEnables1.clear();
      buildYourEventController.isAdditionalTBDEnables1.clear();
      buildYourEventController.isAdditionalPickTimeEnables1.clear();
      buildYourEventController.isTBDEnables.clear();
      buildYourEventController.isPickTimeEnables.clear();

      for (var field in _additionalEntriesList) {
        field['startDateController']?.clear();
        field['quantityController']?.clear();
        field['numberOfHoursController']?.clear();
        field['timeInController']?.clear();
        field['timeEndController']?.clear();
      }
      _additionalEntriesList.clear();
      buildYourEventController.isAdditionalPickTimeEnables1.clear();
      buildYourEventController.isAdditionalTBDEnables1.clear();
      // _additionalEntriesList();
      // _addNewField(); // Add a default field
    });
  }

  //toogle Method for TBD and PickTime
  void togglePickTimeTBD(int index, {bool isFromCaledarPick = false}) {
    buildYourEventController.isTBDEnables1[index] =
        !buildYourEventController.isTBDEnables1[index];
    buildYourEventController.isPickTimeEnables1[index] =
        !buildYourEventController.isPickTimeEnables1[index];
    if (isFromCaledarPick) {
      if (buildYourEventController.isTBDEnables1[index]) {
        // Clear Time In and Time End for all fields
        for (var field in _fieldsList) {
          field['timeInController'].clear();
          field['timeEndController'].clear();
        }
      } else {
        // Clear Number of Hours for all fields
        for (var field in _fieldsList) {
          field['numberOfHoursController'].clear();
        }
      }
    }
    if (buildYourEventController.isTBDEnables1[index]) {
      _fieldsList[index]['timeInController'].text = "";
      _fieldsList[index]['timeEndController'].text = "";
    } else {
      _fieldsList[index]['numberOfHoursController'].text = "";
    }
  }

  ///Manage In Depth Positions Dialog popup Method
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

    if (buildYourEventController.addAllDatesofSession.value) {
      DateTime startDateNew = DateTime.parse(startDate!);
      DateTime endDateNew = DateTime.parse(endDates!);
      while (startDateNew.isBefore(endDateNew) ||
          startDateNew.isAtSameMomentAs(endDateNew)) {
        sessionDates.add(DateFormat('yyyy-MM-dd').format(startDateNew));
        startDateNew = startDateNew.add(const Duration(days: 1));
      }
    }
    void processItems(List<dynamic> items, List<bool> tbdList,
        List<bool> pickTimeList, bool isAdditional) {
      // Iterate over each selected position
      for (var position in buildYourEventController.selectedPositions) {
        for (int index = 0; index < items.length; index++) {
          var item = items[index];

          // Validate TBD and PickTime lists
          if (index >= tbdList.length) {
            CustomWidgets.errorSnackBar(
                content: "Internal error: TBD data mismatch");
            return;
          }
          if (index >= pickTimeList.length) {
            CustomWidgets.errorSnackBar(
                content: "Internal error: PickTime data mismatch");
            return;
          }

          final isTBD = tbdList[index];
          final isPickTime = pickTimeList[index];

          // Get the date for this field
          String startDate;
          if (isAdditional) {
            startDate = DateFormat('yyyy-MM-dd').format(
                DateFormat('E MM/dd/yyyy')
                    .parse(item['startDateController'].text));
          } else {
            startDate = sessionDates.isNotEmpty
                ? sessionDates[index] // Use the date at the same index
                : DateFormat('yyyy-MM-dd').format(DateFormat('E MM/dd/yyyy')
                    .parse(item['startDateController'].text));
          }

          // Get the quantity for this item
          int quantity = int.tryParse(item["quantityController"].text) ?? 1;

          // Add an entry for this position and field based on the quantity
          for (int i = 0; i < quantity; i++) {
            _positionsList.add({
              "position": position.positionName,
              "isBackupPosition": position.isBackupPosition,
              "sId": position.sId,
              "date": startDate,
              "quantity": item["quantityController"].text.toString().isNotEmpty
                  ? "1"
                  : "1", //item["quantityController"].text,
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
      _positionsList.refresh();
    }

    // Process fields with isTBDEnables1
    if (_fieldsList.isNotEmpty) {
      processItems(_fieldsList, buildYourEventController.isTBDEnables1,
          buildYourEventController.isPickTimeEnables1, false);
    }

    // Process additionalEntries if provided
    if (_additionalEntriesList.isNotEmpty) {
      processItems(
        _additionalEntriesList,
        buildYourEventController.isAdditionalTBDEnables1 ?? [],
        buildYourEventController.isAdditionalPickTimeEnables1 ?? [],
        true,
      );
    }
    final newIndex = _positionsList.length;

    _initializeControllers(newIndex);
    saveInitialPositions();
    loadPositions();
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
                  text: "Manage Positions (${_positionsList.length} positions)",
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
                    if (selectedPositionsManage.length > 1 &&
                        (selectedPositionFilter.isNotEmpty ||
                            selectedDateFilter.isNotEmpty))
                      SizedBox(width: 2.w),
                    if (selectedPositionsManage.length > 1)
                      Expanded(
                        child: CustomButton(
                          onTap: () {
                            if (selectedPositionsManage.isEmpty) {
                              CustomWidgets.errorSnackBar(
                                  content: "No positions selected");
                              return;
                            }

                            // Delete selected positions
                            final selectedIndices = selectedPositionsManage
                                .toList()
                              ..sort((a, b) => b.compareTo(
                                  a)); // Delete from highest index first

                            for (int index in selectedIndices) {
                              if (index < _positionsList.length) {
                                _positionsList.removeAt(index);
                              }
                            }

                            // Clear selection and refresh
                            selectedPositionsManage.clear();
                            allSelected.value = false;
                            _positionsList.refresh();
                          },
                          color: pinkColor, // Use appropriate color
                          title:
                              "Delete Selected (${selectedPositionsManage.length})",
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
                          hitAddPositionFromManagePositionApi(_positionsList);
                        },
                        color: pinkColor,
                        title: "Add Position"),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

//Manage In Depth Positions UI Method

  // Add these variables in your controller
  RxList<int> selectedPositionsManage = <int>[].obs;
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
        position[fieldName] = value;
      }
    }
    _positionsList.refresh();
  }

  void _applyToSelected(String fieldName, dynamic value, int sourceIndex) {
    for (var index in selectedPositionsManage) {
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
      for (int index in selectedPositionsManage) {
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
                _showCopyContextMenu(context, index); // For checkbox column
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

    numberOfHoursControllers[index].text = field['numberOfHours'] ?? "";
    additionalComment[index].text = field['comments'] ?? "N/A";
    final TextEditingController controller = additionalComment[index];

    final RxBool isEditing = isEditingComments[index];
    final RxBool isNumberOfHoursEdit = isEditingNumberOfHours[index];
    final isSelected = selectedPositionsManage.contains(
        index); // Changed from selectedPositions to selectedPositionsManage
    final rowColor = isSelected
        ? const Color(0xffb4659d) // Pink color for selected rows
        : (index % 2 == 0 ? rowColor1 : rowColor2); // Normal alternating colors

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
                      selectedPositionsManage.add(index);
                    } else {
                      selectedPositionsManage.remove(index);
                    }
                    allSelected.value =
                        selectedPositionsManage.length == _positionsList.length;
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
                context, true, startDate, endDates, index, true),
            fieldName: 'date',
            fieldValue: startDateControllers[index].text,
            index: index,
            columnIndex: 2),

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
                        text: numberOfHoursControllers[index].text.isEmpty
                            ? "-"
                            : "${numberOfHoursControllers[index].text} Hours",
                        textColor: whiteColor,
                        textSize: 9,
                      ),
                    );
            },
          ),
          onTap: () => setState(() {
            isNumberOfHoursEdit.value = true;
            hoursFocusNode.requestFocus();
          }),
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

  List<RxBool> isEditingComments = [];
  List<RxBool> isEditingNumberOfHours = [];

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
                          selectedPositionsManage.value =
                              List.generate(_positionsList.length, (i) => i);
                        } else {
                          selectedPositionsManage.clear();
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

  // Remove Method Manage In Depth Position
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

// toggle method Manage In Depth Position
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
}

// double calcEstimate(dynamic terms, dynamic appliedRate, double timeDiff,
//     {bool afterFullTime = true,
//     double overT = 0,
//     dynamic position,
//     double overtimeForHalfDay = 0}) {
//   // log(appliedRate);
//   double halfDay = terms?.halfDayHours?.toDouble() ?? 0;
//   double fullDay = terms?.fullDayHours?.toDouble() ?? 0;
//   double overTime = terms?.overTimeHours?.toDouble() ?? 0;

//   // Parse the UTC dates
//   DateTime? break1 = DateTime.tryParse(position?.firstBreak ?? "");
//   DateTime? break1In = DateTime.tryParse(position?.afterFirstBreakIn ?? "");
//   DateTime? break2 = DateTime.tryParse(position?.secondBreak ?? "");
//   DateTime? break2In = DateTime.tryParse(position?.afterSecondBreakIn ?? "");
//   bool isHalfDay = false;
//   if (position?.isHalfdayHours != null) {
//     if (position.isHalfdayHours is RxBool) {
//       isHalfDay = position.isHalfdayHours.value;
//     } else {
//       isHalfDay = position.isHalfdayHours;
//     }
//   }

//   double? hoursDifferenceBreak2;
//   double? hoursDifferenceBreak1;
//   if (position.selectOption != "NA") {
//     if (position.selectOption != "meal provided") {
//       if (break1 != null && break1In != null) {
//         int differencebreak1 = break1In.difference(break1).inMilliseconds;
//         int absoluteDifference1 = differencebreak1.abs();
//         // Convert milliseconds to hours
//         hoursDifferenceBreak1 = absoluteDifference1 / (1000 * 60 * 60);
//       }

//       if (break2 != null && break2In != null) {
//         int differencebreak2 = break2In.difference(break2).inMilliseconds ?? 0;
//         int absoluteDifference2 = differencebreak2.abs();

//         // Convert milliseconds to hours
//         hoursDifferenceBreak2 = absoluteDifference2 / (1000 * 60 * 60);
//       }
//     }
//   }

//   // Get the absolute value of the time difference

//   double firstBreak = 0;
//   double secondBreak = 0;
//   if (position?.timeIn == "TBD" &&
//           position?.timeOut == "TBD" &&
//           position.selectOption!.contains("1 hour walk away") ||
//       position?.timeIn == null && position?.timeOut == null) {
//     firstBreak = 1;
//   } else {
//     if (position.selectOption!.contains("1 hour walk away")) {
//       firstBreak = hoursDifferenceBreak1 ?? 0;
//       secondBreak = hoursDifferenceBreak2 ?? 0;
//     }
//   }

//   timeDiff -= (firstBreak + secondBreak);

//   // log("halfDay $halfDay");
//   double estimate = 0;

//   // if (timeDiff == 0) {
//   //   timeDiff = fullDay.toDouble();
//   // }

//   if (halfDay == 0 && fullDay == 0 && overTime == 0) {
//     return 0;
//   }

//   if (afterFullTime) {
//     if (timeDiff <= halfDay) {
//       estimate = appliedRate * halfDay;
//     } else if (timeDiff <= fullDay) {
//       if (isHalfDay) {
//         estimate = appliedRate * halfDay;
//         appliedRate = appliedRate * 1.5;
//         estimate += appliedRate * (fullDay - halfDay);
//       } else {
//         estimate = appliedRate * fullDay;
//       }
//     } else if (timeDiff <= (fullDay + overTime)) {
//       if (isHalfDay) {
//         estimate = appliedRate * halfDay;
//         appliedRate = appliedRate * 1.5;
//         estimate += appliedRate * (fullDay - halfDay) +
//             ((timeDiff - fullDay) * (appliedRate * 1.5));
//       } else {
//         estimate = (appliedRate * fullDay) +
//             ((timeDiff - fullDay) * (appliedRate * 1.5));
//       }
//     } else {
//       if (isHalfDay) {
//         estimate = appliedRate * halfDay;
//         appliedRate = appliedRate * 1.5;
//         estimate += appliedRate * (fullDay - halfDay) +
//             overTime * (appliedRate * 1.5) +
//             (timeDiff - fullDay - overTime) * (appliedRate * 2);
//       } else {
//         estimate = appliedRate * fullDay +
//             overTime * (appliedRate * 1.5) +
//             (timeDiff - fullDay - overTime) * (appliedRate * 2);
//       }
//     }
//     return estimate;
//   } else {
//     double overtimePay = overT * appliedRate * 1.5 * (isHalfDay ? 1.5 : 1);

//     if (timeDiff <= halfDay) {
//       estimate = appliedRate * (halfDay - overT) + overtimePay;
//     } else if (timeDiff <= fullDay) {
//       if (isHalfDay) {
//         if (overtimeForHalfDay > 0) {
//           estimate = appliedRate * (halfDay - overtimeForHalfDay);
//         } else {
//           estimate = appliedRate * halfDay;
//         }
//         appliedRate = appliedRate * 1.5;
//         estimate +=
//             appliedRate * (fullDay - halfDay - (overT - overtimeForHalfDay)) +
//                 overtimePay;
//       } else {
//         estimate = appliedRate * (fullDay - overT) + overtimePay;
//       }
//     } else if (timeDiff <= (fullDay + overTime)) {
//       if (isHalfDay) {
//         if (overtimeForHalfDay > 0) {
//           estimate = appliedRate * (halfDay - overtimeForHalfDay);
//         } else {
//           estimate = appliedRate * halfDay;
//         }
//         appliedRate = appliedRate * 1.5;
//         estimate +=
//             appliedRate * (fullDay - halfDay - (overT - overtimeForHalfDay)) +
//                 ((timeDiff - fullDay) * (appliedRate * 1.5)) +
//                 overtimePay;
//       } else {
//         estimate = appliedRate * (fullDay - overT) +
//             ((timeDiff - fullDay) * (appliedRate * 1.5)) +
//             overtimePay;
//       }
//     } else {
//       if (isHalfDay) {
//         if (overtimeForHalfDay > 0) {
//           estimate = appliedRate * (halfDay - overtimeForHalfDay);
//         } else {
//           estimate = appliedRate * halfDay;
//         }
//         appliedRate = appliedRate * 1.5;
//         estimate +=
//             appliedRate * (fullDay - halfDay - (overT - overtimeForHalfDay)) +
//                 overTime * (appliedRate * 1.5) +
//                 (timeDiff - fullDay - overTime) * (appliedRate * 2) +
//                 overtimePay;
//       } else {
//         estimate = appliedRate * (fullDay - overT) +
//             overTime * (appliedRate * 1.5) +
//             (timeDiff - fullDay - overTime) * (appliedRate * 2) +
//             overtimePay;
//       }
//     }
//   }

//   // log('Estimate: $estimate');
//   return estimate;
// }

Map<String, dynamic> calculateTimeDiff(
  String utcDate1,
  String utcDate2,
  String WA, {
  Terms? terms,
}) {
  try {
    // 1. Validate inputs.
    if (utcDate1.isEmpty || utcDate2.isEmpty || WA.isEmpty) {
      throw Exception("Missing required inputs");
    }

    // 2. Parse the UTC date strings.
    DateTime? date1 = DateTime.tryParse(utcDate1);
    DateTime? date2 = DateTime.tryParse(utcDate2);
    if (date1 == null || date2 == null) {
      throw Exception("Invalid date format");
    }

    // 3. Adjust if date2 is before date1 (overnight shift adjustment).
    if (!date2.isAfter(date1)) {
      // If date2 is before or exactly equal to date1, add one day
      date2 = date2.add(const Duration(days: 1));
    }

    // 4. Calculate the total time difference in hours.
    int differenceInMs = date2.difference(date1).inMilliseconds;
    double totalHours = differenceInMs / (1000 * 60 * 60);
    double timeDiff = double.parse(totalHours.toStringAsFixed(2));

    // 5. Determine the "full day" and "half day" end times.
    // Convert the full day threshold (in hours) into milliseconds.
    int fullDayMilliseconds = (terms?.fullDayHours)! * 60 * 60 * 1000;

    int halfDayMilliseconds = (terms?.halfDayHours)! * 60 * 60 * 1000;

    // Use whichever comes first: date1 + fullDay or date2.
    DateTime candidateFullDay =
        date1.add(Duration(milliseconds: fullDayMilliseconds));
    DateTime fullTimeEnd =
        candidateFullDay.isBefore(date2) ? candidateFullDay : date2;

    DateTime candidateHalfTimeEnd =
        date1.add(Duration(milliseconds: halfDayMilliseconds));
    DateTime halfTimeEnd =
        candidateHalfTimeEnd.isBefore(date2) ? candidateHalfTimeEnd : date2;

    // 6. Determine the overtime window (midnight to 8 AM).
    // Decide which day's midnight to use: if the shift is at least 24 hours,
    // use the day of date1; otherwise, use the day of date2.
    const int dayInMs = 24 * 60 * 60 * 1000;
    DateTime midnight;
    if (date2.difference(date1).inMilliseconds >= dayInMs) {
      midnight = DateTime(date1.year, date1.month, date1.day);
    } else {
      midnight = DateTime(date2.year, date2.month, date2.day);
    }
    DateTime midnightTo6amStart = midnight;
    DateTime midnightTo6amEnd = midnight.add(const Duration(hours: 6));

    // 7. Calculate the effective overlap between the shift and the overtime window.
    // In the JavaScript version, the end of the overlap is taken as the earlier of
    // midnight+8 hours and fullTimeEnd.
    DateTime overlapStart =
        date1.isAfter(midnightTo6amStart) ? date1 : midnightTo6amStart;
    DateTime overlapEnd =
        fullTimeEnd.isBefore(midnightTo6amEnd) ? fullTimeEnd : midnightTo6amEnd;

    DateTime overlapHalfDayEnd =
        halfTimeEnd.isBefore(midnightTo6amEnd) ? halfTimeEnd : midnightTo6amEnd;

    double overtimeHours = 0.0;
    double overtimeHalfDay = 0.0;

    if (overlapEnd.isAfter(overlapStart)) {
      overtimeHours =
          overlapEnd.difference(overlapStart).inMilliseconds / (1000 * 60 * 60);
      overtimeHours = double.parse(overtimeHours.toStringAsFixed(2));

      overtimeHalfDay =
          overlapHalfDayEnd.difference(overlapStart).inMilliseconds /
              (1000 * 60 * 60);
      overtimeHalfDay = double.parse(overtimeHalfDay.toStringAsFixed(2));
    }

    // 8. Determine if the shift is "after full time"
    // (i.e. the full-time period ends before the overtime window begins).
    bool afterFullTime = !fullTimeEnd.isAfter(midnightTo6amStart);

    return {
      "timeDiff": timeDiff,
      "afterFullTime": afterFullTime,
      "overtime": overtimeHours,
      "overtimeHalfDay": overtimeHalfDay,
    };
  } catch (error) {
    // In case of any error, return safe defaults.
    return {
      "timeDiff": 0.00,
      "afterFullTime": true,
      "overtime": 0.00,
      "overtimeHalfDay": 0.00,
    };
  }
}

String _truncateText(String text, int wordLimit) {
  List<String> words = text.split(' ');
  if (words.length > wordLimit) {
    return '${words.sublist(0, wordLimit).join(' ')}...';
  }
  return text;
}
