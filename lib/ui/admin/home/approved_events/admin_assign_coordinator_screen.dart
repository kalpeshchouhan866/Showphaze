import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/network/model/sow_detail_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_and_positions_controller.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_controller.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_coordinator_controller.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_sow_and_po_controller.dart';
import 'package:showphaze/ui/admin/home/approved_events/widgets/build_contractor_info.dart';
import 'package:showphaze/ui/admin/home/approved_events/widgets/multiple_assign_contractor_dialog.dart';
import 'package:showphaze/ui/admin/home/controller/send_opportunity_controller.dart';
import 'package:showphaze/ui/admin/widget/add_new_user_dialog.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
import 'package:showphaze/utils/calculator.dart';
import 'package:showphaze/utils/keyboard_dismiss_on_tap.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../../../network/model/position_info_model.dart';
import '../../../../network/model/positions_model.dart';
import '../../../../widgets/common_time_picker.dart';
import '../../../../widgets/custom_calendar_dropdown.dart';
import '../../../../widgets/custom_dropdown.dart';
import '../../../../widgets/custom_model_dropdown.dart';
import '../../../../widgets/custom_storke_btn.dart';
import '../../../onboarding_contractor/controller/onboarding_controller.dart';
import '../../create_event/widget/build_additional_field_widget.dart';
import '../helper/position_badge_helper.dart';
import 'controller/travel_day_controller.dart';
import 'helpers/action_button_helper.dart';
import 'helpers/checkbox_helper.dart';
import 'helpers/position_actions_helper.dart';
import 'helpers/position_dialog_methods_helper.dart';
import 'helpers/position_header_helper.dart';
import 'helpers/position_widget_helper.dart';
import 'helpers/session_info_widget_helper.dart';
import 'widgets/session_management_widget/session_filter_option_popup.dart';

class AdminAssignCoordinatorScreen extends StatefulWidget {
  const AdminAssignCoordinatorScreen({super.key});

  @override
  State<AdminAssignCoordinatorScreen> createState() =>
      _AdminAssignCoordinatorScreenState();
}

