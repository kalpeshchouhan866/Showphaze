import 'dart:developer';
import 'dart:async';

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
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/network/model/position_info_model.dart';
import 'package:showphaze/network/model/positions_model.dart';
import 'package:showphaze/network/model/session_info_model.dart';
import 'package:showphaze/network/model/session_positions_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/create_event/multiple_positions_update.dart';
import 'package:showphaze/ui/admin/create_event/widget/build_additional_field_widget.dart';
import 'package:showphaze/ui/admin/home/controller/send_opportunity_controller.dart';
import 'package:showphaze/ui/admin/home/helper/position_actions_popup_helper.dart';
import 'package:showphaze/ui/admin/widget/over_night_icon.dart';
import 'package:showphaze/utils/calculator.dart';
import 'package:showphaze/ui/admin/home/estimate/controller/estimateController.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_time_picker.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_calendar_dropdown.dart';
import 'package:showphaze/widgets/custom_model_dropdown.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import 'dart:math' as math;

import '../../../../services/js_calculator_service.dart';
import '../../../../widgets/custom_dropdown.dart';
import '../../../../widgets/custom_switch.dart';
import '../../../../widgets/custom_text_field.dart';
import '../approved_events/controller/admin_approved_event_and_positions_controller.dart';
import '../approved_events/controller/admin_approved_event_controller.dart';
import '../approved_events/controller/admin_sow_and_po_controller.dart';
import '../approved_events/controller/travel_day_controller.dart';
import '../approved_events/helpers/position_actions_helper.dart';
import '../approved_events/helpers/position_dialog_methods_helper.dart';
import '../approved_events/helpers/position_form_dialog_helper.dart';
import '../approved_events/helpers/position_header_helper.dart';
import '../approved_events/helpers/position_widget_helper.dart';
import '../approved_events/helpers/session_info_widget_helper.dart';
import '../approved_events/widgets/admin_terms_popup_widget.dart';
import '../approved_events/widgets/session_management_widget/session_filter_option_popup.dart';
import '../helper/get_terms_short_string.dart';
import '../helper/position_badge_helper.dart';

class EstimatePositionAdminScreen extends StatefulWidget {
  final void Function() onBackTap;

  const EstimatePositionAdminScreen({super.key, required this.onBackTap});

  @override
  State<EstimatePositionAdminScreen> createState() =>
      _EstimatePositionAdminScreenState();
}