class _AdminAssignCoordinatorScreenState
    extends State<AdminAssignCoordinatorScreen> {
  final RxList<Map<String, dynamic>> _positionsList =
      <Map<String, dynamic>>[].obs;
  final List<TextEditingController> timeEndControllers = [];
  RxBool isOverNightShift = false.obs;
  List<RxBool> isEditingComments = [];
  final List<TextEditingController> startDateControllers = [];
  final List<TextEditingController> timeInControllers = [];
  final RxString selectedPositionFilter = ''.obs;
  final List<TextEditingController> quantityControllers = [];
  final List<TextEditingController> additionalComment = [];
  final List<TextEditingController> numberOfHoursControllers = [];
  List<Map<String, dynamic>> initialPositions = [];
  List<RxBool> isEditingNumberOfHours = [];
  List<FocusNode> numberOfHoursFocusNodes = [];
  List<FocusNode> commentsFocusNodes = [];
  final RxString selectedDateFilter = ''.obs;
  final positionStartDateController = TextEditingController();
  final attireController = TextEditingController();
  final searchQuery = RxString('');
  RxList<int> selectedPositions = <int>[].obs;
  RxBool allSelected = false.obs;
  TextEditingController eventStartDateController = TextEditingController();
  TextEditingController eventEndDateController = TextEditingController();
  final TextEditingController _contractorSearchController =
      TextEditingController();
  AdminSowAndPoController adminSowAndPoController =
      Get.put(AdminSowAndPoController());

  Map<DateTime, bool> dateExpansionStates = {};

  // final submittedEventsController = Get.put(SubmittedEventsController());
  final buildYourEventController = Get.put(BuildYourEventController());

  // ADD THESE NEW DECLARATIONS:
  final onboardingController = Get.put(OnboardingController());

  // Dialog Controllers
  final timeInController = TextEditingController();
  final timeEndController = TextEditingController();
  final numberOfHoursController = TextEditingController();
  final quantityController = TextEditingController();
  final additionalCommentController = TextEditingController();
  bool overnight = false;

  // Field Lists
  final RxList<Map<String, dynamic>> _fieldsList = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> _additionalEntriesList =
      <Map<String, dynamic>>[].obs;

  // Time tracking
  TimeOfDay? selectedTimeIn;
  TimeOfDay? selectedTimeOut;
  TimeOfDay selectedTime = TimeOfDay.now();
  var isTimeValid = false.obs;

  NewRequestDetailModel event = NewRequestDetailModel();
  final approvedEventController = Get.put(AdminApprovedEventController());
  final approvedEventCoordinatorController =
      Get.put(AdminApprovedEventCoordinatorController());
  Map<String, dynamic> arguments = Get.arguments;
  String? startDate;
  String? endDates;
  String? id;
  String? eventId;
  bool isFromConfilict = false;
  Map<String, bool> expandedMap = {};
  var isLoading = false.obs;
  final sendOpportunityController = Get.put(SendOpportunityController());
  UserModel? userModel;
  String? previousEventId;
  late PositionDialogMethodsHelper _dialogHelper;

  // Contractor rate controller cache — keyed by position sId so it survives list rebuilds
  final Map<String, TextEditingController>
      _appliedContractorRateControllerCache = {};

  @override
  void initState() {
    super.initState();
    userModel = Get.find<Storage>().restoreUserData() ?? UserModel();
    Get.put(AdminSowAndPoController());
    startDate = arguments['startDate'] as String?;
    endDates = arguments['endDate'] as String?;
    id = arguments['id'] as String?;
    eventId = arguments['eventId'] as String?;
    previousEventId = arguments['previousEventId'] as String?;
    if (arguments['isFromConfilict'] != null) {
      isFromConfilict = arguments['isFromConfilict'] as bool;
    }

    approvedEventCoordinatorController.hitGetAssignedByApi();
    Get.find<AdminApprovedEventAndPositionsController>().sessionId.value = id!;

    // ADD THIS LINE:
    onboardingController.hitGetPositionsApi();

    _dialogHelper = PositionDialogMethodsHelper(
      buildYourEventController: buildYourEventController,
      fieldsList: _fieldsList,
      additionalEntriesList: _additionalEntriesList,
      sessionId: id,
      eventId: eventId,
      startDate: startDate,
      endDate: endDates,
      setStateCallback: (fn) => setState(fn),
      isFromEstimateTab: false,
      isFromApprovedTab: true,
      isFromNewRequestTab: false,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      buildYourEventController.isAllPositionEnable.value = false;
      buildYourEventController.positionsSelection.clear();

      // ADD THESE LINES:
      _dialogHelper.clearAllDates();
      _dialogHelper.clearFields();
      quantityController.clear();
      numberOfHoursController.clear();
      overnight = false;
      buildYourEventController.isPickTimeEnable(true);
      buildYourEventController.isTBDEnable(false);
      timeInController.clear();
      timeEndController.clear();
    });
  }

  @override
  void dispose() {
    if (isFromConfilict) {
      Get.find<AdminApprovedEventAndPositionsController>()
          .hitGetActionRequiredDetailApi(
        sendOpportunityController.previousEventId.value.isNotEmpty
            ? sendOpportunityController.previousEventId.value
            : previousEventId!,
        isEventsTab: true,
      );
    }
    // buildYourEventController.isAllPositionEnable.value = false;
    // buildYourEventController.positionsSelection.clear();
    // Dispose cached rate controllers
    for (var c in _appliedContractorRateControllerCache.values) {
      c.dispose();
    }
    _appliedContractorRateControllerCache.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      EventData eventData = Get.find<AdminApprovedEventAndPositionsController>()
              .newRequestDetailModel
              .value
              .eventData ??
          EventData();
      SessionData sessionData =
          Get.find<AdminApprovedEventAndPositionsController>()
                  .newRequestDetailModel
                  .value
                  .sessionData
                  ?.firstWhere(
                    (element) => element.sId == id,
                    orElse: () => SessionData(),
                  ) ??
              SessionData();
      // log(id);
      // log(Get.find<AdminApprovedEventAndPositionsController>().sessionPositions);

      var positionsDetailsList =
          Get.find<AdminApprovedEventAndPositionsController>()
                  .sessionPositions[id] ??
              [];

      // if (expandedList.isEmpty) {
      //   expandedList = List<bool>.generate(
      //       positionsDetailsList.length, (index) => index == 0);
      // }
      Map<DateTime, List<PositionsDetails>> groupedPositions = {};
      for (var position in positionsDetailsList) {
        DateTime date = DateTime.parse(position.startDate!);
        if (!groupedPositions.containsKey(date)) {
          groupedPositions[date] = [];
        }
        groupedPositions[date]!.add(position);
      }

      // Sort positions within each group by startDate (including time) if needed,
      // though they should already be in order if positionsDetailsList was sorted.
      // Matching AdminSessionManagementScreen's explicit sort within the group.
      for (var list in groupedPositions.values) {
        list.sort((a, b) {
          int nameComp = (a.positionName ?? '').compareTo(b.positionName ?? '');
          if (nameComp != 0) return nameComp;

          return (a.positionOrder ?? 0).compareTo(b.positionOrder ?? 0);
        });
      }

// Sort dates in ascending order
      List<DateTime> sortedDates = groupedPositions.keys.toList()..sort();
      return Scaffold(
        backgroundColor: Colors.transparent,
        appBar: CustomWidgets.noAppBar(),
        body: KeyboardDismissOnTap(
          child: CustomBackgroundContainer(
            child: SingleChildScrollView(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                child: Column(
                  children: [
                    CommonToolBar(),
                    SizedBox(
                      height: 2.h,
                    ),
                    // Column(
                    //   mainAxisAlignment: MainAxisAlignment.center,
                    //   crossAxisAlignment: CrossAxisAlignment.center,
                    //   children: [
                    //     CustomText(
                    //       text: eventData.eventName ?? "",
                    //       textColor: whiteColor,
                    //     ),
                    //     CustomText(
                    //       text: "(${sessionData.sessionName})",
                    //       fontWeight: FontWeight.w300,
                    //       textColor: greenColor,
                    //     )
                    //   ],
                    // ),
                    SessionInfoWidgetHelper.buildCompleteSessionInfo(
                        eventName: eventData.eventName ?? "",
                        sessionName: sessionData.sessionName ?? "",
                        positionsCount: sessionData.positionsCount ?? 0,
                        shiftCount: sessionData.shiftCount ?? 0,
                        startDate: startDate ?? "",
                        endDate: endDates ?? "",
                        eventVenue: eventData.eventVenue ?? "",
                        venueCity: eventData.venueCity ?? "",
                        venueState: eventData.venueState ?? ""),
                    SizedBox(
                      height: 1.2.h,
                    ),
                    PositionHeaderHelper.buildPositionsHeaderRow(
                      onAddNewTap: () =>
                          _addPositionDialog(startDate, endDates),
                      onFilterTap: (tapDownDetails) {
                        showSessionFilterOption(
                            tapDownDetails.globalPosition,
                            positionsDetailsList,
                            _contractorSearchController,
                            setState);
                      },
                      onCalendarTap: (tapDownDetails) {
                        _showSessionCalenderFilterOption(
                            tapDownDetails.globalPosition);
                      },
                      filterCount:
                          Get.find<AdminSowAndPoController>().filterCount,
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    // Row(
                    //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    //   children: [
                    //     InkWell(
                    //       onTap: () {
                    //         setState(() {
                    //           // buildYourEventController.isAllPositionEnable.value =
                    //           //     !buildYourEventController
                    //           //         .isAllPositionEnable.value;
                    //           bool newValue = !buildYourEventController
                    //               .isAllPositionEnable.value;
                    //           buildYourEventController
                    //               .isAllPositionEnable.value = newValue;

                    //           // Update all positions
                    //           if (newValue) {
                    //             buildYourEventController.positionsSelection
                    //                 .addAll(positionsDetailsList.where((e) =>
                    //                     !buildYourEventController
                    //                         .positionsSelection
                    //                         .contains(e)));
                    //           } else {
                    //             buildYourEventController.positionsSelection
                    //                 .clear();
                    //           }
                    //         });
                    //       },
                    //       child: Center(
                    //         child: Row(
                    //           crossAxisAlignment: CrossAxisAlignment.center,
                    //           mainAxisSize: MainAxisSize.min,
                    //           children: [
                    //             (buildYourEventController
                    //                     .isAllPositionEnable.value)
                    //                 ? Image(
                    //                     image: const AssetImage(
                    //                         "assets/images/ic_pink_check_box.png"),
                    //                     height: 3.h,
                    //                   )
                    //                 : Container(
                    //                     height: 2.5.h,
                    //                     width: 2.5.h,
                    //                     decoration: BoxDecoration(
                    //                         border:
                    //                             Border.all(color: pinkColor),
                    //                         borderRadius:
                    //                             BorderRadius.circular(4)),
                    //                   ),
                    //             SizedBox(
                    //               width: 2.w,
                    //             ),
                    //             const CustomText(
                    //               text: "Positions",
                    //               textColor: whiteColor,
                    //               textSize: 12,
                    //               fontWeight: FontWeight.w300,
                    //             ),
                    //           ],
                    //         ),
                    //       ),
                    //     ),
                    //     if (buildYourEventController
                    //             .isAllPositionEnable.value ||
                    //         positionsDetailsList
                    //             .where((e) => buildYourEventController
                    //                 .positionsSelection
                    //                 .contains(e))
                    //             .isNotEmpty)
                    //       Row(
                    //         children: [
                    //           if (!buildYourEventController.positionsSelection
                    //               .any((position) =>
                    //                   position.isBackupPosition == true))
                    //             InkWell(
                    //               onTap: () async {
                    //                 final travelDayController =
                    //                     Get.put(TravelDayController());

                    //                 // Get selected positions
                    //                 List<dynamic> selectedPositions =
                    //                     buildYourEventController
                    //                         .positionsSelection
                    //                         .toList();

                    //                 if (selectedPositions.isEmpty) {
                    //                   CustomWidgets.errorSnackBar(
                    //                       content: "Please select positions");
                    //                   return;
                    //                 }
                    //                 if (selectedPositions.length > 1) {
                    //                   await Get.toNamed(
                    //                     Routes.travelDayScreen,
                    //                     arguments: {
                    //                       'eventId': eventId,
                    //                       'positionIdList': selectedPositions,
                    //                       'isMultiplePosition': true,
                    //                       'eventName':
                    //                           eventData.eventName ?? '',
                    //                       'eventTimeZone':
                    //                           eventData.eventTimeZone ?? 'UTC',
                    //                       'sessionName':
                    //                           sessionData.sessionName ?? '',
                    //                       'isEditMode': true,
                    //                     },
                    //                   );
                    //                 } else if (selectedPositions.length == 1) {
                    //                   final positionsDetails =
                    //                       selectedPositions.first;
                    //                   await Get.toNamed(
                    //                     Routes.travelDayScreen,
                    //                     arguments: {
                    //                       'eventId': eventId,
                    //                       'positionId': positionsDetails.sId,
                    //                       'positionName':
                    //                           positionsDetails.positionName,
                    //                       'contractorName': (positionsDetails
                    //                                       .assignedContractor
                    //                                       ?.preferredName !=
                    //                                   null &&
                    //                               positionsDetails
                    //                                   .assignedContractor!
                    //                                   .preferredName!
                    //                                   .isNotEmpty)
                    //                           ? positionsDetails
                    //                               .assignedContractor!
                    //                               .preferredName
                    //                           : '${positionsDetails.assignedContractor?.firstName ?? ''} ${positionsDetails.assignedContractor?.lastName ?? ''}'
                    //                               .trim(),
                    //                       'positionStartDate':
                    //                           DateTime.tryParse(
                    //                               positionsDetails.startDate ??
                    //                                   ''),
                    //                       'traveldayDetails': {
                    //                         'travelDayType': positionsDetails
                    //                             .traveldayDetails!
                    //                             .travelDayType,
                    //                         'numberOfDays': positionsDetails
                    //                             .traveldayDetails!.numberOfDays,
                    //                         'note': positionsDetails
                    //                             .traveldayDetails!.note,
                    //                         'travelDetails': positionsDetails
                    //                             .traveldayDetails!.travelDetails
                    //                             ?.map((e) => {
                    //                                   'date': e.date,
                    //                                   'rate': e.rate,
                    //                                   'customRateValue':
                    //                                       e.customRateValue,
                    //                                   'chargesAppliesTo':
                    //                                       e.chargesAppliesTo,
                    //                                   'customRateType':
                    //                                       e.customRateType,
                    //                                 })
                    //                             .toList(),
                    //                       },
                    //                       'isEditMode': true,
                    //                     },
                    //                   );
                    //                 }
                    //                 // Refresh data after returning
                    //                 if (travelDayController
                    //                     .isDataModified.value) {
                    //                   travelDayController.isDataModified.value =
                    //                       false;

                    //                   // Refresh session positions
                    //                   await Get.find<
                    //                           AdminApprovedEventAndPositionsController>()
                    //                       .fetchSessionPositions(
                    //                           eventIds: eventId ?? '');

                    //                   // Update selected positions with fresh data
                    //                   _updateSelectedPositionsWithFreshData(
                    //                       selectedPositions);
                    //                 }
                    //               },
                    //               child: const CustomText(
                    //                 text: "Add Travel Day",
                    //                 textColor: pinkColor,
                    //                 textSize: 11,
                    //                 underline: true,
                    //               ),
                    //             ),
                    //           if (buildYourEventController
                    //                   .positionsSelection.isNotEmpty &&
                    //               !buildYourEventController.positionsSelection
                    //                   .any((position) =>
                    //                       position.isBackupPosition == true))
                    //             SizedBox(width: 3.w),
                    //           InkWell(
                    //             onTap: () {
                    //               showMutipleAssignContractorDialog(
                    //                   sessionName:
                    //                       sessionData.sessionName ?? "",
                    //                   eventId: eventId ?? "",
                    //                   sessionId: sessionData.sId ?? "");
                    //             },
                    //             child: const CustomText(
                    //               text: "Assign Contractor",
                    //               textColor: pinkColor,
                    //               textSize: 11,
                    //               underline: true,
                    //             ),
                    //           ),
                    //         ],
                    //       )
                    //   ],
                    // ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Select All Checkbox
                        CheckboxHelper.buildSelectAllCheckboxSimple(
                          isAllSelected: buildYourEventController
                              .isAllPositionEnable.value,
                          onChanged: (value) {
                            setState(() {
                              buildYourEventController
                                  .isAllPositionEnable.value = value;
                              if (value) {
                                buildYourEventController.positionsSelection
                                    .addAll(
                                  positionsDetailsList.where((e) =>
                                      !buildYourEventController
                                          .positionsSelection
                                          .contains(e)),
                                );
                              } else {
                                buildYourEventController.positionsSelection
                                    .clear();
                              }
                            });
                          },
                        ),

                        // Action Buttons (only show when positions are selected)
                        if (buildYourEventController
                                .isAllPositionEnable.value ||
                            buildYourEventController
                                .positionsSelection.isNotEmpty)
                          Row(
                            children: [
                              // Travel Day Button (hide for backup positions)
                              if (!buildYourEventController.positionsSelection
                                  .any((position) =>
                                      position.isBackupPosition == true))
                                PositionActionsHelper
                                    .buildTravelDayButtonSimple(
                                  context: context,
                                  selectedPositions: buildYourEventController
                                      .positionsSelection,
                                  eventData: eventData,
                                  sessionData: sessionData,
                                  eventId: eventId,
                                  onUpdateSelectedPositions: () {
                                    _updateSelectedPositionsWithFreshData(
                                        buildYourEventController
                                            .positionsSelection);
                                  },
                                ),

                              if (!buildYourEventController.positionsSelection
                                  .any((position) =>
                                      position.isBackupPosition == true))
                                SizedBox(width: 3.w),

                              // Assign Contractor Button
                              ActionButtonHelper.buildAssignContractorButton(
                                onTap: () {
                                  showMutipleAssignContractorDialog(
                                    sessionName: sessionData.sessionName ?? "",
                                    eventId: eventId ?? "",
                                    sessionId: sessionData.sId ?? "",
                                  );
                                },
                              ),
                            ],
                          ),
                      ],
                    ),
                    SizedBox(
                      height: 1.5.h,
                    ),
                    for (DateTime date in sortedDates)
                      if (_hasVisiblePositions(date, groupedPositions))
                        Column(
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
                            SizedBox(
                              height: 1.5.h,
                            ),
                            if (dateExpansionStates[date] ?? true)
                              ListView.builder(
                                  physics: const NeverScrollableScrollPhysics(),
                                  shrinkWrap: true,
                                  itemCount: groupedPositions[date]?.length,
                                  itemBuilder: (context, index) {
                                    final positionsDetails =
                                        groupedPositions[date]?[index];

                                    if (positionsDetails == null) {
                                      return const SizedBox.shrink();
                                    }

                                    // Use cached controller keyed by position sId to avoid
                                    // re-creating it on every list rebuild.
                                    final posId =
                                        positionsDetails.sId ?? 'pos_$index';
                                    final appliedContractorRateController =
                                        _appliedContractorRateControllerCache
                                            .putIfAbsent(
                                      posId,
                                      () => TextEditingController(
                                        text: (positionsDetails
                                                        .updatedContractorRate !=
                                                    null &&
                                                positionsDetails
                                                        .updatedContractorRate !=
                                                    0)
                                            ? positionsDetails
                                                .updatedContractorRate!
                                                .toString()
                                            : (positionsDetails.contractorRate
                                                    ?.toString() ??
                                                ''),
                                      ),
                                    );

                                    // ADD FILTERING LOGIC HERE:
                                    DateFormat dateFormat1 =
                                        DateFormat('E MM/dd/yyyy');
                                    DateFormat dateFormat2 =
                                        DateFormat('yyyy-MM-dd');

                                    DateTime? positionStartDate;
                                    try {
                                      positionStartDate =
                                          positionsDetails.startDate != null
                                              ? dateFormat1.parse(
                                                  positionsDetails.startDate!)
                                              : null;
                                    } catch (e) {
                                      positionStartDate =
                                          positionsDetails.startDate != null
                                              ? dateFormat2.parse(
                                                  positionsDetails.startDate!)
                                              : null;
                                    }

                                    DateTime? filterStartDate =
                                        eventStartDateController.text.isNotEmpty
                                            ? dateFormat1.parse(
                                                eventStartDateController.text)
                                            : null;
                                    DateTime? filterEndDate =
                                        eventEndDateController.text.isNotEmpty
                                            ? dateFormat1.parse(
                                                eventEndDateController.text)
                                            : null;

                                    bool matchesDate = true;
                                    if (positionStartDate != null) {
                                      if (filterStartDate != null &&
                                          filterEndDate != null) {
                                        matchesDate = (positionStartDate
                                                    .isAfter(filterStartDate) ||
                                                positionStartDate
                                                    .isAtSameMomentAs(
                                                        filterStartDate)) &&
                                            (positionStartDate
                                                    .isBefore(filterEndDate) ||
                                                positionStartDate
                                                    .isAtSameMomentAs(
                                                        filterEndDate));
                                      } else if (filterStartDate != null) {
                                        matchesDate = positionStartDate
                                                .isAfter(filterStartDate) ||
                                            positionStartDate.isAtSameMomentAs(
                                                filterStartDate);
                                      } else if (filterEndDate != null) {
                                        matchesDate = positionStartDate
                                                .isBefore(filterEndDate) ||
                                            positionStartDate.isAtSameMomentAs(
                                                filterEndDate);
                                      }
                                    }

                                    bool matchesPosition = Get.find<
                                                AdminSowAndPoController>()
                                            .filterPositionName
                                            .value
                                            .isEmpty ||
                                        positionsDetails.positionName ==
                                            Get.find<AdminSowAndPoController>()
                                                .filterPositionName
                                                .value;

                                    bool matchesContractor = Get.find<
                                                AdminSowAndPoController>()
                                            .filterContractorName
                                            .value
                                            .isEmpty ||
                                        (positionsDetails.assignedContractor !=
                                                null &&
                                            getContractorDisplayName(
                                                    positionsDetails
                                                        .assignedContractor) ==
                                                Get.find<
                                                        AdminSowAndPoController>()
                                                    .filterContractorName
                                                    .value);

                                    if (Get.find<AdminSowAndPoController>()
                                            .filterPositionName
                                            .value
                                            .isNotEmpty &&
                                        Get.find<AdminSowAndPoController>()
                                            .filterContractorName
                                            .value
                                            .isNotEmpty) {
                                      if (!(matchesPosition &&
                                          matchesContractor &&
                                          matchesDate)) {
                                        return const SizedBox.shrink();
                                      }
                                    } else if (Get.find<
                                            AdminSowAndPoController>()
                                        .filterPositionName
                                        .value
                                        .isNotEmpty) {
                                      if (!(matchesPosition && matchesDate)) {
                                        return const SizedBox.shrink();
                                      }
                                    } else if (Get.find<
                                            AdminSowAndPoController>()
                                        .filterContractorName
                                        .value
                                        .isNotEmpty) {
                                      if (!(matchesContractor && matchesDate)) {
                                        return const SizedBox.shrink();
                                      }
                                    } else {
                                      if (!matchesDate) {
                                        return const SizedBox.shrink();
                                      }
                                    }
                                    final positionId = positionsDetails.sId;
                                    bool isExpanded =
                                        expandedMap.containsKey(positionId)
                                            ? expandedMap[positionId]!
                                            : false;
                                    UserModel userModel =
                                        Get.find<Storage>().restoreUserData();

                                    // if (positionsDetails?.assignedByName == null ||
                                    //     (positionsDetails?.assignedByName != null &&
                                    //         positionsDetails!
                                    //             .assignedByName!.isEmpty)) {
                                    //   positionsDetails?.assignedByName =
                                    //       "${userModel.firstName?.split(" ")[0]} ${userModel.lastName}";
                                    // } else {
                                    //   // positionsDetails.assignedByName?.split(" ")[0];
                                    // }
                                    final assignedByName =
                                        positionsDetails.assignedBy?.fullName;

                                    String selectedValue;

                                    if (assignedByName == null ||
                                        assignedByName.isEmpty) {
                                      selectedValue = "Select User";
                                    } else {
                                      // Use only the first element if there is only one word, otherwise use both.
                                      selectedValue = assignedByName.length > 1
                                          ? "${assignedByName[0]} ${assignedByName[1] != "null" ? assignedByName[1] : ""}"
                                          : assignedByName[0];
                                    }
                                    bool isSelected = buildYourEventController
                                        .positionsSelection
                                        .contains(positionsDetails);

                                    return GestureDetector(
                                      onTap: () => setState(() {
                                        // expandedMap[positionId!] =
                                        //     !expandedMap[positionId]!;
                                      }),
                                      child: Container(
                                        width: double.infinity,
                                        margin:
                                            const EdgeInsets.only(bottom: 10),
                                        decoration: BoxDecoration(
                                            border:
                                                Border.all(color: whiteColor),
                                            color: positionsDetails
                                                        .isBackupPosition ==
                                                    true
                                                ? highlightedColor
                                                    .withOpacity(0.5)
                                                : Colors.transparent,
                                            borderRadius:
                                                BorderRadius.circular(5)),
                                        child: Column(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.all(10),
                                              child: Column(
                                                children: [
                                                  Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Row(
                                                        children: [
                                                          Expanded(
                                                            child: Column(
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                              children: [
                                                                Row(
                                                                  children: [
                                                                    Flexible(
                                                                      child: PositionWidgetHelper
                                                                          .buildPositionNameWithAction(
                                                                        context:
                                                                            context,
                                                                        positionsDetails:
                                                                            positionsDetails,
                                                                        eventId:
                                                                            eventId,
                                                                        sessionId:
                                                                            id,
                                                                      ),
                                                                    ),
                                                                    // GestureDetector(
                                                                    //   onDoubleTapDown:
                                                                    //       (TapDownDetails
                                                                    //           details) {
                                                                    //     if (positionsDetails!
                                                                    //             .isBackupPosition ==
                                                                    //         true) {
                                                                    //       return;
                                                                    //     } else {
                                                                    //       PositionActionsPopupHelper
                                                                    //           .showPopup(
                                                                    //         context:
                                                                    //             context,
                                                                    //         tapPosition:
                                                                    //             details.globalPosition,
                                                                    //         positionsDetails:
                                                                    //             positionsDetails,
                                                                    //         eventId:
                                                                    //             eventId,
                                                                    //       );
                                                                    //     }
                                                                    //   },
                                                                    //   onDoubleTap:
                                                                    //       () {},
                                                                    //   child:
                                                                    //       CustomText(
                                                                    //     text:
                                                                    //         "${positionsDetails?.positionName ?? ""}"
                                                                    //         "${positionsDetails?.positionOrder != 0 ? " -${positionsDetails?.positionOrder}" : ""}",
                                                                    //     textColor:
                                                                    //         whiteColor,
                                                                    //     textSize:
                                                                    //         10,
                                                                    //   ),
                                                                    // ),
                                                                    SizedBox(
                                                                      width:
                                                                          1.0.h,
                                                                    ),
                                                                    if (positionsDetails
                                                                            .traveldayDetails !=
                                                                        null)
                                                                      Padding(
                                                                        padding: const EdgeInsets
                                                                            .only(
                                                                            right:
                                                                                4,
                                                                            bottom:
                                                                                4),
                                                                        child:
                                                                            InkWell(
                                                                          onTap:
                                                                              () async {
                                                                            final travelDayController =
                                                                                Get.put(TravelDayController());
                                                                            Get.toNamed(
                                                                              Routes.travelDayScreen,
                                                                              arguments: {
                                                                                'eventId': eventId,
                                                                                'positionId': positionsDetails.sId,
                                                                                'positionName': positionsDetails.positionName,
                                                                                'contractorName': (positionsDetails.assignedContractor?.preferredName != null && positionsDetails.assignedContractor!.preferredName!.isNotEmpty) ? positionsDetails.assignedContractor!.preferredName : '${positionsDetails.assignedContractor?.firstName ?? ''} ${positionsDetails.assignedContractor?.lastName ?? ''}'.trim(),
                                                                                'positionStartDate': DateTime.tryParse(positionsDetails.startDate ?? ''),
                                                                                'traveldayDetails': {
                                                                                  'travelDayType': positionsDetails.traveldayDetails!.travelDayType,
                                                                                  'numberOfDays': positionsDetails.traveldayDetails!.numberOfDays,
                                                                                  'note': positionsDetails.traveldayDetails!.note,
                                                                                  'travelDetails': positionsDetails.traveldayDetails!.travelDetails
                                                                                      ?.map((e) => {
                                                                                            'date': e.date,
                                                                                            'rate': e.rate,
                                                                                            'customRateValue': e.customRateValue,
                                                                                            'chargesAppliesTo': e.chargesAppliesTo,
                                                                                            'customRateType': e.customRateType,
                                                                                          })
                                                                                      .toList(),
                                                                                },
                                                                                'isEditMode': true,
                                                                              },
                                                                            )?.then((_) {
                                                                              if (travelDayController.isDataModified.value) {
                                                                                travelDayController.isDataModified.value = false; // Reset flag
                                                                                Get.find<AdminApprovedEventAndPositionsController>().fetchSessionPositions(eventIds: eventId ?? '');
                                                                                // hitGetSessionPositions(); // Refresh the list
                                                                              }
                                                                            });
                                                                          },
                                                                          child: Image(
                                                                              image: const AssetImage("assets/images/calendar_aeroplane.png"),
                                                                              height: 3.h,
                                                                              color: whiteColor),
                                                                        ),
                                                                      ),
                                                                    SizedBox(
                                                                      width:
                                                                          1.0.h,
                                                                    ),
                                                                    if (PositionBadgeHelper
                                                                        .shouldShowFullDayBadge(
                                                                      isFullDay:
                                                                          positionsDetails.isFullDay ??
                                                                              false,
                                                                      isHalfDay: (positionsDetails.isHalfdayHours?.value ??
                                                                              false)
                                                                          ? (((positionsDetails.positionTerms?.clientHalfDayInc ?? eventData.terms?.clientHalfDayInc ?? false) &&
                                                                              (positionsDetails.positionTerms?.contractorHalfDayInc ?? eventData.terms?.contractorHalfDayInc ?? false)))
                                                                          : false,
                                                                      isHourlyRate: ((positionsDetails.positionTerms?.clientHourlyRate ??
                                                                              eventData
                                                                                  .terms?.clientHourlyRate ??
                                                                              false) &&
                                                                          (positionsDetails.positionTerms?.contractorHourlyRate ??
                                                                              eventData.terms?.contractorHourlyRate ??
                                                                              false)),
                                                                    ))
                                                                      PositionBadgeHelper
                                                                          .fullDayBadge(
                                                                              context),
                                                                  ],
                                                                ),

                                                                // Row(
                                                                //   crossAxisAlignment:
                                                                //       CrossAxisAlignment
                                                                //           .end,
                                                                //   children: [
                                                                //     if (positionsDetails
                                                                //                 .timeIn ==
                                                                //             "TBD" ||
                                                                //         positionsDetails
                                                                //                 .timeOut ==
                                                                //             "TBD")
                                                                //       CustomText(
                                                                //         text:
                                                                //             "${CustomWidgets.formattedStringDates(positionsDetails.startDate ?? "")} TBD (${positionsDetails.numberOfHours ?? ""} Hours)",
                                                                //         textColor:
                                                                //             whiteColor,
                                                                //         textSize:
                                                                //             isTab()
                                                                //                 ? 9
                                                                //                 : 8,
                                                                //       )
                                                                //     else
                                                                //       CustomText(
                                                                //         text:
                                                                //             "${CustomWidgets.formattedStringDates(positionsDetails.startDate ?? "")} ${CustomWidgets.utcToTimezone(positionsDetails.timeIn ?? "", eventData.eventTimeZone ?? "UTC")} - ${CustomWidgets.utcToTimezone(positionsDetails.timeOut ?? "", eventData.eventTimeZone ?? "UTC")}",
                                                                //         textColor:
                                                                //             whiteColor,
                                                                //         textSize:
                                                                //             isTab()
                                                                //                 ? 9
                                                                //                 : 8,
                                                                //       ),
                                                                //     SizedBox(
                                                                //       width: 2.w,
                                                                //     ),
                                                                //     if (positionsDetails
                                                                //             .overNightShift ==
                                                                //         true)
                                                                //       const OverNightIcon()
                                                                //   ],
                                                                // ),
                                                                PositionWidgetHelper
                                                                    .buildPositionTimeRow(
                                                                  positionsDetails:
                                                                      positionsDetails,
                                                                  eventData:
                                                                      eventData,
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                          InkWell(
                                                            onTap: () {
                                                              // setState(() {
                                                              if (isSelected) {
                                                                buildYourEventController
                                                                    .positionsSelection
                                                                    .remove(
                                                                        positionsDetails);
                                                              } else {
                                                                buildYourEventController
                                                                    .positionsSelection
                                                                    .add(positionsDetails ??
                                                                        PositionsDetails());
                                                              }
                                                              // Update "All Positions" state
                                                              buildYourEventController.isAllPositionEnable(buildYourEventController
                                                                      .positionsSelection
                                                                      .length ==
                                                                  positionsDetailsList
                                                                      .length);
                                                              // });
                                                            },
                                                            child: Row(
                                                              children: [
                                                                buildYourEventController
                                                                        .positionsSelection
                                                                        .contains(
                                                                            positionsDetails)
                                                                    ? Image(
                                                                        image: const AssetImage(
                                                                            "assets/images/ic_pink_check_box.png"),
                                                                        height:
                                                                            3.h,
                                                                      )
                                                                    : Container(
                                                                        height:
                                                                            2.5.h,
                                                                        width:
                                                                            2.5.h,
                                                                        decoration: BoxDecoration(
                                                                            border:
                                                                                Border.all(color: pinkColor),
                                                                            borderRadius: BorderRadius.circular(4)),
                                                                      ),
                                                              ],
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      SizedBox(
                                                        height: 1.5.h,
                                                      ),
                                                      Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Row(
                                                            children: [
                                                              const CustomText(
                                                                text:
                                                                    "Assigned Contractor : ",
                                                                textColor:
                                                                    whiteColor,
                                                                textSize: 10,
                                                              ),
                                                              Expanded(
                                                                child: positionsDetails
                                                                            .outSourceContractorId !=
                                                                        null
                                                                    ? buildContractorInfo(
                                                                        context,
                                                                        positionsDetails
                                                                            .outSourceContractorId,
                                                                        eventId:
                                                                            eventId)
                                                                    : buildContractorInfo(
                                                                        context,
                                                                        positionsDetails
                                                                            .assignedContractor,
                                                                        isFlagged: positionsDetails.assignedContractor?.isContractorFlagged ??
                                                                            false,
                                                                        isRestricted:
                                                                            positionsDetails.assignedContractor?.isContractorRestricted ??
                                                                                false,
                                                                        eventId:
                                                                            eventId),
                                                              ),
                                                            ],
                                                          ),
                                                          Row(
                                                            children: [
                                                              const CustomText(
                                                                text:
                                                                    "Breaks: " ??
                                                                        "",
                                                                textColor:
                                                                    whiteColor,
                                                                textSize: 10,
                                                              ),
                                                              Column(
                                                                children: [
                                                                  if ((positionsDetails.timeIn ==
                                                                              "TBD" &&
                                                                          positionsDetails.timeOut ==
                                                                              "TBD") &&
                                                                      (positionsDetails
                                                                              .numberOfHours
                                                                              ?.toInt())! >
                                                                          5 &&
                                                                      positionsDetails
                                                                          .selectOption
                                                                          .toString()
                                                                          .toLowerCase()
                                                                          .contains(
                                                                              "1 hour walk away"))
                                                                    const CustomText(
                                                                      text:
                                                                          "1 Hour Break" ??
                                                                              "",
                                                                      textColor:
                                                                          whiteColor,
                                                                      textSize:
                                                                          9,
                                                                    )
                                                                  else
                                                                    CustomText(
                                                                      text:
                                                                          "${CustomWidgets.utcToTimezone(positionsDetails.firstBreak ?? "", eventData.eventTimeZone!)} - ${CustomWidgets.utcToTimezone(positionsDetails.afterFirstBreakIn ?? "", eventData.eventTimeZone!)}" ??
                                                                              "",
                                                                      textColor:
                                                                          whiteColor,
                                                                      textSize:
                                                                          9,
                                                                    ),
                                                                  // CustomText(
                                                                  //   text:
                                                                  //       "${CustomWidgets.utcToTimezone(positionsDetails.secondBreak ?? "", eventData.eventTimeZone!)} - ${CustomWidgets.utcToTimezone(positionsDetails.afterSecondBreakIn ?? "", eventData.eventTimeZone!)}" ??
                                                                  //           "",
                                                                  //   textColor: whiteColor,
                                                                  //   textSize: 9,
                                                                  // ),
                                                                ],
                                                              )
                                                            ],
                                                          ),
                                                          SizedBox(
                                                            height: 1.h,
                                                          ),
                                                          Row(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .spaceBetween,
                                                            children: [
                                                              Row(
                                                                children: [
                                                                  CustomText(
                                                                    text:
                                                                        "Applied Contractor Rate: ",
                                                                    textColor:
                                                                        pinkColor,
                                                                    textSize:
                                                                        isTab()
                                                                            ? 9
                                                                            : 10,
                                                                  ),
                                                                  SizedBox(
                                                                    width: 70,
                                                                    child:
                                                                        CustomTextField(
                                                                      controller:
                                                                          appliedContractorRateController,
                                                                      textColor:
                                                                          whiteColor,
                                                                      fontSize:
                                                                          isTab()
                                                                              ? 9
                                                                              : 10,
                                                                      height:
                                                                          3.5.h,
                                                                      borderColor:
                                                                          pinkColor,
                                                                      borderRadius:
                                                                          5,
                                                                      textInputType: const TextInputType
                                                                          .numberWithOptions(
                                                                          decimal:
                                                                              true,
                                                                          signed:
                                                                              true),
                                                                      hintText:
                                                                          "Rate",
                                                                      onEditingComplete:
                                                                          () {
                                                                        final contractorController =
                                                                            appliedContractorRateController;

                                                                        if (contractorController !=
                                                                            null) {
                                                                          String
                                                                              value =
                                                                              (contractorController.text ?? "").trim();
                                                                          if (value
                                                                              .isNotEmpty) {
                                                                            double
                                                                                effectiveAppliedContractorRate =
                                                                                double.tryParse(value) ?? 0.0;

                                                                            // Calculate CA rate based on the three OR conditions
                                                                            double?
                                                                                calculatedCARate;

                                                                            final terms =
                                                                                eventData.terms;
                                                                            final positionTerms =
                                                                                positionsDetails.positionTerms;

                                                                            // Calculate time difference
                                                                            double
                                                                                timeDiff =
                                                                                0;
                                                                            if (positionsDetails.timeIn != null &&
                                                                                positionsDetails.timeOut != null &&
                                                                                positionsDetails.timeIn != "TBD" &&
                                                                                positionsDetails.timeOut != "TBD") {
                                                                              final timeDiffData = Calculator.calculateTimeDiffNew(positionsDetails.timeIn ?? "", positionsDetails.timeOut ?? "", positionsDetails.selectOption ?? "", isHalfday: positionsDetails.isHalfdayHours?.value ?? false, terms: terms);
                                                                              timeDiff = timeDiffData['timeDiff'] ?? 0;
                                                                            } else if (positionsDetails.numberOfHours != null) {
                                                                              timeDiff = positionsDetails.numberOfHours!.toDouble();
                                                                            }

                                                                            // Check the three conditions (OR logic)
                                                                            bool
                                                                                contractorHourlyRateOn =
                                                                                positionTerms?.contractorHourlyRate ?? false;
                                                                            bool
                                                                                contractorHalfDayOn =
                                                                                positionTerms?.contractorHalfDayInc ?? false;
                                                                            bool
                                                                                timeDiffLessThanOrEqual5 =
                                                                                timeDiff <= 5;

                                                                            // If ANY condition is true, CA rate = applied contractor rate
                                                                            bool
                                                                                isFullDay =
                                                                                positionsDetails.isFullDay ?? false;
                                                                            if (timeDiffLessThanOrEqual5) {
                                                                              // For <= 5 hours case
                                                                              if (isFullDay && !contractorHourlyRateOn && !contractorHalfDayOn) {
                                                                                // Default full day is true and hourly/half-day are disabled
                                                                                calculatedCARate = (effectiveAppliedContractorRate * 10) / 11; // California rate
                                                                              } else {
                                                                                // Others: contractor rate == California rate
                                                                                calculatedCARate = effectiveAppliedContractorRate;
                                                                              }
                                                                            } else {
                                                                              // For > 5 hours case
                                                                              if (contractorHourlyRateOn || contractorHalfDayOn || timeDiffLessThanOrEqual5) {
                                                                                calculatedCARate = effectiveAppliedContractorRate;
                                                                              } else {
                                                                                calculatedCARate = (effectiveAppliedContractorRate * 10) / 11;
                                                                              }
                                                                            }

                                                                            // if (contractorHourlyRateOn ||
                                                                            //     contractorHalfDayOn ||
                                                                            //     timeDiffLessThanOrEqual5) {
                                                                            //   calculatedCARate =
                                                                            //       effectiveAppliedContractorRate;
                                                                            // } else {
                                                                            //   // Apply formula
                                                                            //   calculatedCARate =
                                                                            //       (effectiveAppliedContractorRate * 10) /
                                                                            //           11;
                                                                            // }

                                                                            // Update position's rates locally
                                                                            positionsDetails.updatedContractorRate =
                                                                                effectiveAppliedContractorRate.toInt();
                                                                            positionsDetails.californiaContractorRate =
                                                                                double.parse(calculatedCARate.toStringAsFixed(2));

                                                                            // Update in controller
                                                                            Get.find<AdminApprovedEventAndPositionsController>().updateAppliedContractorRate(
                                                                              positionsDetails.sId ?? '',
                                                                              effectiveAppliedContractorRate,
                                                                              id!,
                                                                            );

                                                                            // Force recalculation
                                                                            Get.find<AdminApprovedEventAndPositionsController>().calculateTotals();

                                                                            // Force UI refresh
                                                                            Get.find<AdminApprovedEventAndPositionsController>().filteredSessionPositions.refresh();

                                                                            // Trigger setState to rebuild the widget
                                                                            setState(() {});

                                                                            // Call API with CA rate
                                                                            Get.find<AdminApprovedEventAndPositionsController>().hitEstimatedAppliedContractorRateApi(
                                                                              updatedContractorRate: effectiveAppliedContractorRate,
                                                                              documentId: positionsDetails.sId ?? "",
                                                                              sessionId: sessionData.sId ?? "",
                                                                              californiaContractorRate: calculatedCARate,
                                                                            );
                                                                          }
                                                                        }
                                                                      },
                                                                    ),
                                                                  )
                                                                ],
                                                              ),
                                                              // Row(
                                                              //   children: [
                                                              //     CustomText(
                                                              //       text:
                                                              //           "Applied Contractor Rate: ",
                                                              //       textColor:
                                                              //           pinkColor,
                                                              //       textSize: isTab()
                                                              //           ? 9
                                                              //           : 10,
                                                              //     ),
                                                              //     // Wrap the CustomTextField in a Container with fixed width
                                                              //     SizedBox(
                                                              //       width:
                                                              //           70, // Fixed width to prevent unbounded width error
                                                              //       child:
                                                              //           CustomTextField(
                                                              //         controller: Get.find<
                                                              //                     AdminApprovedEventAndPositionsController>()
                                                              //                 .appliedContractorRateControllers[
                                                              //             id]![index],
                                                              //         textColor:
                                                              //             whiteColor,
                                                              //         fontSize:
                                                              //             isTab()
                                                              //                 ? 9
                                                              //                 : 10,
                                                              //         height: 3.5.h,
                                                              //         borderColor:
                                                              //             pinkColor,
                                                              //         borderRadius: 5,
                                                              //         textInputType:
                                                              //             TextInputType
                                                              //                 .number,
                                                              //         hintText:
                                                              //             "Rate",
                                                              //         onEditingComplete:
                                                              //             () {
                                                              //           final contractorController =
                                                              //               Get.find<AdminApprovedEventAndPositionsController>()
                                                              //                       .appliedContractorRateControllers[id]
                                                              //                   ?[
                                                              //                   index];

                                                              //           if (contractorController !=
                                                              //               null) {
                                                              //             String
                                                              //                 value =
                                                              //                 (contractorController.text ??
                                                              //                         "")
                                                              //                     .trim();
                                                              //             if (value
                                                              //                 .isNotEmpty) {
                                                              //               double
                                                              //                   effectiveAppliedContractorRate =
                                                              //                   double.tryParse(value) ??
                                                              //                       0.0;

                                                              //               // Calculate CA rate based on conditions
                                                              //               double?
                                                              //                   calculatedCARate;

                                                              //               // Get terms for calculation
                                                              //               final terms =
                                                              //                   eventData
                                                              //                       .terms;
                                                              //               final positionTerms =
                                                              //                   positionsDetails
                                                              //                       ?.positionTerms;

                                                              //               // Calculate time difference
                                                              //               double
                                                              //                   timeDiff =
                                                              //                   0;
                                                              //               if (positionsDetails?.timeIn != null &&
                                                              //                   positionsDetails?.timeOut !=
                                                              //                       null &&
                                                              //                   positionsDetails?.timeIn !=
                                                              //                       "TBD" &&
                                                              //                   positionsDetails?.timeOut !=
                                                              //                       "TBD") {
                                                              //                 final timeDiffData = Calculator.calculateTimeDiffNew(
                                                              //                     positionsDetails?.timeIn ??
                                                              //                         "",
                                                              //                     positionsDetails?.timeOut ??
                                                              //                         "",
                                                              //                     positionsDetails?.selectOption ??
                                                              //                         "",
                                                              //                     isHalfday: positionsDetails?.isHalfdayHours?.value ??
                                                              //                         false,
                                                              //                     terms:
                                                              //                         terms);
                                                              //                 timeDiff =
                                                              //                     timeDiffData['timeDiff'] ??
                                                              //                         0;
                                                              //               } else if (positionsDetails
                                                              //                       ?.numberOfHours !=
                                                              //                   null) {
                                                              //                 timeDiff = positionsDetails!
                                                              //                     .numberOfHours!
                                                              //                     .toDouble()!;
                                                              //               }

                                                              //               // Check the three conditions
                                                              //               bool
                                                              //                   contractorHourlyRateOn =
                                                              //                   positionTerms?.contractorHourlyRate ??
                                                              //                       false;
                                                              //               bool
                                                              //                   contractorHalfDayOn =
                                                              //                   positionTerms?.contractorHalfDayInc ??
                                                              //                       false;
                                                              //               bool
                                                              //                   timeDiffLessThanOrEqual5 =
                                                              //                   timeDiff <=
                                                              //                       5;

                                                              //               // Apply the OR logic for CA rate calculation
                                                              //               if (contractorHourlyRateOn ||
                                                              //                   contractorHalfDayOn ||
                                                              //                   timeDiffLessThanOrEqual5) {
                                                              //                 calculatedCARate =
                                                              //                     effectiveAppliedContractorRate; // Equal to applied contractor rate
                                                              //               } else {
                                                              //                 calculatedCARate =
                                                              //                     (effectiveAppliedContractorRate * 10) /
                                                              //                         11; // Apply formula
                                                              //               }

                                                              //               // Update the position's rates locally
                                                              //               positionsDetails
                                                              //                       ?.updatedContractorRate =
                                                              //                   effectiveAppliedContractorRate
                                                              //                       .toInt();
                                                              //               positionsDetails
                                                              //                       ?.californiaContractorRate =
                                                              //                   double.parse(
                                                              //                       calculatedCARate.toStringAsFixed(2));

                                                              //               // Update in controller
                                                              //               Get.find<
                                                              //                       AdminApprovedEventAndPositionsController>()
                                                              //                   .updateAppliedContractorRate(
                                                              //                 index,
                                                              //                 effectiveAppliedContractorRate,
                                                              //                 id!,
                                                              //               );

                                                              //               // Force recalculation
                                                              //               Get.find<
                                                              //                       AdminApprovedEventAndPositionsController>()
                                                              //                   .calculateTotals();

                                                              //               // Force UI refresh
                                                              //               Get.find<
                                                              //                       AdminApprovedEventAndPositionsController>()
                                                              //                   .filteredSessionPositions
                                                              //                   .refresh();

                                                              //               // Trigger setState to rebuild the widget
                                                              //               setState(
                                                              //                   () {});

                                                              //               // Call API with CA rate
                                                              //               Get.find<
                                                              //                       AdminApprovedEventAndPositionsController>()
                                                              //                   .hitEstimatedAppliedContractorRateApi(
                                                              //                 updatedContractorRate:
                                                              //                     effectiveAppliedContractorRate.toInt(),
                                                              //                 documentId:
                                                              //                     positionsDetails?.sId ??
                                                              //                         "",
                                                              //                 sessionId:
                                                              //                     sessionData.sId ??
                                                              //                         "",
                                                              //                 californiaContractorRate:
                                                              //                     calculatedCARate, // Pass the calculated CA rate
                                                              //               );
                                                              //             }
                                                              //             return value;
                                                              //           }
                                                              //           return "";
                                                              //         },
                                                              //       ),
                                                              //     )
                                                              //   ],
                                                              // ),
                                                              if (eventData
                                                                      .terms
                                                                      ?.californiaContractorPO_SOW ??
                                                                  false)
                                                                Row(
                                                                  children: [
                                                                    CustomText(
                                                                      text:
                                                                          "CA Rate: ",
                                                                      textColor:
                                                                          pinkColor,
                                                                      textSize:
                                                                          isTab()
                                                                              ? 9
                                                                              : 10,
                                                                    ),
                                                                    CustomText(
                                                                      text:
                                                                          "\$${(positionsDetails.californiaContractorRate != null && positionsDetails.californiaContractorRate != 0 && positionsDetails.californiaContractorRate.toString() != "0") ? positionsDetails.californiaContractorRate?.toStringAsFixed(2) : (positionsDetails.defaultRate != null ? positionsDetails.defaultRate?.toStringAsFixed(2) : "")}",
                                                                      textColor:
                                                                          whiteColor,
                                                                      textSize:
                                                                          isTab()
                                                                              ? 9
                                                                              : 10,
                                                                    )
                                                                  ],
                                                                ),
                                                            ],
                                                          )
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                  Visibility(
                                                    visible: isExpanded,
                                                    child: Column(
                                                      children: [
                                                        Divider(
                                                          color: pinkColor,
                                                          height: 2.h,
                                                        ),
                                                        Row(
                                                          children: [
                                                            Expanded(
                                                              child: Row(
                                                                children: [
                                                                  const CustomText(
                                                                    text:
                                                                        "Attire: ",
                                                                    textColor:
                                                                        pinkColor,
                                                                    textSize:
                                                                        10,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w400,
                                                                  ),
                                                                  CustomText(
                                                                    text: positionsDetails
                                                                            .attire ??
                                                                        "",
                                                                    textColor:
                                                                        whiteColor,
                                                                    textSize:
                                                                        10,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w400,
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            // Expanded(
                                                            //   child: Row(
                                                            //     mainAxisAlignment:
                                                            //         MainAxisAlignment.end,
                                                            //     children: [
                                                            //       InkWell(
                                                            //         onTap: () {
                                                            //           UpdatePosition()
                                                            //               .showUpdatePositionDialog(
                                                            //                   model:
                                                            //                       positionsDetails,
                                                            //                   data: sessionData,
                                                            //                   context: context,
                                                            //                   index: index,
                                                            //                   setState: setState);
                                                            //         },
                                                            //         child: Image(
                                                            //           image: const AssetImage(
                                                            //               "assets/images/ic_edit_admin.png"),
                                                            //           height: 3.h,
                                                            //         ),
                                                            //       ),
                                                            //       SizedBox(
                                                            //         width: 2.w,
                                                            //       ),
                                                            //       InkWell(
                                                            //         onTap: () {
                                                            //           UpdatePosition()
                                                            //               .showDeletePositionDialog(
                                                            //                   model:
                                                            //                       positionsDetails,
                                                            //                   index: index,
                                                            //                   data: sessionData,
                                                            //                   id: id!);
                                                            //         },
                                                            //         child: Image(
                                                            //           image: const AssetImage(
                                                            //               "assets/images/ic_delete_admin.png"),
                                                            //           height: 3.h,
                                                            //         ),
                                                            //       ),
                                                            //     ],
                                                            //   ),
                                                            // ),
                                                          ],
                                                        ),
                                                        Divider(
                                                          color: pinkColor,
                                                          height: 2.h,
                                                        ),
                                                        Row(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            const CustomText(
                                                              text: "Comment: ",
                                                              textColor:
                                                                  pinkColor,
                                                              textSize: 10,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                            ),
                                                            Expanded(
                                                              child: CustomText(
                                                                text: positionsDetails
                                                                        .additionalComments ??
                                                                    "",
                                                                textColor:
                                                                    whiteColor,
                                                                textSize: 10,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                        Divider(
                                                          color: pinkColor,
                                                          height: 2.h,
                                                        ),
                                                        SizedBox(
                                                          height: 1.h,
                                                        ),
                                                        Row(
                                                          children: [
                                                            Expanded(
                                                              child: InkWell(
                                                                onTap: () {
                                                                  buildYourEventController
                                                                      .positionsSelection
                                                                      .clear();
                                                                  buildYourEventController
                                                                      .positionsSelection
                                                                      .add(positionsDetails ??
                                                                          PositionsDetails());
                                                                  showMutipleAssignContractorDialog(
                                                                      sessionName:
                                                                          sessionData.sessionName ??
                                                                              "",
                                                                      eventId:
                                                                          eventId ??
                                                                              "",
                                                                      sessionId:
                                                                          sessionData.sId ??
                                                                              "");
                                                                },
                                                                child:
                                                                    Container(
                                                                  width: double
                                                                      .infinity,
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .all(
                                                                          14),
                                                                  decoration: BoxDecoration(
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              5),
                                                                      border: Border.all(
                                                                          color:
                                                                              whiteColor)),
                                                                  child:
                                                                      CustomText(
                                                                    textColor:
                                                                        whiteColor,
                                                                    textSize:
                                                                        11,
                                                                    text: Get.find<AdminApprovedEventAndPositionsController>().isContractorPrivacyEnabled.value ==
                                                                            true
                                                                        ? (() {
                                                                            final name =
                                                                                positionsDetails.contractorName?.trim().replaceAll(RegExp(r'\s+'), ' ');

                                                                            if (name != null &&
                                                                                name.split(" ").length >= 2) {
                                                                              final parts = name.split(" ");
                                                                              return "${parts[0]} ${parts[1][0]}.";
                                                                            } else if (positionsDetails.assignedContractor != null || positionsDetails.outSourceContractorId != null) {
                                                                              final contractor = positionsDetails.outSourceContractorId ?? positionsDetails.assignedContractor;

                                                                              if (contractor?.preferredName != null && contractor?.preferredName!.trim().isNotEmpty) {
                                                                                return contractor.preferredName!;
                                                                              }
                                                                              debugPrint("Contractor Name: ${contractor?.firstName} ${contractor?.lastName}");
                                                                              return "${contractor?.firstName ?? ""} ${contractor?.lastName?.isNotEmpty == true ? contractor?.lastName : ""}".trim();
                                                                            } else {
                                                                              return "Select Contractor";
                                                                            }
                                                                          })()
                                                                        : (() {
                                                                            if (positionsDetails.assignedContractor != null ||
                                                                                positionsDetails.outSourceContractorId != null) {
                                                                              final contractor = positionsDetails.outSourceContractorId ?? positionsDetails.assignedContractor;

                                                                              if (contractor?.preferredName != null && contractor.preferredName!.trim().isNotEmpty) {
                                                                                return contractor.preferredName!;
                                                                              }

                                                                              final fullName = "${contractor.firstName ?? ""} ${contractor.lastName ?? ""}".trim();
                                                                              return fullName.isNotEmpty ? fullName : "Select Contractor";
                                                                            }
                                                                            return "Select Contractor";
                                                                          })(),
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                            SizedBox(
                                                              width: 1.w,
                                                            ),
                                                            InkWell(
                                                              onTapDown: (e) {
                                                                showMenu(
                                                                    context:
                                                                        context,
                                                                    position: RelativeRect.fromLTRB(
                                                                        e.globalPosition
                                                                            .dx,
                                                                        e.globalPosition
                                                                            .dy,
                                                                        e.globalPosition
                                                                            .dx,
                                                                        e.globalPosition
                                                                            .dy),
                                                                    items: [
                                                                      PopupMenuItem(
                                                                        onTap:
                                                                            () {
                                                                          showNewUserAddDialog(
                                                                              title: "Assign Contractor User",
                                                                              btnName: "Assign User",
                                                                              onTap: (payload) async {
                                                                                payload['isInviteContractor'] = true;
                                                                                payload['positionIds'] = [
                                                                                  {
                                                                                    "id": positionsDetails.sId
                                                                                  }
                                                                                ];

                                                                                payload['assignToPositions'] = true;
                                                                                payload['sessionId'] = sessionData.sId;
                                                                                payload['eventId'] = eventId;
                                                                                payload['positions'] = [
                                                                                  {
                                                                                    "Id": positionsDetails.sId,
                                                                                    "positionId": positionsDetails.positionId,
                                                                                    "sessionId": sessionData.sId,
                                                                                  }
                                                                                ];

                                                                                // Check if phone only (no email)
                                                                                // bool hasEmail = (payload['email'] as String?)?.isNotEmpty ?? false;
                                                                                // bool hasPhone = (payload['mobile'] as String?)?.isNotEmpty ?? false;
                                                                                // bool isProvisional = hasPhone && !hasEmail;
                                                                                // if (isProvisional) {
                                                                                //   // Phone only - use provisional API for 3rd party/outsourced/normal
                                                                                //   await approvedEventController.hitAddContractorAPi(payload, eventId ?? "", isProvisional: true);
                                                                                //   // print(payload);
                                                                                // } else
                                                                                bool result = false;
                                                                                if (payload['is3rdParty'] == true) {
                                                                                  String contractorType = payload['contractorType'] ?? "thirdParty";

                                                                                  if (contractorType == "outSource" || contractorType == "thirdParty") {
                                                                                    // Email provided - use regular outsourced API
                                                                                    result = await approvedEventController.hitAddOutsourcedContractorApi(payload, eventId ?? "");
                                                                                    // print(payload);
                                                                                  }
                                                                                } else {
                                                                                  // Email provided - use regular API
                                                                                  result = await approvedEventController.hitAddContractorAPi(payload, eventId ?? "", isProvisional: false);
                                                                                  // print(payload);
                                                                                }
                                                                                return result;
                                                                              });
                                                                        },
                                                                        child:
                                                                            CustomText(
                                                                          text:
                                                                              "Assign New Contractor",
                                                                          textColor:
                                                                              pinkColor,
                                                                          textSize: isTab()
                                                                              ? 4.sp
                                                                              : 8.sp,
                                                                        ),
                                                                      ),
                                                                      if (positionsDetails.assignedContractor !=
                                                                              null &&
                                                                          positionsDetails.isGeneratedPo ==
                                                                              false)
                                                                        PopupMenuItem(
                                                                          onTap:
                                                                              () {
                                                                            CustomAlertDialog.showAlertDialog(
                                                                                onTap: () {
                                                                                  Get.back();
                                                                                  final payload = {
                                                                                    "Ids": [
                                                                                      {
                                                                                        "Id": positionsDetails.sId,
                                                                                        "contractorId": positionsDetails.assignedContractor?.id,
                                                                                      }
                                                                                    ]
                                                                                  };
                                                                                  approvedEventController.hitRemoveAssignedContractor(payload, eventId ?? "");
                                                                                },
                                                                                title: "Alert",
                                                                                btnText: "Unassign",
                                                                                subTitle: "Are you sure, you want to remove this contractor from this positon .");
                                                                          },
                                                                          child:
                                                                              CustomText(
                                                                            text:
                                                                                "Unassign Contractor",
                                                                            textColor:
                                                                                pinkColor,
                                                                            textSize: isTab()
                                                                                ? 4.sp
                                                                                : 8.sp,
                                                                          ),
                                                                        ),
                                                                    ]);
                                                              },
                                                              child: const Icon(
                                                                Icons
                                                                    .more_vert_rounded,
                                                                color:
                                                                    whiteColor,
                                                                size: 26,
                                                              ),
                                                            )
                                                          ],
                                                        ),

                                                        SizedBox(
                                                          height: 1.h,
                                                        ),
                                                        const Align(
                                                          alignment: Alignment
                                                              .centerLeft,
                                                          child: CustomText(
                                                            text:
                                                                "Assigned By:",
                                                            fontWeight:
                                                                FontWeight.w300,
                                                            textSize: 12,
                                                            textColor:
                                                                whiteColor,
                                                          ),
                                                        ),
                                                        SizedBox(
                                                          height: .5.h,
                                                        ),
                                                        Container(
                                                          height: 6.h,
                                                          width: MediaQuery.of(
                                                                          context)
                                                                      .orientation ==
                                                                  Orientation
                                                                      .portrait
                                                              ? MediaQuery.of(
                                                                      context)
                                                                  .size
                                                                  .width
                                                              : MediaQuery.of(
                                                                          context)
                                                                      .size
                                                                      .width *
                                                                  0.8,
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  horizontal:
                                                                      15),
                                                          decoration:
                                                              BoxDecoration(
                                                            border: Border.all(
                                                                color:
                                                                    whiteColor,
                                                                width: 0.8),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        5),
                                                          ),
                                                          child:
                                                              DropdownButtonHideUnderline(
                                                            child:
                                                                DropdownButton<
                                                                    Map<String,
                                                                        String>>(
                                                              // icon: const Icon(
                                                              //     Icons
                                                              //         .keyboard_arrow_down,
                                                              //     color: Colors
                                                              //         .transparent),
                                                              // iconEnabledColor:
                                                              //     Colors.transparent,
                                                              isExpanded: true,
                                                              isDense: true,
                                                              dropdownColor:
                                                                  blackColor,
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          10),
                                                              hint: Text(
                                                                assignedByName ??
                                                                    "Select User",
                                                                style:
                                                                    TextStyle(
                                                                  fontSize:
                                                                      isTab()
                                                                          ? 8.sp
                                                                          : 12.sp,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                  color: selectedValue ==
                                                                          null
                                                                      ? lightWhiteColor
                                                                      : whiteColor,
                                                                ),
                                                              ),
                                                              items: approvedEventCoordinatorController
                                                                  .assignedBy
                                                                  .map((user) {
                                                                return DropdownMenuItem<
                                                                    Map<String,
                                                                        String>>(
                                                                  value: {
                                                                    "id":
                                                                        user.id ??
                                                                            "",
                                                                    "fullName":
                                                                        user.fullName ??
                                                                            "",
                                                                    "userRole":
                                                                        user.userRole ??
                                                                            ""
                                                                  },
                                                                  child: Text(
                                                                    user.fullName ??
                                                                        "",
                                                                    style:
                                                                        TextStyle(
                                                                      fontSize: isTab()
                                                                          ? 8.sp
                                                                          : 11.sp,
                                                                      color:
                                                                          whiteColor,
                                                                    ),
                                                                  ),
                                                                );
                                                              }).toList(),
                                                              onChanged:
                                                                  (selectedUser) {
                                                                if (selectedUser !=
                                                                    null) {
                                                                  String
                                                                      userId =
                                                                      selectedUser[
                                                                              "id"] ??
                                                                          "";
                                                                  String
                                                                      userRole =
                                                                      selectedUser[
                                                                              "userRole"] ??
                                                                          "";

                                                                  final payload =
                                                                      {
                                                                    "ids": [
                                                                      {
                                                                        "id": positionsDetails
                                                                            .sId,
                                                                        "sessionId":
                                                                            sessionData.sId,
                                                                        "userId":
                                                                            userId,
                                                                        "isFreelanceEC": userRole ==
                                                                                "FreelanceEC"
                                                                            ? true
                                                                            : false,
                                                                      }
                                                                    ]
                                                                  };
                                                                  // CustomWidgets
                                                                  //     .showLoader();
                                                                  approvedEventController
                                                                      .hitAssignByApi(
                                                                          payload,
                                                                          eventId ??
                                                                              "");
                                                                  // Call API with userId
                                                                  // DioClient().patch(
                                                                  //   "${ApiUrls.updateAssignedBy}?sessionId=${sessionData.sId}&Id=${positionsDetails?.sId ?? ""}&userId=$userId",
                                                                  //   {},
                                                                  // ).then((value) {
                                                                  //   Get.back();
                                                                  //   if (value !=
                                                                  //       null) {
                                                                  //     CustomWidgets.successSnackBar(
                                                                  //         content: value
                                                                  //                 .data["message"] ??
                                                                  //             "User Assigned Successfully");
                                                                  //     WidgetsBinding
                                                                  //         .instance
                                                                  //         .addPostFrameCallback(
                                                                  //             (timeStamp) async {
                                                                  //       Get.back();
                                                                  //       Get.find<AdminApprovedEventAndPositionsController>().hitGetActionRequiredDetailApi(
                                                                  //           eventId ??
                                                                  //               "",
                                                                  //           isEventsTab:
                                                                  //               true);
                                                                  //     });
                                                                  //   }
                                                                  // });

                                                                  // Update selected value
                                                                  selectedValue =
                                                                      userId;
                                                                }
                                                              },
                                                            ),
                                                          ),
                                                        ),
                                                        // CustomDropdownButton(
                                                        //   selectedValue: selectedValue ??
                                                        //       "Select User", // Fix selectedValue handling
                                                        //   heading: "Assigned By",
                                                        //   items: submittedEventsController
                                                        //       .assignedBy
                                                        //       .map((e) => e.fullName ?? "")
                                                        //       .toList(),
                                                        //   onChanged: (selectedUser) {},
                                                        // ),

                                                        SizedBox(
                                                          height: 1.3.h,
                                                        ),
                                                        Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .center,
                                                          children: [
                                                            Expanded(
                                                              child: CustomButton(
                                                                  onTap:
                                                                      // positionsDetails.isBackupPosition == true
                                                                      //     ? null // Disable button for backup positions
                                                                      //     :
                                                                      () {
                                                                    void showDisabledReasonDialog(
                                                                        List<String>
                                                                            reasons) {
                                                                      showDialog(
                                                                        context:
                                                                            context,
                                                                        builder:
                                                                            (context) =>
                                                                                AlertDialog(
                                                                          backgroundColor:
                                                                              blackColor,
                                                                          shape:
                                                                              RoundedRectangleBorder(
                                                                            borderRadius:
                                                                                BorderRadius.circular(15),
                                                                            side:
                                                                                const BorderSide(color: pinkColor, width: 1),
                                                                          ),
                                                                          title:
                                                                              const CustomText(
                                                                            text:
                                                                                "Cannot Generate SOW",
                                                                            textColor:
                                                                                pinkColor,
                                                                            fontWeight:
                                                                                FontWeight.bold,
                                                                            textSize:
                                                                                16,
                                                                          ),
                                                                          content:
                                                                              Column(
                                                                            mainAxisSize:
                                                                                MainAxisSize.min,
                                                                            crossAxisAlignment:
                                                                                CrossAxisAlignment.start,
                                                                            children: reasons
                                                                                .map((reason) => Padding(
                                                                                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                                                                                      child: Row(
                                                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                                                        children: [
                                                                                          const CustomText(text: "• ", textColor: whiteColor),
                                                                                          Expanded(
                                                                                            child: CustomText(
                                                                                              text: reason,
                                                                                              textColor: whiteColor,
                                                                                              textSize: 14,
                                                                                            ),
                                                                                          ),
                                                                                        ],
                                                                                      ),
                                                                                    ))
                                                                                .toList(),
                                                                          ),
                                                                          actions: [
                                                                            CustomButton(
                                                                              onTap: () => Navigator.pop(context),
                                                                              title: "OK",
                                                                              color: pinkColor,
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      );
                                                                    }

                                                                    // Disable if no contractor assigned OR contractor hasn't accepted agreements
                                                                    final contractor =
                                                                        positionsDetails
                                                                            .assignedContractor;
                                                                    List<String>
                                                                        reasons =
                                                                        [];

                                                                    if (contractor ==
                                                                        null) {
                                                                      reasons.add(
                                                                          "No contractor assigned to this position.");
                                                                    } else {
                                                                      if (contractor
                                                                              .isAgreementAccepted ==
                                                                          false) {
                                                                        reasons.add(
                                                                            "Contractor has not accepted the required agreements yet.");
                                                                      }
                                                                      if (contractor
                                                                              .isGustoApproved ==
                                                                          false) {
                                                                        reasons.add(
                                                                            "Contractor is not HR approved.");
                                                                      }
                                                                    }

                                                                    if (reasons
                                                                        .isNotEmpty) {
                                                                      showDisabledReasonDialog(
                                                                          reasons);
                                                                      return;
                                                                    }
                                                                    adminSowAndPoController
                                                                            .sessionId
                                                                            .value =
                                                                        id ??
                                                                            "";
                                                                    adminSowAndPoController
                                                                            .eventId
                                                                            .value =
                                                                        eventId ??
                                                                            "";
                                                                    adminSowAndPoController
                                                                        .positionId
                                                                        .value = positionsDetails
                                                                            .sId ??
                                                                        "";
                                                                    positionsDetails.assignedContractor !=
                                                                            null
                                                                        ? Get.toNamed(
                                                                            Routes
                                                                                .adminSowAndPoGenerateScreen,
                                                                            arguments: {
                                                                                "isFromFrom": true,
                                                                                "assignedContractor": positionsDetails.assignedContractor?.id
                                                                              })?.then(
                                                                            (_) {
                                                                            List<dynamic>
                                                                                selectedPositions =
                                                                                buildYourEventController.positionsSelection.toList();
                                                                            _updateSelectedPositionsWithFreshData(selectedPositions);
                                                                          })
                                                                        : null;
                                                                  },
                                                                  height: 5.h,
                                                                  isElevation: positionsDetails.isGeneratedSow! ? 2 : 0,
                                                                  color:
                                                                      // positionsDetails.isBackupPosition == true
                                                                      //     ? const Color(0xff4d4d4d) // Grey color for disabled state
                                                                      //     :
                                                                      positionsDetails.assignedContractor != null
                                                                          ? (positionsDetails.assignedContractor?.isAgreementAccepted == false || positionsDetails.assignedContractor?.isGustoApproved == false)
                                                                              ? const Color(0xff4d4d4d) // grey — agreement not accepted or not HR approved
                                                                              : positionsDetails.isGeneratedSow == true
                                                                                  ? nameColor
                                                                                  : pinkColor
                                                                          : const Color(0xff4d4d4d),
                                                                  title: positionsDetails.isGeneratedSow == true ? "Regenerate SOW" : "Generate SOW"),
                                                            ),
                                                            if (positionsDetails
                                                                    .isGeneratedSow ==
                                                                true)
                                                              IconButton(
                                                                padding:
                                                                    EdgeInsets
                                                                        .zero,
                                                                onPressed: () {
                                                                  showAlertDailogSavedByList(
                                                                      positionsDetails
                                                                              .savedBy ??
                                                                          [],
                                                                      context,
                                                                      eventData
                                                                          .eventTimeZone!);
                                                                },
                                                                icon:
                                                                    const Icon(
                                                                  Icons
                                                                      .info_outline,
                                                                  color: Colors
                                                                      .white,
                                                                ),
                                                              )
                                                          ],
                                                        ),
                                                        SizedBox(
                                                          height: 1.3.h,
                                                        )
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Container(
                                              width: double.infinity,
                                              decoration: const BoxDecoration(
                                                color: pinkColor,
                                                borderRadius: BorderRadius.only(
                                                  bottomLeft:
                                                      Radius.circular(5),
                                                  bottomRight:
                                                      Radius.circular(5),
                                                ),
                                              ),
                                              child: InkWell(
                                                onTap: () {
                                                  setState(() {
                                                    expandedMap[positionId!] =
                                                        !isExpanded;
                                                  });
                                                },
                                                child: Center(
                                                  child: Icon(
                                                    isExpanded
                                                        ? Icons
                                                            .keyboard_arrow_up
                                                        : Icons
                                                            .keyboard_arrow_down,
                                                    color: appColor,
                                                    size: 24,
                                                  ),
                                                ),
                                              ),
                                            )
                                          ],
                                        ),
                                      ),
                                    );
                                  }),
                          ],
                        ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    });
  }

  generateSow(PositionsDetails data) async {
    CustomWidgets.showLoader();
    // String url = "${ApiUrls.SOWGenerated}?eventId=${eventId!}&contractorId=${data.assignedContractor.id}";
    // String id = "${data.assignedContractor.id}";
    await DioClient().patch(
        "${ApiUrls.SOWGenerated}?eventId=${eventId!}&contractorId=${data.assignedContractor?.id}",
        {}).then((value) {
      Get.back();
      if (value != null) {
        if (data.isGeneratedSow == false) {
          WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
            await Get.find<AdminApprovedEventAndPositionsController>()
                .hitGetActionRequiredDetailApi(eventId ?? "", isEventsTab: true)
                .then((_) {
              Get.back();
              hitSowDetailApi(data.assignedContractor);
            });
          });
        }
        hitSowDetailApi(data.assignedContractor?.id);
        // var response = SingleResponse<SowDetailModel>.fromJson(
        //     value.data, (json) => SowDetailModel.fromJson(json));
        // adminSowAndPoController.sowDetailModel.value =
        //     response.data ?? SowDetailModel();
        // adminSowAndPoController.positionData.clear();
        // for (PositionDataModel positionDatas
        //     in (adminSowAndPoController.sowDetailModel.value.positionData ??
        //         [])) {
        //   adminSowAndPoController.positionData.add(positionDatas);
        // }
        // Get.toNamed(Routes.adminSowAndPoGenerateScreen, arguments: {
        //   "isFromFrom": false,
        //   "assignedContractor": contractorId
        // });
      }
    });
  }

  hitSowDetailApi(contractorId) async {
    CustomWidgets.showLoader();
    await DioClient()
        .get(
            "${ApiUrls.getEventContractorDetailsForSowV6}?eventId=${eventId!}&contractorId=$contractorId")
        .then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<SowDetailModel>.fromJson(
            value.data, (json) => SowDetailModel.fromJson(json));
        adminSowAndPoController.sowDetailModel.value =
            response.data ?? SowDetailModel();
        adminSowAndPoController.positionDataList.clear();
        for (PositionDataModel positionData
            in (adminSowAndPoController.sowDetailModel.value.positionData ??
                [])) {
          adminSowAndPoController.isCaliforniaEvent.value =
              adminSowAndPoController.sowDetailModel.value.positionData!.first
                  .isCaliforniaPositionDailyRate!;
          adminSowAndPoController.positionDataList.add(positionData);
        }
        Get.toNamed(Routes.adminSowAndPoGenerateScreen, arguments: {
          "isFromFrom": true,
          "assignedContractor": contractorId
        });
      }
    });
  }

  showAlertDailogSavedByList(
      List<SavedBy> save, BuildContext context, String timeZone) {
    save.sort((a, b) => b.date.compareTo(a.date));

    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          contentPadding: const EdgeInsets.symmetric(horizontal: 15),
          backgroundColor: Colors.transparent,
          content: Container(
            margin: const EdgeInsets.all(10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (int i = 0; i < save.length; i++) ...[
                    Row(
                      children: [
                        const CustomText(
                          text: "Saved by: ",
                          textColor: greenColor,
                          textSize: 12,
                        ),
                        CustomText(
                          text: save[i].name ?? 'N/A',
                          textColor: whiteColor,
                          textSize: 12,
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const CustomText(
                          text: "Saved at: ",
                          textColor: greenColor,
                          textSize: 9,
                        ),
                        CustomText(
                          text: CustomWidgets.utcToLocalInMDYT(save[i].date),
                          textColor: whiteColor,
                          textSize: 9,
                        ),
                      ],
                    ),
                    if (i != save.length - 1) const Divider(color: pinkColor),
                  ]
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _updateSelectedPositionsWithFreshData(
      List<dynamic> oldSelectedPositions) {
    // Get fresh positions from controller
    List<PositionsDetails> freshPositions =
        Get.find<AdminApprovedEventAndPositionsController>()
                .sessionPositions[id] ??
            [];

    // Extract selected IDs
    Set<String> selectedIds = oldSelectedPositions
        .map((p) => p.sId as String? ?? '')
        .where((id) => id.isNotEmpty)
        .toSet();

    // Clear and re-add with fresh data
    buildYourEventController.positionsSelection.clear();

    for (var freshPosition in freshPositions) {
      if (selectedIds.contains(freshPosition.sId)) {
        buildYourEventController.positionsSelection.add(freshPosition);
      }
    }

    // Update "All Positions" checkbox state
    buildYourEventController.isAllPositionEnable.value =
        buildYourEventController.positionsSelection.length ==
            freshPositions.length;

    setState(() {});
  }

  // Add Position Dialog
  // void _addPositionDialog(startDate, endDates) {
  //   PositionFormDialogHelper.showAddPositionDialog(
  //     context: context,
  //     startDate: startDate,
  //     endDate: endDates,
  //     buildYourEventController: buildYourEventController,
  //     onboardingController: onboardingController,
  //     timeInController: timeInController,
  //     timeEndController: timeEndController,
  //     numberOfHoursController: numberOfHoursController,
  //     quantityController: quantityController,
  //     additionalCommentController: additionalCommentController,
  //     overnight: overnight,
  //     setOvernight: (value) => setState(() => overnight = value),
  //     fieldsList: _fieldsList,
  //     additionalEntriesList: _additionalEntriesList,
  //     handleCalendarDates: _dialogHelper.handleCalendarDates,
  //     buildField: (context, index) => _dialogHelper.buildField(index),
  //     selectTime: _dialogHelper.selectTime,
  //     showManagePositionsDialog: _dialogHelper.showManagePositionsDialog,
  //     togglePickTimeTBD: _dialogHelper.togglePickTimeTBD,
  //     selectAllDatesInSession: _dialogHelper.selectAllDatesInSession,
  //     clearAllDates: _dialogHelper.clearAllDates,
  //     clearFields: _dialogHelper.clearFields,
  //     selectAdditionalDatePosition: _dialogHelper.selectAdditionalDatePosition,
  //     addNewAdditionalField: _dialogHelper.addNewAdditionalField,
  //     hitAddPositionApi: _dialogHelper.hitAddPositionApi,
  //     setState: (_) => setState(() {}),
  //     isFromEstimateTab: false,
  //     isFromApprovedTab: true,
  //     isFromNewRequestTab: false,
  //   );
  // }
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
                              items: onboardingController.positionsList,
                              onChanged: (value) {
                                buildYourEventController
                                    .selectedPositions.value = value;
                              },
                            ),
                          ),
                          SizedBox(
                            height: 1.h,
                          ),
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
                                        Get.back();
                                        Get.find<
                                                AdminApprovedEventAndPositionsController>()
                                            .isTBDEnable(false);
                                        Get.find<
                                                AdminApprovedEventAndPositionsController>()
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
      Get.find<AdminApprovedEventAndPositionsController>().isTBDEnable(false);
      Get.find<AdminApprovedEventAndPositionsController>()
          .isPickTimeEnable(true);
      buildYourEventController.selectedPositions.clear();
      buildYourEventController.addAllDatesofSession(false);
      _clearFields();
      _clearAllDates();
      buildYourEventController.isTBDEnable(false);
      buildYourEventController.isPickTimeEnable(true);
    });
  }

  String getContractorDisplayName(dynamic contractor) {
    if (contractor == null) return "N/A";

    if (contractor.preferredName != null &&
        contractor.preferredName!.isNotEmpty) {
      return contractor.preferredName!;
    }

    return "${contractor.firstName ?? ''} ${contractor.lastName ?? ''}".trim();
  }

  void _showSessionCalenderFilterOption(dynamic offset) {
    showMenu(
        color: blackColor,
        context: context,
        position:
            RelativeRect.fromLTRB(offset.dx, offset.dy, offset.dx, offset.dy),
        items: [
          PopupMenuItem(
              enabled: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: () {
                      _selectDatePositionCalender(
                          context, true, startDate, endDates);
                    },
                    child: CustomTextField(
                      maxLines: 1,
                      controller: eventStartDateController,
                      hintText: "MM/DD/YYYY",
                      suffixIcon: 'assets/images/ic_calender.png',
                      textInputType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      enabled: false,
                      heading: "Start Date  ",
                    ),
                  )
                ],
              )),
          PopupMenuItem(
              enabled: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 1.h,
                  ),
                  InkWell(
                    onTap: () {
                      _selectDatePositionCalender(
                          context, false, startDate, endDates);
                    },
                    child: CustomTextField(
                      maxLines: 1,
                      controller: eventEndDateController,
                      hintText: "MM/DD/YYYY",
                      suffixIcon: 'assets/images/ic_calender.png',
                      textInputType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      enabled: false,
                      heading: "End Date  ",
                    ),
                  )
                ],
              )),
          PopupMenuItem(
              enabled: false,
              child: Align(
                  alignment: Alignment.centerRight,
                  child: InkWell(
                      onTap: () {
                        setState(() {
                          eventStartDateController.clear();
                          eventEndDateController.clear();
                        });
                      },
                      child: const CustomText(
                        text: "Clear",
                        textColor: pinkColor,
                        textSize: 11,
                      )))),
        ]);
  }

  DateTime selectedDatePosition = DateTime.now();

  Future<void> _selectDatePositionCalender(
      BuildContext context, bool fromDate, startDate, endDates) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: parseDateTime(startDate.toString()),
        firstDate: parseDateTime(startDate.toString()),
        lastDate: parseDateTime(endDates.toString()));
    if (picked != null) {
      setState(() {
        selectedDatePosition = picked;
        if (fromDate) {
          eventStartDateController.text = CustomWidgets.formattedStringDateYy(
              selectedDatePosition.toIso8601String());
        } else {
          eventEndDateController.text = CustomWidgets.formattedStringDateYy(
              selectedDatePosition.toIso8601String());
        }
      });
    }
  }

  parseDateTime(String? dateTimeString) {
    if (dateTimeString == null || dateTimeString.isEmpty) {
      return null;
    }

    try {
      return DateTime.parse(dateTimeString);
    } catch (e) {
      return null;
    }
  }

  // Add these helper methods to your _AdminAssignCoordinatorScreenState class

  bool _hasVisiblePositions(
      DateTime date, Map<DateTime, List<PositionsDetails>> groupedPositions) {
    return groupedPositions[date]?.any((position) {
          return _positionMatchesFilters(position);
        }) ??
        false;
  }

  bool _positionMatchesFilters(PositionsDetails positionsDetails) {
    DateFormat dateFormat1 = DateFormat('E MM/dd/yyyy');
    DateFormat dateFormat2 = DateFormat('yyyy-MM-dd');

    // Date filtering
    DateTime? positionStartDate;
    try {
      positionStartDate = positionsDetails.startDate != null
          ? dateFormat1.parse(positionsDetails.startDate!)
          : null;
    } catch (e) {
      positionStartDate = positionsDetails.startDate != null
          ? dateFormat2.parse(positionsDetails.startDate!)
          : null;
    }

    DateTime? filterStartDate = eventStartDateController.text.isNotEmpty
        ? dateFormat1.parse(eventStartDateController.text)
        : null;
    DateTime? filterEndDate = eventEndDateController.text.isNotEmpty
        ? dateFormat1.parse(eventEndDateController.text)
        : null;

    bool matchesDate = true;
    if (positionStartDate != null) {
      if (filterStartDate != null && filterEndDate != null) {
        matchesDate = (positionStartDate.isAfter(filterStartDate) ||
                positionStartDate.isAtSameMomentAs(filterStartDate)) &&
            (positionStartDate.isBefore(filterEndDate) ||
                positionStartDate.isAtSameMomentAs(filterEndDate));
      } else if (filterStartDate != null) {
        matchesDate = positionStartDate.isAfter(filterStartDate) ||
            positionStartDate.isAtSameMomentAs(filterStartDate);
      } else if (filterEndDate != null) {
        matchesDate = positionStartDate.isBefore(filterEndDate) ||
            positionStartDate.isAtSameMomentAs(filterEndDate);
      }
    }

    // Position name filtering
    bool matchesPosition =
        Get.find<AdminSowAndPoController>().filterPositionName.value.isEmpty ||
            positionsDetails.positionName ==
                Get.find<AdminSowAndPoController>().filterPositionName.value;

    // Contractor filtering
    bool matchesContractor = Get.find<AdminSowAndPoController>()
            .filterContractorName
            .value
            .isEmpty ||
        (positionsDetails.assignedContractor != null &&
            getContractorDisplayName(positionsDetails.assignedContractor) ==
                Get.find<AdminSowAndPoController>().filterContractorName.value);

    // Combined filter logic
    if (Get.find<AdminSowAndPoController>()
            .filterPositionName
            .value
            .isNotEmpty &&
        Get.find<AdminSowAndPoController>()
            .filterContractorName
            .value
            .isNotEmpty) {
      return matchesPosition && matchesContractor && matchesDate;
    } else if (Get.find<AdminSowAndPoController>()
        .filterPositionName
        .value
        .isNotEmpty) {
      return matchesPosition && matchesDate;
    } else if (Get.find<AdminSowAndPoController>()
        .filterContractorName
        .value
        .isNotEmpty) {
      return matchesContractor && matchesDate;
    } else {
      return matchesDate;
    }
  }

  // // Calendar Date Handling
  // bool _areAllSessionDatesSelected() {
  //   DateTime sessionStart = DateTime.parse(startDate ?? "");
  //   DateTime sessionEnd = DateTime.parse(endDates ?? "");

  //   final selectedDates = buildYourEventController.selectedDates;
  //   final sessionDates = <DateTime>[];
  //   DateTime currentDate = sessionStart;
  //   while (currentDate.isBefore(sessionEnd) ||
  //       currentDate.isAtSameMomentAs(sessionEnd)) {
  //     sessionDates.add(currentDate);
  //     currentDate = currentDate.add(const Duration(days: 1));
  //   }

  //   return sessionDates.every((sessionDate) => selectedDates.any(
  //       (selectedDate) =>
  //           selectedDate.year == sessionDate.year &&
  //           selectedDate.month == sessionDate.month &&
  //           selectedDate.day == sessionDate.day));
  // }

  // void _handleCalendarDates(List<DateTime> dates) {
  //   final newDates = dates.toSet().toList();

  //   _fieldsList.removeWhere((field) => !newDates.contains(field['date']));

  //   for (DateTime date in newDates) {
  //     if (!_fieldsList.any((field) => field['date'] == date)) {
  //       _addNewField(date: date);
  //     }
  //   }

  //   buildYourEventController.addAllDatesofSession.value =
  //       _areAllSessionDatesSelected();

  //   buildYourEventController.selectedDates.refresh();
  //   setState(() {});
  // }

  // void _selectAllDatesInSession(
  //     DateTime sessionStartDate, DateTime sessionEndDate) {
  //   buildYourEventController.selectedDates.clear();

  //   DateTime currentDate = sessionStartDate;
  //   while (currentDate.isBefore(sessionEndDate) ||
  //       currentDate.isAtSameMomentAs(sessionEndDate)) {
  //     buildYourEventController.selectedDates.add(currentDate);
  //     currentDate = currentDate.add(const Duration(days: 1));
  //   }
  //   _handleCalendarDates(buildYourEventController.selectedDates);
  //   buildYourEventController.selectedDates.refresh();
  // }

  // void _clearAllDates() {
  //   buildYourEventController.selectedDates.clear();
  //   _handleCalendarDates(buildYourEventController.selectedDates);
  //   buildYourEventController.selectedDates.refresh();
  // }

  // void _clearFields() {
  //   setState(() {
  //     for (var field in _fieldsList) {
  //       field['startDateController']?.clear();
  //       field['quantityController']?.clear();
  //       field['numberOfHoursController']?.clear();
  //       field['timeInController']?.clear();
  //       field['timeEndController']?.clear();
  //     }
  //     _fieldsList.clear();
  //     buildYourEventController.isPickTimeEnables1.clear();
  //     buildYourEventController.isTBDEnables1.clear();
  //     buildYourEventController.isAdditionalTBDEnables1.clear();
  //     buildYourEventController.isAdditionalPickTimeEnables1.clear();

  //     for (var field in _additionalEntriesList) {
  //       field['startDateController']?.clear();
  //       field['quantityController']?.clear();
  //       field['numberOfHoursController']?.clear();
  //       field['timeInController']?.clear();
  //       field['timeEndController']?.clear();
  //     }
  //     _additionalEntriesList.clear();
  //   });
  // }

  // // Build Field Widget
  // Widget _buildField(int index) {
  //   final field = _fieldsList[index];
  //   return Obx(() {
  //     final showPickTime =
  //         buildYourEventController.isPickTimeEnables1.length > index &&
  //             buildYourEventController.isPickTimeEnables1[index];

  //     final showTBD = buildYourEventController.isTBDEnables1.length > index &&
  //         buildYourEventController.isTBDEnables1[index];

  //     return Container(
  //       decoration: BoxDecoration(
  //           border: Border.all(width: 1.5, color: pinkColor),
  //           borderRadius: BorderRadius.circular(8),
  //           color: blackColor),
  //       padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
  //       child: Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           Row(
  //             children: [
  //               Expanded(
  //                 child: InkWell(
  //                   onTap: () {
  //                     _selectDatePosition(
  //                         context, true, startDate, endDates, index, false);
  //                   },
  //                   child: CustomTextField(
  //                     heading: "Start Date",
  //                     controller: field['startDateController'],
  //                     hintText: "Type here...",
  //                     suffixIcon: 'assets/images/ic_calender.png',
  //                     textInputType: TextInputType.text,
  //                     textInputAction: TextInputAction.next,
  //                     enabled: false,
  //                   ),
  //                 ),
  //               ),
  //               SizedBox(width: 3.w),
  //               Expanded(
  //                 child: CustomTextField(
  //                   controller: field['quantityController'],
  //                   heading: "Quantity",
  //                   textInputType: TextInputType.number,
  //                   hintText: "0",
  //                 ),
  //               ),
  //             ],
  //           ),
  //           SizedBox(height: 0.8.h),
  //           if (showPickTime)
  //             Row(
  //               crossAxisAlignment: CrossAxisAlignment.center,
  //               children: [
  //                 Expanded(
  //                   child: InkWell(
  //                     onTap: () {
  //                       _selectTime(context, true, index, false);
  //                     },
  //                     child: CustomTextField(
  //                       controller: field['timeInController'],
  //                       enabled: false,
  //                       heading: "Time In",
  //                       suffixHeadingWidget: TextButton(
  //                         onPressed: () => togglePickTimeTBD(index),
  //                         child: const CustomText(
  //                           text: "TBD?",
  //                           textColor: pinkColor,
  //                           fontWeight: FontWeight.w600,
  //                           textSize: 11,
  //                         ),
  //                       ),
  //                       hintText: "Select Time",
  //                       suffixIcon: "assets/images/ic_white_clock.png",
  //                     ),
  //                   ),
  //                 ),
  //                 SizedBox(width: 3.w),
  //                 Expanded(
  //                   child: InkWell(
  //                     onTap: () {
  //                       _selectTime(context, false, index, false);
  //                     },
  //                     child: CustomTextField(
  //                       controller: field['timeEndController'],
  //                       heading: "Time End",
  //                       suffixHeadingWidget: const TextButton(
  //                         onPressed: null,
  //                         child: CustomText(
  //                           text: "",
  //                           textSize: 11,
  //                         ),
  //                       ),
  //                       enabled: false,
  //                       hintText: "Select Time",
  //                       suffixIcon: "assets/images/ic_white_clock.png",
  //                     ),
  //                   ),
  //                 ),
  //               ],
  //             )
  //           else if (showTBD)
  //             Row(
  //               children: [
  //                 Expanded(
  //                     child: CustomTextField(
  //                   controller: field['numberOfHoursController'],
  //                   enabled: true,
  //                   heading: "No of Hours ",
  //                   suffixHeadingWidget: TextButton(
  //                     onPressed: () => togglePickTimeTBD(index),
  //                     child: const CustomText(
  //                       text: "PickTime?",
  //                       textColor: pinkColor,
  //                       fontWeight: FontWeight.w600,
  //                       textSize: 11,
  //                     ),
  //                   ),
  //                   hintText: "10",
  //                   inputFormatters: [FilteringTextInputFormatter.digitsOnly],
  //                 )),
  //                 SizedBox(
  //                   width: 3.w,
  //                 ),
  //               ],
  //             ),
  //           SizedBox(height: 0.8.h),
  //           Row(
  //             crossAxisAlignment: CrossAxisAlignment.center,
  //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //             children: [
  //               Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   const CustomText(
  //                       text: "OverNight", textSize: 12, textColor: whiteColor),
  //                   Transform.scale(
  //                     scale: 1.4,
  //                     child: Obx(
  //                       () => Checkbox(
  //                         shape: RoundedRectangleBorder(
  //                             borderRadius: BorderRadius.circular(5)),
  //                         visualDensity: VisualDensity.compact,
  //                         side: const BorderSide(color: pinkColor),
  //                         activeColor: pinkColor,
  //                         checkColor: whiteColor,
  //                         value: field["isOvernight"].value,
  //                         onChanged: (value) {
  //                           field['isOvernight'].value = value!;
  //                         },
  //                       ),
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //               if (!buildYourEventController.addAllDatesofSession.value)
  //                 Row(
  //                   children: [
  //                     InkWell(
  //                       onTap: () {
  //                         _addNewField(fieldData: _fieldsList[index]);
  //                       },
  //                       child: Image(
  //                         image:
  //                             const AssetImage("assets/images/ic_square.png"),
  //                         height: 5.2.h,
  //                       ),
  //                     ),
  //                     SizedBox(width: 3.w),
  //                     if (_fieldsList.length > 1)
  //                       InkWell(
  //                         onTap: () {
  //                           _deleteField(index);
  //                         },
  //                         child: Image(
  //                           image: const AssetImage(
  //                               "assets/images/ic_delete_admin.png"),
  //                           height: 5.2.h,
  //                         ),
  //                       ),
  //                   ],
  //                 )
  //               else
  //                 Row(
  //                   children: [
  //                     if (index == _fieldsList.length - 1)
  //                       InkWell(
  //                         onTap: () {
  //                           _addNewAdditionalField();
  //                         },
  //                         child: Container(
  //                             height: 5.2.h,
  //                             width: 11.w,
  //                             decoration: BoxDecoration(
  //                                 color: whiteColor,
  //                                 borderRadius: BorderRadius.circular(8)),
  //                             child: const Center(
  //                                 child: Icon(
  //                               Icons.add,
  //                               color: pinkColor,
  //                               size: 30,
  //                             ))),
  //                       ),
  //                     SizedBox(width: 3.w),
  //                     if (_fieldsList.length > 1)
  //                       InkWell(
  //                         onTap: () {
  //                           _deleteField(index);
  //                         },
  //                         child: Image(
  //                           image: const AssetImage(
  //                               "assets/images/ic_delete_admin.png"),
  //                           height: 5.2.h,
  //                         ),
  //                       ),
  //                   ],
  //                 )
  //             ],
  //           ),
  //         ],
  //       ),
  //     );
  //   });
  // }

  // void _deleteField(int index) {
  //   setState(() {
  //     _fieldsList.removeAt(index);
  //     buildYourEventController.isPickTimeEnables1.removeAt(index);
  //     buildYourEventController.isTBDEnables1.removeAt(index);
  //     if (_fieldsList.isEmpty) {
  //       _addNewField();
  //     }
  //   });
  // }

  // void _addNewField({Map<String, dynamic>? fieldData, DateTime? date}) {
  //   setState(() {
  //     DateTime fieldDate = date ?? DateTime.now();

  //     bool alreadyExists =
  //         _fieldsList.any((field) => field['date'] == fieldDate);
  //     if (alreadyExists) return;

  //     String currentTimeIn = timeInController.text;
  //     String currentTimeEnd = timeEndController.text;
  //     String currentQuantity = quantityController.text;
  //     String currentNumberOfHours = numberOfHoursController.text;
  //     bool currentOvernight = overnight;

  //     _fieldsList.add({
  //       'date': fieldDate,
  //       'startDateController': TextEditingController(
  //         text: fieldData?['startDateController']?.text ??
  //             CustomWidgets.formattedStringDateYy(fieldDate.toIso8601String()),
  //       ),
  //       'quantityController': TextEditingController(
  //         text: fieldData?['quantityController']?.text ?? currentQuantity,
  //       ),
  //       'timeInController': TextEditingController(
  //         text: fieldData?['timeInController']?.text ?? currentTimeIn,
  //       ),
  //       'numberOfHoursController': TextEditingController(
  //         text: fieldData?['numberOfHoursController']?.text ??
  //             currentNumberOfHours,
  //       ),
  //       'timeEndController': TextEditingController(
  //         text: fieldData?['timeEndController']?.text ?? currentTimeEnd,
  //       ),
  //       'isOvernight':
  //           RxBool(fieldData?['isOvernight']?.value ?? currentOvernight),
  //       "complexity": buildYourEventController.complexity.value,
  //       "attire": buildYourEventController.attire.value,
  //       "Comments": additionalCommentController.text,
  //       "mealOption": buildYourEventController.radioOption.value,
  //     });

  //     int currentIndex = _fieldsList.length - 1;

  //     if (fieldData == null) {
  //       buildYourEventController.isPickTimeEnables1
  //           .add(buildYourEventController.isPickTimeEnable.value);
  //       buildYourEventController.isTBDEnables1
  //           .add(buildYourEventController.isTBDEnable.value);
  //     } else {
  //       bool previousPickTimeEnable =
  //           buildYourEventController.isPickTimeEnables1[currentIndex - 1];
  //       bool previousTBDEnable =
  //           buildYourEventController.isTBDEnables1[currentIndex - 1];

  //       buildYourEventController.isPickTimeEnables1.add(previousPickTimeEnable);
  //       buildYourEventController.isTBDEnables1.add(previousTBDEnable);
  //     }

  //     buildYourEventController.isPickTimeEnables1.refresh();
  //     buildYourEventController.isTBDEnables1.refresh();
  //   });
  // }

  // void togglePickTimeTBD(int index, {bool isFromCaledarPick = false}) {
  //   buildYourEventController.isTBDEnables1[index] =
  //       !buildYourEventController.isTBDEnables1[index];
  //   buildYourEventController.isPickTimeEnables1[index] =
  //       !buildYourEventController.isPickTimeEnables1[index];

  //   if (isFromCaledarPick) {
  //     if (buildYourEventController.isTBDEnables1[index]) {
  //       for (var field in _fieldsList) {
  //         field['timeInController'].clear();
  //         field['timeEndController'].clear();
  //       }
  //     } else {
  //       for (var field in _fieldsList) {
  //         field['numberOfHoursController'].clear();
  //       }
  //     }
  //   }

  //   if (buildYourEventController.isTBDEnables1[index]) {
  //     _fieldsList[index]['timeInController'].text = "";
  //     _fieldsList[index]['timeEndController'].text = "";
  //   } else {
  //     _fieldsList[index]['numberOfHoursController'].text = "";
  //   }
  // }

  // // Additional Entry Methods
  // void _addNewAdditionalField({Map<String, dynamic>? fieldData}) {
  //   setState(() {
  //     _additionalEntriesList.add({
  //       'startDateController': TextEditingController(
  //           text: fieldData?['startDateController']?.text ?? ""),
  //       'quantityController': TextEditingController(
  //           text: fieldData?['quantityController']?.text ?? ""),
  //       'timeInController': TextEditingController(
  //           text: fieldData?['timeInController']?.text ?? ""),
  //       'numberOfHoursController': TextEditingController(
  //           text: fieldData?['numberOfHoursController']?.text ?? ""),
  //       'timeEndController': TextEditingController(
  //           text: fieldData?['timeEndController']?.text ?? ""),
  //       'isOvernight': RxBool(fieldData?['isOvernight']?.value ?? false),
  //       "mealOption": buildYourEventController.radioOption.value,
  //       "complexity": buildYourEventController.complexity.value,
  //       "attire": buildYourEventController.attire.value,
  //       "Comments": additionalCommentController.text
  //     });

  //     int currentIndex = _additionalEntriesList.length - 1;

  //     if (fieldData != null) {
  //       bool previousPickTimeEnable = buildYourEventController
  //           .isAdditionalPickTimeEnables1[currentIndex - 1];
  //       bool previousTBDEnable =
  //           buildYourEventController.isAdditionalTBDEnables1[currentIndex - 1];

  //       buildYourEventController.isAdditionalPickTimeEnables1
  //           .add(previousPickTimeEnable);
  //       buildYourEventController.isAdditionalTBDEnables1.add(previousTBDEnable);
  //     } else {
  //       buildYourEventController.isAdditionalPickTimeEnables1.add(true);
  //       buildYourEventController.isAdditionalTBDEnables1.add(false);
  //     }

  //     buildYourEventController.isAdditionalPickTimeEnables1.refresh();
  //     buildYourEventController.isAdditionalTBDEnables1.refresh();
  //   });
  // }

  // // Date Selection
  // DateTime selectedDatePosition = DateTime.now();

  // parseDateTime(String? dateTimeString) {
  //   if (dateTimeString == null || dateTimeString.isEmpty) {
  //     return null; // Return null if the input is null or empty
  //   }

  //   try {
  //     return DateTime.parse(dateTimeString);
  //   } catch (e) {
  //     // Handle parsing errors, e.g., log the error or return null
  //     // log('Error parsing date: $e');
  //     return null;
  //   }
  // }

  // Future<void> _selectDatePosition(BuildContext context, bool fromDate,
  //     startDate, endDates, int index, bool isFromManage) async {
  //   final DateTime? picked = await showDatePicker(
  //       context: context,
  //       initialDate: parseDateTime(startDate.toString()),
  //       firstDate: parseDateTime(startDate.toString()),
  //       lastDate: parseDateTime(endDates.toString()));

  //   if (picked != null) {
  //     setState(() {
  //       selectedDatePosition = picked;
  //       if (fromDate && !isFromManage) {
  //         _fieldsList[index]['date'] = picked;
  //         _fieldsList[index]['startDateController'].text =
  //             CustomWidgets.formattedStringDateYy(picked.toIso8601String());
  //         buildYourEventController.selectedDates[index] = picked;
  //         buildYourEventController.selectedDates.refresh();
  //       }
  //     });
  //     _fieldsList.refresh();
  //   }
  // }

  // Future<void> _selectAdditionalDatePosition(
  //     BuildContext context, bool fromDate, int index, bool isFromManage) async {
  //   DateTime now = DateTime.now();
  //   DateTime sessionstart = DateTime.parse(startDate ?? "");
  //   DateTime sessionend = DateTime.parse(endDates ?? "");
  //   DateTime initialDate = now.isBefore(sessionstart) ? sessionstart : now;

  //   final DateTime? picked = await showDatePicker(
  //     context: context,
  //     initialDate: initialDate,
  //     firstDate: sessionstart,
  //     lastDate: sessionend,
  //   );

  //   if (picked != null) {
  //     setState(() {
  //       selectedDatePosition = picked;
  //       _additionalEntriesList[index]['startDateController'].text =
  //           CustomWidgets.formattedStringDateYy(
  //               selectedDatePosition.toIso8601String());
  //     });
  //   }
  // }

  // // Time Selection
  // void validateTime(bool isOvernightShift) {
  //   if (selectedTimeIn != null && selectedTimeOut != null) {
  //     int timeInMinutes = selectedTimeIn!.hour * 60 + selectedTimeIn!.minute;
  //     int timeOutMinutes = selectedTimeOut!.hour * 60 + selectedTimeOut!.minute;

  //     if (!isOvernightShift) {
  //       isTimeValid.value = timeOutMinutes >= timeInMinutes;
  //     } else {
  //       isTimeValid.value = false;
  //     }
  //   } else {
  //     isTimeValid.value = false;
  //   }
  // }

  // String _formatTimeOfDay(TimeOfDay time) {
  //   final now = DateTime.now();
  //   final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
  //   final format = MaterialLocalizations.of(context).formatTimeOfDay;
  //   return format(time);
  // }

  // Future<void> _selectTime(
  //     BuildContext context, bool isFromIn, int index, bool isFromManage,
  //     {bool isFromAdditional = false, bool isFromCaledarPick = false}) async {
  //   TimeOfDay initialTime;
  //   if (isFromIn) {
  //     initialTime = selectedTimeIn ?? const TimeOfDay(hour: 0, minute: 0);
  //   } else {
  //     initialTime = selectedTimeOut ?? const TimeOfDay(hour: 12, minute: 0);
  //   }

  //   final TimeOfDay? pickedTime = await showTimePicker(
  //       context: context,
  //       initialTime: initialTime,
  //       builder: (BuildContext? context, Widget? child) {
  //         return MediaQuery(
  //           data:
  //               MediaQuery.of(context!).copyWith(alwaysUse24HourFormat: false),
  //           child: child!,
  //         );
  //       });

  //   if (pickedTime != null) {
  //     setState(() {
  //       selectedTime = pickedTime;
  //       final formattedTime = _formatTimeOfDay(selectedTime);

  //       if (isFromCaledarPick) {
  //         if (isFromIn) {
  //           selectedTimeIn = pickedTime;
  //           bool isOverNightShift = _fieldsList[index]["isOvernight"].value;
  //           validateTime(isOverNightShift);
  //           for (var field in _fieldsList) {
  //             field['timeInController'].text = formattedTime;
  //           }
  //         } else {
  //           selectedTimeOut = pickedTime;
  //           bool isOverNightShift = _fieldsList[index]["isOvernight"].value;
  //           validateTime(isOverNightShift);

  //           if (!isOverNightShift && !isTimeValid.value) {
  //             CustomWidgets.errorSnackBar(
  //                 content:
  //                     "Time out should be greater than or equal to  time in");
  //             return;
  //           }
  //           for (var field in _fieldsList) {
  //             field['timeEndController'].text = formattedTime;
  //           }
  //         }
  //       }

  //       if (isFromAdditional) {
  //         if (isFromIn) {
  //           selectedTimeIn = pickedTime;
  //           bool isOverNightShift =
  //               _additionalEntriesList[index]["isOvernight"].value;
  //           validateTime(isOverNightShift);

  //           _additionalEntriesList[index]["timeInController"].text =
  //               formattedTime;
  //           timeInController.text = formattedTime;
  //         } else {
  //           selectedTimeOut = pickedTime;
  //           bool isOverNightShift =
  //               _additionalEntriesList[index]["isOvernight"].value;
  //           validateTime(isOverNightShift);

  //           if (!isOverNightShift && !isTimeValid.value) {
  //             CustomWidgets.errorSnackBar(
  //                 content:
  //                     "Time out should be greater than or equal to  time in");
  //             return;
  //           }
  //           _additionalEntriesList[index]["timeEndController"].text =
  //               formattedTime;
  //           timeEndController.text = formattedTime;
  //         }
  //       } else {
  //         if (isFromIn) {
  //           selectedTimeIn = pickedTime;
  //           bool isOverNightShift = _fieldsList[index]["isOvernight"].value;
  //           validateTime(isOverNightShift);
  //           _fieldsList[index]["timeInController"].text = formattedTime;
  //           timeInController.text = formattedTime;
  //         } else {
  //           selectedTimeOut = pickedTime;
  //           bool isOverNightShift = _fieldsList[index]["isOvernight"].value;
  //           validateTime(isOverNightShift);

  //           if (!isOverNightShift && !isTimeValid.value) {
  //             CustomWidgets.errorSnackBar(
  //                 content:
  //                     "Time out should be greater than or equal to  time in");
  //             return;
  //           }
  //           _fieldsList[index]["timeEndController"].text = formattedTime;
  //           timeEndController.text = formattedTime;
  //         }
  //       }
  //     });
  //   }
  // }

  // // Manage Positions Dialog (stub - you can implement full functionality later)
  // void _showManagePositionsDialog(BuildContext context) {
  //   CustomWidgets.errorSnackBar(
  //       content: "Manage positions dialog not implemented");
  // }

  // // Hit Add Position API
  // void hitAddPositionApi(dynamic fields,
  //     {String? startDate,
  //     String? endDate,
  //     List<dynamic>? additionalEntries}) async {
  //   String eventTimezone = Get.find<AdminApprovedEventAndPositionsController>()
  //           .newRequestDetailModel
  //           .value
  //           .eventData
  //           ?.eventTimeZone ??
  //       "UTC";

  //   if (buildYourEventController.selectedPositions.isEmpty) {
  //     CustomWidgets.errorSnackBar(content: "Please select position");
  //     return;
  //   }

  //   List positions = [];
  //   List<String> sessionDates = [];

  //   if (buildYourEventController.addAllDatesofSession.value) {
  //     DateTime startDateNew = DateTime.parse(startDate!);
  //     DateTime endDateNew = DateTime.parse(endDate!);

  //     for (DateTime date = startDateNew;
  //         date.isBefore(endDateNew) || date.isAtSameMomentAs(endDateNew);
  //         date = date.add(const Duration(days: 1))) {
  //       sessionDates.add(DateFormat('yyyy-MM-dd').format(date));
  //     }
  //   }

  //   void processItems(
  //       List<dynamic> items, List<bool> tbdList, bool isAdditional) {
  //     for (int index = 0; index < items.length; index++) {
  //       var item = items[index];

  //       if (index >= tbdList.length) {
  //         CustomWidgets.errorSnackBar(
  //             content: "Internal error: TBD data mismatch");
  //         return;
  //       }

  //       final isTBD = tbdList[index];

  //       if (item["startDateController"].text.trim().isEmpty &&
  //           sessionDates.isEmpty) {
  //         CustomWidgets.errorSnackBar(content: "Please select start date");
  //         return;
  //       }

  //       List<String> datesToProcess;
  //       if (isAdditional) {
  //         datesToProcess = [
  //           DateFormat('yyyy-MM-dd').format(DateFormat('E MM/dd/yyyy')
  //               .parse(item['startDateController'].text))
  //         ];
  //       } else {
  //         datesToProcess = sessionDates.isNotEmpty
  //             ? sessionDates
  //             : [
  //                 DateFormat('yyyy-MM-dd').format(DateFormat('E MM/dd/yyyy')
  //                     .parse(item['startDateController'].text))
  //               ];
  //       }

  //       if (item["quantityController"].text.trim().isEmpty) {
  //         CustomWidgets.errorSnackBar(content: "Please enter quantity");
  //         return;
  //       }

  //       for (var pos in buildYourEventController.selectedPositions) {
  //         for (String startDate in datesToProcess) {
  //           String timeIn = "";
  //           String timeOut = "";

  //           if (!isTBD) {
  //             if (item['timeInController'].text.trim().isEmpty) {
  //               CustomWidgets.errorSnackBar(content: "Please select time in");
  //               return;
  //             }
  //             if (item['timeEndController'].text.trim().isEmpty) {
  //               CustomWidgets.errorSnackBar(content: "Please select time end");
  //               return;
  //             }

  //             timeIn = CustomWidgets.convertToUtc(item['timeInController'].text,
  //                 DateTime.parse(startDate), eventTimezone ?? "");

  //             timeOut = CustomWidgets.convertToUtc(
  //                 item['timeEndController'].text,
  //                 DateTime.parse(startDate),
  //                 eventTimezone ?? "");

  //             DateTime parsedTimeIn =
  //                 DateFormat("hh:mm a").parse(item['timeInController'].text);
  //             DateTime parsedTimeOut =
  //                 DateFormat("hh:mm a").parse(item['timeEndController'].text);

  //             bool isOverNightShift = item['isOvernight'].value;

  //             if (!isOverNightShift && parsedTimeOut.isBefore(parsedTimeIn)) {
  //               CustomWidgets.errorSnackBar(
  //                   content:
  //                       "Time Out must be greater than or equal to Time In");
  //               return;
  //             }
  //           } else {
  //             if (item["numberOfHoursController"].text.trim().isEmpty) {
  //               CustomWidgets.errorSnackBar(
  //                   content: "Please enter number of hours");
  //               return;
  //             }
  //           }

  //           positions.add({
  //             "positionId": pos.sId ?? "",
  //             "positionName": pos.positionName ?? "",
  //             "isBackupPosition": pos.isBackupPosition ?? "",
  //             "startDate": startDate,
  //             "timeIn": isTBD ? "TBD" : timeIn,
  //             "timeOut": isTBD ? "TBD" : timeOut,
  //             "numberOfHours":
  //                 isTBD ? item['numberOfHoursController'].text : null,
  //             "quantity": int.parse(item["quantityController"].text),
  //             "complexity":
  //                 buildYourEventController.complexity.value.toLowerCase(),
  //             "selectOption": buildYourEventController.radioOption.value == -1
  //                 ? "NA"
  //                 : buildYourEventController.radioOption.value == 0
  //                     ? "meal provided"
  //                     : "1 hour walk away",
  //             "additionalComments": additionalCommentController.text.trim(),
  //             "attire": buildYourEventController.attire.value,
  //             'overNightShift': item['isOvernight'].value
  //           });
  //         }
  //       }
  //     }
  //   }

  //   if (fields.isNotEmpty) {
  //     processItems(fields, buildYourEventController.isTBDEnables1, false);
  //   }

  //   if (additionalEntries != null && additionalEntries.isNotEmpty) {
  //     processItems(
  //       additionalEntries,
  //       buildYourEventController.isAdditionalTBDEnables1 ?? [],
  //       true,
  //     );
  //   }

  //   var map = {
  //     "positions": positions,
  //   };

  //   CustomWidgets.showLoader();
  //   Get.find<AdminApprovedEventAndPositionsController>().eventId.value =
  //       eventId!;
  //   await DioClient()
  //       .post("${ApiUrls.addMultiplePositions}/$id", map)
  //       .then((value) async {
  //     CustomWidgets.hideLoader();
  //     if (value != null) {
  //       var response = SingleResponse<PositionsInfoModel>.fromJson(
  //         value.data,
  //         (json) => PositionsInfoModel.fromJson(json),
  //       );
  //       if (response.success ?? false) {
  //         UserModel userModel = Get.find<Storage>().restoreUserData();
  //         await DioClient().put(
  //             "${ApiUrls.addLog}/${Get.find<AdminApprovedEventAndPositionsController>().eventId.value}",
  //             {
  //               "actionById": userModel.id,
  //               "positionId": buildYourEventController.positionData.value.sId,
  //               "description":
  //                   "${buildYourEventController.positionData.value.positionName} position is added"
  //             });

  //         buildYourEventController.radioOption.value = -1;
  //         buildYourEventController.radioOptionEdit.value = -1;
  //         buildYourEventController.positionData.value =
  //             Positions(positionName: "");
  //         Get.back();
  //         CustomWidgets.successSnackBar(content: "Position Added");
  //         buildYourEventController.attire.value = "";
  //         _clearFields();
  //         _clearAllDates();
  //         timeEndController.clear();
  //         timeInController.clear();
  //         quantityController.clear();
  //         numberOfHoursController.clear();
  //         overnight = false;
  //         buildYourEventController.attire.value = "";
  //         buildYourEventController.complexity.value = "";

  //         numberOfHoursController.text = "";
  //         buildYourEventController.isTBDEnable(false);
  //         buildYourEventController.isPickTimeEnable(true);
  //         Get.find<AdminApprovedEventAndPositionsController>()
  //             .isTBDEnable(false);
  //         Get.find<AdminApprovedEventAndPositionsController>()
  //             .isPickTimeEnable(true);
  //         buildYourEventController.addAllDatesofSession(false);

  //         Get.back();

  //         Get.find<AdminApprovedEventAndPositionsController>()
  //             .fetchSessionPositions(eventIds: eventId ?? '');

  //         Get.find<AdminApprovedEventAndPositionsController>()
  //             .hitGetActionRequiredDetailApi(eventId ?? '');
  //       } else {
  //         CustomWidgets.errorSnackBar(content: response.message.toString());
  //         Get.back();
  //       }
  //     }
  //   });
  // }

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

  hitAddPositionApi(dynamic fields,
      {String? startDate,
      String? endDate,
      List<dynamic>? additionalEntries}) async {
    String eventTimezone = Get.find<AdminApprovedEventAndPositionsController>()
            .newRequestDetailModel
            .value
            .eventData
            ?.eventTimeZone ??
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
                  DateTime.parse(startDate), eventTimezone ?? "");

              timeOut = CustomWidgets.convertToUtc(
                  item['timeEndController'].text,
                  DateTime.parse(startDate),
                  eventTimezone ?? "");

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

    // final prettyJson =
    //     const JsonEncoder.withIndent('  ').convert(map); // Pretty log

    // log("API Response:\n$prettyJson");
    CustomWidgets.showLoader();
    Get.find<AdminApprovedEventAndPositionsController>().eventId.value =
        eventId!;
    await DioClient()
        .post("${ApiUrls.addMultiplePositions}/$id", map)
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
              "${ApiUrls.addLog}/${Get.find<AdminApprovedEventAndPositionsController>().eventId.value}",
              {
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
          buildYourEventController.radioOption.value = -1;
          buildYourEventController.radioOptionEdit.value = -1;
          buildYourEventController.positionData.value =
              Positions(positionName: "");
          Get.back();
          CustomWidgets.successSnackBar(content: "Position Added");
          // buildYourEventController.positionDataList.clear();
          buildYourEventController.attire.value = "";
          isOverNightShift(false);
          _clearFields();
          _clearAllDates();
          timeEndController.clear();
          timeInController.clear();
          quantityController.clear();
          numberOfHoursController.clear();
          overnight = false;
          buildYourEventController.attire.value = "";
          buildYourEventController.complexity.value = "";

          numberOfHoursController.text = "";
          buildYourEventController.isTBDEnable(false);
          buildYourEventController.isPickTimeEnable(true);
          Get.find<AdminApprovedEventAndPositionsController>()
              .isTBDEnable(false);
          Get.find<AdminApprovedEventAndPositionsController>()
              .isPickTimeEnable(true);
          buildYourEventController.addAllDatesofSession(false);

          Get.back();
          // await Get.find<AdminApprovedEventAndPositionsController>()
          //     .hitGetSessionApprovedEstimatePositions(id ?? '')
          //     .whenComplete(() {
          //   Get.find<AdminApprovedEventAndPositionsController>()
          //       .updateAppliedRateControllers(
          //           id ?? '',
          //           Get.find<AdminApprovedEventAndPositionsController>()
          //                   .filteredSessionPositions[id ?? ''] ??
          //               []);
          // });
          Get.find<AdminApprovedEventAndPositionsController>()
              .fetchSessionPositions(eventIds: eventId ?? '')
              .whenComplete(() {
            Get.find<AdminApprovedEventAndPositionsController>()
                .updateFilteredPositions(id ?? '');

            Get.find<AdminApprovedEventAndPositionsController>()
                .updateFilteredPositions(id ?? '');
          });
          // Get.find<AdminApprovedEventAndPositionsController>()
          //     .filteredSessionPositions
          //     .refresh();

          //     .newRequestPositionDetailsList
          //     .refresh();
          Get.find<AdminApprovedEventAndPositionsController>()
              .hitGetActionRequiredDetailApi(eventId ?? '',
                  hideLoader: false, isEventsTab: true);
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
          Get.back();
        }
      }
    });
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
    buildYourEventController.addAllDatesofSession.value =
        _areAllSessionDatesSelected();

    buildYourEventController.selectedDates.refresh();
    setState(() {});
  }

  void _clearAllDates() {
    // Clear all selected dates
    buildYourEventController.selectedDates.clear();
    _handleCalendarDates(buildYourEventController.selectedDates);
    // Trigger UI update
    buildYourEventController.selectedDates.refresh();
  }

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

  // TimeOfDay selectedTime = TimeOfDay.now();
  // TimeOfDay? selectedTimeIn;
  // TimeOfDay? selectedTimeOut;
  // var isTimeValid = false.obs;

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

  String _formatTimeOfDay(TimeOfDay time) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    final format = MaterialLocalizations.of(context).formatTimeOfDay;
    return format(time);
  }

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

    List<RxBool> isEditingComments = [];
    List<RxBool> isEditingNumberOfHours = [];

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

  void loadPositions() {
    // Sort by date initially
    _sortPositionsByDate();
  }

  void _sortPositionsByDate() {
    final sorted = _positionsList.toList()
      ..sort((a, b) => a['date'].compareTo(b['date']));
    _positionsList.assignAll(sorted);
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

  hitAddPositionFromManagePositionApi(dynamic fileds) async {
    String eventTimeZone = Get.find<AdminApprovedEventAndPositionsController>()
            .newRequestDetailModel
            .value
            .eventData
            ?.eventTimeZone ??
        "UTC";
    List positions = [];

    for (int index = 0; index < _positionsList.length; index++) {
      final position = _positionsList[index];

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

    CustomWidgets.showLoader();

    await DioClient()
        .post("${ApiUrls.addMultiplePositions}/$id", map)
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
          buildYourEventController.radioOption.value = -1;
          buildYourEventController.radioOptionEdit.value = -1;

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
          Get.find<AdminApprovedEventAndPositionsController>()
              .hitGetSessionPositions(id ?? '');
          Get.find<AdminApprovedEventAndPositionsController>()
              .hitGetActionRequiredDetailApi(eventId ?? '',
                  hideLoader: false, isEventsTab: true);
          buildYourEventController.selectedPositions.clear();
          Get.find<AdminApprovedEventAndPositionsController>()
              .hitGetSessionApprovedEstimatePositions(id ?? '');
          Get.back();
          // Get.find<AdminApprovedEventAndPositionsController>()
          //     .hitGetSessionApprovedEstimatePositions(id ?? '');
          // Get.find<AdminApprovedEventAndPositionsController>()
          //     .newRequestPositionDetailsList
          //     .refresh();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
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
        mealOptionText = 'NA';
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
    additionalComment[index].text = field['comments'] ?? "NA";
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
                        text: numberOfHoursControllers[index].text.isEmpty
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
                  mealOptionText = 'NA';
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
                    text: controller.text.isEmpty ? 'NA' : controller.text,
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

  RxList<Map<String, dynamic>> copiedPositions = <Map<String, dynamic>>[].obs;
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
}