class _EstimatePositionAdminScreenState
    extends State<EstimatePositionAdminScreen> {
  TextEditingController eventStartDateController = TextEditingController();
  TextEditingController eventEndDateController = TextEditingController();
  final TextEditingController _contractorSearchController =
      TextEditingController();
  // final submittedEventsController = Get.put(SubmittedEventsController());
  late PositionDialogMethodsHelper _dialogHelper;
  Map<DateTime, bool> dateExpansionStates = {};
  final RxMap<String, bool> halfDayLoadingStates = <String, bool>{}.obs;
  var showHalfDayForClient = true.obs;
  var showHalfDayForContractor = false.obs;
  final estimateController = Get.put(Estimatecontroller());
  final buildYourEventController = Get.put(BuildYourEventController());
  final onboardingController = Get.put(OnboardingController());
  final sendOpportunityController = Get.put(SendOpportunityController());
  final RxBool isLoadingPositions = false.obs;
  final RxBool isUpdatingPosition = false.obs;
  final RxBool isDeletingPosition = false.obs;
  final RxBool isAddingPosition = false.obs;
  final RxBool isLoadingSessionData = false.obs;

  Map<String, dynamic> arguments = Get.arguments;
  String? startDate;
  String? endDates;
  String? id;
  String? eventId;
  bool? isHalfdayIncrement;

  bool? isFromEstimateTab;
  bool? isFromEventTab;

  /// Position TextController
  final positionStartDateController = TextEditingController();
  final timeInController = TextEditingController();
  final timeEndController = TextEditingController();
  final numberOfHoursController = TextEditingController();

  final quantityController = TextEditingController();
  final attireController = TextEditingController();
  final additionalCommentController = TextEditingController();

  // Add this with your other controller declarations
  List<TextEditingController> appliedContractorRateControllers = [];

  final positionStartDateEditController = TextEditingController();
  final positionEndDateEditController = TextEditingController();

  final timeInEditController = TextEditingController();
  final timeEndEditController = TextEditingController();
  final quantityEditController = TextEditingController();
  final attireEditController = TextEditingController();
  final additionalEditCommentController = TextEditingController();
  List<TextEditingController> appliedRateControllers = [];

  final focusNode = FocusNode();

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
  List<FocusNode> appliedRateFocusNode = [];
  List<FocusNode> appliedContractorRateFocusNode = [];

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
  // final _debouncer = Debouncer(delay: Duration(milliseconds: 500));

  void _initializeAppliedRateFocusNodes() {
    final positions = estimateController.sessionPositions[id] ?? [];

    // Dispose old focus nodes if they exist
    for (var node in appliedRateFocusNode) {
      node.dispose();
    }

    appliedRateFocusNode = List.generate(
      positions.length,
      (index) {
        final focusNode = FocusNode();

        // Add listener to detect focus loss
        focusNode.addListener(() {
          if (!focusNode.hasFocus) {
            // Focus lost - trigger API call
            final positionsDetails = positions[index];
            String trimmedValue =
                (appliedRateControllers[index].text ?? "").trim();

            if (trimmedValue.isNotEmpty) {
              double effectiveAppliedRate =
                  double.tryParse(trimmedValue) ?? 0.0;

              estimateController.updateAppliedRate(
                index,
                effectiveAppliedRate,
                id!,
              );

              estimateController.hitEstimatedAppliedRateApi(
                estimatedAppliedRate: effectiveAppliedRate,
                documentId: positionsDetails.sId ?? "",
                sessionId: id!,
              );
            }
          }
        });

        return focusNode;
      },
    );
  }

  void _initializeContractorAppliedRateFocusNodes() {
    final positions = estimateController.sessionPositions[id] ?? [];

    // Dispose old focus nodes if they exist
    for (var node in appliedContractorRateFocusNode) {
      node.dispose();
    }

    appliedContractorRateFocusNode = List.generate(
      positions.length,
      (index) {
        final focusNode = FocusNode();

        // Add listener to detect focus loss
        focusNode.addListener(() {
          if (!focusNode.hasFocus) {
            // Focus lost - trigger API call
            final positionsDetails = positions[index];
            final contractorController =
                appliedContractorRateControllers[index];

            if (contractorController != null) {
              String trimmedValue = (contractorController.text ?? "").trim();

              if (trimmedValue.isNotEmpty) {
                double effectiveAppliedContractorRate =
                    double.tryParse(trimmedValue) ?? 0.0;

                // Get event data from controller
                final eventData = estimateController.estimate.value;
                if (eventData == null) return;

                // Calculate CA rate based on the three OR conditions
                double? calculatedCARate;

                final terms = eventData.terms;
                final positionTerms = positionsDetails.positionTerms;

                // Calculate time difference
                double timeDiff = 0;
                if (positionsDetails.timeIn != null &&
                    positionsDetails.timeOut != null &&
                    positionsDetails.timeIn != "TBD" &&
                    positionsDetails.timeOut != "TBD") {
                  final timeDiffData = Calculator.calculateTimeDiffNew(
                    positionsDetails.timeIn!,
                    positionsDetails.timeOut!,
                    positionsDetails.selectOption ?? "",
                    isHalfday: positionsDetails.isHalfdayHours?.value ?? false,
                    terms: terms,
                  );
                  timeDiff = timeDiffData['timeDiff'] ?? 0;
                } else if (positionsDetails.numberOfHours != null) {
                  timeDiff = positionsDetails.numberOfHours!.toDouble();
                }

                // Check the three conditions
                bool condition1ContractorHourlyRate =
                    positionTerms?.contractorHourlyRate ?? false;
                bool condition2ContractorHalfDay =
                    positionTerms?.contractorHalfDayInc ?? false;
                bool condition3TimeDiffLessThanOrEqual5 = timeDiff <= 5;

                // Determine if it's full day based on position terms
                bool isFullDay = !(condition1ContractorHourlyRate ||
                    condition2ContractorHalfDay);

                if (condition3TimeDiffLessThanOrEqual5) {
                  // For <= 5 hours case
                  if (isFullDay &&
                      !condition1ContractorHourlyRate &&
                      !condition2ContractorHalfDay) {
                    // Default full day is true and hourly/half-day are disabled
                    calculatedCARate = (effectiveAppliedContractorRate * 10) /
                        11; // California rate
                  } else {
                    // Others: contractor rate == California rate
                    calculatedCARate = effectiveAppliedContractorRate;
                  }
                } else {
                  // For > 5 hours case
                  if (condition1ContractorHourlyRate ||
                      condition2ContractorHalfDay ||
                      condition3TimeDiffLessThanOrEqual5) {
                    calculatedCARate = effectiveAppliedContractorRate;
                  } else {
                    calculatedCARate =
                        (effectiveAppliedContractorRate * 10) / 11;
                  }
                }

                // Update position's rates locally
                positionsDetails.updatedContractorRate =
                    effectiveAppliedContractorRate;
                positionsDetails.californiaContractorRate =
                    double.parse(calculatedCARate.toStringAsFixed(2));

                estimateController.updateAppliedContractorRate(
                  index,
                  effectiveAppliedContractorRate,
                  id!,
                );

                estimateController.hitEstimatedAppliedContractorRateApi(
                  updatedContractorRate: effectiveAppliedContractorRate,
                  documentId: positionsDetails.sId ?? "",
                  sessionId: id!,
                  californiaContractorRate: calculatedCARate,
                );
              }
            }
          }
        });

        return focusNode;
      },
    );
  }

  @override
  void initState() {
    super.initState();
    Get.put(AdminApprovedEventController());
    Get.put(AdminSowAndPoController());
    startDate = arguments['startDate'] as String?;
    endDates = arguments['endDate'] as String?;
    id = arguments['id'] as String?;
    eventId = arguments['eventId'] as String?;
    isFromEventTab = arguments["isFromEventTab"] as bool?;
    isFromEstimateTab = arguments["isFromEstimateTab"] as bool?;
    isHalfdayIncrement = arguments['isHalfdayIncrement'];

    estimateController.eventIds.value = eventId!;
    estimateController.sessionId.value = id!;

    // ✅ INITIALIZE HELPER FIRST (before using it)
    _dialogHelper = PositionDialogMethodsHelper(
      buildYourEventController: buildYourEventController,
      fieldsList: _fieldsList,
      additionalEntriesList: _additionalEntriesList,
      sessionId: id,
      eventId: eventId,
      startDate: startDate,
      endDate: endDates,
      setStateCallback: (fn) => setState(fn),
      isFromEstimateTab: true, // ✅ PASS FLAGS
      isFromApprovedTab: false,
    );

    // ✅ Initialize controllers and clear data using helper
    isLoadingSessionData.value = true;
    estimateController.hitGetSessionPositions(id ?? "").then((onValue) {
      if (mounted) {
        isLoadingSessionData.value = false;
      }
    }).catchError((error) {
      isLoadingSessionData.value = false;
    });

    onboardingController.hitGetPositionsApi();
    _dialogHelper.clearAllDates();
    _dialogHelper.clearFields();
    quantityController.clear();
    numberOfHoursController.clear();
    overnight = false;
    buildYourEventController.isPickTimeEnable(true);
    buildYourEventController.isTBDEnable(false);
    timeInController.clear();
    timeEndController.clear();
    buildYourEventController.isAllPositionEnable.value = false;
    _initializeAppliedRateFocusNodes();
    _initializeContractorAppliedRateFocusNodes();
  }

  final Map<String, bool> positionExpandStates = {};

  @override
  void dispose() {
    buildYourEventController.isAllPositionEnable.value = false;
    buildYourEventController.positionsSelection.clear();
    isEmailSentContClient.value = false;
    Get.delete<AdminApprovedEventController>();
    Get.delete<AdminApprovedEventAndPositionsController>();
    try {
      final travelDayController = Get.find<TravelDayController>();
      travelDayController.isDataModified.value = false;
    } catch (e) {
      // Controller not found, ignore
    }
    for (final node in numberOfHoursFocusNodes) {
      node.dispose();
    }
    for (final node in commentsFocusNodes) {
      node.dispose();
    }
    for (var node in appliedRateFocusNode) {
      node.dispose();
    }
    for (var node in appliedContractorRateFocusNode) {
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
    buildYourEventController.addAllDatesofSession.value =
        _areAllSessionDatesSelected();

    buildYourEventController.selectedDates.refresh();
    if (mounted) {
      setState(() {});
    }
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
  // void _clearAllDates() {
  //   _dialogHelper.clearAllDates();
  // }

  Color? clientRateHighlight(
      bool isClientDefaultRate, bool isClientRateChanged) {
    if (isClientDefaultRate == true) {
      return blueColor;
    }

    if (isClientRateChanged == true) {
      return pinkColor;
    }

    return whiteColor;
  }

  Color? contractorRateHighlight(
      bool isContractorDefaultRate, bool isContractorRateChanged) {
    if (isContractorDefaultRate == true) {
      return blueColor;
    }

    if (isContractorRateChanged == true) {
      return pinkColor;
    }

    return whiteColor;
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Fetch the session data
      EventData eventData = estimateController.estimate.value ?? EventData();
      SessionPositionsNewModel sessionData;
      if (estimateController.sessionsList.isNotEmpty) {
        sessionData = estimateController.sessionsList
                .where((element) => element.sId == id)
                .first ??
            SessionPositionsNewModel();
      } else {
        sessionData = SessionPositionsNewModel();
      }
      // SessionPositionsNewModel sessionPositionsNewModel =
      //     Get.find<AdminApprovedEventAndPositionsController>()
      //         .sessionsList
      //         .firstWhere((session) => session.sId == sessionData.sId,
      //             orElse: () => SessionPositionsNewModel());

      List<PositionsDetails> positionsDetailsList = [];
      var availablePositions = estimateController.sessionPositions[id];

      if (availablePositions != null) {
        int totalAvailable = availablePositions.length;

        int itemsToFetch = estimateController.pageSize.value > totalAvailable
            ? totalAvailable
            : estimateController.pageSize.value;

        // Get the session date for the current session
        String? sessionDate = sessionData.sessionStart;

        // Find all sessions with the same date
        List<String?> sameDateSessions = estimateController.sessionsList
            .where((session) => session.sessionStart == sessionDate)
            .map((session) => session.sId)
            .toList();

        // Get the first session for the date
        String? firstSessionId =
            sameDateSessions.isNotEmpty ? sameDateSessions.first : null;

        positionsDetailsList = estimateController
            .getPositionsForSession(
                id!, estimateController.currentPage.value, itemsToFetch)
            .where((position) {
          if (position.isAutoAddedCrew ?? false) {
            // Exclude Crew Lead if not the first session for the date
            // return id == firstSessionId;
          }
          if (isFromEstimateTab == true &&
              (position.isBackupPosition ?? false)) {
            return false;
          }
          return true; // Include all other positions
        }).toList();

        // positionsDetailsList.sort((a, b) {
        //   // Compare by date first
        //   int dateComparison = (a.startDate ?? '').compareTo(b.startDate ?? '');
        //   if (dateComparison != 0) {
        //     return dateComparison;
        //   }

        //   // For the same date, prioritize specific positionsd
        //   List<String> priorityPositions = ["Crew Lead", "Crew Steward"];

        //   bool aIsPriority = priorityPositions.contains(a.positionName);
        //   bool bIsPriority = priorityPositions.contains(b.positionName);

        //   if (aIsPriority && !bIsPriority) {
        //     return -1; // `a` comes first
        //   } else if (!aIsPriority && bIsPriority) {
        //     return 1; // `b` comes first
        //   }

        //   // If both are priority or neither, sort by position name alphabetically
        //   return (a.positionName ?? '').compareTo(b.positionName ?? '');
        // });
      } else {
        positionsDetailsList = [];
      }
      // List<dynamic> sessionPositionData =
      //     estimateController.sessionPositions[id] ?? [];
      // Repeat the same for `sessionPositionData`
      // sessionPositionData.sort((a, b) {
      //   int dateComparison = (a.startDate ?? '').compareTo(b.startDate ?? '');
      //   if (dateComparison != 0) {
      //     return dateComparison;
      //   }

      //   List<String> priorityPositions = ["Crew Lead", "Crew Steward"];
      //   bool aIsPriority = priorityPositions.contains(a.positionName);
      //   bool bIsPriority = priorityPositions.contains(b.positionName);

      //   if (aIsPriority && !bIsPriority) {
      //     return -1;
      //   } else if (!aIsPriority && bIsPriority) {
      //     return 1;
      //   }

      //   return (a.positionName ?? '').compareTo(b.positionName ?? '');
      // });

      appliedRateControllers = List.generate(
          positionsDetailsList.length,
          (index) => TextEditingController(
                text: positionsDetailsList[index].estimateAppliedRate != 0 &&
                        positionsDetailsList[index].estimateAppliedRate != null
                    ? positionsDetailsList[index]
                        .estimateAppliedRate
                        ?.toString()
                    : positionsDetailsList[index]?.defaultRate?.toString(),
              ));
      if (appliedRateFocusNode.length != positionsDetailsList.length) {
        _initializeAppliedRateFocusNodes();
      }
      appliedContractorRateControllers = List.generate(
          positionsDetailsList.length,
          (index) => TextEditingController(
                text: positionsDetailsList[index].updatedContractorRate != 0 &&
                        positionsDetailsList[index].updatedContractorRate !=
                            null
                    ? positionsDetailsList[index]
                        .updatedContractorRate
                        ?.toString()
                    : positionsDetailsList[index]?.contractorRate?.toString(),
              ));

      if (appliedContractorRateFocusNode.length !=
          positionsDetailsList.length) {
        _initializeContractorAppliedRateFocusNodes();
      }

      Map<DateTime, List<dynamic>> groupedPositions = {};
      for (var position in positionsDetailsList) {
        DateTime date = DateTime.parse(position.startDate!);
        if (!groupedPositions.containsKey(date)) {
          groupedPositions[date] = [];
        }
        groupedPositions[date]!.add(position);
      }

// Sort dates in ascending order
      List<DateTime> sortedDates = groupedPositions.keys.toList()..sort();

// Sort positions within each date group
      groupedPositions.forEach((date, positions) {
        positions.sort((a, b) {
          int nameComp = (a.positionName ?? '').compareTo(b.positionName ?? '');
          if (nameComp != 0) return nameComp;

          return (a.positionOrder ?? 0).compareTo(b.positionOrder ?? 0);
        });
      });

// Create a map to store expansion states for positions

      return Stack(
        children: [
          GestureDetector(
            onTap: () {
              FocusScope.of(context).unfocus();
            },
            child: Scaffold(
              appBar: CustomWidgets.noAppBar(),
              backgroundColor: Colors.transparent,
              body: CustomBackgroundContainer(
                child: SingleChildScrollView(
                  controller: estimateController.scrollController,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      CommonToolBar(onBackClick: () {
                        widget.onBackTap();
                        Get.back();

                        //  submittedEventsController
                        //         .hitGetActionRequiredDetailApi(eventData.sId ?? 0);
                      }),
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
                        height: 1.h,
                      ),
                      if (isFromEventTab == false && isFromEstimateTab == true)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CustomText(
                              text: "Session Estimate: ",
                              textColor: whiteColor,
                              textSize: isTab() ? 5.sp : 12.sp,
                            ),
                            Obx(
                              () => CustomText(
                                text:
                                    "\$${estimateController.result.value?.positionEachSessionTotals?[sessionData.sId]?['regular']?.toStringAsFixed(2)}",
                                textColor: whiteColor,
                                textSize: isTab() ? 5.sp : 12.sp,
                              ),
                            )
                          ],
                        ),
                      SizedBox(
                        height: 1.h,
                      ),
                      // PositionHeaderHelper.buildPositionsHeaderRow(
                      //   onAddNewTap: () =>
                      //       _addPositionDialog(startDate, endDates),
                      // ),
                      PositionHeaderHelper.buildPositionsHeaderRow(
                        onAddNewTap: () =>
                            _addPositionDialog(startDate, endDates),
                        onFilterTap: (tapDownDetails) {
                          showSessionFilterOption(
                              tapDownDetails.globalPosition,
                              positionsDetailsList,
                              _contractorSearchController,
                              setState,
                              isFromEventDetail: true);
                        },
                        onCalendarTap: (tapDownDetails) {
                          _showSessionCalenderFilterOption(
                              tapDownDetails.globalPosition);
                        },
                        filterCount:
                            Get.find<AdminSowAndPoController>().filterCount,
                      ),
                      // Row(
                      //   children: [
                      //     const CustomText(
                      //       text: "Positions",
                      //       textColor: whiteColor,
                      //       textSize: 15,
                      //     ),
                      //     const Spacer(),
                      //     // if (isFromEventTab == true && isFromEstimateTab == false)
                      //     InkWell(
                      //       onTap: () {
                      //         _addPositionDialog(startDate, endDates);
                      //       },
                      //       child: Container(
                      //         height: 5.h,
                      //         width: 5.h,
                      //         margin: const EdgeInsets.only(bottom: 5),
                      //         decoration: BoxDecoration(
                      //           gradient: const LinearGradient(
                      //               colors: [
                      //                 Color(0xFFFF00FF),
                      //                 Color(0xFF8F00FF),
                      //               ],
                      //               begin: FractionalOffset(0.0, 0.0),
                      //               end: FractionalOffset(1.0, 0.0),
                      //               stops: [0.0, 1.0],
                      //               tileMode: TileMode.clamp),
                      //           borderRadius: BorderRadius.circular(5),
                      //           border: Border.all(color: whiteColor),
                      //         ),
                      //         child: const Center(
                      //           child: Icon(
                      //             Icons.add,
                      //             color: whiteColor,
                      //             size: 25,
                      //           ),
                      //         ),
                      //       ),
                      //     )
                      //   ],
                      // ),
                      SizedBox(
                        height: 1.5.h,
                      ),
                      // if (isFromEventTab == true)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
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
                                      .addAll(positionsDetailsList.where((e) =>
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
                                  (buildYourEventController
                                          .isAllPositionEnable.value)
                                      ? Image(
                                          image: const AssetImage(
                                              "assets/images/ic_pink_check_box.png"),
                                          height: 2.5.h,
                                        )
                                      : Container(
                                          height: 2.5.h,
                                          width: 2.5.h,
                                          decoration: BoxDecoration(
                                              border:
                                                  Border.all(color: pinkColor),
                                              borderRadius:
                                                  BorderRadius.circular(4)),
                                        ),
                                  SizedBox(
                                    width: 2.w,
                                  ),
                                  const CustomText(
                                    text: "Select All",
                                    textColor: whiteColor,
                                    textSize: 12,
                                    fontWeight: FontWeight.w300,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (buildYourEventController
                                  .isAllPositionEnable.value ||
                              positionsDetailsList
                                  .where((e) => buildYourEventController
                                      .positionsSelection
                                      .contains(e))
                                  .isNotEmpty)
                            Row(
                              children: [
                                // if (isFromEstimateTab == false)
                                if (!buildYourEventController.positionsSelection
                                    .any((position) =>
                                        position.isBackupPosition == true))
                                  InkWell(
                                    onTap: () async {
                                      final travelDayController =
                                          Get.put(TravelDayController());

                                      // Prepare position ID list from selected positions
                                      sendOpportunityController.positionIdList
                                          .assignAll(buildYourEventController
                                              .positionsSelection);

                                      if (sendOpportunityController
                                              .positionIdList.length >
                                          1) {
                                        await Get.toNamed(
                                            Routes.travelDayScreen,
                                            arguments: {
                                              'eventId': eventId,
                                              'positionIdList':
                                                  sendOpportunityController
                                                      .positionIdList,
                                              'isMultiplePosition': true,
                                              'eventName': eventData.eventName,
                                              'eventTimeZone':
                                                  eventData.eventTimeZone,
                                              'sessionName':
                                                  sessionData.sessionName,
                                              'isEditMode': true
                                            });
                                      } else if (sendOpportunityController
                                              .positionIdList.length ==
                                          1) {
                                        // Get the single selected position
                                        final selectedPosition =
                                            buildYourEventController
                                                .positionsSelection.first;

                                        await Get.toNamed(
                                          Routes.travelDayScreen,
                                          arguments: {
                                            'eventId': eventId,
                                            'positionId': selectedPosition.sId,
                                            'positionName':
                                                selectedPosition.positionName,
                                            'contractorName': (selectedPosition
                                                            .assignedContractor
                                                            ?.preferredName !=
                                                        null &&
                                                    selectedPosition
                                                        .assignedContractor!
                                                        .preferredName!
                                                        .isNotEmpty)
                                                ? selectedPosition
                                                    .assignedContractor!
                                                    .preferredName
                                                : '${selectedPosition.assignedContractor?.firstName ?? ''} ${selectedPosition.assignedContractor?.lastName ?? ''}'
                                                    .trim(),
                                            'positionStartDate':
                                                DateTime.tryParse(
                                                    selectedPosition
                                                            .startDate ??
                                                        ''),
                                            'traveldayDetails': selectedPosition
                                                        .traveldayDetails !=
                                                    null
                                                ? {
                                                    'travelDayType':
                                                        selectedPosition
                                                            .traveldayDetails!
                                                            .travelDayType,
                                                    'numberOfDays':
                                                        selectedPosition
                                                            .traveldayDetails!
                                                            .numberOfDays,
                                                    'note': selectedPosition
                                                        .traveldayDetails!.note,
                                                    'travelDetails':
                                                        selectedPosition
                                                            .traveldayDetails!
                                                            .travelDetails
                                                            ?.map((e) => {
                                                                  'date':
                                                                      e.date,
                                                                  'rate':
                                                                      e.rate,
                                                                  'customRateValue':
                                                                      e.customRateValue,
                                                                  'chargesAppliesTo':
                                                                      e.chargesAppliesTo,
                                                                  'customRateType':
                                                                      e.customRateType,
                                                                })
                                                            .toList(),
                                                  }
                                                : null,
                                            'isEditMode': true,
                                          },
                                        );
                                      }

                                      // Always refresh when returning from travel day screen
                                      if (travelDayController
                                          .isDataModified.value) {
                                        travelDayController
                                            .isDataModified.value = false;

                                        CustomWidgets.showLoader();

                                        try {
                                          // Refresh data from API
                                          await estimateController
                                              .hitGetSessionsApi(
                                                  eventIds: eventId ?? "",
                                                  hideLoader: true);

                                          await estimateController
                                              .hitGetSessionPositions(id ?? '');

                                          // Wait for data to settle
                                          await Future.delayed(const Duration(
                                              milliseconds: 500));

                                          // Update BOTH selection lists with fresh data
                                          _updateSelectedPositionsWithFreshData();

                                          CustomWidgets.hideLoader();

                                          // Force complete rebuild
                                          if (mounted) {
                                            setState(() {});
                                          }
                                        } catch (e) {
                                          CustomWidgets.hideLoader();
                                          CustomWidgets.errorSnackBar(
                                              content:
                                                  "Failed to refresh data");
                                        }
                                      }
                                    },
                                    child: const CustomText(
                                      text: "Add Travel Day",
                                      textColor: pinkColor,
                                      textSize: 11,
                                      underline: true,
                                    ),
                                  ),
                                if (!buildYourEventController.positionsSelection
                                    .any((position) =>
                                        position.isBackupPosition == true))
                                  SizedBox(
                                    width: 2.w,
                                  ),

                                if (isFromEstimateTab == false)
                                  InkWell(
                                    onTap: () {
                                      sendOpportunityController.positionIdList
                                          .assignAll(buildYourEventController
                                              .positionsSelection);
                                      Get.toNamed(
                                          Routes.adminSendOppurtunityScreen,
                                          arguments: {
                                            'sessionId': id,
                                            'eventId': eventData.sId,
                                            'isMultipleOpportunity': true,
                                            'sessionName':
                                                sessionData.sessionName,
                                            'eventName': eventData.eventName,
                                            'eventTimeZone':
                                                eventData.eventTimeZone,
                                            'positionIdList':
                                                sendOpportunityController
                                                    .positionIdList,
                                          });
                                    },
                                    child: const CustomText(
                                      text: "Send Opp.",
                                      textColor: pinkColor,
                                      textSize: 11,
                                      underline: true,
                                    ),
                                  ),
                                SizedBox(
                                  width: 3.w,
                                ),
                                // InkWell(
                                //   onTap: () {
                                //     _showEditMultiplePositionDialog(
                                //         buildYourEventController
                                //             .positionsSelection as List<dynamic>,
                                //         sessionData);
                                //   },
                                //   child: Image(
                                //     image: const AssetImage(
                                //         "assets/images/ic_edit_admin.png"),
                                //     height: 4.h,
                                //   ),
                                // ),

                                AdminManagePositions(
                                    listOfPositions: buildYourEventController
                                        .positionsSelection as List<dynamic>,
                                    listOfSessions: [sessionData],
                                    isFromNewReuest: false,
                                    isFromEstimate: true,
                                    isFromEvents: false,
                                    eventId: eventId,
                                    eventStartDate: estimateController
                                            .newRequestDetailModel
                                            .value
                                            .eventData
                                            ?.eventStart ??
                                        "",
                                    eventEndDate: estimateController
                                            .newRequestDetailModel
                                            .value
                                            .eventData
                                            ?.eventEnd ??
                                        "",
                                    eventTimeZone: estimateController
                                            .newRequestDetailModel
                                            .value
                                            .eventData
                                            ?.eventTimeZone ??
                                        ""),
                                SizedBox(
                                  width: 3.w,
                                ),
                                InkWell(
                                  onTap: () async {
                                    CustomAlertDialog.showDelayedDeleteDialog(
                                        onTap: () {
                                          // Close the confirmation dialog first
                                          Get.back();
                                          // Then call the delete API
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
                                        borderRadius: BorderRadius.circular(5),
                                        color: whiteColor),
                                    child: Image(
                                      image: const AssetImage(
                                          "assets/images/ic_delete_admin.png"),
                                      height: 4.0.h,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),

                      SizedBox(
                        height: 1.0.h,
                      ),
                      for (DateTime date in sortedDates)
                        if (_hasVisiblePositions(date, groupedPositions))
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              PositionHeaderHelper.buildDateExpansionHeader(
                                date: DateFormat('yyyy-MM-dd').format(
                                    date), // ✅ Convert DateTime to String for display
                                isExpanded: dateExpansionStates[date] ??
                                    true, // ✅ Now uses DateTime as key
                                onTap: () {
                                  setState(() {
                                    dateExpansionStates[date] =
                                        !(dateExpansionStates[date] ??
                                            true); // ✅ DateTime key
                                  });
                                },
                              ),
                              SizedBox(height: 1.5.h),

                              // Show positions only if expanded
                              if (dateExpansionStates[date] ?? true)
                                ListView.builder(
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    shrinkWrap: true,
                                    itemCount: groupedPositions[date]!.length,
                                    itemBuilder: (context, index) {
                                      final positionsDetails =
                                          groupedPositions[date]![index];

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
                                          eventStartDateController
                                                  .text.isNotEmpty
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
                                                      .isAfter(
                                                          filterStartDate) ||
                                                  positionStartDate
                                                      .isAtSameMomentAs(
                                                          filterStartDate)) &&
                                              (positionStartDate.isBefore(
                                                      filterEndDate) ||
                                                  positionStartDate
                                                      .isAtSameMomentAs(
                                                          filterEndDate));
                                        } else if (filterStartDate != null) {
                                          matchesDate = positionStartDate
                                                  .isAfter(filterStartDate) ||
                                              positionStartDate
                                                  .isAtSameMomentAs(
                                                      filterStartDate);
                                        } else if (filterEndDate != null) {
                                          matchesDate = positionStartDate
                                                  .isBefore(filterEndDate) ||
                                              positionStartDate
                                                  .isAtSameMomentAs(
                                                      filterEndDate);
                                        }
                                      }

                                      bool matchesPosition = Get.find<
                                                  AdminSowAndPoController>()
                                              .filterPositionName
                                              .value
                                              .isEmpty ||
                                          positionsDetails.positionName ==
                                              Get.find<
                                                      AdminSowAndPoController>()
                                                  .filterPositionName
                                                  .value;

                                      bool matchesContractor = Get.find<
                                                  AdminSowAndPoController>()
                                              .filterContractorName
                                              .value
                                              .isEmpty ||
                                          (positionsDetails
                                                      .assignedContractor !=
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
                                        if (!(matchesContractor &&
                                            matchesDate)) {
                                          return const SizedBox.shrink();
                                        }
                                      } else {
                                        if (!matchesDate) {
                                          return const SizedBox.shrink();
                                        }
                                      }

                                      final originalIndex = positionsDetailsList
                                          .indexOf(positionsDetails);
                                      final model = positionsDetails;
                                      bool isSelected = buildYourEventController
                                          .positionsSelection
                                          .contains(positionsDetails);

                                      // Calculate the total estimates
                                      double regularEstimate = 0;
                                      double overtimeEstimate = 0;
                                      double doubleTimeEstimate = 0;

                                      dynamic appliedRate =
                                          model.estimateAppliedRate != 0 &&
                                                  model.estimateAppliedRate !=
                                                      null
                                              ? model.estimateAppliedRate
                                              : model.defaultRate;

                                      num clientPreferredRate = (model
                                                          .clientPreferredRate !=
                                                      0 &&
                                                  model.clientPreferredRate !=
                                                      null
                                              ? model.clientPreferredRate
                                              : 0) ??
                                          0;

                                      String timeIn = "";
                                      String timeOut = "";
                                      if (positionsDetails.timeIn != null &&
                                          positionsDetails.timeOut != null) {
                                        // timeIn = CustomWidgets.utcToTimezoneDateAndTime(
                                        //     positionsDetails.timeIn!,
                                        //     eventData.eventTimeZone!);
                                        timeIn = positionsDetails.timeIn!;
                                        // timeOut = CustomWidgets.utcToTimezoneDateAndTime(
                                        //     positionsDetails.timeOut!,
                                        //     eventData.eventTimeZone!);
                                        timeOut = positionsDetails.timeOut!;
                                      }

                                      double hoursDifferenceBreak1 = 0.0;
                                      DateTime? break1 = DateTime.tryParse(
                                          positionsDetails.firstBreak ?? "");

                                      DateTime? break1In = DateTime.tryParse(
                                          positionsDetails.afterFirstBreakIn ??
                                              "");
                                      if (break1 != null && break1In != null) {
                                        int differencebreak1 = break1In
                                            .difference(break1)
                                            .inMilliseconds;
                                        int absoluteDifference1 =
                                            differencebreak1.abs();
                                        // Convert milliseconds to hours
                                        if (positionsDetails.selectOption !=
                                                "meal provided" &&
                                            positionsDetails.selectOption !=
                                                "NA") {
                                          hoursDifferenceBreak1 =
                                              absoluteDifference1 /
                                                  (1000 * 60 * 60);
                                        }
                                      }

                                      if (positionsDetails.timeIn == "TBD" ||
                                          positionsDetails.timeOut == "TBD") {
                                        if (positionsDetails.numberOfHours! >
                                            5) {
                                          if (positionsDetails.selectOption !=
                                                  "meal provided" &&
                                              positionsDetails.selectOption !=
                                                  "NA") {
                                            hoursDifferenceBreak1 = 1;
                                          }
                                        }
                                      }

                                      bool isFullDayPR =
                                          positionsDetails.isFullDay ?? false;
                                      bool isHalfDayPR = (positionsDetails
                                                  .isHalfdayHours?.value ??
                                              false)
                                          ? (positionsDetails.positionTerms
                                                  ?.clientHalfDayInc ??
                                              eventData
                                                  .terms?.clientHalfDayInc ??
                                              false)
                                          : false;

                                      bool isHourlyRatePR = positionsDetails
                                              .positionTerms
                                              ?.clientHourlyRate ??
                                          eventData.terms?.clientHourlyRate ??
                                          false;

                                      Map<String, double> estimatesPR = JsCalculatorService.instance
                                          .calcFullAndOtEstimatePRJs(
                                              halfDayHours: (isFullDayPR &&
                                                      !isHalfDayPR &&
                                                      !isHourlyRatePR)
                                                  ? 0
                                                  : (positionsDetails
                                                              .positionTerms
                                                              ?.termsForClient ??
                                                          false)
                                                      ? positionsDetails
                                                          .positionTerms
                                                          ?.halfDayHours
                                                      : eventData
                                                          .terms?.halfDayHours,
                                              fullDayHours:
                                                  (positionsDetails.positionTerms?.termsForClient ?? false)
                                                      ? positionsDetails
                                                          .positionTerms
                                                          ?.fullDayHours
                                                      : eventData
                                                          .terms?.fullDayHours,
                                              overTimeHours: (positionsDetails
                                                          .positionTerms
                                                          ?.termsForClient ??
                                                      false)
                                                  ? positionsDetails
                                                      .positionTerms
                                                      ?.overTimeHours
                                                  : eventData.terms?.overTimeHours,
                                              appliedRate: clientPreferredRate.toDouble(),
                                              timeIn: timeIn,
                                              timeOut: timeOut,
                                              eventTimezone: eventData.eventTimeZone,
                                              numberOfHours: positionsDetails.numberOfHours?.toDouble(),
                                              isHalfDay: (positionsDetails.isHalfdayHours?.value ?? false) ? (positionsDetails.positionTerms?.clientHalfDayInc ?? eventData.terms?.clientHalfDayInc ?? false) : false,
                                              isHourlyRate: positionsDetails.positionTerms?.clientHourlyRate ?? eventData.terms?.clientHourlyRate ?? false,
                                              firstBreak: hoursDifferenceBreak1.toInt());
                                      double totalPREstimate =
                                          estimatesPR["totalEstimate"] ??
                                              0; // Excluding OT/DT
                                      String clientNotes =
                                          positionsDetails.clientNotes ?? "";

                                      bool isFullDay =
                                          positionsDetails.isFullDay ?? false;
                                      bool isHalfDay = (positionsDetails
                                                  .isHalfdayHours?.value ??
                                              false)
                                          ? (positionsDetails.positionTerms
                                                  ?.clientHalfDayInc ??
                                              eventData
                                                  .terms?.clientHalfDayInc ??
                                              false)
                                          : false;
                                      bool isHourlyRate = positionsDetails
                                              .positionTerms
                                              ?.clientHourlyRate ??
                                          eventData.terms?.clientHourlyRate ??
                                          false;

                                      Map<String, double> estimates = JsCalculatorService.instance
                                          .calcFullAndOtEstimateJs(
                                              halfDayHours: (isFullDay &&
                                                      !isHalfDay &&
                                                      !isHourlyRate)
                                                  ? 0
                                                  : (positionsDetails.positionTerms?.termsForClient ??
                                                          false)
                                                      ? positionsDetails
                                                          .positionTerms
                                                          ?.halfDayHours
                                                      : eventData
                                                          .terms?.halfDayHours,
                                              halfDayHoursData: (positionsDetails.positionTerms?.termsForClient ?? false)
                                                  ? positionsDetails
                                                      .positionTerms
                                                      ?.halfDayHours
                                                  : eventData
                                                      .terms?.halfDayHours,
                                              fullDayHours: (positionsDetails.positionTerms?.termsForClient ?? false)
                                                  ? positionsDetails
                                                      .positionTerms
                                                      ?.fullDayHours
                                                  : eventData
                                                      .terms?.fullDayHours,
                                              overTimeHours: (positionsDetails.positionTerms?.termsForClient ?? false)
                                                  ? positionsDetails
                                                      .positionTerms
                                                      ?.overTimeHours
                                                  : eventData.terms?.overTimeHours,
                                              travelDays: positionsDetails.traveldayDetails,
                                              isClient: true,
                                              appliedRate: appliedRate.toDouble(),
                                              timeIn: timeIn,
                                              timeOut: timeOut,
                                              eventTimezone: eventData.eventTimeZone,
                                              numberOfHours: positionsDetails.numberOfHours?.toDouble(),
                                              isHalfDay: isHalfDay,
                                              isHourlyRate: isHourlyRate,
                                              firstBreak: hoursDifferenceBreak1.toInt());

                                      double fullTimeEstimate =
                                          estimates["fullTimeEstimate"] ??
                                              0; // Excluding OT/DT
                                      double overTimeEstimate =
                                          estimates["overTimeEstimate"] ??
                                              0; // OT/DT only
                                      double travelCharges =
                                          estimates["travelAmount"] ?? 0;
                                      double totalEstimate =
                                          estimates["totalEstimate"] ?? 0;
                                      regularEstimate += fullTimeEstimate;
                                      overtimeEstimate += overTimeEstimate;
                                      doubleTimeEstimate +=
                                          estimates["doubleTimeEstimate"] ?? 0;

                                      // double vatAmounts =
                                      //     (model.positionData?.defaultRate ?? 0)
                                      //             .toDouble() *
                                      //         10;
                                      estimateController.estimateValue.value =
                                          regularEstimate;
                                      String info;
                                      if (model.selectOption
                                          .toString()
                                          .toLowerCase()
                                          .contains("1 hour walk away")) {
                                        info = "WA";
                                      } else if (model.selectOption
                                          .toString()
                                          .toLowerCase()
                                          .contains("meal provided")) {
                                        info = "MP";
                                      } else {
                                        info = "NA";
                                      }

                                      String termsString = GetTermsShortString()
                                          .getShortTermsString(positionsDetails,
                                              eventTerms:
                                                  eventData.terms ?? Terms(),
                                              eventTimeZone:
                                                  eventData.eventTimeZone ??
                                                      "UTC");

                                      return Container(
                                        width: double.infinity,
                                        margin:
                                            const EdgeInsets.only(bottom: 8),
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
                                                  Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      // if (isFromEventTab == true)
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .only(top: 30),
                                                        child: InkWell(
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
                                                                  .add(
                                                                      positionsDetails);
                                                            }
                                                            // Update "All Positions" state
                                                            buildYourEventController.isAllPositionEnable(
                                                                buildYourEventController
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
                                                                          border: Border.all(
                                                                              color:
                                                                                  pinkColor),
                                                                          borderRadius:
                                                                              BorderRadius.circular(4)),
                                                                    ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                      SizedBox(
                                                        width: 2.w,
                                                      ),
                                                      Expanded(
                                                          flex: 3,
                                                          child: Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              Row(
                                                                children: [
                                                                  Flexible(
                                                                    // flex:4,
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
                                                                    //     GestureDetector(
                                                                    //   onDoubleTapDown:
                                                                    //       (TapDownDetails
                                                                    //           details) {
                                                                    //     if (positionsDetails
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
                                                                    //   child:
                                                                    //       CustomText(
                                                                    //     text:
                                                                    //         "${positionsDetails.positionName ?? ""}"
                                                                    //         "${positionsDetails.positionOrder != 0 ? " -${positionsDetails.positionOrder}" : ""}",
                                                                    //     textColor:
                                                                    //         whiteColor,
                                                                    //     textSize:
                                                                    //         10,
                                                                    //   ),
                                                                    // ),
                                                                  ),
                                                                  SizedBox(
                                                                    width:
                                                                        1.0.h,
                                                                  ),
                                                                  //  bool isFullDay =
                                                                  //     positionsDetails.isFullDay ?? false;
                                                                  // bool isHalfDay =
                                                                  //     (positionsDetails.isHalfdayHours?.value ??
                                                                  //             false)
                                                                  //         ? (positionsDetails.positionTerms
                                                                  //                 ?.clientHalfDayInc ??
                                                                  //             eventData.terms?.clientHalfDayInc ??
                                                                  //             false)
                                                                  //         : false;
                                                                  // bool isHourlyRate = positionsDetails
                                                                  //         .positionTerms?.clientHourlyRate ??
                                                                  //     eventData.terms?.clientHourlyRate ??
                                                                  //     false;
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
                                                                          Get
                                                                              .toNamed(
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
                                                                          )?.then(
                                                                              (_) {
                                                                            if (travelDayController.isDataModified.value) {
                                                                              travelDayController.isDataModified.value = false; // Reset flag
                                                                              // await estimateController.hitGetActionRequiredDetailApi(eventId);

                                                                              estimateController.hitGetSessionsApi(eventIds: eventId ?? "");

                                                                              // estimateController.hitGetSessionPositions(id ?? "")...
                                                                              // Get.find<AdminApprovedEventAndPositionsController>().fetchSessionPositions(
                                                                              //     eventIds:
                                                                              //         eventId ?? '');
                                                                              // hitGetSessionPositions(); // Refresh the list
                                                                            }
                                                                          });
                                                                        },
                                                                        child: Image(
                                                                            image:
                                                                                const AssetImage("assets/images/calendar_aeroplane.png"),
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
                                                                            (positionsDetails.positionTerms?.contractorHalfDayInc ??
                                                                                eventData.terms?.contractorHalfDayInc ??
                                                                                false)))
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
                                                              //       Expanded(
                                                              //         child:
                                                              //             CustomText(
                                                              //           text:
                                                              //               "${CustomWidgets.formattedStringDates(positionsDetails.startDate ?? "")} TBD (${positionsDetails.numberOfHours ?? ""} Hours)",
                                                              //           textColor:
                                                              //               whiteColor,
                                                              //           textSize:
                                                              //               isTab()
                                                              //                   ? 9
                                                              //                   : 8,
                                                              //         ),
                                                              //       )
                                                              //     else
                                                              //       Expanded(
                                                              //         child:
                                                              //             CustomText(
                                                              //           text:
                                                              //               "${CustomWidgets.formattedStringDates(positionsDetails.startDate ?? "")}\n${CustomWidgets.utcToTimezone(positionsDetails.timeIn ?? "", eventData.eventTimeZone ?? "UTC")} - ${CustomWidgets.utcToTimezone(positionsDetails.timeOut ?? "", eventData.eventTimeZone ?? "UTC")}",
                                                              //           textColor:
                                                              //               whiteColor,
                                                              //           textSize:
                                                              //               isTab()
                                                              //                   ? 9
                                                              //                   : 8,
                                                              //         ),
                                                              //       ),
                                                              //     SizedBox(
                                                              //       width: 2.w,
                                                              //     ),
                                                              //     if (positionsDetails
                                                              //             .overNightShift ==
                                                              //         true)
                                                              //       const OverNightIcon()
                                                              //   ],
                                                              // )
                                                              PositionWidgetHelper
                                                                  .buildPositionTimeRow(
                                                                positionsDetails:
                                                                    positionsDetails,
                                                                eventData:
                                                                    eventData,
                                                              ),
                                                            ],
                                                          )),
                                                      Expanded(
                                                          flex: 3,
                                                          child: Row(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .end,
                                                            children: [
                                                              Column(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .end,
                                                                children: [
                                                                  Row(
                                                                    children: [
                                                                      CustomText(
                                                                        text:
                                                                            "Client rate: ",
                                                                        textColor:
                                                                            whiteColor.withAlpha(90),
                                                                        textSize: isTab()
                                                                            ? 9
                                                                            : 8,
                                                                      ),
                                                                      CustomText(
                                                                        text:
                                                                            " \$${positionsDetails.defaultRate ?? ""}",
                                                                        textColor: clientRateHighlight(
                                                                            positionsDetails.isClientDefaultRate ??
                                                                                false,
                                                                            positionsDetails.isClientRateChanged ??
                                                                                false),
                                                                        textSize: isTab()
                                                                            ? 9
                                                                            : 8,
                                                                      )
                                                                    ],
                                                                  ),
                                                                  isFromEventTab ==
                                                                              false &&
                                                                          isFromEstimateTab ==
                                                                              true
                                                                      ? Row(
                                                                          children: [
                                                                            CustomText(
                                                                              text: "Applied rate: ",
                                                                              textColor: whiteColor.withAlpha(90),
                                                                              textSize: isTab() ? 10 : 8,
                                                                            ),
                                                                            CustomText(
                                                                              text: "\$${(positionsDetails.estimateAppliedRate != null && positionsDetails.estimateAppliedRate! <= 0) ? positionsDetails.defaultRate ?? "" : positionsDetails.estimateAppliedRate ?? ""}",
                                                                              textColor: clientRateHighlight(positionsDetails.isClientDefaultRate ?? false, positionsDetails.isClientRateChanged ?? false),
                                                                              textSize: isTab() ? 9 : 8,
                                                                            )
                                                                          ],
                                                                        )
                                                                      : Row(
                                                                          children: [
                                                                            CustomText(
                                                                              text: "Complexity: ",
                                                                              textColor: whiteColor.withAlpha(90),
                                                                              textSize: isTab() ? 9 : 8,
                                                                            ),
                                                                            CustomText(
                                                                              text: positionsDetails.complexity ?? "",
                                                                              textColor: whiteColor,
                                                                              textSize: isTab() ? 9 : 8,
                                                                            )
                                                                          ],
                                                                        ),
                                                                  if (isFromEventTab ==
                                                                          false &&
                                                                      isFromEstimateTab ==
                                                                          true)
                                                                    Row(
                                                                      children: [
                                                                        CustomText(
                                                                          text:
                                                                              "Estimate: ",
                                                                          textColor:
                                                                              whiteColor.withAlpha(90),
                                                                          textSize: isTab()
                                                                              ? 9
                                                                              : 8,
                                                                        ),
                                                                        CustomText(
                                                                          text:
                                                                              "\$${totalEstimate.toStringAsFixed(2)}",
                                                                          // "\$${regularEstimate.toStringAsFixed(2)} ",
                                                                          textColor:
                                                                              whiteColor,
                                                                          textSize: isTab()
                                                                              ? 9
                                                                              : 8,
                                                                        )
                                                                      ],
                                                                    ),

                                                                  // Row(
                                                                  //   children: [
                                                                  //     CustomText(
                                                                  //       text:
                                                                  //           "Quantity: ",
                                                                  //       textColor:
                                                                  //           whiteColor
                                                                  //               .withAlpha(
                                                                  //                   90),
                                                                  //       textSize:
                                                                  //           isTab()
                                                                  //               ? 9
                                                                  //               : 8,
                                                                  //     ),
                                                                  //     CustomText(
                                                                  //       text:
                                                                  //           "${positionsDetails.quantity} Seats",
                                                                  //       textColor:
                                                                  //           whiteColor,
                                                                  //       textSize:
                                                                  //           isTab()
                                                                  //               ? 9
                                                                  //               : 8,
                                                                  //     )
                                                                  //   ],
                                                                  // ),
                                                                  if (isFromEventTab ==
                                                                          false &&
                                                                      isFromEstimateTab ==
                                                                          true)
                                                                    clientNotes
                                                                            .isNotEmpty
                                                                        ? InkWell(
                                                                            onTapDown:
                                                                                (TapDownDetails details) {
                                                                              final RenderBox overlay = Overlay.of(context).context.findRenderObject() as RenderBox;

                                                                              showMenu(
                                                                                  color: Colors.transparent,
                                                                                  position: RelativeRect.fromRect(
                                                                                    details.globalPosition & const Size(20, 20),
                                                                                    Offset.zero & overlay.size,
                                                                                  ),
                                                                                  context: context,
                                                                                  items: [
                                                                                    PopupMenuItem(
                                                                                      child: Container(
                                                                                        // width: 250,
                                                                                        padding: const EdgeInsets.all(10),
                                                                                        decoration: BoxDecoration(
                                                                                          color: blackColor,
                                                                                          borderRadius: BorderRadius.circular(8),
                                                                                          border: Border.all(color: pinkColor, width: 1),
                                                                                        ),
                                                                                        child: Text(
                                                                                          clientNotes,
                                                                                          style: const TextStyle(
                                                                                            color: whiteColor,
                                                                                            fontSize: 14,
                                                                                          ),
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  ]);
                                                                            },
                                                                            child:
                                                                                Row(
                                                                              children: [
                                                                                CustomText(
                                                                                  text: "PR+20% S.C: ",
                                                                                  textColor: whiteColor.withAlpha(90),
                                                                                  textSize: isTab() ? 9 : 8,
                                                                                ),
                                                                                CustomText(
                                                                                  text: "\$${totalPREstimate.toStringAsFixed(2)}",
                                                                                  textColor: whiteColor,
                                                                                  textSize: isTab() ? 9 : 8,
                                                                                )
                                                                              ],
                                                                            ),
                                                                          )
                                                                        : Row(
                                                                            children: [
                                                                              CustomText(
                                                                                text: "PR+20% S.C: ",
                                                                                textColor: whiteColor.withAlpha(90),
                                                                                textSize: isTab() ? 9 : 8,
                                                                              ),
                                                                              CustomText(
                                                                                text: "\$${totalPREstimate.toStringAsFixed(2)}",
                                                                                textColor: whiteColor,
                                                                                textSize: isTab() ? 9 : 8,
                                                                              )
                                                                            ],
                                                                          ),
                                                                  Row(
                                                                    children: [
                                                                      CustomText(
                                                                        text:
                                                                            "Travel Charges: ",
                                                                        textColor:
                                                                            whiteColor.withAlpha(90),
                                                                        textSize: isTab()
                                                                            ? 9
                                                                            : 8,
                                                                      ),
                                                                      CustomText(
                                                                        text:
                                                                            "\$${travelCharges.toStringAsFixed(2)}",
                                                                        textColor:
                                                                            whiteColor,
                                                                        textSize: isTab()
                                                                            ? 9
                                                                            : 8,
                                                                      )
                                                                    ],
                                                                  ),
                                                                ],
                                                              ),

                                                              if (isFromEventTab ==
                                                                      false &&
                                                                  isFromEstimateTab ==
                                                                      true)
                                                                SizedBox(
                                                                  width: 2.w,
                                                                ),

                                                              // if (isFromEventTab ==
                                                              //         false &&
                                                              //     isFromEstimateTab ==
                                                              //         true)
                                                              //   Transform.rotate(
                                                              //     angle: (positionsDetails
                                                              //                 .isExpand ??
                                                              //             false)
                                                              //         ? -80 *
                                                              //             math.pi /
                                                              //             80
                                                              //         : 0,
                                                              //     child: Image(
                                                              //       image: const AssetImage(
                                                              //           'assets/images/ic_arrow_down.png'),
                                                              //       height: 3.h,
                                                              //     ),
                                                              //   )
                                                            ],
                                                          )),
                                                    ],
                                                  ),
                                                  SizedBox(
                                                    height: 1.5.h,
                                                  ),
                                                  if (isFromEventTab == false &&
                                                      isFromEstimateTab == true)
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                      // mainAxisSize: MainAxisSize.min,
                                                      children: [
                                                        const CustomText(
                                                            text: 'Terms: ',
                                                            textColor:
                                                                pinkColor,
                                                            textSize: 10),
                                                        InkWell(
                                                          onTapDown: (details) {
                                                            // AdminTermsPopupWidget
                                                            //     .showSessionTermsDialog(
                                                            //         positionsDetails,
                                                            //         eventId ?? "",
                                                            //         positionsDetails
                                                            //             .estimateAppliedRate,
                                                            //         hideHalfDayRow:
                                                            //             true);
                                                            AdminTermsPopupWidget.showSessionTermsDialog(
                                                                positionsDetails,
                                                                eventId ?? "",
                                                                positionsDetails
                                                                    .estimateAppliedRate,
                                                                terms: eventData
                                                                    .terms,
                                                                hideHalfDayRow:
                                                                    true,
                                                                onValueChanged:
                                                                    () {
                                                              // Recalculate terms string
                                                              //  termsString =
                                                              //       GetTermsShortString().getShortTermsString(
                                                              //           positionsDetails,
                                                              //           eventTerms:
                                                              //               eventData
                                                              //                       .terms ??
                                                              //                   Terms(),
                                                              //           eventTimeZone:
                                                              //               eventData
                                                              //                       .eventTimeZone ??
                                                              //                   "UTC");

                                                              // Trigger UI rebuild
                                                              setState(() {
                                                                // This will cause the widget to rebuild with the new terms string
                                                              });

                                                              // Also refresh the observable list to ensure the UI updates
                                                              estimateController
                                                                  .sessionPositions
                                                                  .refresh();
                                                            });
                                                          },
                                                          child: CustomText(
                                                            text: termsString,
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 10,
                                                            underline: true,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  if (isFromEventTab == false &&
                                                      isFromEstimateTab == true)
                                                    SizedBox(
                                                      height: 1.0.h,
                                                    ),
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    children: [
                                                      // SizedBox(
                                                      //   width: 7.w,
                                                      // ),
                                                      Flexible(
                                                        child: Row(
                                                          children: [
                                                            const CustomText(
                                                              text: "Breaks: ",
                                                              textColor:
                                                                  whiteColor,
                                                              textSize: 10,
                                                            ),
                                                            Flexible(
                                                              child: Column(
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
                                                                          "1 Hour Break",
                                                                      textColor:
                                                                          whiteColor,
                                                                      textSize:
                                                                          9,
                                                                    )
                                                                  else
                                                                    CustomText(
                                                                      text:
                                                                          "${CustomWidgets.utcToTimezone(positionsDetails.firstBreak ?? "", eventData.eventTimeZone ?? "UTC")} - ${CustomWidgets.utcToTimezone(positionsDetails.afterFirstBreakIn ?? "", eventData.eventTimeZone ?? "UTC")}",
                                                                      textColor:
                                                                          whiteColor,
                                                                      textSize:
                                                                          9,
                                                                    ),
                                                                  // CustomText(
                                                                  //   text:
                                                                  //       "${CustomWidgets.utcToTimezone(positionsDetails.secondBreak ?? "", eventData.eventTimeZone ?? "UTC")} - ${CustomWidgets.utcToTimezone(positionsDetails.afterSecondBreakIn ?? "", eventData.eventTimeZone ?? "UTC")}" ??
                                                                  //           "",
                                                                  //   textColor: whiteColor,
                                                                  //   textSize: 9,
                                                                  // ),
                                                                ],
                                                              ),
                                                            )
                                                          ],
                                                        ),
                                                      ),
                                                      if (isFromEstimateTab ==
                                                              true &&
                                                          isFromEventTab ==
                                                              false)
                                                        Expanded(
                                                          child: Row(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .end,
                                                            children: [
                                                              InkWell(
                                                                onTap: () {
                                                                  // _showEditDialog(sessionData,sessionData.sessionStart, sessionData.sessionEnd);
                                                                  _showUpdatePositionDialog(
                                                                      positionsDetails,
                                                                      index,
                                                                      sessionData);
                                                                },
                                                                child: Image(
                                                                  image: const AssetImage(
                                                                      "assets/images/ic_edit_admin.png"),
                                                                  height: 3.h,
                                                                ),
                                                              ),
                                                              SizedBox(
                                                                width: 2.w,
                                                              ),
                                                              InkWell(
                                                                onTap: () {
                                                                  _showDeletePositionDialog(
                                                                      positionsDetails,
                                                                      index,
                                                                      sessionData);
                                                                },
                                                                child: Image(
                                                                  image: const AssetImage(
                                                                      "assets/images/ic_delete_admin.png"),
                                                                  height: 3.h,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                    ],
                                                  ),
                                                  Visibility(
                                                    visible: isFromEventTab ==
                                                                false &&
                                                            isFromEstimateTab ==
                                                                true
                                                        ? positionExpandStates[
                                                                positionsDetails
                                                                    .sId] ??
                                                            false
                                                        : true,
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
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .spaceBetween,
                                                                children: [
                                                                  Row(
                                                                    children: [
                                                                      const CustomText(
                                                                        text:
                                                                            "Attire: ",
                                                                        textColor:
                                                                            pinkColor,
                                                                        textSize:
                                                                            10,
                                                                        fontWeight:
                                                                            FontWeight.w400,
                                                                      ),
                                                                      CustomText(
                                                                        text: positionsDetails.attire ??
                                                                            "",
                                                                        textColor:
                                                                            whiteColor,
                                                                        textSize:
                                                                            10,
                                                                        fontWeight:
                                                                            FontWeight.w400,
                                                                      ),
                                                                    ],
                                                                  ),
                                                                  if (isFromEstimateTab ==
                                                                          true &&
                                                                      isFromEventTab ==
                                                                          false)
                                                                    Row(
                                                                      children: [
                                                                        const CustomText(
                                                                          text:
                                                                              "Complexity: ",
                                                                          textColor:
                                                                              pinkColor,
                                                                          textSize:
                                                                              10,
                                                                          fontWeight:
                                                                              FontWeight.w400,
                                                                        ),
                                                                        CustomText(
                                                                          text: positionsDetails.complexity ??
                                                                              "",
                                                                          textColor:
                                                                              whiteColor,
                                                                          textSize:
                                                                              10,
                                                                          fontWeight:
                                                                              FontWeight.w400,
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  if (isFromEstimateTab ==
                                                                          true &&
                                                                      isFromEventTab ==
                                                                          false)
                                                                    Row(
                                                                      children: [
                                                                        const CustomText(
                                                                          text:
                                                                              "Meal Option: ",
                                                                          textColor:
                                                                              pinkColor,
                                                                          textSize:
                                                                              10,
                                                                          fontWeight:
                                                                              FontWeight.w400,
                                                                        ),
                                                                        CustomText(
                                                                          text:
                                                                              info,
                                                                          textColor:
                                                                              whiteColor,
                                                                          textSize:
                                                                              10,
                                                                          fontWeight:
                                                                              FontWeight.w400,
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  //positionsDetails.selectOption
                                                                ],
                                                              ),
                                                            ),
                                                            if (isFromEstimateTab ==
                                                                    false &&
                                                                isFromEventTab ==
                                                                    true)
                                                              Expanded(
                                                                child: Row(
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .end,
                                                                  children: [
                                                                    InkWell(
                                                                      onTap:
                                                                          () {
                                                                        // _showEditDialog(sessionData,sessionData.sessionStart, sessionData.sessionEnd);
                                                                        _showUpdatePositionDialog(
                                                                            positionsDetails,
                                                                            index,
                                                                            sessionData);
                                                                      },
                                                                      child:
                                                                          Image(
                                                                        image: const AssetImage(
                                                                            "assets/images/ic_edit_admin.png"),
                                                                        height:
                                                                            3.h,
                                                                      ),
                                                                    ),
                                                                    SizedBox(
                                                                      width:
                                                                          2.w,
                                                                    ),
                                                                    InkWell(
                                                                      onTap:
                                                                          () {
                                                                        _showDeletePositionDialog(
                                                                            positionsDetails,
                                                                            index,
                                                                            sessionData);
                                                                      },
                                                                      child:
                                                                          Image(
                                                                        image: const AssetImage(
                                                                            "assets/images/ic_delete_admin.png"),
                                                                        height:
                                                                            3.h,
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                          ],
                                                        ),
                                                        if (isFromEventTab ==
                                                                false &&
                                                            isFromEstimateTab ==
                                                                true)
                                                          Divider(
                                                            color: pinkColor,
                                                            height: 2.h,
                                                          ),
                                                        if (isFromEventTab ==
                                                                false &&
                                                            isFromEstimateTab ==
                                                                true)
                                                          Row(
                                                            children: [
                                                              Expanded(
                                                                child: Row(
                                                                  children: [
                                                                    const CustomText(
                                                                      text:
                                                                          "Contractor Rate: ",
                                                                      textColor:
                                                                          pinkColor,
                                                                      textSize:
                                                                          10,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                    ),
                                                                    CustomText(
                                                                      text:
                                                                          "\$${positionsDetails?.contractorRate?.toStringAsFixed(2)}" ??
                                                                              "",
                                                                      textColor: contractorRateHighlight(
                                                                              positionsDetails.isContractorDefaultRate ?? false,
                                                                              positionsDetails.isContractorRateChanged ?? false) ??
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
                                                              Expanded(
                                                                child: Row(
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .end,
                                                                  children: [
                                                                    const CustomText(
                                                                      text:
                                                                          "Client rate: ",
                                                                      textColor:
                                                                          pinkColor,
                                                                      textSize:
                                                                          10,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                    ),
                                                                    CustomText(
                                                                      text:
                                                                          "\$${positionsDetails.defaultRate?.toStringAsFixed(2)}",
                                                                      textColor: clientRateHighlight(
                                                                              positionsDetails.isClientDefaultRate ?? false,
                                                                              positionsDetails.isClientRateChanged ?? false) ??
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
                                                            ],
                                                          ),
                                                        if (isFromEventTab ==
                                                                false &&
                                                            isFromEstimateTab ==
                                                                true)
                                                          Divider(
                                                            color: pinkColor,
                                                            height: 2.h,
                                                          ),
                                                        if (isFromEventTab ==
                                                                false &&
                                                            isFromEstimateTab ==
                                                                true)
                                                          Row(
                                                            children: [
                                                              Expanded(
                                                                flex: 5,
                                                                child: Column(
                                                                  crossAxisAlignment:
                                                                      CrossAxisAlignment
                                                                          .start,
                                                                  children: [
                                                                    CustomText(
                                                                      text:
                                                                          "Applied Rate: ",
                                                                      textColor:
                                                                          pinkColor,
                                                                      textSize:
                                                                          10,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                    ),
                                                                    SizedBox(
                                                                        height:
                                                                            1.h),
                                                                    if (!estimateController
                                                                        .showOTDTSeparately
                                                                        .value)
                                                                      CustomTextField(
                                                                        textColor:
                                                                            clientRateHighlight(positionsDetails.isClientDefaultRate ?? false, positionsDetails.isClientRateChanged ?? false) ??
                                                                                whiteColor,
                                                                        maxLines:
                                                                            1,
                                                                        controller:
                                                                            appliedRateControllers[originalIndex],
                                                                        focusNode:
                                                                            appliedRateFocusNode[originalIndex],
                                                                        // inputFormatters: [
                                                                        //   FilteringTextInputFormatter
                                                                        //       .digitsOnly,
                                                                        // ],
                                                                        textInputAction:
                                                                            TextInputAction.done,
                                                                        height:
                                                                            4.h,
                                                                        hintText:
                                                                            "Rate ",
                                                                        borderColor:
                                                                            // isNewAdded
                                                                            //     ? greenColor
                                                                            //     : isEdited
                                                                            //         ? yelloShade
                                                                            //         :
                                                                            clientRateHighlight(positionsDetails.isClientDefaultRate ?? false, positionsDetails.isClientRateChanged ?? false) ??
                                                                                whiteColor,
                                                                        borderRadius:
                                                                            5,
                                                                        textInputType: const TextInputType
                                                                            .numberWithOptions(
                                                                            decimal:
                                                                                true,
                                                                            signed:
                                                                                true),
                                                                        onEditingComplete:
                                                                            () {
                                                                          String
                                                                              trimmedValue =
                                                                              (appliedRateControllers[index].text ?? "").trim();
                                                                          if (trimmedValue
                                                                              .isNotEmpty) {
                                                                            double
                                                                                effectiveAppliedRate =
                                                                                double.tryParse(trimmedValue) ?? 0.0;

                                                                            estimateController.updateAppliedRate(
                                                                              index,
                                                                              effectiveAppliedRate,
                                                                              id!,
                                                                            );

                                                                            estimateController.hitEstimatedAppliedRateApi(
                                                                                estimatedAppliedRate: effectiveAppliedRate,
                                                                                documentId: positionsDetails.sId ?? "",
                                                                                sessionId: id!);
                                                                          }
                                                                        },
                                                                        suffixIcons: (positionsDetails.isClientDefaultRate == true ||
                                                                                positionsDetails.isClientRateChanged == true)
                                                                            ? InkWell(
                                                                                onTap: () async {
                                                                                  String value = (appliedRateControllers[index].text ?? "").trim();
                                                                                  double effectiveAppliedRate = double.tryParse(value) ?? 0.0;
                                                                                  // final response = await estimateController.hitEstimatedAppliedRateApi(estimatedAppliedRate: effectiveAppliedRate, documentId: positionsDetails.sId ?? "", sessionId: id!, isAppliedRateUpdate: true);
                                                                                  final response = await estimateController.hitUpdateClientContractorRatesApi(data: {
                                                                                    "Ids": [
                                                                                      {
                                                                                        "Id": positionsDetails.sId,
                                                                                        "isClientDefaultRate": false,
                                                                                        "isContractorDefaultRate": false
                                                                                      }
                                                                                    ]
                                                                                  }, isAppliedRateUpdate: true);
                                                                                  if (response == true) {
                                                                                    setState(() {
                                                                                      positionsDetailsList[index].isClientRateChanged = false;
                                                                                      positionsDetailsList[index].isClientDefaultRate = false;
                                                                                      positionsDetailsList[index].isContractorRateChanged = false;
                                                                                      positionsDetailsList[index].isContractorDefaultRate = false;

                                                                                      // Also update in the controller's observable list
                                                                                      var sessionPositions = estimateController.sessionPositions[id];
                                                                                      if (sessionPositions != null) {
                                                                                        var positionInController = sessionPositions.firstWhere(
                                                                                          (p) => p.sId == positionsDetails.sId,
                                                                                          orElse: () => positionsDetails,
                                                                                        );
                                                                                        positionInController.isClientRateChanged = false;
                                                                                        positionInController.isClientDefaultRate = false;
                                                                                        positionInController.isContractorRateChanged = false;
                                                                                        positionInController.isContractorDefaultRate = false;
                                                                                      }

                                                                                      // Refresh the observable list to trigger UI update
                                                                                      estimateController.sessionPositions.refresh();
                                                                                      // positionsDetails.isClientRateChanged = false;
                                                                                    });
                                                                                  }
                                                                                },
                                                                                onLongPress: () {
                                                                                  showDialog(
                                                                                    context: context,
                                                                                    builder: (context) => Dialog(
                                                                                      shape: RoundedRectangleBorder(
                                                                                        borderRadius: BorderRadius.circular(10),
                                                                                        side: const BorderSide(color: pinkColor),
                                                                                      ),
                                                                                      child: Container(
                                                                                        padding: const EdgeInsets.all(16),
                                                                                        decoration: BoxDecoration(
                                                                                          color: appColor,
                                                                                          borderRadius: BorderRadius.circular(10),
                                                                                        ),
                                                                                        child: Column(
                                                                                          mainAxisSize: MainAxisSize.min,
                                                                                          children: [
                                                                                            const Icon(
                                                                                              Icons.info_outline,
                                                                                              color: pinkColor,
                                                                                              size: 40,
                                                                                            ),
                                                                                            const SizedBox(height: 12),
                                                                                            const CustomText(
                                                                                              text: "This cell is highlighted because there is a difference between the client's default rate and the currently applied rate in this list.\n\nTo remove the highlight, you can click the check icon to save the current rate, or edit the cell value.",
                                                                                              textColor: whiteColor,
                                                                                              textSize: 12,
                                                                                              textAlign: TextAlign.center,
                                                                                            ),
                                                                                            const SizedBox(height: 20),
                                                                                            CustomButton(
                                                                                              onTap: () => Get.back(),
                                                                                              color: pinkColor,
                                                                                              title: "Got It",
                                                                                            ),
                                                                                          ],
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  );
                                                                                },
                                                                                child: Obx(
                                                                                  () => Padding(
                                                                                    padding: const EdgeInsets.only(right: 6),
                                                                                    child: estimateController.isAppliedRateLoading.value
                                                                                        ? Center(
                                                                                            child: CircularProgressIndicator(
                                                                                            color: pinkColor,
                                                                                            strokeWidth: 2,
                                                                                            constraints: BoxConstraints(
                                                                                              maxHeight: 20,
                                                                                              maxWidth: 20,
                                                                                              minHeight: 20,
                                                                                              minWidth: 20,
                                                                                            ),
                                                                                          ))
                                                                                        : Icon(Icons.check_circle_outline_outlined, color: clientRateHighlight(positionsDetails.isClientDefaultRate ?? false, positionsDetails.isClientRateChanged ?? false) ?? whiteColor),
                                                                                  ),
                                                                                ),
                                                                              )
                                                                            : null,
                                                                      )
                                                                    else
                                                                      CustomTextField(
                                                                        textColor:
                                                                            //  isNewAdded
                                                                            //     ? greenColor
                                                                            //     : isEdited
                                                                            //         ? yelloShade
                                                                            //         :
                                                                            whiteColor,
                                                                        controller:
                                                                            appliedRateControllers[index],
                                                                        focusNode:
                                                                            appliedRateFocusNode[index],
                                                                        // inputFormatters: [
                                                                        //   FilteringTextInputFormatter
                                                                        //       .digitsOnly,
                                                                        // ],
                                                                        textInputAction:
                                                                            TextInputAction.done,
                                                                        height:
                                                                            4.h,
                                                                        hintText:
                                                                            "Rate ",
                                                                        borderColor:
                                                                            // isNewAdded
                                                                            //     ? greenColor
                                                                            //     : isEdited
                                                                            //         ? yelloShade
                                                                            //         :
                                                                            whiteColor,
                                                                        borderRadius:
                                                                            5,
                                                                        textInputType: const TextInputType
                                                                            .numberWithOptions(
                                                                            decimal:
                                                                                true,
                                                                            signed:
                                                                                true),
                                                                        onEditingComplete:
                                                                            () {
                                                                          String
                                                                              trimmedValue =
                                                                              (appliedRateControllers[index].text ?? "").trim();
                                                                          if (trimmedValue
                                                                              .isNotEmpty) {
                                                                            double
                                                                                effectiveAppliedRate =
                                                                                double.tryParse(trimmedValue) ?? 0.0;

                                                                            estimateController.updateAppliedRate(
                                                                              index,
                                                                              effectiveAppliedRate,
                                                                              id!,
                                                                            );

                                                                            estimateController.hitEstimatedAppliedRateApi(
                                                                                estimatedAppliedRate: effectiveAppliedRate,
                                                                                documentId: positionsDetails.sId ?? "",
                                                                                sessionId: id!);
                                                                          }
                                                                        },
                                                                      )
                                                                  ],
                                                                ),
                                                              ),
                                                              SizedBox(
                                                                  width: 4.w),
                                                              // Applied Contractor Rate field
                                                              Expanded(
                                                                flex: 5,
                                                                child: Column(
                                                                  crossAxisAlignment:
                                                                      CrossAxisAlignment
                                                                          .start,
                                                                  children: [
                                                                    CustomText(
                                                                      text:
                                                                          "Applied Contractor Rate: ",
                                                                      textColor:
                                                                          pinkColor,
                                                                      textSize:
                                                                          10,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                    ),
                                                                    SizedBox(
                                                                        height:
                                                                            1.h),
                                                                    CustomTextField(
                                                                      textColor:
                                                                          //  isNewAdded
                                                                          //     ? greenColor
                                                                          //     : isEdited
                                                                          //         ? yelloShade
                                                                          //         :
                                                                          contractorRateHighlight(positionsDetails.isContractorDefaultRate ?? false, positionsDetails.isContractorRateChanged ?? false) ??
                                                                              whiteColor,
                                                                      controller:
                                                                          appliedContractorRateControllers[
                                                                              originalIndex],
                                                                      focusNode:
                                                                          appliedContractorRateFocusNode[
                                                                              originalIndex],
                                                                      // inputFormatters: [
                                                                      //   FilteringTextInputFormatter
                                                                      //       .digitsOnly,
                                                                      // ],
                                                                      textInputAction:
                                                                          TextInputAction
                                                                              .done,
                                                                      height:
                                                                          4.h,
                                                                      hintText:
                                                                          "Rate ",
                                                                      maxLines:
                                                                          1,
                                                                      borderColor:
                                                                          // isNewAdded
                                                                          //     ? greenColor
                                                                          //     : isEdited
                                                                          //         ? yelloShade
                                                                          //         :
                                                                          contractorRateHighlight(positionsDetails.isContractorDefaultRate ?? false, positionsDetails.isContractorRateChanged ?? false) ??
                                                                              whiteColor,
                                                                      borderRadius:
                                                                          5,
                                                                      textInputType: const TextInputType
                                                                          .numberWithOptions(
                                                                          decimal:
                                                                              true,
                                                                          signed:
                                                                              true),
                                                                      onEditingComplete:
                                                                          () {
                                                                        final contractorController =
                                                                            appliedContractorRateControllers[index];

                                                                        if (contractorController !=
                                                                            null) {
                                                                          String
                                                                              trimmedValue =
                                                                              (contractorController.text ?? "").trim();
                                                                          if (trimmedValue
                                                                              .isNotEmpty) {
                                                                            double
                                                                                effectiveAppliedContractorRate =
                                                                                double.tryParse(trimmedValue) ?? 0.0;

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
                                                                              final timeDiffData = Calculator.calculateTimeDiffNew(positionsDetails.timeIn!, positionsDetails.timeOut!, positionsDetails.selectOption ?? "", isHalfday: positionsDetails.isHalfdayHours?.value ?? false, terms: terms);
                                                                              timeDiff = timeDiffData['timeDiff'] ?? 0;
                                                                            } else if (positionsDetails.numberOfHours != null) {
                                                                              timeDiff = positionsDetails.numberOfHours!.toDouble();
                                                                            }

                                                                            // Check the three conditions (ANY of these being true means CA rate = applied contractor rate)
                                                                            bool
                                                                                condition1ContractorHourlyRate =
                                                                                positionTerms?.contractorHourlyRate ?? false;
                                                                            bool
                                                                                condition2ContractorHalfDay =
                                                                                positionTerms?.contractorHalfDayInc ?? false;
                                                                            bool
                                                                                condition3TimeDiffLessThanOrEqual5 =
                                                                                timeDiff <= 5;

                                                                            if (condition3TimeDiffLessThanOrEqual5) {
                                                                              // For <= 5 hours case
                                                                              if (isFullDay && !condition1ContractorHourlyRate && !condition2ContractorHalfDay) {
                                                                                // Default full day is true and hourly/half-day are disabled
                                                                                calculatedCARate = (effectiveAppliedContractorRate * 10) / 11; // California rate
                                                                              } else {
                                                                                // Others: contractor rate == California rate
                                                                                calculatedCARate = effectiveAppliedContractorRate;
                                                                              }
                                                                            } else {
                                                                              // For > 5 hours case
                                                                              if (condition1ContractorHourlyRate || condition2ContractorHalfDay || condition3TimeDiffLessThanOrEqual5) {
                                                                                calculatedCARate = effectiveAppliedContractorRate;
                                                                              } else {
                                                                                calculatedCARate = (effectiveAppliedContractorRate * 10) / 11;
                                                                              }
                                                                            }

                                                                            // Update position's rates locally
                                                                            positionsDetails.updatedContractorRate =
                                                                                effectiveAppliedContractorRate;
                                                                            positionsDetails.californiaContractorRate =
                                                                                double.parse(calculatedCARate.toStringAsFixed(2));

                                                                            estimateController.updateAppliedContractorRate(
                                                                              index,
                                                                              effectiveAppliedContractorRate,
                                                                              id!,
                                                                            );

                                                                            estimateController.hitEstimatedAppliedContractorRateApi(
                                                                              updatedContractorRate: effectiveAppliedContractorRate,
                                                                              documentId: positionsDetails.sId ?? "",
                                                                              sessionId: id!,
                                                                              californiaContractorRate: calculatedCARate,
                                                                            );

                                                                            FocusScope.of(context).unfocus();
                                                                          }
                                                                        }
                                                                      },
                                                                      suffixIcons: (positionsDetails.isContractorDefaultRate == true ||
                                                                              positionsDetails.isContractorRateChanged == true)
                                                                          ? InkWell(
                                                                              onTap: () async {
                                                                                final contractorController = appliedContractorRateControllers[index];
                                                                                String value = contractorController.text;
                                                                                double effectiveAppliedRate = double.tryParse(value) ?? 0.0;
                                                                                // final response = await estimateController.hitEstimatedAppliedRateApi(estimatedAppliedRate: effectiveAppliedRate, documentId: positionsDetails.sId ?? "", sessionId: id!, isAppliedRateUpdate: true);
                                                                                final response = await estimateController.hitUpdateClientContractorRatesApi(data: {
                                                                                  "Ids": [
                                                                                    {
                                                                                      "Id": positionsDetails.sId,
                                                                                      "isClientDefaultRate": false,
                                                                                      "isContractorDefaultRate": false
                                                                                    }
                                                                                  ]
                                                                                }, isAppliedRateUpdate: true);
                                                                                if (response == true) {
                                                                                  setState(() {
                                                                                    positionsDetailsList[index].isContractorRateChanged = false;
                                                                                    positionsDetailsList[index].isContractorDefaultRate = false;
                                                                                    positionsDetailsList[index].isClientRateChanged = false;
                                                                                    positionsDetailsList[index].isClientDefaultRate = false;

                                                                                    // Also update in the controller's observable list
                                                                                    var sessionPositions = estimateController.sessionPositions[id];
                                                                                    if (sessionPositions != null) {
                                                                                      var positionInController = sessionPositions.firstWhere(
                                                                                        (p) => p.sId == positionsDetails.sId,
                                                                                        orElse: () => positionsDetails,
                                                                                      );
                                                                                      positionInController.isContractorRateChanged = false;
                                                                                      positionInController.isContractorDefaultRate = false;
                                                                                      positionInController.isClientRateChanged = false;
                                                                                      positionInController.isClientDefaultRate = false;
                                                                                    }

                                                                                    // Refresh the observable list to trigger UI update
                                                                                    estimateController.sessionPositions.refresh();
                                                                                    // positionsDetails.isClientRateChanged = false;
                                                                                  });
                                                                                }
                                                                              },
                                                                              // onLongPress:
                                                                              //     () {
                                                                              //   showDialog(
                                                                              //     context:
                                                                              //         context,
                                                                              //     builder: (context) =>
                                                                              //         Dialog(
                                                                              //       shape: RoundedRectangleBorder(
                                                                              //         borderRadius: BorderRadius.circular(10),
                                                                              //         side: const BorderSide(color: pinkColor),
                                                                              //       ),
                                                                              //       child: Container(
                                                                              //         padding: const EdgeInsets.all(16),
                                                                              //         decoration: BoxDecoration(
                                                                              //           color: appColor,
                                                                              //           borderRadius: BorderRadius.circular(10),
                                                                              //         ),
                                                                              //         child: Column(
                                                                              //           mainAxisSize: MainAxisSize.min,
                                                                              //           children: [
                                                                              //             const Icon(
                                                                              //               Icons.info_outline,
                                                                              //               color: pinkColor,
                                                                              //               size: 40,
                                                                              //             ),
                                                                              //             const SizedBox(height: 12),
                                                                              //             const CustomText(
                                                                              //               text: "This cell is highlighted because there is a difference between the client's default rate and the currently applied rate in this list.\n\nTo remove the highlight, you can click the check icon to save the current rate, or edit the cell value.",
                                                                              //               textColor: whiteColor,
                                                                              //               textSize: 12,
                                                                              //               textAlign: TextAlign.center,
                                                                              //             ),
                                                                              //             const SizedBox(height: 20),
                                                                              //             CustomButton(
                                                                              //               onTap: () => Get.back(),
                                                                              //               color: pinkColor,
                                                                              //               title: "Got It",
                                                                              //             ),
                                                                              //           ],
                                                                              //         ),
                                                                              //       ),
                                                                              //     ),
                                                                              //   );
                                                                              // },
                                                                              child: Obx(
                                                                                () => Padding(
                                                                                  padding: const EdgeInsets.only(right: 6),
                                                                                  child: estimateController.isAppliedRateLoading.value
                                                                                      ? Center(
                                                                                          child: CircularProgressIndicator(
                                                                                          color: pinkColor,
                                                                                          strokeWidth: 2,
                                                                                          constraints: BoxConstraints(
                                                                                            maxHeight: 20,
                                                                                            maxWidth: 20,
                                                                                            minHeight: 20,
                                                                                            minWidth: 20,
                                                                                          ),
                                                                                        ))
                                                                                      : Icon(Icons.check_circle_outline_outlined, color: contractorRateHighlight(positionsDetails.isContractorDefaultRate ?? false, positionsDetails.isContractorRateChanged ?? false)),
                                                                                ),
                                                                              ),
                                                                            )
                                                                          : null,
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        if (isFromEventTab ==
                                                                false &&
                                                            isFromEstimateTab ==
                                                                true)
                                                          if (positionsDetails
                                                                      .californiaContractorRate !=
                                                                  null &&
                                                              (estimateController
                                                                  .isSOWPOPerCAState
                                                                  .value))
                                                            Divider(
                                                              color: pinkColor,
                                                              height: 2.h,
                                                            ),
                                                        if (isFromEventTab ==
                                                                false &&
                                                            isFromEstimateTab ==
                                                                true)
                                                          if (positionsDetails
                                                                      .californiaContractorRate !=
                                                                  null &&
                                                              (estimateController
                                                                  .isSOWPOPerCAState
                                                                  .value))
                                                            SizedBox(
                                                                height: 1.h),
                                                        // CA Rate field - show when needed
                                                        if (isFromEventTab ==
                                                                false &&
                                                            isFromEstimateTab ==
                                                                true)
                                                          if (positionsDetails
                                                                      .californiaContractorRate !=
                                                                  null &&
                                                              (estimateController
                                                                  .isSOWPOPerCAState
                                                                  .value))
                                                            Row(
                                                              children: [
                                                                const CustomText(
                                                                  text:
                                                                      "CA Rate: ",
                                                                  textColor:
                                                                      pinkColor,
                                                                  textSize: 10,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w400,
                                                                ),
                                                                CustomText(
                                                                  textColor:
                                                                      // isNewAdded
                                                                      //     ? greenColor
                                                                      //     : isEdited
                                                                      //         ? yelloShade
                                                                      //         :
                                                                      whiteColor,
                                                                  text:
                                                                      "\$ ${positionsDetails.californiaContractorRate?.toStringAsFixed(2) ?? ""}",
                                                                  textSize: 10,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w400,
                                                                )
                                                              ],
                                                            ),
                                                        SizedBox(height: 1.h),
                                                        if (isFromEventTab ==
                                                                false &&
                                                            isFromEstimateTab ==
                                                                true)
                                                          Divider(
                                                            color: pinkColor,
                                                            height: 2.h,
                                                          ),
                                                        if (isFromEventTab ==
                                                                false &&
                                                            isFromEstimateTab ==
                                                                true)
                                                          Row(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .start,
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              // OT/DT or Estimate Display
                                                              Expanded(
                                                                flex: 1,
                                                                child: !estimateController
                                                                        .showOTDTSeparately
                                                                        .value
                                                                    ? Column(
                                                                        crossAxisAlignment:
                                                                            CrossAxisAlignment.start,
                                                                        mainAxisAlignment:
                                                                            MainAxisAlignment.start,
                                                                        children: [
                                                                          const CustomText(
                                                                            text:
                                                                                "Estimate:  ",
                                                                            textColor:
                                                                                pinkColor,
                                                                            textSize:
                                                                                10,
                                                                            fontWeight:
                                                                                FontWeight.w400,
                                                                          ),
                                                                          CustomText(
                                                                            text:
                                                                                "\$${totalEstimate.toStringAsFixed(2)}",
                                                                            textColor:
                                                                                //  isNewAdded
                                                                                //     ? greenColor
                                                                                //     : isEdited
                                                                                //         ? yelloShade
                                                                                //         :
                                                                                whiteColor,
                                                                            textSize:
                                                                                10,
                                                                            fontWeight:
                                                                                FontWeight.w400,
                                                                          ),
                                                                        ],
                                                                      )
                                                                    : Column(
                                                                        crossAxisAlignment:
                                                                            CrossAxisAlignment.start,
                                                                        mainAxisAlignment:
                                                                            MainAxisAlignment.start,
                                                                        children: [
                                                                          const CustomText(
                                                                            text:
                                                                                "OT/DT : ",
                                                                            textColor:
                                                                                pinkColor,
                                                                            textSize:
                                                                                10,
                                                                            fontWeight:
                                                                                FontWeight.w400,
                                                                          ),
                                                                          CustomText(
                                                                            text:
                                                                                "\$${(overtimeEstimate + doubleTimeEstimate).toStringAsFixed(2)}",
                                                                            textColor:
                                                                                greenColor,
                                                                            textSize:
                                                                                9.5,
                                                                            fontWeight:
                                                                                FontWeight.w400,
                                                                          ),
                                                                        ],
                                                                      ),
                                                              ),

                                                              // Half Day Toggle Section
                                                              Row(
                                                                children: [
                                                                  const CustomText(
                                                                    text:
                                                                        "Half Day: ",
                                                                    textColor:
                                                                        pinkColor,
                                                                    textSize:
                                                                        10,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w400,
                                                                  ),
                                                                  Transform
                                                                      .scale(
                                                                    scale: 0.8,
                                                                    child: Obx(
                                                                      () => halfDayLoadingStates[positionsDetails.sId] ??
                                                                              false
                                                                          ? const SizedBox(
                                                                              width: 20,
                                                                              height: 20,
                                                                              child: Center(
                                                                                child: CircularProgressIndicator(
                                                                                  strokeWidth: 2,
                                                                                  valueColor: AlwaysStoppedAnimation<Color>(whiteColor),
                                                                                ),
                                                                              ),
                                                                            )
                                                                          : Switch(
                                                                              value: positionsDetails.isHalfdayHours!.value,
                                                                              onChanged: (value) async {
                                                                                // Set loading state BEFORE any async operations
                                                                                final positionId = positionsDetails.sId ?? "";
                                                                                halfDayLoadingStates[positionId] = true;
                                                                                setState(() {}); // Force UI update to show loading

                                                                                try {
                                                                                  positionsDetails.isHalfdayHours!.value = value;

                                                                                  if (value) {
                                                                                    // When turning ON
                                                                                    positionsDetails.positionTerms ??= PositionTerms();
                                                                                    positionsDetails.positionTerms!.clientHalfDayInc = true;
                                                                                    positionsDetails.positionTerms!.contractorHalfDayInc = false;

                                                                                    showHalfDayForClient.value = true;
                                                                                    showHalfDayForContractor.value = false;

                                                                                    await _updatePositionTerms(
                                                                                      positionsDetails,
                                                                                      isClientHalfDay: true,
                                                                                      isContractorHalfDay: false,
                                                                                    );
                                                                                  } else {
                                                                                    // When turning OFF
                                                                                    positionsDetails.positionTerms ??= PositionTerms();
                                                                                    positionsDetails.positionTerms!.clientHalfDayInc = false;
                                                                                    positionsDetails.positionTerms!.contractorHalfDayInc = false;

                                                                                    showHalfDayForClient.value = false;
                                                                                    showHalfDayForContractor.value = false;

                                                                                    await _updatePositionTerms(
                                                                                      positionsDetails,
                                                                                      isClientHalfDay: false,
                                                                                      isContractorHalfDay: false,
                                                                                    );
                                                                                  }

                                                                                  await estimateController.handleHalfDayPriceIncrementUpdateSinglePosition(value, positionData: positionsDetails, positionId: positionsDetails.sId ?? "", sessionData: sessionData, eventTimeZone: eventData.eventTimeZone, eventId: eventData.sId);
                                                                                } catch (e) {
                                                                                  CustomWidgets.errorSnackBar(content: "Failed to update half day settings");
                                                                                } finally {
                                                                                  // Clear loading state AFTER all operations complete
                                                                                  halfDayLoadingStates[positionsDetails.sId ?? ""] = false;
                                                                                  setState(() {}); // Force UI update to hide loading
                                                                                }
                                                                              },
                                                                              activeColor: pinkColor,
                                                                              activeTrackColor: pinkColor.withOpacity(0.5),
                                                                              inactiveThumbColor: whiteColor,
                                                                              inactiveTrackColor: whiteColor.withOpacity(0.3),
                                                                            ),
                                                                    ),
                                                                  ),
                                                                  SizedBox(
                                                                      width: 0.5
                                                                          .w),
                                                                  // Info icon with popup
                                                                  Obx(() => positionsDetails
                                                                          .isHalfdayHours!
                                                                          .value
                                                                      ? (halfDayLoadingStates[positionsDetails.sId] ??
                                                                              false)
                                                                          ? const SizedBox
                                                                              .shrink() // Hide icon when loading
                                                                          : InkWell(
                                                                              onTapDown: (TapDownDetails details) {
                                                                                if (halfDayLoadingStates[positionsDetails.sId] ?? false) {
                                                                                  return;
                                                                                }
                                                                                // Initialize toggle states
                                                                                showHalfDayForClient.value = positionsDetails.positionTerms?.clientHalfDayInc ?? true;
                                                                                showHalfDayForContractor.value = positionsDetails.positionTerms?.contractorHalfDayInc ?? false;

                                                                                final RenderBox overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
                                                                                showMenu(
                                                                                  color: blackColor,
                                                                                  position: RelativeRect.fromRect(
                                                                                    details.globalPosition & const Size(40, 40),
                                                                                    Offset.zero & overlay.size,
                                                                                  ),
                                                                                  context: context,
                                                                                  shape: RoundedRectangleBorder(
                                                                                    borderRadius: BorderRadius.circular(8),
                                                                                    side: const BorderSide(color: pinkColor),
                                                                                  ),
                                                                                  items: [
                                                                                    PopupMenuItem(
                                                                                      enabled: false,
                                                                                      child: Container(
                                                                                        padding: const EdgeInsets.all(8),
                                                                                        child: Column(
                                                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                                                          mainAxisSize: MainAxisSize.min,
                                                                                          children: [
                                                                                            const CustomText(
                                                                                              text: "Half Day For:",
                                                                                              textColor: whiteColor,
                                                                                              textSize: 12,
                                                                                              fontWeight: FontWeight.w600,
                                                                                            ),
                                                                                            SizedBox(height: 1.h),
                                                                                            Row(
                                                                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                              children: [
                                                                                                const CustomText(
                                                                                                  text: "Client:",
                                                                                                  textColor: whiteColor,
                                                                                                  textSize: 11,
                                                                                                ),
                                                                                                SizedBox(width: 2.w),
                                                                                                StatefulBuilder(
                                                                                                  builder: (context, setState) => CustomSwitch(
                                                                                                    isActive: showHalfDayForClient.value,
                                                                                                    onChanged: (value) async {
                                                                                                      setState(() {
                                                                                                        showHalfDayForClient.value = value;
                                                                                                      });
                                                                                                      Navigator.pop(context);
                                                                                                      await _updatePositionTerms(
                                                                                                        positionsDetails,
                                                                                                        isClientHalfDay: value,
                                                                                                        isContractorHalfDay: showHalfDayForContractor.value,
                                                                                                      );
                                                                                                    },
                                                                                                  ),
                                                                                                ),
                                                                                              ],
                                                                                            ),
                                                                                            SizedBox(height: 0.5.h),
                                                                                            Row(
                                                                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                              children: [
                                                                                                const CustomText(
                                                                                                  text: "Contractor:",
                                                                                                  textColor: whiteColor,
                                                                                                  textSize: 11,
                                                                                                ),
                                                                                                SizedBox(width: 2.w),
                                                                                                StatefulBuilder(
                                                                                                  builder: (context, setState) => CustomSwitch(
                                                                                                    isActive: showHalfDayForContractor.value,
                                                                                                    onChanged: (value) async {
                                                                                                      setState(() {
                                                                                                        showHalfDayForContractor.value = value;
                                                                                                      });
                                                                                                      Navigator.pop(context);
                                                                                                      await _updatePositionTerms(
                                                                                                        positionsDetails,
                                                                                                        isClientHalfDay: showHalfDayForClient.value,
                                                                                                        isContractorHalfDay: value,
                                                                                                      );
                                                                                                    },
                                                                                                  ),
                                                                                                ),
                                                                                              ],
                                                                                            ),
                                                                                          ],
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  ],
                                                                                );
                                                                              },
                                                                              child: const Icon(
                                                                                Icons.info_outline,
                                                                                color: whiteColor,
                                                                                size: 20,
                                                                              ),
                                                                            )
                                                                      : const SizedBox
                                                                          .shrink()),
                                                                ],
                                                              ),
                                                            ],
                                                          ),
                                                        Divider(
                                                          color: pinkColor,
                                                          height: 2.h,
                                                        ),
                                                        if (estimateController
                                                            .showOTDTSeparately
                                                            .value)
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
                                                                        "\$${fullTimeEstimate.toStringAsFixed(2)}",
                                                                    textColor:
                                                                        greenColor,
                                                                    textSize:
                                                                        9.5,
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
                                                                    textSize:
                                                                        9.5,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w400,
                                                                  ),
                                                                ],
                                                              ),
                                                            ],
                                                          ),
                                                        if (estimateController
                                                            .showOTDTSeparately
                                                            .value)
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
                                                        SizedBox(
                                                          height: 1.h,
                                                        ),
                                                        if (isFromEventTab ==
                                                                true &&
                                                            isFromEstimateTab ==
                                                                false)
                                                          SizedBox(
                                                            height: 5.h,
                                                            child: Row(
                                                              children: [
                                                                Expanded(
                                                                  child:
                                                                      CustomButton(
                                                                    onTap: () {
                                                                      Get.toNamed(
                                                                          Routes
                                                                              .adminSendOppurtunityScreen,
                                                                          arguments: {
                                                                            'positionId':
                                                                                positionsDetails.sId,
                                                                            'sessionId':
                                                                                id,
                                                                            'sessionName':
                                                                                sessionData.sessionName,
                                                                            'eventId':
                                                                                eventId,
                                                                            'eventName':
                                                                                eventData.eventName,
                                                                            'eventTimeZone':
                                                                                eventData.eventTimeZone,
                                                                          });
                                                                    },
                                                                    color: const Color(
                                                                        0xffFF00FF),
                                                                    title:
                                                                        'Send Opportunity',
                                                                    textSize:
                                                                        10,
                                                                  ),
                                                                ),
                                                                SizedBox(
                                                                  width: 2.w,
                                                                ),
                                                                Expanded(
                                                                    child:
                                                                        CustomStrokeBtn(
                                                                  onTap: () {
                                                                    Get.toNamed(
                                                                        Routes
                                                                            .adminViewOppurtunityScreen,
                                                                        arguments: {
                                                                          'positionId':
                                                                              positionsDetails.sId,
                                                                          'sessionId':
                                                                              id,
                                                                          'eventData':
                                                                              eventData,
                                                                          'sessionData': Get.find<Estimatecontroller>()
                                                                              .newRequestDetailModel
                                                                              .value
                                                                              .sessionData
                                                                        });
                                                                  },
                                                                  title:
                                                                      'View Opportunity',
                                                                  textSize: 10,
                                                                ))
                                                              ],
                                                            ),
                                                          )
                                                      ],
                                                    ),
                                                  )
                                                ],
                                              ),
                                            ),
                                            SizedBox(height: 1.h),
                                            if (isFromEventTab == false &&
                                                isFromEstimateTab == true)
                                              Container(
                                                width: double.infinity,
                                                // height: 4.h,
                                                decoration: const BoxDecoration(
                                                  color: pinkColor,
                                                  borderRadius:
                                                      BorderRadius.only(
                                                    bottomLeft:
                                                        Radius.circular(5),
                                                    bottomRight:
                                                        Radius.circular(5),
                                                  ),
                                                ),
                                                child: InkWell(
                                                  onTap: () {
                                                    if (isFromEventTab ==
                                                            false &&
                                                        isFromEstimateTab ==
                                                            true) {
                                                      bool isExpanded =
                                                          positionExpandStates[
                                                                  positionsDetails
                                                                          .sId ??
                                                                      ""] ??
                                                              false;
                                                      positionExpandStates[
                                                          positionsDetails
                                                                  .sId ??
                                                              ""] = !isExpanded;
                                                      model.isExpand =
                                                          isExpanded;
                                                      estimateController
                                                          .sessionPositions
                                                          .refresh();
                                                    }
                                                  },
                                                  child: Center(
                                                    child: Icon(
                                                      (positionExpandStates[
                                                                  positionsDetails
                                                                      .sId] ??
                                                              false)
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
          if (isLoadingPositions.value ||
              isUpdatingPosition.value ||
              isDeletingPosition.value ||
              isAddingPosition.value ||
              isLoadingSessionData.value)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: Center(child: CustomWidgets.cupertino()),
            ),
        ],
      );
    });
  }

  //  void _addPositionDialog(startDate, endDates) {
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
  //     isFromEstimateTab: true,
  //     isFromApprovedTab: false,
  //   );
  // }

  // Position Logic
  RxBool isOverNightShift = false.obs;

  void _addPositionDialog(startDate, endDates) {
    showDialog(
      context: Get.context!,
      builder: (_) => Dialog(
          insetPadding: EdgeInsets.zero,
          backgroundColor: Colors.black,
          child: StatefulBuilder(builder: (context, setState) {
            return LayoutBuilder(builder: (context, constraints) {
              return GestureDetector(
                onTap: () {
                  FocusScope.of(context).unfocus();
                },
                child: Container(
                  width: double.infinity,
                  height: constraints.maxHeight *
                      0.8, // Adjust this factor as needed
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
                                  border:
                                      Border.all(width: 1, color: pinkColor),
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
                                                Obx(() =>
                                                    buildYourEventController
                                                            .isCalendarVisible
                                                            .value
                                                        ? SizedBox(
                                                            width:
                                                                double.infinity,
                                                            child: Wrap(
                                                              spacing: 2.0,
                                                              runSpacing: 8.0,
                                                              crossAxisAlignment:
                                                                  WrapCrossAlignment
                                                                      .start,
                                                              children: buildYourEventController
                                                                  .selectedDates
                                                                  .map((date) {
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
                                                                          BorderRadius.circular(
                                                                              15.5), // Rounded corners
                                                                      border:
                                                                          Border
                                                                              .all(
                                                                        color: Colors
                                                                            .white, // White border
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
                                                                            text:
                                                                                buildYourEventController.getFormattedDate(date),
                                                                            textColor:
                                                                                Colors.white, // White text
                                                                            textSize:
                                                                                9.5,
                                                                          ),
                                                                          const SizedBox(
                                                                              width: 8), // Space between text and icon
                                                                          GestureDetector(
                                                                            onTap:
                                                                                () {
                                                                              buildYourEventController.removeDate(date, sessionStart: startDate, sessionEnd: endDates);
                                                                              if (buildYourEventController.selectedDates.isEmpty) {
                                                                                quantityController.clear();
                                                                              }
                                                                              buildYourEventController.selectedDates.refresh();
                                                                              _fieldsList.removeWhere((field) => field['date'] == date);
                                                                            },
                                                                            child:
                                                                                Container(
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
                                                        shape: RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        5)),
                                                        visualDensity:
                                                            VisualDensity
                                                                .compact,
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
                                                                      (index,
                                                                          _) {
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
                                                                  FontWeight
                                                                      .w600,
                                                              textSize: 11,
                                                            ),
                                                          ),
                                                          hintText:
                                                              "Select Time",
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
                                                          hintText:
                                                              "Select Time",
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
                                                              .isTBDEnable(
                                                                  false);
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
                                                            TextInputType
                                                                .number,
                                                        hintText: "0",
                                                      ),
                                                    ),
                                                    SizedBox(
                                                      width: 3.w,
                                                    ),
                                                    Expanded(
                                                      child: Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .only(top: 12),
                                                        child: Row(
                                                          children: [
                                                            Transform.scale(
                                                              scale: 1.6,
                                                              alignment:
                                                                  Alignment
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
                                                              textAlign:
                                                                  TextAlign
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
                                    // height:
                                    //     _additionalEntriesList.length * 30.h,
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
                                      buildYourEventController
                                          .radioOption.value = 0;
                                      _fieldsList
                                          .asMap()
                                          .forEach((index, field) {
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
                                                  color:
                                                      buildYourEventController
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
                                      buildYourEventController
                                          .radioOption.value = 1;
                                      _fieldsList
                                          .asMap()
                                          .forEach((index, field) {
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
                                                  color:
                                                      buildYourEventController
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
                                      buildYourEventController
                                          .complexity.value = value ?? "";
                                      _fieldsList
                                          .asMap()
                                          .forEach((index, field) {
                                        field['complexity'] = value;
                                      });
                                    },
                                    heading: "Complexity",
                                    selectedValue: buildYourEventController
                                        .complexity.value,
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
                                          estimateController.isTBDEnable(false);
                                          estimateController
                                              .isPickTimeEnable(true);
                                          buildYourEventController
                                              .selectedPositions
                                              .clear();
                                          buildYourEventController
                                              .addAllDatesofSession(false);
                                          buildYourEventController
                                              .isTBDEnable(false);
                                          buildYourEventController
                                              .isPickTimeEnable(true);
                                          _clearFields();
                                          _clearAllDates();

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
            });
          })),
    ).then((e) {
      estimateController.isTBDEnable(false);
      estimateController.isPickTimeEnable(true);
      buildYourEventController.selectedPositions.clear();
      buildYourEventController.addAllDatesofSession(false);
      _clearFields();
      _clearAllDates();
      buildYourEventController.isTBDEnable(false);
      buildYourEventController.isPickTimeEnable(true);
    });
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
        "mealOption": buildYourEventController.radioOption.value,
        'isOvernight': RxBool(fieldData?['isOvernight']?.value ?? false),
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

//Manage In Depth Positions UI Method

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
/*old code(used in time picker)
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
          selectedTimeIn = pickedTime;
          bool isOverNightShift = _positionsList[index]["isOvernight"].value;
          validateTime(isOverNightShift);
          timeInControllers[index].text = _formatTimeOfDay(selectedTime);
          _positionsList[index]['timeIn'] = timeInControllers[index].text;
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
          _positionsList[index]['timeOut'] = timeEndControllers[index].text;
        }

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

  Future<void> _selectAdditionalDatePosition(
      BuildContext context, bool fromDate, int index, bool isFromManage) async {
    DateTime now = DateTime.now();
    // session start date
    DateTime sessionstart = DateTime.parse(startDate ?? "");
    // session end date
    DateTime sessionend = DateTime.parse(endDates ?? "");
    // DateTime initialDate = now.isBefore(sessionstart) ? sessionstart : now;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: sessionstart,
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

  DateTime selectedDatePosition = DateTime.now();

  Future<void> _selectDatePosition(BuildContext context, bool fromDate,
      startDate, endDates, int index, bool isFromManage) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: estimateController.parseDateTime(startDate.toString()),
        firstDate: estimateController.parseDateTime(startDate.toString()),
        lastDate: estimateController.parseDateTime(endDates.toString()));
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

  hitAddPositionApi(dynamic fields,
      {String? startDate,
      String? endDate,
      List<dynamic>? additionalEntries}) async {
    // if ((buildYourEventController.positionData.value.sId ?? "").isEmpty) {
    //   CustomWidgets.errorSnackBar(content: "Please select position");
    //   return;
    // }
    // if (positionStartDateController.text.trim().isEmpty) {
    //   CustomWidgets.errorSnackBar(content: "Please select start date");
    //   return;
    // }
    // if (timeInController.text.trim().isEmpty) {
    //   CustomWidgets.errorSnackBar(content: "Please select time in");
    //   return;
    // }
    // if (timeEndController.text.trim().isEmpty) {
    //   CustomWidgets.errorSnackBar(content: "Please select time end");
    //   return;
    // }
    // if (quantityController.text.trim().isEmpty) {
    //   CustomWidgets.errorSnackBar(content: "Please enter quantity");
    //   return;
    // }
    // if (additionalCommentController.text.trim().isEmpty) {
    //   CustomWidgets.errorSnackBar(content: "Please enter additional comment");
    //   return;
    // }
    String eventTimezone = estimateController
            .newRequestDetailModel.value.eventData?.eventTimeZone ??
        "UTC";
    // String startDate = "";
    // if (positionStartDateController.text.trim().isNotEmpty) {
    //   startDate = DateFormat('yyyy-MM-dd').format(DateFormat('E MM/dd/yyyy')
    //       .parse(positionStartDateController.text.trim()));
    // }

    // String timeIn = "";
    // String timeOut = "";
    // if (timeInController.text.trim().isNotEmpty &&
    //     timeEndController.text.trim().isNotEmpty) {
    //   if (submittedEventsController.isTBDEnable.value == true) {
    //     // Handle TBD case
    //   } else {
    //     timeIn = CustomWidgets.convertToUtc(timeInController.text.trim(),
    //         DateTime.parse(startDate), eventTimezone);
    //     timeOut = CustomWidgets.convertToUtc(timeEndController.text.trim(),
    //         DateTime.parse(startDate), eventTimezone);
    //   }
    // }

    // String timeOut = CustomWidgets.combineDateAndTime(
    //     startDate, timeEndController.text.toString());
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
          /* old code
      // if (positionStartDateController.text.trim().isEmpty &&
      //     sessionDates.isEmpty) {
      //   CustomWidgets.errorSnackBar(content: "Please select start date");
      //   return;
      // }

      // List<String> datesToProcess = sessionDates.isNotEmpty
      //     ? sessionDates
      //     : [
      //         DateFormat('yyyy-MM-dd').format(DateFormat('E MM/dd/yyyy')
      //             .parse(positionStartDateController.text.trim()))
      //       ];

      // for (String startDate in datesToProcess) {
      //   String timeIn = "";
      //   String timeOut = "";

      //   if (submittedEventsController.isTBDEnable.value == false) {
      //     if (timeInController.text.trim().isEmpty) {
      //       CustomWidgets.errorSnackBar(content: "Please select time in");
      //       return;
      //     }
      //     if (timeEndController.text.trim().isEmpty) {
      //       CustomWidgets.errorSnackBar(content: "Please select time end");
      //       return;
      //     }
      //   } else {
      //     if (numberOfHoursController.text.trim().isEmpty) {
      //       CustomWidgets.errorSnackBar(
      //           content: "Please enter number of hours");
      //       return;
      //     }
      //   }

      //   timeIn = CustomWidgets.convertToUtc(timeInController.text.trim(),
      //       DateTime.parse(startDate), eventTimezone ?? "");

      //   timeOut = CustomWidgets.convertToUtc(timeEndController.text.trim(),
      //       DateTime.parse(startDate), eventTimezone ?? "");

      //   if (quantityController.text.trim().isEmpty) {
      //     CustomWidgets.errorSnackBar(content: "Please enter quantity");
      //     return;
      //   }

      //   positions.add({
      //     "positionId": pos.sId ?? "",
      //     "positionName": pos.positionName ?? "",
      //     "startDate": startDate,
      //     "numberOfHours": submittedEventsController.isTBDEnable.value == true
      //         ? numberOfHoursController.text.trim()
      //         : null,
      //     "timeIn": submittedEventsController.isTBDEnable.value == true
      //         ? "TBD"
      //         : timeIn,
      //     "timeOut": submittedEventsController.isTBDEnable.value == true
      //         ? "TBD"
      //         : timeOut,
      //     "quantity": int.parse(quantityController.text.trim()),
      //     "complexity": buildYourEventController.complexity.value.toLowerCase(),
      //     "selectOption": buildYourEventController.radioOption.value == -1
      //         ? null
      //         : buildYourEventController.radioOption.value == 0
      //             ? "meal provided"
      //             : "1 hour walk away",
      //     "additionalComments": additionalCommentController.text.trim(),
      //     "attire": buildYourEventController.attire.value,
      //     "overNightShift": isOverNightShift.value
      //   });
      // }
*/
          // if (submittedEventsController.isTBDEnable.value == false) {
          //   if (timeInController.text.trim().isEmpty) {
          //     CustomWidgets.errorSnackBar(content: "Please select time in");
          //     return;
          //   }
          //   if (timeEndController.text.trim().isEmpty) {
          //     CustomWidgets.errorSnackBar(content: "Please select time end");
          //     return;
          //   }
          // } else {
          //   if (numberOfHoursController.text.trim().isEmpty) {
          //     CustomWidgets.errorSnackBar(content: "Please enter number of hours");
          //     return;
          //   }
          // }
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
              "startDate": startDate,
              "isBackupPosition": pos.isBackupPosition ?? "",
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
    isAddingPosition.value = true;
    // submittedEventsController.eventId.value = eventId!;
    try {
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
            await DioClient()
                .put("${ApiUrls.addLog}/${estimateController.eventIds.value}", {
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
            estimateController.isTBDEnable(false);
            estimateController.isPickTimeEnable(true);
            buildYourEventController.addAllDatesofSession(false);

            Get.back();
            estimateController.hitGetSessionsApi(eventIds: eventId ?? "");
            estimateController.sessionPositions.refresh();
            estimateController.hitGetSessionPositions(id ?? '');
            estimateController.hitGetActionRequiredDetailApi(eventId ?? '');

            // submittedEventsController.newRequestPositionDetailsList.refresh();
          } else {
            CustomWidgets.errorSnackBar(content: response.message.toString());
            Get.back();
          }
        }
      });
    } catch (e) {
      CustomWidgets.errorSnackBar(content: e.toString());
    } finally {
      isAddingPosition.value = false; // Replace CustomWidgets.hideLoader()
    }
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
          "sessionId": id ?? "",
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

    var map = {
      "positions": positions,
    };

    // final prettyJson =
    //     const JsonEncoder.withIndent('  ').convert(map); // Pretty log

    // log("API Response:\n$prettyJson");
    isDeletingPosition.value = true;
    estimateController.eventIds.value = eventId!;
    try {
      await DioClient()
          .put("${ApiUrls.deleteMultiplePositions}?eventId=$eventId", map)
          .then((value) async {
        CustomWidgets.hideLoader();
        if (value != null) {
          var response = SingleResponse<PositionsInfoModel>.fromJson(
            value.data,
            (json) => PositionsInfoModel.fromJson(json),
          );
          if (response.success ?? false) {
            UserModel userModel = Get.find<Storage>().restoreUserData();
            await DioClient()
                .put("${ApiUrls.addLog}/${estimateController.eventIds.value}", {
              "actionById": userModel.id,
              "description": description,
              "positionIds": positionsId
            });

            // Get.back();
            CustomWidgets.successSnackBar(content: "Position Deleted");
            buildYourEventController.positionsSelection.clear();
            buildYourEventController.isAllPositionEnable(false);
            estimateController.hitGetSessionsApi(eventIds: eventId ?? "");
            estimateController.sessionPositions.refresh();

            CustomWidgets.hideLoader();
          } else {
            CustomWidgets.errorSnackBar(content: response.message.toString());
            CustomWidgets.hideLoader();
          }
        }
      });
    } catch (e) {
      CustomWidgets.errorSnackBar(content: e.toString());
    } finally {
      isDeletingPosition.value = false;
    }
  }

  hitAddPositionFromManagePositionApi(dynamic fileds) async {
    String eventTimeZone = estimateController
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

    isAddingPosition.value = true;
    try {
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
            buildYourEventController.radioOption.value = -1;
            buildYourEventController.radioOptionEdit.value = -1;
            buildYourEventController.positionData.value =
                Positions(positionName: "");

            CustomWidgets.successSnackBar(content: "Position Added");
            buildYourEventController.positionDataList.clear();
            buildYourEventController.attire.value = "";
            // for (Position positionData
            //     in (response.data?.session?.position ?? [])) {
            //   buildYourEventController.positionDataList
            //       .addAll(positionData.positionData ?? []);
            //   // Store data in GetStorage
            //   Get.find<Storage>().storePositionInfo(positionData);
            // }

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
            CustomWidgets.hideLoader();

            estimateController.hitGetSessionsApi(eventIds: eventId ?? "");
            estimateController.sessionPositions.refresh();
            estimateController.hitGetSessionPositions(id ?? '');
            estimateController.hitGetActionRequiredDetailApi(eventId ?? '');

            buildYourEventController.selectedPositions.clear();
            CustomWidgets.hideLoader();
            // estimateController.newRequestPositionDetailsList.refresh();
          } else {
            CustomWidgets.errorSnackBar(content: response.message.toString());
          }
        }
      });
    } catch (e) {
      CustomWidgets.errorSnackBar(content: e.toString());
    } finally {
      isAddingPosition.value = false;
    }
  }

  // void _showDialog() {
  //   showDialog(
  //     context: Get.context!,
  //     builder: (_) => AlertDialog(
  //       contentPadding: EdgeInsets.zero,
  //       insetPadding: EdgeInsets.zero,
  //       backgroundColor: Colors.black,
  //       content: Container(
  //         width: double.infinity,
  //         height: 24.h,
  //         margin: const EdgeInsets.all(15),
  //         decoration: BoxDecoration(
  //             color: blackColor,
  //             borderRadius: BorderRadius.circular(6),
  //             border: Border.all(color: pinkColor, width: 1)),
  //         padding: const EdgeInsets.all(15),
  //         child: Column(
  //           children: [
  //             CustomText(
  //               text: "Delete",
  //               textColor: whiteColor,
  //             ),
  //             SizedBox(
  //               height: 2.h,
  //             ),
  //             CustomText(
  //               text: "Are you sure you want to delete this position?",
  //               textColor: whiteColor,
  //               textAlign: TextAlign.center,
  //               textSize: 12,
  //             ),
  //             SizedBox(
  //               height: 2.5.h,
  //             ),
  //             Row(
  //               children: [
  //                 Expanded(
  //                     child: CustomButton(
  //                         onTap: () {}, color: redColor, title: "Delete")),
  //                 SizedBox(
  //                   width: 4.w,
  //                 ),
  //                 Expanded(
  //                     child: CustomStrokeBtn(onTap: () {}, title: "Cancel"))
  //               ],
  //             )
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }
  RxBool isEmailSentContClient = false.obs;

  void _showUpdatePositionDialog(dynamic model, int index, dynamic data) {
    positionStartDateEditController.text =
        CustomWidgets.formattedStringDateYy(model.startDate ?? "");
    // positionEndDateEditController.text = CustomWidgets.formattedStringDateYy(model.endDate ?? "");
    // timeInEditController.text =
    //     CustomWidgets.utcToTimezone(model.timeIn ?? "");
    // timeEndEditController.text =
    //     CustomWidgets.utcToTimezone(model.timeOut ?? "");

    timeInEditController.text = CustomWidgets.utcToTimezone(
        model.timeIn ?? "",
        estimateController
                .newRequestDetailModel.value.eventData?.eventTimeZone ??
            "UTC");
    timeEndEditController.text = CustomWidgets.utcToTimezone(
        model.timeOut ?? "",
        estimateController
                .newRequestDetailModel.value.eventData?.eventTimeZone ??
            "UTC");
    quantityEditController.text = (model.quantity ?? 0).toString();
    buildYourEventController.complexityEdit.value = model.complexity ?? "";

    // log(model.selectOption ?? "");

    if ((model.selectOption ?? "").contains("NA")) {
      buildYourEventController.radioOptionEdit.value = (-1);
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
                        _selectDatePositionEdit(context, true,
                            data.sessionStart!, data.sessionEnd!);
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
                            child: Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: CustomDropdownButton(
                            customHeight: 48,
                            items: const ["None", "Low", "Medium", "High"],
                            onChanged: (value) {
                              buildYourEventController.complexityEdit.value =
                                  value ?? "";
                            },
                            heading: "Complexity",
                            selectedValue:
                                buildYourEventController.complexityEdit.value,
                          ),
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
                                Get.back();
                                hitUpdatePositionApi(model, model.sId ?? "",
                                    model.positionName ?? "", index, data.sId!);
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

  hitUpdatePositionApi(dynamic model, String positionId, String positionName,
      int index, String sid) async {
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
    EventData eventData = estimateController.estimate.value;

    String startDate = DateFormat('yyyy-MM-dd').format(
        DateFormat('E MM/dd/yyyy')
            .parse(positionStartDateEditController.text.trim()));
    String timeIn = CustomWidgets.convertToUtc(timeInEditController.text.trim(),
        DateTime.parse(startDate), eventData.eventTimeZone ?? "");
    String timeOut = CustomWidgets.convertToUtc(
        timeEndEditController.text.trim(),
        DateTime.parse(startDate),
        eventData.eventTimeZone ?? "");
    // String timeIn = CustomWidgets.combineDateAndTime(
    //     startDate, timeInEditController.text.toString());
    // String timeOut = CustomWidgets.combineDateAndTime(
    //     startDate, timeEndEditController.text.toString());
    List positions = [];
    positions.add({
      "id": model.sId ?? "",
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
      // "overNightShift": isOverNightShift.value,
      "positions": positions,
      "isEmail_Sent_Cont_Client": isEmailSentContClient.value
    };

    // CustomWidgets.showLoader();
    isUpdatingPosition.value = true;
    try {
      await DioClient()
          .put("${ApiUrls.updateMultiplePositions}/?sessionId=$sid", map)
          .then((value) async {
        CustomWidgets.hideLoader();
        if (value != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            estimateController.hitGetSessionPositions(id ?? '');
            // Get.back();
          });
          await Future.delayed(const Duration(milliseconds: 400));
          CustomWidgets.successSnackBar(content: "Position updated");
          // CustomWidgets.successSnackBar(content: "Position updated");
          // Get.back();

          // model.positionName = positionName;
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
          // buildYourEventController.positionDataList.refresh();
          buildYourEventController.attireEdit.value = "";

          if (estimateController.estimate.value.isEstimateGenerated!) {
            // log("object");
            var eventMap = {
              "isEventEditedAfterEstimate": true,
            };
            await DioClient()
                .patch(
                    "${ApiUrls.isEventEditedAfterEstimate}/$eventId", eventMap)
                .then((value) {});
          }
          // estimateController.hitGetSessionPositions(id ?? '');
          await estimateController.hitGetActionRequiredDetailApi(eventId);
          await estimateController.hitGetSessionsApi(
              eventIds: eventId ?? "", hideLoader: true);

          estimateController.sessionPositions.refresh();
        }
      });
    } catch (e) {
      CustomWidgets.errorSnackBar(content: e.toString());
    } finally {
      isUpdatingPosition.value = false;
    }
  }

  void _showDeletePositionDialog(dynamic model, int index, dynamic data) {
    CustomAlertDialog.showDelayedDeleteDialog(
      color: redColor,
      title: "Delete",
      subTitle: "Are you sure you want to delete this position?",
      onTap: () async {
        isDeletingPosition.value = true;
        try {
          var map = {
            "positions": [
              {"sessionId": "${data.sId}", "id": "${model.sId ?? ""}"}
            ],
            "anyway": false
          };
          await DioClient()
              .put("${ApiUrls.deleteMultiplePositions}?eventId=$eventId", map);

          estimateController.sessionPositions[id]?.removeAt(index);
          estimateController.hitGetSessionsApi(eventIds: eventId ?? "");

          CustomWidgets.successSnackBar(
              content: "Position deleted successfully");
        } catch (e) {
          CustomWidgets.errorSnackBar(content: e.toString());
        } finally {
          isDeletingPosition.value = false;
        }
      },
    );
  }

  DateTime selectedDatePositionEdit = DateTime.now();

  Future<void> _selectDatePositionEdit(BuildContext context, bool fromDate,
      String startDate, String endDate) async {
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

  Future<void> _selectTimeEdit(BuildContext context, bool isFromIn) async {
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

  TextEditingController sessionNameEditController = TextEditingController();
  TextEditingController sessionStartDateEditController =
      TextEditingController();
  TextEditingController sessionEndDateEditController = TextEditingController();
  TextEditingController sessionPointOfContactEditController =
      TextEditingController();
  TextEditingController sessionContactPhoneEditController =
      TextEditingController();
  TextEditingController sessionCheckInLocationEditController =
      TextEditingController();

  Future<void> _updatePositionTerms(
    PositionsDetails position, {
    required bool isClientHalfDay,
    required bool isContractorHalfDay,
    bool manageLoadingState = true,
  }) async {
    if (manageLoadingState) {
      halfDayLoadingStates[position.sId ?? ""] = true;
    }

    try {
      // Calculate time difference
      double timeDiff = 0;
      if (position.timeIn != null &&
          position.timeOut != null &&
          position.timeIn != "TBD" &&
          position.timeOut != "TBD") {
        String eventTimezone = estimateController
                .newRequestDetailModel.value.eventData?.eventTimeZone ??
            "UTC";

        final timeDiffData = Calculator.calculateTimeDiffNew(
            position.timeIn!, position.timeOut!, position.selectOption ?? "",
            isHalfday: position.isHalfdayHours?.value ?? false,
            terms: estimateController
                .newRequestDetailModel.value.eventData?.terms);
        timeDiff = timeDiffData['timeDiff'] ?? 0;
      } else if (position.numberOfHours != null) {
        timeDiff = position.numberOfHours!.toDouble();
      }

      // Get the applied contractor rate
      double? appliedContractorRate;
      int positionIndex = -1;

      var positionsDetailsList = estimateController.sessionPositions[id] ?? [];
      for (int i = 0; i < positionsDetailsList.length; i++) {
        if (positionsDetailsList[i].sId == position.sId) {
          positionIndex = i;
          break;
        }
      }

      if (positionIndex != -1 &&
          appliedContractorRateControllers.length > positionIndex) {
        String controllerText =
            appliedContractorRateControllers[positionIndex].text;
        appliedContractorRate = double.tryParse(controllerText) ??
            position.contractorRate?.toDouble();
      } else {
        appliedContractorRate = position.contractorRate?.toDouble();
      }

      // Calculate CA rate based on THREE OR conditions
      double? calculatedCARate;
      if (appliedContractorRate != null) {
        // Check the three conditions
        bool condition1Contractorhourlyrate =
            position.positionTerms?.contractorHourlyRate ?? false;
        bool condition2Contractorhalfday = isContractorHalfDay;
        bool condition3Timedifflessthanorequal5 = timeDiff <= 5;

        // If ANY condition is true, CA rate equals applied contractor rate
        if (condition1Contractorhourlyrate ||
            condition2Contractorhalfday ||
            condition3Timedifflessthanorequal5) {
          calculatedCARate = appliedContractorRate;
        } else {
          // Apply formula only if ALL conditions are false
          calculatedCARate = (appliedContractorRate * 10) / 11;
        }
      }

      // Update payload with both client and contractor half-day values
      var payload = {
        "positionIds": [
          {
            "id": position.sId,
            "positionTerms": {
              "halfDayHours": position.positionTerms?.halfDayHours ?? 5,
              "fullDayHours": position.positionTerms?.fullDayHours ?? 10,
              "overTimeHours": position.positionTerms?.overTimeHours ?? 4,
              "contractorHourlyRate":
                  position.positionTerms?.contractorHourlyRate ?? false,
              "clientHourlyRate":
                  position.positionTerms?.clientHourlyRate ?? false,
              "clientHalfDayInc": isClientHalfDay,
              "contractorHalfDayInc": isContractorHalfDay,
            }
          }
        ]
      };

      // Make API call to update position terms
      await DioClient()
          .put("${ApiUrls.updatePositionTerms}?eventId=${eventId}", payload)
          .then((value) async {
        if (value != null) {
          // Update CA rate if calculated
          if (calculatedCARate != null) {
            var updateRatePayload = {
              "fieldsToUpdate": [
                {
                  "id": position.sId,
                  "sessionId": id,
                  "californiaContractorRate":
                      double.parse(calculatedCARate.toStringAsFixed(2))
                }
              ]
            };

            await DioClient().put(
                "${ApiUrls.updateRateForMulPositions}?eventId=${eventId}",
                updateRatePayload);
          }

          // Refresh positions from API
          await estimateController.hitGetSessionPositions(id ?? '');
          await estimateController.hitGetSessionsApi(eventIds: eventId!);
          estimateController.sessionPositions.refresh();
        }
      });
    } catch (error) {
      CustomWidgets.errorSnackBar(content: "Failed to update position terms");
    } finally {
      halfDayLoadingStates[position.sId ?? ""] = false;
      setState(() {});
    }
  }

  void _updateSelectedPositionsWithFreshData() {
    // Get the latest fresh positions from controller
    List<PositionsDetails> freshPositions =
        estimateController.sessionPositions[id] ?? [];

    if (freshPositions.isEmpty) return;

    // Get the IDs of currently selected positions
    Set<String> selectedIds = buildYourEventController.positionsSelection
        .map((p) => p.sId as String?)
        .whereType<String>()
        .toSet();

    // Clear BOTH lists
    buildYourEventController.positionsSelection.clear();
    sendOpportunityController.positionIdList.clear();

    // Re-populate with fresh data
    for (var freshPosition in freshPositions) {
      if (selectedIds.contains(freshPosition.sId)) {
        buildYourEventController.positionsSelection.add(freshPosition);
        sendOpportunityController.positionIdList.add(freshPosition);
      }
    }

    // Force refresh both observables
    buildYourEventController.positionsSelection.refresh();
    sendOpportunityController.positionIdList.refresh();

    // Update all positions checkbox state
    buildYourEventController.isAllPositionEnable.value =
        buildYourEventController.positionsSelection.length ==
            freshPositions.length;

    buildYourEventController.isAllPositionEnable.refresh();

    log('Updated selected positions: ${buildYourEventController.positionsSelection.length}');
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

  Future<void> _selectDatePositionCalender(
      BuildContext context, bool fromDate, startDate, endDates) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: estimateController.parseDateTime(startDate.toString()),
        firstDate: estimateController.parseDateTime(startDate.toString()),
        lastDate: estimateController.parseDateTime(endDates.toString()));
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

  String getContractorDisplayName(dynamic contractor) {
    if (contractor == null) return "N/A";

    if (contractor.preferredName != null &&
        contractor.preferredName!.isNotEmpty) {
      return contractor.preferredName!;
    }

    return "${contractor.firstName ?? ''} ${contractor.lastName ?? ''}".trim();
  }

  bool _hasVisiblePositions(
      DateTime date, Map<DateTime, List<dynamic>> groupedPositions) {
    return groupedPositions[date]?.any((position) {
          return _positionMatchesFilters(position);
        }) ??
        false;
  }

  bool _positionMatchesFilters(PositionsDetails positionsDetails) {
    DateFormat dateFormat1 = DateFormat('E MM/dd/yyyy');
    DateFormat dateFormat2 = DateFormat('yyyy-MM-dd');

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

    bool matchesPosition =
        Get.find<AdminSowAndPoController>().filterPositionName.value.isEmpty ||
            positionsDetails.positionName ==
                Get.find<AdminSowAndPoController>().filterPositionName.value;

    bool matchesContractor = Get.find<AdminSowAndPoController>()
            .filterContractorName
            .value
            .isEmpty ||
        (positionsDetails.assignedContractor != null &&
            getContractorDisplayName(positionsDetails.assignedContractor) ==
                Get.find<AdminSowAndPoController>().filterContractorName.value);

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
}
