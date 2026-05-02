import 'dart:developer';
import 'dart:math' hide log;

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/network/model/session_positions_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/services/js_calculator_service.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/contractors/contractors_controlller.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_and_positions_controller.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_logs_controller.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_sow_and_po_controller.dart';
import 'package:showphaze/ui/admin/home/approved_events/widgets/admin_terms_popup_widget.dart';
import 'package:showphaze/ui/admin/home/approved_events/widgets/build_contractor_info.dart';
import 'package:showphaze/ui/admin/home/approved_events/widgets/po_time_sheet_status_dropdown.dart';
import 'package:showphaze/ui/admin/home/approved_events/widgets/session_management_widget/session_filter_option_popup.dart';
import 'package:showphaze/ui/admin/home/approved_events/widgets/session_management_widget/session_management_function.dart';
import 'package:showphaze/ui/admin/home/helper/get_terms_short_string.dart';
import 'package:showphaze/ui/admin/widget/over_night_icon.dart';
import 'package:showphaze/utils/calculator.dart';

import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/utils/keyboard_dismiss_on_tap.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import 'package:showphaze/ui/admin/widget/po_history_dialog.dart';
import '../../../../network/model/common_models/single_model.dart';
import '../../../../network/model/opportunity_conflict_model.dart';
import '../../../../network/model/position_info_model.dart';
import '../../../../network/model/positions_model.dart';
import '../../../../widgets/common_time_picker.dart';
import '../../../../widgets/custom_calendar_dropdown.dart';
import '../../../../widgets/custom_dropdown.dart';
import '../../../../widgets/custom_model_dropdown.dart';
import '../../create_event/widget/build_additional_field_widget.dart';
import '../helper/position_actions_popup_helper.dart';
import '../helper/position_badge_helper.dart';
import 'controller/travel_day_controller.dart';
import 'helpers/action_button_helper.dart';
import 'helpers/checkbox_helper.dart';
import 'helpers/position_actions_helper.dart';
import 'helpers/position_dialog_methods_helper.dart';
import 'helpers/position_form_dialog_helper.dart';
import 'helpers/position_header_helper.dart';
import 'helpers/position_widget_helper.dart';
import 'helpers/session_info_widget_helper.dart';
import 'package:showphaze/ui/admin/home/approved_events/widgets/unsaved_changes_dialog_content.dart';
import 'widgets/multiple_assign_contractor_dialog.dart';

class AdminSessionManagementScreen extends StatefulWidget {
  const AdminSessionManagementScreen({super.key});

  @override
  State<AdminSessionManagementScreen> createState() =>
      _AdminSessionManagementScreenState();
}

class _AdminSessionManagementScreenState
    extends State<AdminSessionManagementScreen> {
  final List<TextEditingController> timeEndControllers = [];
  final submittedContractorsController = Get.put(SubmitContractors());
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
  Map<String, bool> dateExpansionStates = {};
  final Map<String, TextEditingController> contractorActualStartControllers =
      {};
  final RxList<Map<String, dynamic>> _positionsList =
      <Map<String, dynamic>>[].obs;
  final searchQuery = RxString('');
  RxList<int> selectedPositions = <int>[].obs;
  RxBool allSelected = false.obs;
  final Map<String, TextEditingController> contractorActualEndControllers = {};
  final Map<String, TextEditingController> contractorOtControllers = {};
  final Map<String, TextEditingController> contractorDtControllers = {};
  final Map<String, TextEditingController> contractorPenaltyHoursControllers =
      {};
  final Map<String, TextEditingController> contractorMidnightOtControllers = {};
  final Map<String, TextEditingController> contractorInBreak1Controllers = {};
  final Map<String, TextEditingController> contractorOutBreak1Controllers = {};
  final Map<String, TextEditingController> contractorInBreak2Controllers = {};
  final Map<String, TextEditingController> contractorOutBreak2Controllers = {};

  final Map<String, TextEditingController> clientActualStartControllers = {};
  final Map<String, TextEditingController> clientActualEndControllers = {};
  final Map<String, TextEditingController> clientOtControllers = {};
  final Map<String, TextEditingController> clientDtControllers = {};
  final Map<String, TextEditingController> clientPenaltyHoursControllers = {};
  final Map<String, TextEditingController> clientMidnightOtControllers = {};
  final Map<String, TextEditingController> clientInBreak1Controllers = {};
  final Map<String, TextEditingController> clientOutBreak1Controllers = {};
  final Map<String, TextEditingController> clientInBreak2Controllers = {};
  final Map<String, TextEditingController> clientOutBreak2Controllers = {};

  final Map<String, TextEditingController> noteControllers = {};
  final Map<String, String> contractorMealPenaltyMap = {};
  final Map<String, String> clientMealPenaltyMap = {};
  final Map<String, bool> selectedPositionsMap = {};
  final Map<String, bool> expandedListMap = {};
  final Map<String, bool> hasUnsavedChangesMap = {};

  // final submittedEventsController = Get.put(SubmittedEventsController());
  final buildYourEventController = Get.put(BuildYourEventController());
  final onboardingController = Get.put(OnboardingController());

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

  late PositionDialogMethodsHelper _dialogHelper;

  AdminSowAndPoController adminSowAndPoController =
      Get.put(AdminSowAndPoController());
  AdminApprovedEventAndPositionsController
      adminApprovedEventAndPositionsController =
      Get.put(AdminApprovedEventAndPositionsController());

  Map<String, dynamic> arguments = Get.arguments;
  String? startDate;
  String? endDates;
  String? id;
  String? eventId;

  // TextEditingController _getOrCreateController(
  //   Map<String, TextEditingController> controllerMap,
  //   String positionId,
  //   String initialValue,
  // ) {
  //   if (!controllerMap.containsKey(positionId)) {
  //     controllerMap[positionId] = TextEditingController(text: initialValue);
  //   } else if (controllerMap[positionId]!.text != initialValue) {
  //     // Only update if the value actually changed (to preserve user edits)
  //     controllerMap[positionId]!.text = initialValue;
  //   }
  //   return controllerMap[positionId]!;
  // }
  void _getOrCreateController(
    Map<String, TextEditingController> controllerMap,
    String positionId,
    String initialValue,
  ) {
    if (!controllerMap.containsKey(positionId)) {
      controllerMap[positionId] = TextEditingController(text: initialValue);
    } else {
      // Update the controller text if the position hasn't been manually edited
      if (!(hasUnsavedChangesMap[positionId] ?? false)) {
        controllerMap[positionId]!.text = initialValue;
      }
    }
    // Remove the else if that overwrites
  }

  RxList<PositionsDetails> editedPositions = <PositionsDetails>[].obs;
  final TextEditingController _contractorSearchController =
      TextEditingController();
  // String? adminSowAndPoController.filterPositionName.value;
  // String? adminSowAndPoController.filterContractorName.value;
  // int get filterCount =>
  //     (adminSowAndPoController.filterPositionName.value != null ? 1 : 0) +
  //     (adminSowAndPoController.filterContractorName.value != null ? 1 : 0);

  TextEditingController eventStartDateController = TextEditingController();
  TextEditingController eventEndDateController = TextEditingController();
  UserModel? userModel;
  @override
  void initState() {
    super.initState();
    startDate = arguments['startDate'] as String?;
    endDates = arguments['endDate'] as String?;
    id = arguments['id'] as String?;
    eventId = arguments['eventId'] as String?;
    userModel = Get.find<Storage>().restoreUserData() ?? UserModel();

    // Clear previous selections when entering this screen
    buildYourEventController.positionsSelection.clear();
    buildYourEventController.isAllPositionEnable.value = false;

    Get.find<AdminApprovedEventAndPositionsController>().sessionId.value = id!;

    // ADD THIS LINE:
    onboardingController.hitGetPositionsApi();

    // ADD THIS INITIALIZATION:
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

    Future.delayed(Duration.zero, () {
      adminApprovedEventAndPositionsController
          .getAssignedFreelancersEcForEvent(eventId ?? "");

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
    // Dispose all controllers
    contractorActualStartControllers.values.forEach((c) => c.dispose());
    contractorActualEndControllers.values.forEach((c) => c.dispose());
    contractorOtControllers.values.forEach((c) => c.dispose());
    contractorDtControllers.values.forEach((c) => c.dispose());
    contractorPenaltyHoursControllers.values.forEach((c) => c.dispose());
    contractorMidnightOtControllers.values.forEach((c) => c.dispose());
    contractorInBreak1Controllers.values.forEach((c) => c.dispose());
    contractorOutBreak1Controllers.values.forEach((c) => c.dispose());
    contractorInBreak2Controllers.values.forEach((c) => c.dispose());
    contractorOutBreak2Controllers.values.forEach((c) => c.dispose());

    clientActualStartControllers.values.forEach((c) => c.dispose());
    clientActualEndControllers.values.forEach((c) => c.dispose());
    clientOtControllers.values.forEach((c) => c.dispose());
    clientDtControllers.values.forEach((c) => c.dispose());
    clientPenaltyHoursControllers.values.forEach((c) => c.dispose());
    clientMidnightOtControllers.values.forEach((c) => c.dispose());
    clientInBreak1Controllers.values.forEach((c) => c.dispose());
    clientOutBreak1Controllers.values.forEach((c) => c.dispose());
    clientInBreak2Controllers.values.forEach((c) => c.dispose());
    clientOutBreak2Controllers.values.forEach((c) => c.dispose());

    noteControllers.values.forEach((c) => c.dispose());

    super.dispose();
  }

  AdminApprovedEventLogsController approvedEventLogsController =
      Get.put(AdminApprovedEventLogsController());

  Map<String, dynamic> _calculatePositionTotal(
      PositionsDetails position, dynamic eventTimeZone, dynamic terms,
      {bool isContractor = false,
      double? halfDayHours,
      double? fullDayHours,
      double? overTimeHours,
      bool forceAutoFill = false}) {
    final rate = isContractor
        ? (position.updatedContractorRate?.toDouble() ??
            position.contractorRate?.toDouble() ??
            0.0)
        : (position.updatedContractorRate?.toDouble() ??
            position.contractorRate?.toDouble() ??
            0.0);
    // final quantity = position.quantity ?? 1;

    // Calculate break durations
    DateTime? break1 = isContractor
        ? DateTime.tryParse(position.contractorFirstBreak ?? "")
        : DateTime.tryParse(position.firstBreak ?? "");
    DateTime? break1In = isContractor
        ? DateTime.tryParse(position.contractorAfterFirstBreakIn ?? "")
        : DateTime.tryParse(position.afterFirstBreakIn ?? "");
    DateTime? break2 = isContractor
        ? DateTime.tryParse(position.contractorSecondBreak ?? "")
        : DateTime.tryParse(position.secondBreak ?? "");
    DateTime? break2In = isContractor
        ? DateTime.tryParse(position.contractorAfterSecondBreakIn ?? "")
        : DateTime.tryParse(position.afterSecondBreakIn ?? "");

    double? hoursDifferenceBreak2;
    double? hoursDifferenceBreak1;
    if (position.selectOption != "NA") {
      if (position.selectOption != "meal provided") {
        if (break1 != null && break1In != null) {
          int differencebreak1 = break1In.difference(break1).inMilliseconds;
          int absoluteDifference1 = differencebreak1.abs();
          // Convert milliseconds to hours
          hoursDifferenceBreak1 = absoluteDifference1 / (1000 * 60 * 60);
        }

        if (break2 != null && break2In != null) {
          int differencebreak2 = break2In.difference(break2).inMilliseconds;
          int absoluteDifference2 = differencebreak2.abs();

          // Convert milliseconds to hours
          hoursDifferenceBreak2 = absoluteDifference2 / (1000 * 60 * 60);
        }
      }
    }
    // Get the absolute value of the time difference
    double firstBreak = 0;
    double secondBreak = 0;
    if ((position.selectOption ?? "").contains("1 hour walk away")) {
      if (position.timeIn == "TBD" || position.timeOut == "TBD") {
        // firstBreak = 1;
        firstBreak = hoursDifferenceBreak1 ?? 0;
        secondBreak = hoursDifferenceBreak2 ?? 0;
      } else {
        firstBreak = hoursDifferenceBreak1 ?? 0;
        secondBreak = hoursDifferenceBreak2 ?? 0;
      }
    }
    // Calculate time differences
    final timeIn = isContractor
        ? (position.contractorActualStart ?? position.timeIn)
        : (position.actualStart ?? position.timeIn);
    final timeOut = isContractor
        ? (position.contractorActualEnd ?? position.timeOut)
        : (position.actualEnd ?? position.timeOut);
    // Use per-party half-day flag: contractor uses contractorHalfDayInc, client uses clientHalfDayInc
    final bool effectiveHalfDay = isContractor
        ? (position.positionTerms?.contractorHalfDayInc ??
            position.isHalfdayHours?.value ??
            false)
        : (position.positionTerms?.clientHalfDayInc ??
            position.isHalfdayHours?.value ??
            false);
    final timeDiffData = Calculator.calculateTimeDiffNew(
      CustomWidgets.utcToTimezoneDateAndTime(timeIn!, eventTimeZone ?? ""),
      CustomWidgets.utcToTimezoneDateAndTime(timeOut!, eventTimeZone ?? ""),
      position.selectOption ?? "",
      terms: terms,
      isHalfday: effectiveHalfDay,
    );

    final breaks = {
      "firstBreak": firstBreak,
      "secondBreak": secondBreak,
    };
    Map data = {};
    // Get calculation data
    final halfDay = double.parse(terms.halfDayHours.toString());
    final fullDay = double.parse(terms.fullDayHours.toString());
    final overTime = double.parse(terms.overTimeHours.toString());
    firstBreak = double.tryParse(breaks['firstBreak']?.toString() ?? '') ?? 0.0;
    secondBreak =
        double.tryParse(breaks['secondBreak']?.toString() ?? '') ?? 0.0;
    //final isHourlyRate = (position.positionTerms?.clientHourlyRate ?? false) ||
    //       (position.positionTerms?.contractorHourlyRate ?? false);
    final isHourlyRate = isContractor
        ? (position.positionTerms?.contractorHourlyRate ?? false)
        : (position.positionTerms?.clientHourlyRate ?? false);
    if (terms.californiaContractorPO_SOW == true) {
      bool isFullDay = position.isFullDay ?? false;
      // Use per-party half-day for California calculation
      //bool isHalfDay = position.isHalfdayHours?.value ?? false;
      bool isHalfDay = (position.isHalfdayHours?.value ?? false)
          ? (isContractor
              ? (position.positionTerms?.contractorHalfDayInc ?? false)
              : (position.positionTerms?.clientHalfDayInc ?? false))
          : false;
      data = JsCalculatorService.instance.calcEstimateForCaliforniaPO(
        // halfDayHours: (isFullDay && !isHalfDay && !isHourlyRate)
        //     ? 0
        //     : halfDayHours ?? halfDay,
        // fullDayHours: fullDayHours ?? fullDay,
        // overTimeHours: overTimeHours ?? overTime,
        halfDayHours: (isFullDay && !isHalfDay && !isHourlyRate)
            ? 0
            : isContractor
                ? 5
                : (position.positionTerms?.termsForClient ?? false)
                    ? position.positionTerms?.halfDayHours
                    : terms?.halfDayHours,
        halfDayHoursData: isContractor
            ? 5
            : (position.positionTerms?.termsForClient ?? false)
                ? position.positionTerms?.halfDayHours
                : terms?.halfDayHours,
        fullDayHours: isContractor
            ? 8
            : (position.positionTerms?.termsForClient ?? false)
                ? position.positionTerms?.fullDayHours
                : terms?.fullDayHours,
        overTimeHours: isContractor
            ? 4
            : (position.positionTerms?.termsForClient ?? false)
                ? position.positionTerms?.overTimeHours
                : terms?.overTimeHours,
        appliedRate: rate,
        timeIn: timeIn,
        timeOut: timeOut,
        eventTimezone: eventTimeZone ?? "",
        numberOfHours: position.numberOfHours?.toDouble() ?? 0,
        isHalfDay: isHalfDay,
        isHourlyRate: isHourlyRate,
        firstBreak: firstBreak.toInt(),
        secondBreak: secondBreak.toInt(),
        givenOt: forceAutoFill ? null : position.contractorOT,
        givenDt: forceAutoFill ? null : position.contractorDT,
        givenMOt: forceAutoFill ? null : position.contractorActualMidnightOT,
        isFullDayPos: (isFullDay && !isHalfDay && !isHourlyRate) ? true : false,
      );
    } else {
      bool isFullDay = position.isFullDay ?? false;
      // Use per-party half-day for standard calculation
      bool isHalfDay = (position.isHalfdayHours?.value ?? false)
          ? (isContractor
              ? (position.positionTerms?.contractorHalfDayInc ?? false)
              : (position.positionTerms?.clientHalfDayInc ?? false))
          : false;

      // bool isTermForContractor = position.positionTerms!.termsForContractor ?? false;
      // bool   isHourlyRate = isHourlyRate;
      data = JsCalculatorService.instance.calcEstimateForPO(
        // halfDayHours: (isFullDay && !isHalfDay && !isHourlyRate)
        //     ? 0
        //     : halfDayHours ?? halfDay,
        // fullDayHours: fullDayHours ?? fullDay,
        // overTimeHours: overTimeHours ?? overTime,
        halfDayHours: (isFullDay && !isHalfDay && !isHourlyRate)
            ? 0
            : isContractor
                ? (position.positionTerms?.termsForContractor ?? false)
                    ? position.positionTerms?.halfDayHours
                    : terms?.halfDayHours
                : (position.positionTerms?.termsForClient ?? false)
                    ? position.positionTerms?.halfDayHours
                    : terms?.halfDayHours,
        halfDayHoursData: isContractor
            ? (position.positionTerms?.termsForContractor ?? false)
                ? position.positionTerms?.halfDayHours
                : terms?.halfDayHours
            : (position.positionTerms?.termsForClient ?? false)
                ? position.positionTerms?.halfDayHours
                : terms?.halfDayHours,
        fullDayHours: isContractor
            ? (position.positionTerms?.termsForContractor ?? false)
                ? position.positionTerms?.fullDayHours
                : terms?.fullDayHours
            : (position.positionTerms?.termsForClient ?? false)
                ? position.positionTerms?.fullDayHours
                : terms?.fullDayHours,
        overTimeHours: isContractor
            ? (position.positionTerms?.termsForContractor ?? false)
                ? position.positionTerms?.overTimeHours
                : terms?.overTimeHours
            : (position.positionTerms?.termsForClient ?? false)
                ? position.positionTerms?.overTimeHours
                : terms?.overTimeHours,
        appliedRate: rate,
        timeIn: timeIn,
        timeOut: timeOut,
        eventTimezone: eventTimeZone ?? "",
        numberOfHours: position.numberOfHours?.toDouble() ?? 0,
        isHalfDay: isHalfDay,
        isHourlyRate: isHourlyRate,
        firstBreak: firstBreak.toInt(),
        secondBreak: secondBreak.toInt(),
        givenOt: forceAutoFill ? null : position.contractorOT,
        givenDt: forceAutoFill ? null : position.contractorDT,
        givenMOt: forceAutoFill ? null : position.contractorActualMidnightOT,
      );
    }

    // Calculate totals
    final estimate = (data["estimate"] ?? 0.0);
    final mealHours = isContractor
        ? (double.tryParse(position.contractorMealPenaltyHours ?? "0") ?? 0.0)
        : (double.tryParse(position.mealPenaltyHours ?? "0") ?? 0.0);
    final mealPenalty = mealHours * rate * 1.5;

    return {
      "estimate": estimate + mealPenalty,
      "posname": position.positionName,
      "ftHour": data["ftHours"],
      "otHour": data["otHours"],
      "dtHours": data["dtHours"],
      "actualMidnightOT": data["overT"],
      "totalHours": data["totalHours"],
    };
  }
  // Map<String, dynamic> _calculatePositionTotal(
  //     PositionsDetails position, dynamic eventTimeZone, dynamic terms,
  //     {bool isContractor = false,
  //     double? halfDayHours,
  //     double? fullDayHours,
  //     double? overTimeHours,
  //     bool forceAutoFill = false}) {
  //   final rate = isContractor
  //       ? (position.updatedContractorRate?.toDouble() ??
  //           position.contractorRate?.toDouble() ??
  //           0.0)
  //       : (position.updatedContractorRate?.toDouble() ??
  //           position.contractorRate?.toDouble() ??
  //           0.0);
  //   // final quantity = position.quantity ?? 1;

  //   // Calculate break durations
  //   DateTime? break1 = isContractor
  //       ? DateTime.tryParse(position.contractorFirstBreak ?? "")
  //       : DateTime.tryParse(position.firstBreak ?? "");
  //   DateTime? break1In = isContractor
  //       ? DateTime.tryParse(position.contractorAfterFirstBreakIn ?? "")
  //       : DateTime.tryParse(position.afterFirstBreakIn ?? "");
  //   DateTime? break2 = isContractor
  //       ? DateTime.tryParse(position.contractorSecondBreak ?? "")
  //       : DateTime.tryParse(position.secondBreak ?? "");
  //   DateTime? break2In = isContractor
  //       ? DateTime.tryParse(position.contractorAfterSecondBreakIn ?? "")
  //       : DateTime.tryParse(position.afterSecondBreakIn ?? "");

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
  //         int differencebreak2 = break2In.difference(break2).inMilliseconds;
  //         int absoluteDifference2 = differencebreak2.abs();

  //         // Convert milliseconds to hours
  //         hoursDifferenceBreak2 = absoluteDifference2 / (1000 * 60 * 60);
  //       }
  //     }
  //   }
  //   // Get the absolute value of the time difference
  //   double firstBreak = 0;
  //   double secondBreak = 0;
  //   if ((position.selectOption ?? "").contains("1 hour walk away")) {
  //     if (position.timeIn == "TBD" || position.timeOut == "TBD") {
  //       // firstBreak = 1;
  //       firstBreak = hoursDifferenceBreak1 ?? 0;
  //       secondBreak = hoursDifferenceBreak2 ?? 0;
  //     } else {
  //       firstBreak = hoursDifferenceBreak1 ?? 0;
  //       secondBreak = hoursDifferenceBreak2 ?? 0;
  //     }
  //   }
  //   // Calculate time differences
  //   final timeIn = isContractor
  //       ? (position.contractorActualStart ?? position.timeIn)
  //       : (position.actualStart ?? position.timeIn);
  //   final timeOut = isContractor
  //       ? (position.contractorActualEnd ?? position.timeOut)
  //       : (position.actualEnd ?? position.timeOut);
  //   final timeDiffData = Calculator.calculateTimeDiffNew(
  //     CustomWidgets.utcToTimezoneDateAndTime(timeIn!, eventTimeZone ?? ""),
  //     CustomWidgets.utcToTimezoneDateAndTime(timeOut!, eventTimeZone ?? ""),
  //     position.selectOption ?? "",
  //     terms: terms,
  //     isHalfday: position.isHalfdayHours?.value ?? false,
  //   );

  //   final breaks = {
  //     "firstBreak": firstBreak,
  //     "secondBreak": secondBreak,
  //   };
  //   Map data = {};
  //   // Get calculation data
  //   final halfDay = double.parse(terms.halfDayHours.toString());
  //   final fullDay = double.parse(terms.fullDayHours.toString());
  //   final overTime = double.parse(terms.overTimeHours.toString());
  //   firstBreak = double.tryParse(breaks['firstBreak']?.toString() ?? '') ?? 0.0;
  //   secondBreak =
  //       double.tryParse(breaks['secondBreak']?.toString() ?? '') ?? 0.0;
  //   final isHourlyRate = (position.positionTerms?.clientHourlyRate ?? false) ||
  //       (position.positionTerms?.contractorHourlyRate ?? false);
  //   if (terms.californiaContractorPO_SOW == true) {
  //     bool isFullDay = position.isFullDay ?? false;
  //     bool isHalfDay = position.isHalfdayHours?.value ?? false;
  //     data = JsCalculatorService.instance.calcEstimateForCaliforniaPO(
  //       // halfDayHours: (isFullDay && !isHalfDay && !isHourlyRate)
  //       //     ? 0
  //       //     : halfDayHours ?? halfDay,
  //       // fullDayHours: fullDayHours ?? fullDay,
  //       // overTimeHours: overTimeHours ?? overTime,
  //       halfDayHours: (isFullDay && !isHalfDay && !isHourlyRate)
  //           ? 0
  //           : isContractor
  //               ? 5
  //               : (position.positionTerms?.termsForClient ?? false)
  //                   ? position.positionTerms?.halfDayHours
  //                   : terms?.halfDayHours,
  //       halfDayHoursData: isContractor
  //           ? 5
  //           : (position.positionTerms?.termsForClient ?? false)
  //               ? position.positionTerms?.halfDayHours
  //               : terms?.halfDayHours,
  //       fullDayHours: isContractor
  //           ? 8
  //           : (position.positionTerms?.termsForClient ?? false)
  //               ? position.positionTerms?.fullDayHours
  //               : terms?.fullDayHours,
  //       overTimeHours: isContractor
  //           ? 4
  //           : (position.positionTerms?.termsForClient ?? false)
  //               ? position.positionTerms?.overTimeHours
  //               : terms?.overTimeHours,
  //       appliedRate: rate,
  //       timeIn: timeIn,
  //       timeOut: timeOut,
  //       eventTimezone: eventTimeZone ?? "",
  //       numberOfHours: position.numberOfHours?.toDouble() ?? 0,
  //       isHalfDay: isHalfDay,
  //       isHourlyRate: isHourlyRate,
  //       firstBreak: firstBreak.toInt(),
  //       secondBreak: secondBreak.toInt(),
  //       givenOt: forceAutoFill ? null : position.contractorOT,
  //       givenDt: forceAutoFill ? null : position.contractorDT,
  //       givenMOt: forceAutoFill ? null : position.contractorActualMidnightOT,
  //       isFullDayPos: (isFullDay && !isHalfDay && !isHourlyRate) ? true : false,
  //     );
  //   } else {
  //     bool isFullDay = position.isFullDay ?? false;
  //     bool isHalfDay = position.isHalfdayHours?.value ?? false;

  //     // bool isTermForContractor = position.positionTerms!.termsForContractor ?? false;
  //     // bool   isHourlyRate = isHourlyRate;
  //     data = JsCalculatorService.instance.calcEstimateForPO(
  //       // halfDayHours: (isFullDay && !isHalfDay && !isHourlyRate)
  //       //     ? 0
  //       //     : halfDayHours ?? halfDay,
  //       // fullDayHours: fullDayHours ?? fullDay,
  //       // overTimeHours: overTimeHours ?? overTime,
  //       halfDayHours: (isFullDay && !isHalfDay && !isHourlyRate)
  //           ? 0
  //           : isContractor
  //               ? (position.positionTerms?.termsForContractor ?? false)
  //                   ? position.positionTerms?.halfDayHours
  //                   : terms?.halfDayHours
  //               : (position.positionTerms?.termsForClient ?? false)
  //                   ? position.positionTerms?.halfDayHours
  //                   : terms?.halfDayHours,
  //       halfDayHoursData: isContractor
  //           ? (position.positionTerms?.termsForContractor ?? false)
  //               ? position.positionTerms?.halfDayHours
  //               : terms?.halfDayHours
  //           : (position.positionTerms?.termsForClient ?? false)
  //               ? position.positionTerms?.halfDayHours
  //               : terms?.halfDayHours,
  //       fullDayHours: isContractor
  //           ? (position.positionTerms?.termsForContractor ?? false)
  //               ? position.positionTerms?.fullDayHours
  //               : terms?.fullDayHours
  //           : (position.positionTerms?.termsForClient ?? false)
  //               ? position.positionTerms?.fullDayHours
  //               : terms?.fullDayHours,
  //       overTimeHours: isContractor
  //           ? (position.positionTerms?.termsForContractor ?? false)
  //               ? position.positionTerms?.overTimeHours
  //               : terms?.overTimeHours
  //           : (position.positionTerms?.termsForClient ?? false)
  //               ? position.positionTerms?.overTimeHours
  //               : terms?.overTimeHours,
  //       appliedRate: rate,
  //       timeIn: timeIn,
  //       timeOut: timeOut,
  //       eventTimezone: eventTimeZone ?? "",
  //       numberOfHours: position.numberOfHours?.toDouble() ?? 0,
  //       isHalfDay: isHalfDay,
  //       isHourlyRate: isHourlyRate,
  //       firstBreak: firstBreak.toInt(),
  //       secondBreak: secondBreak.toInt(),
  //       givenOt: forceAutoFill ? null : position.contractorOT,
  //       givenDt: forceAutoFill ? null : position.contractorDT,
  //       givenMOt: forceAutoFill ? null : position.contractorActualMidnightOT,
  //     );
  //   }

  //   // Calculate totals
  //   final estimate = (data["estimate"] ?? 0.0);
  //   final mealHours = isContractor
  //       ? (double.tryParse(position.contractorMealPenaltyHours ?? "0") ?? 0.0)
  //       : (double.tryParse(position.mealPenaltyHours ?? "0") ?? 0.0);
  //   final mealPenalty = mealHours * rate * 1.5;

  //   return {
  //     "estimate": estimate + mealPenalty,
  //     "posname": position.positionName,
  //     "ftHour": data["ftHours"],
  //     "otHour": data["otHours"],
  //     "dtHours": data["dtHours"],
  //     "actualMidnightOT": data["overT"],
  //     "totalHours": data["totalHours"],
  //   };
  // }

  Map<String, List<PositionsDetails>> groupByDate(
      List<PositionsDetails> positionDataList) {
    final Map<String, List<PositionsDetails>> groupedMap = {};

    for (var model in positionDataList) {
      String startDate = model.startDate ?? "";

      // If the date doesn't exist in the map, create an entry for it
      if (!groupedMap.containsKey(startDate)) {
        groupedMap[startDate] = [];
      }

      // Add the model to the list corresponding to its startDate
      groupedMap[startDate]?.add(model);
    }

    return groupedMap;
  }

  bool isClientAndConPosTermsDifferent({
    required PositionsDetails pos,
    bool isCalifornia = false,
  }) {
    EventData eventData = Get.find<AdminApprovedEventAndPositionsController>()
            .newRequestDetailModel
            .value
            .eventData ??
        EventData();
    if (eventData.terms?.californiaContractorPO_SOW == true) {
      return true;
    }
    final termsForContractor =
        isCalifornia ? false : (pos.positionTerms?.termsForContractor ?? false);
    return (pos.positionTerms?.termsForClient ?? false) != termsForContractor ||
        (pos.positionTerms?.clientHourlyRate ?? false) !=
            (pos.positionTerms?.contractorHourlyRate ?? false) ||
        (pos.positionTerms?.clientHalfDayInc ?? false) !=
            (pos.positionTerms?.contractorHalfDayInc ?? false);
  }

  bool hasAnySplitRows(List<PositionsDetails> allPositions) {
    EventData eventData = Get.find<AdminApprovedEventAndPositionsController>()
            .newRequestDetailModel
            .value
            .eventData ??
        EventData();
    return allPositions.any((position) => isClientAndConPosTermsDifferent(
          pos: position,
          isCalifornia: eventData.terms?.californiaContractorPO_SOW == true,
        ));
  }

  // Add this method to update OT/DT values when terms change
  void updateOTDTValuesAfterTermsChange(List<PositionsDetails> allPositions,
      double halfDayHours, double fullDayHours, double overTimeHours) {
    EventData eventData = Get.find<AdminApprovedEventAndPositionsController>()
            .newRequestDetailModel
            .value
            .eventData ??
        EventData();

    for (var position in allPositions) {
      String id = position.sId ?? '';
      if (id.isEmpty || position.assignedContractor == null) continue;

      if (isPositionFieldEditable(position, 'contractorOT')) {
        final positionTotal = _calculatePositionTotal(
            position, eventData.eventTimeZone ?? "UTC", eventData.terms,
            isContractor: true,
            fullDayHours: fullDayHours,
            halfDayHours: halfDayHours,
            overTimeHours: overTimeHours);
        contractorOtControllers[id]!.text =
            positionTotal["otHour"]?.toString() ?? '';
      }

      if (isPositionFieldEditable(position, 'oT')) {
        final positionTotal = _calculatePositionTotal(
            position, eventData.eventTimeZone ?? "UTC", eventData.terms,
            fullDayHours: fullDayHours,
            halfDayHours: halfDayHours,
            overTimeHours: overTimeHours);
        clientOtControllers[id]!.text =
            positionTotal["otHour"]?.toString() ?? '';
      }

      if (isPositionFieldEditable(position, 'contractorDT')) {
        final positionTotal = _calculatePositionTotal(
            position, eventData.eventTimeZone ?? "UTC", eventData.terms,
            isContractor: true,
            fullDayHours: fullDayHours,
            halfDayHours: halfDayHours,
            overTimeHours: overTimeHours);
        contractorDtControllers[id]!.text =
            positionTotal["dtHours"]?.toString() ?? '';
      }

      if (isPositionFieldEditable(position, 'dT')) {
        final positionTotal = _calculatePositionTotal(
            position, eventData.eventTimeZone ?? "UTC", eventData.terms,
            fullDayHours: fullDayHours,
            halfDayHours: halfDayHours,
            overTimeHours: overTimeHours);
        clientDtControllers[id]!.text =
            positionTotal["dtHours"]?.toString() ?? '';
      }

      if (isPositionFieldEditable(position, 'actualMidnightOT')) {
        final positionTotal = _calculatePositionTotal(
            position, eventData.eventTimeZone ?? "UTC", eventData.terms,
            fullDayHours: fullDayHours,
            halfDayHours: halfDayHours,
            overTimeHours: overTimeHours);
        clientMidnightOtControllers[id]!.text =
            positionTotal["actualMidnightOT"]?.toString() ?? '';
      }

      if (isPositionFieldEditable(position, 'contractorActualMidnightOT')) {
        final positionTotal = _calculatePositionTotal(
            position, eventData.eventTimeZone ?? "UTC", eventData.terms,
            isContractor: true,
            fullDayHours: fullDayHours,
            halfDayHours: halfDayHours,
            overTimeHours: overTimeHours);
        contractorMidnightOtControllers[id]!.text =
            positionTotal["actualMidnightOT"]?.toString() ?? '';
      }
    }
  }

  /////autoOTdt?////
  bool _hasPositionBeenEdited(PositionsDetails position, String id) {
    EventData eventData = Get.find<AdminApprovedEventAndPositionsController>()
            .newRequestDetailModel
            .value
            .eventData ??
        EventData();

    String currentContractorActualStart =
        contractorActualStartControllers[id]?.text ?? '';
    String currentClientActualStart =
        clientActualStartControllers[id]?.text ?? "";
    String currentContractorActualEnd =
        contractorActualEndControllers[id]?.text ?? "";
    String currentClientActualEnd = clientActualEndControllers[id]?.text ?? "";
    String currentContractorOT = contractorOtControllers[id]?.text ?? "";
    String currentClientOT = clientOtControllers[id]?.text ?? "";
    String currentContractorDT = contractorDtControllers[id]?.text ?? "";
    String currentClientDT = clientDtControllers[id]?.text ?? "";
    String currentContractorMealPenalty = contractorMealPenaltyMap[id] ?? "";
    String currentClientMealPenalty = clientMealPenaltyMap[id] ?? "";
    String currentContractorMidnightOT =
        contractorMidnightOtControllers[id]?.text ?? "";
    String currentClientMidnightOT =
        clientMidnightOtControllers[id]?.text ?? "";

    // Break Times Current Values
    String currentContractorFirstBreak =
        contractorInBreak1Controllers[id]?.text ?? "";
    String currentClientFirstBreak = clientInBreak1Controllers[id]?.text ?? "";
    String currentContractorAfterFirstBreakIn =
        contractorOutBreak1Controllers[id]?.text ?? "";
    String currentClientAfterFirstBreakIn =
        clientOutBreak1Controllers[id]?.text ?? "";
    String currentContractorSecondBreak =
        contractorInBreak2Controllers[id]?.text ?? "";
    String currentClientSecondBreak = clientInBreak2Controllers[id]?.text ?? "";
    String currentContractorAfterSecondBreakIn =
        contractorOutBreak2Controllers[id]?.text ?? "";
    String currentClientAfterSecondBreakIn =
        clientOutBreak2Controllers[id]?.text ?? "";

    String originalContractorActualStart = CustomWidgets.utcToTimezone(
        position.contractorActualStart?.toString() ?? "",
        eventData.eventTimeZone ?? "UTC");
    String originalClientActualStart = CustomWidgets.utcToTimezone(
        position.actualStart?.toString() ?? "",
        eventData.eventTimeZone ?? "UTC");
    String originalContractorActualEnd = CustomWidgets.utcToTimezone(
        position.contractorActualEnd?.toString() ?? "",
        eventData.eventTimeZone ?? "UTC");
    String originalClientActualEnd = CustomWidgets.utcToTimezone(
        position.actualEnd?.toString() ?? "", eventData.eventTimeZone ?? "UTC");
    String originalContractorOT = position.contractorOT ?? '';
    String originalClientOT = position.oT ?? '';
    String originalContractorDT = position.contractorDT ?? '';
    String originalClientDT = position.dT ?? '';
    String originalContractorMealPenalty =
        position.contractorMealPenalty ?? 'No';
    String originalClientMealPenalty = position.mealPenalty ?? 'No';
    String originalContractorMidnightOT =
        position.contractorActualMidnightOT ?? '';
    String originalClientMidnightOT = position.actualMidnightOT ?? '';

    // Break Times Original Values
    String originalContractorFirstBreak = CustomWidgets.utcToTimezone(
      position.contractorFirstBreak?.trim() ?? '',
      eventData.eventTimeZone ?? "UTC",
    );
    String originalClientFirstBreak = CustomWidgets.utcToTimezone(
      position.firstBreak?.trim() ?? '',
      eventData.eventTimeZone ?? "UTC",
    );
    String originalContractorAfterFirstBreakIn = CustomWidgets.utcToTimezone(
      position.contractorAfterFirstBreakIn?.trim() ?? '',
      eventData.eventTimeZone ?? "UTC",
    );
    String originalClientAfterFirstBreakIn = CustomWidgets.utcToTimezone(
      position.afterFirstBreakIn?.trim() ?? '',
      eventData.eventTimeZone ?? "UTC",
    );
    String originalContractorSecondBreak = CustomWidgets.utcToTimezone(
      position.contractorSecondBreak?.trim() ?? '',
      eventData.eventTimeZone ?? "UTC",
    );
    String originalClientSecondBreak = CustomWidgets.utcToTimezone(
      position.secondBreak?.trim() ?? '',
      eventData.eventTimeZone ?? "UTC",
    );
    String originalContractorAfterSecondBreakIn = CustomWidgets.utcToTimezone(
      position.contractorAfterSecondBreakIn?.trim() ??
          position.afterSecondBreakIn?.trim() ??
          '',
      eventData.eventTimeZone ?? "UTC",
    );
    String originalClientAfterSecondBreakIn = CustomWidgets.utcToTimezone(
      position.afterSecondBreakIn?.trim() ?? '',
      eventData.eventTimeZone ?? "UTC",
    );

    return currentContractorActualStart != originalContractorActualStart ||
        currentClientActualStart != originalClientActualStart ||
        currentContractorActualEnd != originalContractorActualEnd ||
        currentClientActualEnd != originalClientActualEnd ||
        currentContractorOT != originalContractorOT ||
        currentClientOT != originalClientOT ||
        currentContractorDT != originalContractorDT ||
        currentClientDT != originalClientDT ||
        currentContractorMealPenalty != originalContractorMealPenalty ||
        currentClientMealPenalty != originalClientMealPenalty ||
        currentContractorMidnightOT != originalContractorMidnightOT ||
        currentClientMidnightOT != originalClientMidnightOT ||
        currentContractorFirstBreak != originalContractorFirstBreak ||
        currentClientFirstBreak != originalClientFirstBreak ||
        currentContractorAfterFirstBreakIn !=
            originalContractorAfterFirstBreakIn ||
        currentClientAfterFirstBreakIn != originalClientAfterFirstBreakIn ||
        currentContractorSecondBreak != originalContractorSecondBreak ||
        currentClientSecondBreak != originalClientSecondBreak ||
        currentContractorAfterSecondBreakIn !=
            originalContractorAfterSecondBreakIn ||
        currentClientAfterSecondBreakIn != originalClientAfterSecondBreakIn;
  }

  void _updateEditedPosition(String id, PositionsDetails position) {
    bool isEdited = _hasPositionBeenEdited(position, id);
    hasUnsavedChangesMap[id] = isEdited;

    if (isEdited) {
      if (!editedPositions.any((element) => element.sId == id)) {
        editedPositions.add(position);
      }
    } else {
      editedPositions.removeWhere((element) => element.sId == id);
    }
  }

  void _recalculateOTDT(String posId, PositionsDetails position,
      {bool? isContractor}) {
    EventData eventData = Get.find<AdminApprovedEventAndPositionsController>()
            .newRequestDetailModel
            .value
            .eventData ??
        EventData();

    // Parse the position start date to use for time conversion
    DateTime positionDate = DateTime.now();
    if (position.startDate != null && position.startDate!.isNotEmpty) {
      try {
        positionDate = DateFormat('E MM/dd/yyyy').parse(position.startDate!);
      } catch (e) {
        try {
          positionDate = DateFormat('yyyy-MM-dd').parse(position.startDate!);
        } catch (e) {
          // keep default DateTime.now()
        }
      }
    }

    // Create a temporary copy of the position to perform calculations
    PositionsDetails tempPosition =
        PositionsDetails.fromJson(position.toJson());

    // Update the temporary position with values from controllers
    // Standard Fields (Client)
    tempPosition.actualStart = CustomWidgets.convertToUtc(
        clientActualStartControllers[posId]?.text ?? "",
        positionDate,
        eventData.eventTimeZone ?? "UTC");
    tempPosition.actualEnd = CustomWidgets.convertToUtc(
        clientActualEndControllers[posId]?.text ?? "",
        positionDate,
        eventData.eventTimeZone ?? "UTC");
    tempPosition.firstBreak = CustomWidgets.convertToUtc(
        clientInBreak1Controllers[posId]?.text ?? "",
        positionDate,
        eventData.eventTimeZone ?? "UTC");
    tempPosition.afterFirstBreakIn = CustomWidgets.convertToUtc(
        clientOutBreak1Controllers[posId]?.text ?? "",
        positionDate,
        eventData.eventTimeZone ?? "UTC");
    tempPosition.secondBreak = CustomWidgets.convertToUtc(
        clientInBreak2Controllers[posId]?.text ?? "",
        positionDate,
        eventData.eventTimeZone ?? "UTC");
    tempPosition.afterSecondBreakIn = CustomWidgets.convertToUtc(
        clientOutBreak2Controllers[posId]?.text ?? "",
        positionDate,
        eventData.eventTimeZone ?? "UTC");

    // Contractor Fields
    tempPosition.contractorActualStart = CustomWidgets.convertToUtc(
        contractorActualStartControllers[posId]?.text ?? "",
        positionDate,
        eventData.eventTimeZone ?? "UTC");
    tempPosition.contractorActualEnd = CustomWidgets.convertToUtc(
        contractorActualEndControllers[posId]?.text ?? "",
        positionDate,
        eventData.eventTimeZone ?? "UTC");
    tempPosition.contractorFirstBreak = CustomWidgets.convertToUtc(
        contractorInBreak1Controllers[posId]?.text ?? "",
        positionDate,
        eventData.eventTimeZone ?? "UTC");
    tempPosition.contractorAfterFirstBreakIn = CustomWidgets.convertToUtc(
        contractorOutBreak1Controllers[posId]?.text ?? "",
        positionDate,
        eventData.eventTimeZone ?? "UTC");
    tempPosition.contractorSecondBreak = CustomWidgets.convertToUtc(
        contractorInBreak2Controllers[posId]?.text ?? "",
        positionDate,
        eventData.eventTimeZone ?? "UTC");
    tempPosition.contractorAfterSecondBreakIn = CustomWidgets.convertToUtc(
        contractorOutBreak2Controllers[posId]?.text ?? "",
        positionDate,
        eventData.eventTimeZone ?? "UTC");

    // Calculate Client Totals
    if (isContractor == null || isContractor == false) {
      final clientTotals = _calculatePositionTotal(
        tempPosition,
        eventData.eventTimeZone ?? "UTC",
        eventData.terms,
        isContractor: false,
        forceAutoFill: true,
      );

      clientOtControllers[posId]?.text =
          clientTotals["otHour"]?.toString() ?? '';
      clientDtControllers[posId]?.text =
          clientTotals["dtHours"]?.toString() ?? '';
      clientMidnightOtControllers[posId]?.text =
          clientTotals["actualMidnightOT"]?.toString() ?? '';
    }

    // Calculate Contractor Totals
    if (isContractor == null || isContractor == true) {
      final contractorTotals = _calculatePositionTotal(
        tempPosition,
        eventData.eventTimeZone ?? "UTC",
        eventData.terms,
        isContractor: true,
        forceAutoFill: true,
      );

      contractorOtControllers[posId]?.text =
          contractorTotals["otHour"]?.toString() ?? '';
      contractorDtControllers[posId]?.text =
          contractorTotals["dtHours"]?.toString() ?? '';
      contractorMidnightOtControllers[posId]?.text =
          contractorTotals["actualMidnightOT"]?.toString() ?? '';
    }

    _updateEditedPosition(posId, position);
    setState(() {});
  }

  /////autoOTdt?////

  bool isPositionFieldEditable(PositionsDetails position, String fieldType) {
    if (fieldType == 'oT' || fieldType == 'contractorOT') {
      return position.savedBy == null || position.savedBy!.isEmpty;
    } else if (fieldType == 'dT' || fieldType == 'contractorDT') {
      return position.savedBy == null || position.savedBy!.isEmpty;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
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
                ?.where((element) => element.sId == id)
                .first ??
            SessionData();
    SessionPositionsNewModel sessionPositionsNewModel =
        Get.find<AdminApprovedEventAndPositionsController>()
            .sessionsList
            .firstWhere((session) => session.sId == sessionData.sId,
                orElse: () => SessionPositionsNewModel());
    // if (clientActualStartControllers.length != allPositions.length) {

    return Obx(() {
      // List<PositionsDetails> positionsDetailsList = submittedEventsController.sessionPositions[id] ?? [];
      List<PositionsDetails> allPositions = [];
      groupByDate(
        Get.find<AdminApprovedEventAndPositionsController>()
                .isAllSessionEnable
                .value
            ? Get.find<AdminApprovedEventAndPositionsController>()
                .sessionPositions
                .values
                .expand((list) => list)
                .toList()
            : Get.find<AdminApprovedEventAndPositionsController>()
                    .sessionPositions[id] ??
                [],
      ).forEach((key, value) {
        allPositions.addAll(value);
      });

      for (var position in allPositions) {
        String posId = position.sId ?? '';
        if (posId.isEmpty) continue;

        // Compute all initial values first
        String contractorStartInitial = CustomWidgets.utcToTimezone(
          position.contractorActualStart != null
              ? position.contractorActualStart?.trim() ?? ""
              : position.assignedContractor != null
                  ? position.timeIn?.trim() ?? ""
                  : "",
          eventData.eventTimeZone!,
        ).trim();

        String clientStartInitial = CustomWidgets.utcToTimezone(
          position.actualStart != null
              ? position.actualStart?.trim() ?? ""
              : position.assignedContractor != null
                  ? position.timeIn?.trim() ?? ""
                  : "",
          eventData.eventTimeZone!,
        ).trim();

        String contractorEndInitial = CustomWidgets.utcToTimezone(
          position.contractorActualEnd != null
              ? position.contractorActualEnd?.trim() ?? ""
              : position.assignedContractor != null
                  ? position.timeOut?.trim() ?? ""
                  : "",
          eventData.eventTimeZone!,
        );

        String clientEndInitial = CustomWidgets.utcToTimezone(
          position.actualEnd != null
              ? position.actualEnd?.trim() ?? ""
              : position.assignedContractor != null
                  ? position.timeOut?.trim() ?? ""
                  : "",
          eventData.eventTimeZone!,
        );

        // For OT, DT, Midnight - compute if assigned
        String contractorOtInitial = '';
        String clientOtInitial = '';
        String contractorDtInitial = '';
        String clientDtInitial = '';
        String contractorMidnightInitial = '';
        String clientMidnightInitial = '';

        if (position.assignedContractor != null ||
            position.outSourceContractorId != null) {
          final contractorTotal = _calculatePositionTotal(
              position, eventData.eventTimeZone ?? "UTC", eventData.terms,
              isContractor: true);
          final clientTotal = _calculatePositionTotal(
              position, eventData.eventTimeZone ?? "UTC", eventData.terms);

          debugPrint("contractorTotal: $contractorTotal");
          debugPrint("clientTotal: $clientTotal");

          // IMPORTANT: Prioritize API values, fallback to calculation if empty

          String apiContractorOT = position.contractorOT?.trim() ?? '';
          contractorOtInitial =
              (apiContractorOT.isNotEmpty && apiContractorOT != "null")
                  ? apiContractorOT
                  : (contractorTotal["otHour"]?.toString() ?? '');

          String apiClientOT = position.oT?.trim() ?? '';
          clientOtInitial = (apiClientOT.isNotEmpty && apiClientOT != "null")
              ? apiClientOT
              : (clientTotal["otHour"]?.toString() ?? '');

          String apiContractorDT = position.contractorDT?.trim() ?? '';
          contractorDtInitial =
              (apiContractorDT.isNotEmpty && apiContractorDT != "null")
                  ? apiContractorDT
                  : (contractorTotal["dtHours"]?.toString() ?? '');

          String apiClientDT = position.dT?.trim() ?? '';
          clientDtInitial = (apiClientDT.isNotEmpty && apiClientDT != "null")
              ? apiClientDT
              : (clientTotal["dtHours"]?.toString() ?? '');

          String apiContractorMidnight =
              position.contractorActualMidnightOT?.trim() ?? '';
          contractorMidnightInitial = (apiContractorMidnight.isNotEmpty &&
                  apiContractorMidnight != "null")
              ? apiContractorMidnight
              : (contractorTotal["actualMidnightOT"]?.toString() ?? '');

          String apiClientMidnight = position.actualMidnightOT?.trim() ?? '';
          clientMidnightInitial =
              (apiClientMidnight.isNotEmpty && apiClientMidnight != "null")
                  ? apiClientMidnight
                  : (clientTotal["actualMidnightOT"]?.toString() ?? '');
        } else {
          // If no contractor assigned, use position values
          contractorOtInitial = position.contractorOT?.trim() ?? '';
          clientOtInitial = position.oT?.trim() ?? '';
          contractorDtInitial = position.contractorDT?.trim() ?? '';
          clientDtInitial = position.dT?.trim() ?? '';
          contractorMidnightInitial =
              position.contractorActualMidnightOT?.trim() ?? '';
          clientMidnightInitial = position.actualMidnightOT?.trim() ?? '';
        }

        String contractorPenaltyInitial =
            position.contractorMealPenalty == 'Yes'
                ? position.contractorMealPenaltyHours ?? '1'
                : '1';
        String clientPenaltyInitial = position.mealPenalty == 'Yes'
            ? position.mealPenaltyHours ?? '1'
            : '1';

        String contractorInBreak1Initial = CustomWidgets.utcToTimezone(
          position.contractorFirstBreak?.trim() ?? '',
          eventData.eventTimeZone!,
        );
        String clientInBreak1Initial = CustomWidgets.utcToTimezone(
          position.firstBreak?.trim() ?? '',
          eventData.eventTimeZone!,
        );
        String contractorOutBreak1Initial = CustomWidgets.utcToTimezone(
          position.contractorAfterFirstBreakIn?.trim() ?? '',
          eventData.eventTimeZone!,
        );
        String clientOutBreak1Initial = CustomWidgets.utcToTimezone(
          position.afterFirstBreakIn?.trim() ?? '',
          eventData.eventTimeZone!,
        );

        String contractorInBreak2Initial = CustomWidgets.utcToTimezone(
          position.contractorSecondBreak?.trim() ?? '',
          eventData.eventTimeZone!,
        );
        String clientInBreak2Initial = CustomWidgets.utcToTimezone(
          position.secondBreak?.trim() ?? '',
          eventData.eventTimeZone!,
        );
        String contractorOutBreak2Initial = CustomWidgets.utcToTimezone(
          position.contractorAfterSecondBreakIn?.trim() ?? '',
          eventData.eventTimeZone!,
        );
        String clientOutBreak2Initial = CustomWidgets.utcToTimezone(
          position.afterSecondBreakIn?.trim() ?? '',
          eventData.eventTimeZone!,
        );

        String notesInitial = position.notes?.trim() ?? '';

        // Create controllers if not exist
        _getOrCreateController(
            contractorActualStartControllers, posId, contractorStartInitial);
        _getOrCreateController(
            clientActualStartControllers, posId, clientStartInitial);
        _getOrCreateController(
            contractorActualEndControllers, posId, contractorEndInitial);
        _getOrCreateController(
            clientActualEndControllers, posId, clientEndInitial);
        _getOrCreateController(
            contractorOtControllers, posId, contractorOtInitial);
        _getOrCreateController(clientOtControllers, posId, clientOtInitial);
        _getOrCreateController(
            contractorDtControllers, posId, contractorDtInitial);
        _getOrCreateController(clientDtControllers, posId, clientDtInitial);
        _getOrCreateController(
            contractorPenaltyHoursControllers, posId, contractorPenaltyInitial);
        _getOrCreateController(
            clientPenaltyHoursControllers, posId, clientPenaltyInitial);
        _getOrCreateController(
            contractorMidnightOtControllers, posId, contractorMidnightInitial);
        _getOrCreateController(
            clientMidnightOtControllers, posId, clientMidnightInitial);
        _getOrCreateController(
            contractorInBreak1Controllers, posId, contractorInBreak1Initial);
        _getOrCreateController(
            clientInBreak1Controllers, posId, clientInBreak1Initial);
        _getOrCreateController(
            contractorOutBreak1Controllers, posId, contractorOutBreak1Initial);
        _getOrCreateController(
            clientOutBreak1Controllers, posId, clientOutBreak1Initial);
        _getOrCreateController(
            contractorInBreak2Controllers, posId, contractorInBreak2Initial);
        _getOrCreateController(
            clientInBreak2Controllers, posId, clientInBreak2Initial);
        _getOrCreateController(
            contractorOutBreak2Controllers, posId, contractorOutBreak2Initial);
        _getOrCreateController(
            clientOutBreak2Controllers, posId, clientOutBreak2Initial);
        _getOrCreateController(noteControllers, posId, notesInitial);

        // Init meal maps if not exist
        if (!contractorMealPenaltyMap.containsKey(posId)) {
          contractorMealPenaltyMap[posId] =
              position.contractorMealPenalty ?? "No";
        }
        if (!clientMealPenaltyMap.containsKey(posId)) {
          clientMealPenaltyMap[posId] = position.mealPenalty ?? "No";
        }

        // Init other states if not exist
        if (!expandedListMap.containsKey(posId)) {
          expandedListMap[posId] =
              false; // or based on logic, e.g., allPositions.indexOf(position) == 0
        }
        if (!selectedPositionsMap.containsKey(posId)) {
          selectedPositionsMap[posId] = false;
        }
        if (!hasUnsavedChangesMap.containsKey(posId)) {
          hasUnsavedChangesMap[posId] = false;
        }

        // Sync if no unsaved changes
        if (!(hasUnsavedChangesMap[posId] ?? false)) {
          contractorActualStartControllers[posId]!.text =
              contractorStartInitial;
          clientActualStartControllers[posId]!.text = clientStartInitial;
          contractorActualEndControllers[posId]!.text = contractorEndInitial;
          clientActualEndControllers[posId]!.text = clientEndInitial;
          contractorOtControllers[posId]!.text = contractorOtInitial;
          clientOtControllers[posId]!.text = clientOtInitial;
          contractorDtControllers[posId]!.text = contractorDtInitial;
          clientDtControllers[posId]!.text = clientDtInitial;
          contractorPenaltyHoursControllers[posId]!.text =
              contractorPenaltyInitial;
          clientPenaltyHoursControllers[posId]!.text = clientPenaltyInitial;
          contractorMidnightOtControllers[posId]!.text =
              contractorMidnightInitial;
          clientMidnightOtControllers[posId]!.text = clientMidnightInitial;
          contractorInBreak1Controllers[posId]!.text =
              contractorInBreak1Initial;
          clientInBreak1Controllers[posId]!.text = clientInBreak1Initial;
          contractorOutBreak1Controllers[posId]!.text =
              contractorOutBreak1Initial;
          clientOutBreak1Controllers[posId]!.text = clientOutBreak1Initial;
          contractorInBreak2Controllers[posId]!.text =
              contractorInBreak2Initial;
          clientInBreak2Controllers[posId]!.text = clientInBreak2Initial;
          contractorOutBreak2Controllers[posId]!.text =
              contractorOutBreak2Initial;
          clientOutBreak2Controllers[posId]!.text = clientOutBreak2Initial;
          noteControllers[posId]!.text = notesInitial;

          contractorMealPenaltyMap[posId] =
              position.contractorMealPenalty ?? "No";
          clientMealPenaltyMap[posId] = position.mealPenalty ?? "No";
        }
      }
      List<PositionsDetails> positionsDetailsList;
      if (Get.find<AdminApprovedEventAndPositionsController>()
          .isAllSessionEnable
          .value) {
        // Combine all positions across all sessions
        positionsDetailsList =
            Get.find<AdminApprovedEventAndPositionsController>()
                .sessionPositions
                .values
                .expand((list) => list)
                .toList();
      } else {
        // Fetch positions for the specific session ID
        positionsDetailsList =
            Get.find<AdminApprovedEventAndPositionsController>()
                    .sessionPositions[id] ??
                [];
      }

      // Flatten the grouped positions to get the original list of positions
      bool hasPositionBeenEdited(PositionsDetails position, String id) {
        String currentContractorActualStart =
            contractorActualStartControllers[id]?.text ?? '';
        String currentClientActualStart =
            clientActualStartControllers[id]?.text ?? "";
        String currentContractorActualEnd =
            contractorActualEndControllers[id]?.text ?? "";
        String currentClientActualEnd =
            clientActualEndControllers[id]?.text ?? "";
        String currentContractorOT = contractorOtControllers[id]?.text ?? "";
        String currentClientOT = clientOtControllers[id]?.text ?? "";
        String currentContractorDT = contractorDtControllers[id]?.text ?? "";
        String currentClientDT = clientDtControllers[id]?.text ?? "";
        String currentContractorMealPenalty =
            contractorMealPenaltyMap[id] ?? "";
        String currentClientMealPenalty = clientMealPenaltyMap[id] ?? "";
        String currentContractorMidnightOT =
            contractorMidnightOtControllers[id]?.text ?? "";
        String currentClientMidnightOT =
            clientMidnightOtControllers[id]?.text ?? "";

        // Break Times Current Values
        String currentContractorFirstBreak =
            contractorInBreak1Controllers[id]?.text ?? "";
        String currentClientFirstBreak =
            clientInBreak1Controllers[id]?.text ?? "";
        String currentContractorAfterFirstBreakIn =
            contractorOutBreak1Controllers[id]?.text ?? "";
        String currentClientAfterFirstBreakIn =
            clientOutBreak1Controllers[id]?.text ?? "";
        String currentContractorSecondBreak =
            contractorInBreak2Controllers[id]?.text ?? "";
        String currentClientSecondBreak =
            clientInBreak2Controllers[id]?.text ?? "";
        String currentContractorAfterSecondBreakIn =
            contractorOutBreak2Controllers[id]?.text ?? "";
        String currentClientAfterSecondBreakIn =
            clientOutBreak2Controllers[id]?.text ?? "";

        String originalContractorActualStart = CustomWidgets.utcToTimezone(
            position.contractorActualStart?.toString() ?? "",
            eventData.eventTimeZone!);
        String originalClientActualStart = CustomWidgets.utcToTimezone(
            position.actualStart?.toString() ?? "", eventData.eventTimeZone!);
        String originalContractorActualEnd = CustomWidgets.utcToTimezone(
            position.contractorActualEnd?.toString() ?? "",
            eventData.eventTimeZone!);
        String originalClientActualEnd = CustomWidgets.utcToTimezone(
            position.actualEnd?.toString() ?? "", eventData.eventTimeZone!);
        String originalContractorOT = position.contractorOT ?? '';
        String originalClientOT = position.oT ?? '';
        String originalContractorDT = position.contractorDT ?? '';
        String originalClientDT = position.dT ?? '';
        String originalContractorMealPenalty =
            position.contractorMealPenalty ?? 'No';
        String originalClientMealPenalty = position.mealPenalty ?? 'No';
        String originalContractorMidnightOT =
            position.contractorActualMidnightOT ?? '';
        String originalClientMidnightOT = position.actualMidnightOT ?? '';

        // Break Times Original Values
        String originalContractorFirstBreak = CustomWidgets.utcToTimezone(
          position.contractorFirstBreak?.trim() ?? '',
          eventData.eventTimeZone!,
        );
        String originalClientFirstBreak = CustomWidgets.utcToTimezone(
          position.firstBreak?.trim() ?? '',
          eventData.eventTimeZone!,
        );
        String originalContractorAfterFirstBreakIn =
            CustomWidgets.utcToTimezone(
          position.contractorAfterFirstBreakIn?.trim() ?? '',
          eventData.eventTimeZone!,
        );
        String originalClientAfterFirstBreakIn = CustomWidgets.utcToTimezone(
          position.afterFirstBreakIn?.trim() ?? '',
          eventData.eventTimeZone!,
        );
        String originalContractorSecondBreak = CustomWidgets.utcToTimezone(
          position.contractorSecondBreak?.trim() ?? '',
          eventData.eventTimeZone!,
        );
        String originalClientSecondBreak = CustomWidgets.utcToTimezone(
          position.secondBreak?.trim() ?? '',
          eventData.eventTimeZone!,
        );
        String originalContractorAfterSecondBreakIn =
            CustomWidgets.utcToTimezone(
          position.contractorAfterSecondBreakIn?.trim() ??
              position.afterSecondBreakIn?.trim() ??
              '',
          eventData.eventTimeZone!,
        );
        String originalClientAfterSecondBreakIn = CustomWidgets.utcToTimezone(
          position.afterSecondBreakIn?.trim() ?? '',
          eventData.eventTimeZone!,
        );

        return currentContractorActualStart != originalContractorActualStart ||
            currentClientActualStart != originalClientActualStart ||
            currentContractorActualEnd != originalContractorActualEnd ||
            currentClientActualEnd != originalClientActualEnd ||
            currentContractorOT != originalContractorOT ||
            currentClientOT != originalClientOT ||
            currentContractorDT != originalContractorDT ||
            currentClientDT != originalClientDT ||
            currentContractorMealPenalty != originalContractorMealPenalty ||
            currentClientMealPenalty != originalClientMealPenalty ||
            currentContractorMidnightOT != originalContractorMidnightOT ||
            currentClientMidnightOT != originalClientMidnightOT ||
            currentContractorFirstBreak != originalContractorFirstBreak ||
            currentClientFirstBreak != originalClientFirstBreak ||
            currentContractorAfterFirstBreakIn !=
                originalContractorAfterFirstBreakIn ||
            currentClientAfterFirstBreakIn != originalClientAfterFirstBreakIn ||
            currentContractorSecondBreak != originalContractorSecondBreak ||
            currentClientSecondBreak != originalClientSecondBreak ||
            currentContractorAfterSecondBreakIn !=
                originalContractorAfterSecondBreakIn ||
            currentClientAfterSecondBreakIn != originalClientAfterSecondBreakIn;
      }

// Add this method to update edited positions when a field changes
      void updateEditedPosition(String id) {
        final position = allPositions.firstWhere((pos) => pos.sId == id);
        bool isEdited = hasPositionBeenEdited(position, id);
        hasUnsavedChangesMap[id] = isEdited;

        if (isEdited) {
          if (!editedPositions.contains(position)) {
            editedPositions.add(position);
          }
        } else {
          if (editedPositions.contains(position)) {
            editedPositions.remove(position);
          }
        }
      }

      void showUnsavedChangesDialog({VoidCallback? onDiscard}) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => UnsavedChangesDialogContent(
            onDiscard: () {
              editedPositions.clear();
              hasUnsavedChangesMap.clear();
              Navigator.of(context).pop(); // Close dialog
              if (onDiscard != null) {
                onDiscard();
              } else {
                Get.back(); // Default behavior: Leave screen
              }
            },
          ),
        );
      }

      void _wrapWithUnsavedCheck(VoidCallback proceed) {
        if (editedPositions.isNotEmpty) {
          showUnsavedChangesDialog(onDiscard: proceed);
        } else {
          proceed();
        }
      }

      void showDisabledReasonDialog(List<String> reasons) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: blackColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
              side: const BorderSide(color: pinkColor, width: 1),
            ),
            title: const CustomText(
              text: "Cannot Generate PO/TimeSheet",
              textColor: pinkColor,
              fontWeight: FontWeight.bold,
              textSize: 16,
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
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

      return PopScope(
        canPop: editedPositions.isEmpty,
        onPopInvoked: (didPop) {
          if (didPop) return;
          showUnsavedChangesDialog();
        },
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: CustomWidgets.noAppBar(),
          body: KeyboardDismissOnTap(
            child: CustomBackgroundContainer(
              child: Stack(
                children: [
                  SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 10),
                      child: Column(
                        children: [
                          CommonToolBar(
                            onBackPressed: () async {
                              if (editedPositions.isNotEmpty) {
                                showUnsavedChangesDialog();
                                return false; // Prevent immediate pop
                              }
                              return true; // Allow pop if no changes
                            },
                          ),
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
                          //       text:
                          //           "(${Get.find<AdminApprovedEventAndPositionsController>().isAllSessionEnable.value ? "All Session" : sessionData.sessionName})",
                          //       fontWeight: FontWeight.w300,
                          //       textColor: greenColor,
                          //     )
                          //   ],
                          // ),
                          // Row(
                          //   children: [
                          //     const CustomText(
                          //       text: "Positions",
                          //       textColor: whiteColor,
                          //       textSize: 15,
                          //     ),
                          //     const Spacer(),
                          //     InkWell(
                          //       onTapDown: (tapDownDetails) {
                          //         showSessionFilterOption(
                          //             tapDownDetails.globalPosition,
                          //             allPositions,
                          //             _contractorSearchController,
                          //             setState);
                          //       },
                          //       child: Stack(
                          //         clipBehavior: Clip.none,
                          //         children: [
                          //           Container(
                          //             height: 4.h,
                          //             width: 4.h,
                          //             // margin: const EdgeInsets.only(bottom: 5),
                          //             decoration: BoxDecoration(
                          //               gradient: const LinearGradient(
                          //                   colors: [
                          //                     Color(0xFFFF00FF),
                          //                     Color(0xFF8F00FF),
                          //                   ],
                          //                   begin: FractionalOffset(0.0, 0.0),
                          //                   end: FractionalOffset(1.0, 0.0),
                          //                   stops: [0.0, 1.0],
                          //                   tileMode: TileMode.clamp),
                          //               borderRadius: BorderRadius.circular(5),
                          //               border: Border.all(color: whiteColor),
                          //             ),
                          //             child: Center(
                          //               child: Icon(
                          //                 Icons.filter_list,
                          //                 color: whiteColor,
                          //                 size: isTab() ? 3.4.h : 25,
                          //               ),
                          //             ),
                          //           ),
                          //           if (adminSowAndPoController.filterCount > 0)
                          //             Positioned(
                          //               top: -10,
                          //               right: -4,
                          //               child: Container(
                          //                 padding: const EdgeInsets.all(6),
                          //                 decoration: BoxDecoration(
                          //                   shape: BoxShape.circle,
                          //                   color: pinkColor,
                          //                   border: Border.all(color: whiteColor),
                          //                 ),
                          //                 child: CustomText(
                          //                   text: adminSowAndPoController
                          //                       .filterCount
                          //                       .toString(),
                          //                   textSize: 9,
                          //                   textColor: whiteColor,
                          //                 ),
                          //               ),
                          //             ),
                          //         ],
                          //       ),
                          //     ),
                          //     SizedBox(
                          //       width: 2.w,
                          //     ),
                          //     InkWell(
                          //       onTapDown: (tapDownDetails) {
                          //         _showSessionCalenderFilterOption(
                          //             tapDownDetails.globalPosition);
                          //       },
                          //       child: Container(
                          //         height: 4.h,
                          //         width: 4.h,
                          //         // margin: const EdgeInsets.only(bottom: 5),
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
                          //         child: Center(
                          //           child: Icon(
                          //             Icons.calendar_month_rounded,
                          //             color: whiteColor,
                          //             size: isTab() ? 3.4.h : 25,
                          //           ),
                          //         ),
                          //       ),
                          //     ),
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
                            onAddNewTap: () => _wrapWithUnsavedCheck(
                                () => _addPositionDialog(startDate, endDates)),
                            onFilterTap: (tapDownDetails) {
                              showSessionFilterOption(
                                  tapDownDetails.globalPosition,
                                  allPositions,
                                  _contractorSearchController,
                                  setState);
                            },
                            onCalendarTap: (tapDownDetails) {
                              _showSessionCalenderFilterOption(
                                  tapDownDetails.globalPosition);
                            },
                            filterCount: adminSowAndPoController.filterCount,
                          ),
                          SizedBox(
                            height: 1.h,
                          ),

                          // Select All Checkbox
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              CheckboxHelper.buildSelectAllCheckboxSimple(
                                isAllSelected: buildYourEventController
                                    .isAllPositionEnable.value,
                                onChanged: (value) {
                                  setState(() {
                                    buildYourEventController
                                        .isAllPositionEnable.value = value;
                                    if (value) {
                                      buildYourEventController
                                          .positionsSelection
                                          .addAll(
                                        positionsDetailsList.where((e) =>
                                            !buildYourEventController
                                                .positionsSelection
                                                .contains(e)),
                                      );
                                    } else {
                                      buildYourEventController
                                          .positionsSelection
                                          .clear();
                                    }
                                  });
                                },
                              ),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              // Action Buttons (only show when positions are selected)
                              if (buildYourEventController
                                      .isAllPositionEnable.value ||
                                  buildYourEventController
                                      .positionsSelection.isNotEmpty)
                                Row(
                                  children: [
                                    // Travel Day Button
                                    if (!buildYourEventController
                                        .positionsSelection
                                        .any((position) =>
                                            position.isBackupPosition == true))
                                      PositionActionsHelper
                                          .buildTravelDayButtonSimple(
                                        context: context,
                                        selectedPositions:
                                            buildYourEventController
                                                .positionsSelection,
                                        eventData: eventData,
                                        sessionData: sessionData,
                                        eventId: eventId,
                                        onUpdateSelectedPositions: () {
                                          _updateSelectedPositionsWithFreshData(
                                              buildYourEventController
                                                  .positionsSelection
                                                  .toList());
                                        },
                                        onTap: () => _wrapWithUnsavedCheck(
                                          () => PositionActionsHelper
                                              .handleTravelDayActionSimple(
                                            context: context,
                                            selectedPositions:
                                                buildYourEventController
                                                    .positionsSelection,
                                            eventData: eventData,
                                            sessionData: sessionData,
                                            eventId: eventId,
                                            onUpdateSelectedPositions: () {
                                              _updateSelectedPositionsWithFreshData(
                                                  buildYourEventController
                                                      .positionsSelection
                                                      .toList());
                                            },
                                          ),
                                        ),
                                      ),
                                    if (!buildYourEventController
                                        .positionsSelection
                                        .any((position) =>
                                            position.isBackupPosition == true))
                                      SizedBox(width: 2.w),

                                    // Assign Contractor Button
                                    ActionButtonHelper
                                        .buildAssignContractorButton(
                                      onTap: () => _wrapWithUnsavedCheck(() {
                                        showMutipleAssignContractorDialog(
                                          sessionName:
                                              sessionData.sessionName ?? "",
                                          eventId: eventId ?? "",
                                          sessionId: sessionData.sId ?? "",
                                        );
                                      }),
                                    ),
                                    SizedBox(width: 3.w),

                                    // Edit Positions Widget
                                    PositionActionsHelper
                                        .buildManagePositionsWidgetSimple(
                                      selectedPositions:
                                          buildYourEventController
                                              .positionsSelection,
                                      sessionData: sessionData,
                                      eventId: eventId,
                                      wrapOnTap: (defaultOnTap) =>
                                          _wrapWithUnsavedCheck(defaultOnTap),
                                    ),
                                    SizedBox(width: 2.w),

                                    // Delete Button
                                    ActionButtonHelper.buildDeleteButton(
                                      onTap: () => _wrapWithUnsavedCheck(() {
                                        CustomAlertDialog
                                            .showDelayedDeleteDialog(
                                          color: redColor,
                                          onTap: () {
                                            hitDeletePositionApi(
                                                buildYourEventController
                                                    .positionsSelection);
                                          },
                                          title: "Warning",
                                          subTitle:
                                              "Are you sure, you want to delete these selected positions?",
                                        );
                                      }),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                          SizedBox(
                            height: 1.5.h,
                          ),
                          // Row(
                          //   mainAxisAlignment: MainAxisAlignment.end,
                          //   children: const [
                          //     // SizedBox(
                          //     //   width: 2.w,
                          //     // ),
                          //     // ThreeDotsButton(
                          //     //     height: 4.h,
                          //     //     width: 4.h,
                          //     //     onTapDown: (tapDownDetails) {
                          //     //       final offset = tapDownDetails.globalPosition;
                          //     //       showMenu(
                          //     //           context: context,
                          //     //           position: RelativeRect.fromLTRB(
                          //     //               offset.dx, offset.dy, offset.dx, offset.dy),
                          //     //           color: blackColor,
                          //     //           items: [
                          //     //             PopupMenuItem(
                          //     //               onTap: () async {
                          //     //                 List<PositionsDetails> editedPositions =
                          //     //                     [];
                          //     //                 for (int i = 0;
                          //     //                     i < allPositions.length;
                          //     //                     i++) {
                          //     //                   if (hasPositionBeenEdited(
                          //     //                       allPositions[i], i)) {
                          //     //                     editedPositions.add(allPositions[i]);
                          //     //                   }
                          //     //                 }

                          //     //                 if (editedPositions.isNotEmpty) {
                          //     //                   await updateMulSessionsPositionApi(
                          //     //                       editedPositions,
                          //     //                       allPositions,
                          //     //                       sessionData.sId ?? "");
                          //     //                 } else {
                          //     //                   CustomWidgets.errorSnackBar(
                          //     //                       content: "No changes detected");
                          //     //                 }
                          //     //               },
                          //     //               child: CustomText(
                          //     //                 text: "Save All Edits",
                          //     //                 textColor: whiteColor,
                          //     //                 textSize: 10,
                          //     //               ),
                          //     //             ),
                          //     //           ]);
                          //     //     }),
                          //   ],
                          // ),
                          // ListView.builder(
                          //     physics: const NeverScrollableScrollPhysics(),
                          //     shrinkWrap: true,
                          //     itemCount: groupByDate(
                          //       Get.find<AdminApprovedEventAndPositionsController>()
                          //               .isAllSessionEnable
                          //               .value
                          //           ? Get.find<
                          //                   AdminApprovedEventAndPositionsController>()
                          //               .sessionPositions
                          //               .values
                          //               .expand((list) => list)
                          //               .toList()
                          //           : Get.find<AdminApprovedEventAndPositionsController>()
                          //                   .sessionPositions[id] ??
                          //               [],
                          //     ).keys.length,
                          //     itemBuilder: (context, index) {
                          //       final groupedPositions = groupByDate(
                          //         Get.find<AdminApprovedEventAndPositionsController>()
                          //                 .isAllSessionEnable
                          //                 .value
                          //             ? Get.find<
                          //                     AdminApprovedEventAndPositionsController>()
                          //                 .sessionPositions
                          //                 .values
                          //                 .expand((list) => list)
                          //                 .toList()
                          //             : Get.find<AdminApprovedEventAndPositionsController>()
                          //                     .sessionPositions[id] ??
                          //                 [],
                          //       );

                          //       String currentDate =
                          //           groupedPositions.keys.elementAt(index);
                          //       List<PositionsDetails> positions =
                          //           groupedPositions[currentDate] ?? [];

                          //       // // Check if any positions in this date group match filters
                          //       // DateTime parsedDate;
                          //       // try {
                          //       //   parsedDate = DateFormat('E MM/dd/yyyy')
                          //       //       .parse(currentDate);
                          //       // } catch (e) {
                          //       //   parsedDate =
                          //       //       DateFormat('yyyy-MM-dd').parse(currentDate);
                          //       // }

                          //       // if (!_hasVisiblePositions(
                          //       //     parsedDate, groupedPositions)) {
                          //       //   return const SizedBox
                          //       //       .shrink(); // Hide entire date section
                          //       // }

                          //       positions.sort((a, b) {
                          //         if (a.startDate != null &&
                          //             b.startDate != null) {
                          //           return a.startDate!.compareTo(b.startDate!);
                          //         } else {
                          //           return 0;
                          //         }
                          //       });

                          //       // Filter positions based on date/position/contractor filters
                          //       List<PositionsDetails> filteredPositions =
                          //           positions.where((position) {
                          //         DateFormat dateFormat1 =
                          //             DateFormat('E MM/dd/yyyy');
                          //         DateFormat dateFormat2 =
                          //             DateFormat('yyyy-MM-dd');

                          //         DateTime? positionStartDate;
                          //         try {
                          //           positionStartDate = position.startDate != null
                          //               ? dateFormat1.parse(position.startDate!)
                          //               : null;
                          //         } catch (e) {
                          //           positionStartDate = position.startDate != null
                          //               ? dateFormat2.parse(position.startDate!)
                          //               : null;
                          //         }

                          //         DateTime? filterStartDate =
                          //             eventStartDateController.text.isNotEmpty
                          //                 ? dateFormat1.parse(
                          //                     eventStartDateController.text)
                          //                 : null;
                          //         DateTime? filterEndDate =
                          //             eventEndDateController.text.isNotEmpty
                          //                 ? dateFormat1
                          //                     .parse(eventEndDateController.text)
                          //                 : null;

                          //         bool matchesDate = true;
                          //         if (positionStartDate != null) {
                          //           if (filterStartDate != null &&
                          //               filterEndDate != null) {
                          //             matchesDate = (positionStartDate
                          //                         .isAfter(filterStartDate) ||
                          //                     positionStartDate.isAtSameMomentAs(
                          //                         filterStartDate)) &&
                          //                 (positionStartDate
                          //                         .isBefore(filterEndDate) ||
                          //                     positionStartDate.isAtSameMomentAs(
                          //                         filterEndDate));
                          //           } else if (filterStartDate != null) {
                          //             matchesDate = positionStartDate
                          //                     .isAfter(filterStartDate) ||
                          //                 positionStartDate
                          //                     .isAtSameMomentAs(filterStartDate);
                          //           } else if (filterEndDate != null) {
                          //             matchesDate = positionStartDate
                          //                     .isBefore(filterEndDate) ||
                          //                 positionStartDate
                          //                     .isAtSameMomentAs(filterEndDate);
                          //           }
                          //         }

                          //         bool matchesPosition = adminSowAndPoController
                          //                 .filterPositionName.value.isEmpty ||
                          //             position.positionName ==
                          //                 adminSowAndPoController
                          //                     .filterPositionName.value;
                          //         bool matchesContractor = adminSowAndPoController
                          //                 .filterContractorName.value.isEmpty ||
                          //             (position.assignedContractor != null &&
                          //                 getContractorDisplayName(
                          //                         position.assignedContractor) ==
                          //                     adminSowAndPoController
                          //                         .filterContractorName.value);

                          //         if (adminSowAndPoController
                          //                 .filterPositionName.value.isNotEmpty &&
                          //             adminSowAndPoController.filterContractorName
                          //                 .value.isNotEmpty) {
                          //           return matchesPosition &&
                          //               matchesContractor &&
                          //               matchesDate;
                          //         } else if (adminSowAndPoController
                          //             .filterPositionName.value.isNotEmpty) {
                          //           return matchesPosition && matchesDate;
                          //         } else if (adminSowAndPoController
                          //             .filterContractorName.value.isNotEmpty) {
                          //           return matchesContractor && matchesDate;
                          //         } else {
                          //           return matchesDate;
                          //         }
                          //       }).toList();

                          //       return Column(
                          //         crossAxisAlignment: CrossAxisAlignment.start,
                          //         children: [
                          //           // Date Expansion Header
                          //           PositionHeaderHelper.buildDateExpansionHeader(
                          //             date: currentDate,
                          //             isExpanded:
                          //                 dateExpansionStates[currentDate] ??
                          //                     true,
                          //             onTap: () {
                          //               setState(() {
                          //                 dateExpansionStates[currentDate] =
                          //                     !(dateExpansionStates[
                          //                             currentDate] ??
                          //                         true);
                          //               });
                          //             },
                          //           ),
                          //           SizedBox(height: 1.5.h),
                          ListView.builder(
                              physics: const NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              itemCount: groupByDate(
                                Get.find<AdminApprovedEventAndPositionsController>()
                                        .isAllSessionEnable
                                        .value
                                    ? Get.find<
                                            AdminApprovedEventAndPositionsController>()
                                        .sessionPositions
                                        .values
                                        .expand((list) => list)
                                        .toList()
                                    : Get.find<AdminApprovedEventAndPositionsController>()
                                            .sessionPositions[id] ??
                                        [],
                              ).keys.length,
                              itemBuilder: (context, index) {
                                final groupedPositions = groupByDate(
                                  Get.find<AdminApprovedEventAndPositionsController>()
                                          .isAllSessionEnable
                                          .value
                                      ? Get.find<
                                              AdminApprovedEventAndPositionsController>()
                                          .sessionPositions
                                          .values
                                          .expand((list) => list)
                                          .toList()
                                      : Get.find<AdminApprovedEventAndPositionsController>()
                                              .sessionPositions[id] ??
                                          [],
                                );

                                // Sort dates in ascending order
                                List<String> sortedDates =
                                    groupedPositions.keys.toList()..sort();

                                String currentDate = sortedDates[index];

                                // Check if this date has any visible positions
                                if (!_hasVisiblePositions(
                                    currentDate, groupedPositions)) {
                                  return const SizedBox
                                      .shrink(); // Hide entire date section
                                }

                                List<PositionsDetails> positions =
                                    groupedPositions[currentDate] ?? [];

                                positions.sort((a, b) {
                                  int nameComp = (a.positionName ?? '')
                                      .compareTo(b.positionName ?? '');
                                  if (nameComp != 0) return nameComp;

                                  return (a.positionOrder ?? 0)
                                      .compareTo(b.positionOrder ?? 0);
                                });

                                // Filter positions based on date/position/contractor filters
                                List<PositionsDetails> filteredPositions =
                                    positions.where((position) {
                                  return _positionMatchesFilters(position);
                                }).toList();

                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Date Expansion Header
                                    PositionHeaderHelper
                                        .buildDateExpansionHeader(
                                      date: currentDate,
                                      isExpanded:
                                          dateExpansionStates[currentDate] ??
                                              true,
                                      onTap: () {
                                        setState(() {
                                          dateExpansionStates[currentDate] =
                                              !(dateExpansionStates[
                                                      currentDate] ??
                                                  true);
                                        });
                                      },
                                    ),
                                    SizedBox(height: 1.5.h),

                                    // Show positions only if expanded
                                    if (dateExpansionStates[currentDate] ??
                                        true)
                                      ListView.builder(
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          shrinkWrap: true,
                                          itemCount: filteredPositions.length,
                                          itemBuilder: (context, posIndex) {
                                            final positionsDetails =
                                                filteredPositions[posIndex];
                                            String posId =
                                                positionsDetails.sId ?? '';
                                            // if (!_positionMatchesFilters(
                                            //     positionsDetails)) {
                                            //   return const SizedBox
                                            //       .shrink(); // Hide position if doesn't match filters
                                            // }
                                            int allPositionsIndex = allPositions
                                                .indexOf(positionsDetails);
                                            if (posId.isEmpty)
                                              return const SizedBox.shrink();
                                            bool isExpanded =
                                                expandedListMap[posId] ?? false;
                                            bool showClientFields =
                                                isClientAndConPosTermsDifferent(
                                              pos: positionsDetails,
                                              isCalifornia: eventData.terms
                                                      ?.californiaContractorPO_SOW ??
                                                  false,
                                            );

                                            String termsString =
                                                GetTermsShortString()
                                                    .getShortTermsString(
                                                        positionsDetails,
                                                        eventTerms:
                                                            eventData.terms ??
                                                                Terms(),
                                                        eventTimeZone: eventData
                                                                .eventTimeZone ??
                                                            "UTC");
                                            final clientIsYes =
                                                clientMealPenaltyMap[posId] ==
                                                    "Yes";
                                            final contractorIsYes =
                                                contractorMealPenaltyMap[
                                                        posId] ==
                                                    "Yes";
                                            return Container(
                                              width: double.infinity,
                                              margin: const EdgeInsets.only(
                                                  bottom: 8),
                                              decoration: BoxDecoration(
                                                  border: Border.all(
                                                      color: whiteColor),
                                                  color: ((positionsDetails
                                                                  .isContractorChanged ??
                                                              false) ||
                                                          (positionsDetails
                                                                  .isShiftEditedAfterPOSent ??
                                                              false))
                                                      ? pinkColor
                                                          .withOpacity(0.2)
                                                      : positionsDetails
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
                                                    padding:
                                                        const EdgeInsets.all(
                                                            10),
                                                    child: Column(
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
                                                                      // InkWell(
                                                                      //   onTap: () {
                                                                      //     if (positionsDetails
                                                                      //             .assignedContractor ==
                                                                      //         null) {
                                                                      //       _showAlertDialog(
                                                                      //           positionsDetails.positionName!);
                                                                      //     } else {
                                                                      //       setState(
                                                                      //           () {
                                                                      //         selectedPositionsMap[posId] =
                                                                      //             !selectedPositionsMap[posId]!;
                                                                      //       });
                                                                      //     }
                                                                      //   },
                                                                      //   child: selectedPositionsMap[posId] ==
                                                                      //           true
                                                                      //       ? Image(
                                                                      //           image:
                                                                      //               const AssetImage("assets/images/ic_pink_check_box.png"),
                                                                      //           height:
                                                                      //               2.5.h,
                                                                      //         )
                                                                      //       : Container(
                                                                      //           height:
                                                                      //               2.5.h,
                                                                      //           width:
                                                                      //               2.5.h,
                                                                      //           decoration:
                                                                      //               BoxDecoration(border: Border.all(color: pinkColor), borderRadius: BorderRadius.circular(4)),
                                                                      //         ),
                                                                      // ),
                                                                      Padding(
                                                                        padding: const EdgeInsets
                                                                            .only(
                                                                            top:
                                                                                10.0),
                                                                        child:
                                                                            InkWell(
                                                                          onTap:
                                                                              () {
                                                                            bool
                                                                                isSelected =
                                                                                buildYourEventController.positionsSelection.contains(positionsDetails);
                                                                            if (isSelected) {
                                                                              buildYourEventController.positionsSelection.remove(positionsDetails);
                                                                            } else {
                                                                              buildYourEventController.positionsSelection.add(positionsDetails);
                                                                            }
                                                                            buildYourEventController.isAllPositionEnable.value =
                                                                                buildYourEventController.positionsSelection.length == positionsDetailsList.length;
                                                                          },
                                                                          child: buildYourEventController.positionsSelection.contains(positionsDetails)
                                                                              ? Image(image: const AssetImage("assets/images/ic_pink_check_box.png"), height: 3.h)
                                                                              : Container(
                                                                                  height: 2.5.h,
                                                                                  width: 2.5.h,
                                                                                  decoration: BoxDecoration(
                                                                                    border: Border.all(color: pinkColor),
                                                                                    borderRadius: BorderRadius.circular(4),
                                                                                  ),
                                                                                ),
                                                                        ),
                                                                      ),
                                                                      SizedBox(
                                                                        width:
                                                                            1.5.h,
                                                                      ),
                                                                      Expanded(
                                                                        // flex: 2,
                                                                        child:
                                                                            Column(
                                                                          crossAxisAlignment:
                                                                              CrossAxisAlignment.start,
                                                                          children: [
                                                                            Row(
                                                                              children: [
                                                                                Flexible(
                                                                                  child: PositionWidgetHelper.buildPositionNameWithAction(
                                                                                    context: context,
                                                                                    positionsDetails: positionsDetails,
                                                                                    eventId: eventId,
                                                                                    sessionId: id,
                                                                                    onDoubleAction: (proceed) => _wrapWithUnsavedCheck(proceed),
                                                                                  ),
                                                                                  // GestureDetector(
                                                                                  //   onDoubleTapDown: (TapDownDetails details) {
                                                                                  //     if (positionsDetails.isBackupPosition == true) {
                                                                                  //       return;
                                                                                  //     } else {
                                                                                  //       PositionActionsPopupHelper.showPopup(
                                                                                  //         context: context,
                                                                                  //         tapPosition: details.globalPosition,
                                                                                  //         positionsDetails: positionsDetails,
                                                                                  //         eventId: eventId,
                                                                                  //       );
                                                                                  //     }
                                                                                  //   },
                                                                                  //   onDoubleTap: () {},
                                                                                  //   child: CustomText(
                                                                                  //     text: "${positionsDetails.positionName ?? ""}"
                                                                                  //         "${positionsDetails.positionOrder != 0 ? " -${positionsDetails.positionOrder}" : ""}",
                                                                                  //     textColor: whiteColor,
                                                                                  //     textSize: 10,
                                                                                  //   ),
                                                                                  // ),
                                                                                ),
                                                                                // SizedBox(
                                                                                //   width: 1.5.h,
                                                                                // ),
                                                                                if (positionsDetails.traveldayDetails != null)
                                                                                  Padding(
                                                                                    padding: const EdgeInsets.only(right: 4, bottom: 4),
                                                                                    child: InkWell(
                                                                                      onTap: () => _wrapWithUnsavedCheck(() async {
                                                                                        final travelDayController = Get.put(TravelDayController());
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
                                                                                      }),
                                                                                      child: Image(image: const AssetImage("assets/images/calendar_aeroplane.png"), height: 3.h, color: whiteColor),
                                                                                    ),
                                                                                  ),
                                                                                SizedBox(
                                                                                  width: 1.0.h,
                                                                                ),
                                                                                if (PositionBadgeHelper.shouldShowFullDayBadge(
                                                                                  isFullDay: positionsDetails.isFullDay ?? false,
                                                                                  isHalfDay: (positionsDetails.isHalfdayHours?.value ?? false) ? (((positionsDetails.positionTerms?.clientHalfDayInc ?? eventData.terms?.clientHalfDayInc ?? false) && (positionsDetails.positionTerms?.contractorHalfDayInc ?? eventData.terms?.contractorHalfDayInc ?? false))) : false,
                                                                                  isHourlyRate: ((positionsDetails.positionTerms?.clientHourlyRate ?? eventData.terms?.clientHourlyRate ?? false) && (positionsDetails.positionTerms?.contractorHourlyRate ?? eventData.terms?.contractorHourlyRate ?? false)),
                                                                                ))
                                                                                  PositionBadgeHelper.fullDayBadge(context),
                                                                              ],
                                                                            ),
                                                                            PositionWidgetHelper.buildPositionTimeRow(
                                                                              positionsDetails: positionsDetails,
                                                                              eventData: eventData,
                                                                            ),
                                                                            // Row(
                                                                            //   crossAxisAlignment:
                                                                            //       CrossAxisAlignment.end,
                                                                            //   children: [
                                                                            //     if (positionsDetails.timeIn == "TBD" || positionsDetails.timeOut == "TBD")
                                                                            //       CustomText(
                                                                            //         text: "${CustomWidgets.formattedStringDates(positionsDetails.startDate ?? "")} TBD (${positionsDetails.numberOfHours ?? ""} Hours)",
                                                                            //         textColor: whiteColor,
                                                                            //         textSize: isTab() ? 9 : 8,
                                                                            //       )
                                                                            //     else
                                                                            //       CustomText(
                                                                            //         text: "${CustomWidgets.formattedStringDates(positionsDetails.startDate ?? "")}\n${CustomWidgets.utcToTimezone(positionsDetails.timeIn ?? "", eventData.eventTimeZone ?? "UTC")} - ${CustomWidgets.utcToTimezone(positionsDetails.timeOut ?? "", eventData.eventTimeZone ?? "UTC")}",
                                                                            //         textColor: whiteColor,
                                                                            //         textSize: isTab() ? 9 : 8,
                                                                            //       ),
                                                                            //     SizedBox(
                                                                            //       width: 2.w,
                                                                            //     ),
                                                                            //     if (positionsDetails.overNightShift == true)
                                                                            //       const OverNightIcon()
                                                                            //   ],
                                                                            // ),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                      Expanded(
                                                                        child:
                                                                            Row(
                                                                          mainAxisAlignment:
                                                                              MainAxisAlignment.end,
                                                                          children: [
                                                                            Column(
                                                                              crossAxisAlignment: CrossAxisAlignment.end,
                                                                              children: [
                                                                                Row(
                                                                                  children: [
                                                                                    CustomText(
                                                                                      text: "Complexity: ",
                                                                                      textColor: whiteColor.withAlpha(90),
                                                                                      textSize: isTab() ? 9 : 10,
                                                                                    ),
                                                                                    CustomText(
                                                                                      text: positionsDetails.complexity ?? "",
                                                                                      textColor: whiteColor,
                                                                                      textSize: isTab() ? 9 : 10,
                                                                                    )
                                                                                  ],
                                                                                ),
                                                                                Row(
                                                                                  children: [
                                                                                    CustomText(
                                                                                      text: "MP/WA: ",
                                                                                      textColor: whiteColor.withAlpha(90),
                                                                                      textSize: isTab() ? 9 : 10,
                                                                                    ),
                                                                                    CustomText(
                                                                                      text: positionsDetails.selectOption == "meal provided"
                                                                                          ? "MP"
                                                                                          : positionsDetails.selectOption == "1 hour walk away"
                                                                                              ? "WA"
                                                                                              : "NA",
                                                                                      textColor: whiteColor,
                                                                                      textSize: isTab() ? 9 : 10,
                                                                                    )
                                                                                  ],
                                                                                ),
                                                                                Row(
                                                                                  children: [
                                                                                    CustomText(
                                                                                      text: "Attire: ",
                                                                                      textColor: whiteColor.withAlpha(90),
                                                                                      textSize: isTab() ? 9 : 10,
                                                                                    ),
                                                                                    CustomText(
                                                                                      text: positionsDetails.attire ?? "",
                                                                                      textColor: whiteColor,
                                                                                      textSize: isTab() ? 9 : 10,
                                                                                    )
                                                                                  ],
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                  SizedBox(
                                                                    height: 1.h,
                                                                  ),
                                                                  Row(
                                                                    children: [
                                                                      const CustomText(
                                                                        text:
                                                                            "Assigned Contractor : ",
                                                                        textColor:
                                                                            whiteColor,
                                                                        textSize:
                                                                            10,
                                                                      ),
                                                                      Expanded(
                                                                        child: positionsDetails.outSourceContractorId !=
                                                                                null
                                                                            ? buildContractorInfo(context,
                                                                                positionsDetails.outSourceContractorId,
                                                                                eventId:
                                                                                    eventId)
                                                                            : buildContractorInfo(context,
                                                                                positionsDetails.assignedContractor,
                                                                                isFlagged: positionsDetails.assignedContractor?.isContractorFlagged ?? false,
                                                                                isRestricted: positionsDetails.assignedContractor?.isContractorRestricted ?? false,
                                                                                eventId: eventId),
                                                                      ),
                                                                    ],
                                                                  ),

                                                                  // positionsDetails
                                                                  //             .outSourceContractorId !=
                                                                  //         null
                                                                  //     ? buildContractorInfo(
                                                                  //         context,
                                                                  //         positionsDetails
                                                                  //             .outSourceContractorId,
                                                                  //         isAssignedText:
                                                                  //             true,
                                                                  //       )
                                                                  //     // ? InkWell(
                                                                  //     //     onTapDown:
                                                                  //     //         (TapDownDetails
                                                                  //     //             details) {
                                                                  //     //       final RenderBox
                                                                  //     //           overlay =
                                                                  //     //           Overlay.of(context).context.findRenderObject()
                                                                  //     //               as RenderBox;

                                                                  //     //       showMenu(
                                                                  //     //         color:
                                                                  //     //             blackColor,
                                                                  //     //         position:
                                                                  //     //             RelativeRect.fromRect(
                                                                  //     //           details.globalPosition &
                                                                  //     //               const Size(40, 40),
                                                                  //     //           Offset.zero &
                                                                  //     //               overlay.size,
                                                                  //     //         ),
                                                                  //     //         context:
                                                                  //     //             context,
                                                                  //     //         items: [
                                                                  //     //           PopupMenuItem(
                                                                  //     //             height: 200,
                                                                  //     //             child: Container(
                                                                  //     //               width: 250,
                                                                  //     //               padding: const EdgeInsets.all(12),
                                                                  //     //               decoration: BoxDecoration(
                                                                  //     //                 color: blackColor,
                                                                  //     //                 borderRadius: BorderRadius.circular(8),
                                                                  //     //                 border: Border.all(color: pinkColor, width: 1),
                                                                  //     //               ),
                                                                  //     //               child: Column(
                                                                  //     //                 crossAxisAlignment: CrossAxisAlignment.start,
                                                                  //     //                 mainAxisSize: MainAxisSize.min,
                                                                  //     //                 children: [
                                                                  //     //                   const CustomText(
                                                                  //     //                     text: "Contact Info",
                                                                  //     //                     textColor: whiteColor,
                                                                  //     //                     textSize: 14,
                                                                  //     //                     fontWeight: FontWeight.bold,
                                                                  //     //                   ),
                                                                  //     //                   Container(
                                                                  //     //                     height: 1,
                                                                  //     //                     color: whiteColor,
                                                                  //     //                     margin: const EdgeInsets.symmetric(vertical: 8),
                                                                  //     //                   ),
                                                                  //     //                   const SizedBox(height: 8),
                                                                  //     //                   RichText(
                                                                  //     //                     text: TextSpan(
                                                                  //     //                       children: [
                                                                  //     //                         const TextSpan(
                                                                  //     //                           text: "Name : ",
                                                                  //     //                           style: TextStyle(
                                                                  //     //                             color: pinkColor,
                                                                  //     //                             fontSize: 12,
                                                                  //     //                             fontWeight: FontWeight.w500,
                                                                  //     //                           ),
                                                                  //     //                         ),
                                                                  //     //                         TextSpan(
                                                                  //     //                           text: "${positionsDetails.outSourceContractorId?.firstName ?? "N/A"} ${positionsDetails.outSourceContractorId?.lastName ?? ""}".trim(),
                                                                  //     //                           style: const TextStyle(
                                                                  //     //                             color: whiteColor,
                                                                  //     //                             fontSize: 12,
                                                                  //     //                             fontWeight: FontWeight.w300,
                                                                  //     //                           ),
                                                                  //     //                         ),
                                                                  //     //                       ],
                                                                  //     //                     ),
                                                                  //     //                   ),
                                                                  //     //                   const SizedBox(height: 8),
                                                                  //     //                   RichText(
                                                                  //     //                     text: TextSpan(
                                                                  //     //                       children: [
                                                                  //     //                         const TextSpan(
                                                                  //     //                           text: "Email : ",
                                                                  //     //                           style: TextStyle(
                                                                  //     //                             color: pinkColor,
                                                                  //     //                             fontSize: 12,
                                                                  //     //                             fontWeight: FontWeight.w500,
                                                                  //     //                           ),
                                                                  //     //                         ),
                                                                  //     //                         TextSpan(
                                                                  //     //                           text: positionsDetails.outSourceContractorId?.email ?? "N/A",
                                                                  //     //                           style: const TextStyle(
                                                                  //     //                             color: whiteColor,
                                                                  //     //                             fontSize: 12,
                                                                  //     //                             fontWeight: FontWeight.w300,
                                                                  //     //                           ),
                                                                  //     //                         ),
                                                                  //     //                       ],
                                                                  //     //                     ),
                                                                  //     //                   ),
                                                                  //     //                   const SizedBox(height: 8),
                                                                  //     //                   RichText(
                                                                  //     //                     text: TextSpan(
                                                                  //     //                       children: [
                                                                  //     //                         const TextSpan(
                                                                  //     //                           text: "Mobile : ",
                                                                  //     //                           style: TextStyle(
                                                                  //     //                             color: pinkColor,
                                                                  //     //                             fontSize: 12,
                                                                  //     //                             fontWeight: FontWeight.w500,
                                                                  //     //                           ),
                                                                  //     //                         ),
                                                                  //     //                         TextSpan(
                                                                  //     //                           text: positionsDetails.outSourceContractorId?.mobile != null ? CustomWidgets.formatMobileNumber(positionsDetails.outSourceContractorId!.mobile!) : "N/A",
                                                                  //     //                           style: const TextStyle(
                                                                  //     //                             color: whiteColor,
                                                                  //     //                             fontSize: 12,
                                                                  //     //                             fontWeight: FontWeight.w300,
                                                                  //     //                           ),
                                                                  //     //                         ),
                                                                  //     //                       ],
                                                                  //     //                     ),
                                                                  //     //                   ),
                                                                  //     //                 ],
                                                                  //     //               ),
                                                                  //     //             ),
                                                                  //     //           ),
                                                                  //     //         ],
                                                                  //     //       );
                                                                  //     //     },
                                                                  //     //     child:
                                                                  //     //         CustomText(
                                                                  //     //       text: "Assigned Contractor: ${positionsDetails.outSourceContractorId?.firstName ?? "N/A"}${positionsDetails.outSourceContractorId?.middleName != null ? " ${positionsDetails.outSourceContractorId!.middleName!}" : " "} ${positionsDetails.outSourceContractorId?.lastName ?? ""}"
                                                                  //     //           .trim(),
                                                                  //     //       textColor:
                                                                  //     //           whiteColor,
                                                                  //     //       textSize:
                                                                  //     //           10,
                                                                  //     //       underline:
                                                                  //     //           true,
                                                                  //     //     ),
                                                                  //     //   )
                                                                  //     : positionsDetails.assignedContractor ==
                                                                  //             null
                                                                  //         ? const CustomText(
                                                                  //             text:
                                                                  //                 "Assigned Contractor: N/A",
                                                                  //             textColor:
                                                                  //                 Colors.grey,
                                                                  //             textSize:
                                                                  //                 10,
                                                                  //             underline:
                                                                  //                 false,
                                                                  //           )
                                                                  //         : buildContractorInfo(
                                                                  //             context,
                                                                  //             positionsDetails
                                                                  //                 .assignedContractor,
                                                                  //             isAssignedText:
                                                                  //                 true),
                                                                  // : InkWell(
                                                                  //     onTapDown:
                                                                  //         (TapDownDetails details) {
                                                                  //       final RenderBox
                                                                  //           overlay =
                                                                  //           Overlay.of(context).context.findRenderObject() as RenderBox;

                                                                  //       showMenu(
                                                                  //         color: blackColor,
                                                                  //         position: RelativeRect.fromRect(
                                                                  //           details.globalPosition & const Size(40, 40),
                                                                  //           Offset.zero & overlay.size,
                                                                  //         ),
                                                                  //         context: context,
                                                                  //         items: [
                                                                  //           PopupMenuItem(
                                                                  //             height: 200, // Increased height to accommodate new layout
                                                                  //             child: Container(
                                                                  //               width: 250,
                                                                  //               padding: const EdgeInsets.all(12),
                                                                  //               decoration: BoxDecoration(
                                                                  //                 color: blackColor,
                                                                  //                 borderRadius: BorderRadius.circular(8),
                                                                  //                 border: Border.all(color: pinkColor, width: 1),
                                                                  //               ),
                                                                  //               child: Column(
                                                                  //                 crossAxisAlignment: CrossAxisAlignment.start,
                                                                  //                 mainAxisSize: MainAxisSize.min,
                                                                  //                 children: [
                                                                  //                   const CustomText(
                                                                  //                     text: "Contact Information",
                                                                  //                     textColor: whiteColor,
                                                                  //                     textSize: 14,
                                                                  //                     fontWeight: FontWeight.bold,
                                                                  //                   ),
                                                                  //                   Container(
                                                                  //                     height: 1,
                                                                  //                     color: whiteColor,
                                                                  //                     margin: const EdgeInsets.symmetric(vertical: 8),
                                                                  //                   ),
                                                                  //                   const SizedBox(height: 8),
                                                                  //                   RichText(
                                                                  //                     text: TextSpan(
                                                                  //                       children: [
                                                                  //                         const TextSpan(
                                                                  //                           text: "Name : ",
                                                                  //                           style: TextStyle(
                                                                  //                             color: pinkColor,
                                                                  //                             fontSize: 12,
                                                                  //                             fontWeight: FontWeight.w500,
                                                                  //                           ),
                                                                  //                         ),
                                                                  //                         TextSpan(
                                                                  //                           text: (positionsDetails.assignedContractor?.preferredName != null && positionsDetails.assignedContractor!.preferredName!.isNotEmpty) ? positionsDetails.assignedContractor!.preferredName! : "${positionsDetails.assignedContractor?.firstName ?? "N/A"}${positionsDetails.assignedContractor?.middleName != null ? " ${positionsDetails.assignedContractor!.middleName!} " : " "} ${positionsDetails.assignedContractor?.lastName ?? ""}".trim(),
                                                                  //                           style: const TextStyle(
                                                                  //                             color: whiteColor,
                                                                  //                             fontSize: 12,
                                                                  //                             fontWeight: FontWeight.w300,
                                                                  //                           ),
                                                                  //                         ),
                                                                  //                       ],
                                                                  //                     ),
                                                                  //                   ),
                                                                  //                   const SizedBox(height: 8),
                                                                  //                   RichText(
                                                                  //                     text: TextSpan(
                                                                  //                       children: [
                                                                  //                         const TextSpan(
                                                                  //                           text: "Email : ",
                                                                  //                           style: TextStyle(
                                                                  //                             color: pinkColor,
                                                                  //                             fontSize: 12,
                                                                  //                             fontWeight: FontWeight.w500,
                                                                  //                           ),
                                                                  //                         ),
                                                                  //                         TextSpan(
                                                                  //                           text: positionsDetails.assignedContractor?.email ?? "N/A",
                                                                  //                           style: const TextStyle(
                                                                  //                             color: whiteColor,
                                                                  //                             fontSize: 12,
                                                                  //                             fontWeight: FontWeight.w300,
                                                                  //                           ),
                                                                  //                         ),
                                                                  //                       ],
                                                                  //                     ),
                                                                  //                   ),
                                                                  //                   const SizedBox(height: 8),
                                                                  //                   RichText(
                                                                  //                     text: TextSpan(
                                                                  //                       children: [
                                                                  //                         const TextSpan(
                                                                  //                           text: "Mobile : ",
                                                                  //                           style: TextStyle(
                                                                  //                             color: pinkColor,
                                                                  //                             fontSize: 12,
                                                                  //                             fontWeight: FontWeight.w500,
                                                                  //                           ),
                                                                  //                         ),
                                                                  //                         TextSpan(
                                                                  //                           text: positionsDetails.assignedContractor?.mobile != null ? CustomWidgets.formatMobileNumber(positionsDetails.assignedContractor!.mobile!) : "N/A",
                                                                  //                           style: const TextStyle(
                                                                  //                             color: whiteColor,
                                                                  //                             fontSize: 12,
                                                                  //                             fontWeight: FontWeight.w300,
                                                                  //                           ),
                                                                  //                         ),
                                                                  //                       ],
                                                                  //                     ),
                                                                  //                   ),
                                                                  //                   const SizedBox(height: 8),
                                                                  //                   Center(
                                                                  //                     child: InkWell(
                                                                  //                       onTap: () {
                                                                  //                         SessionManagementFunction.showFlagDialog(positionsDetails.assignedContractor);
                                                                  //                       },
                                                                  //                       child: CustomText(
                                                                  //                         text: (positionsDetails.assignedContractor?.isContractorFlagged == true) ? "Unflag Contractor" : "Flag Contractor",
                                                                  //                         textColor: pinkColor,
                                                                  //                         textSize: 12,
                                                                  //                         fontWeight: FontWeight.w500,
                                                                  //                       ),
                                                                  //                     ),
                                                                  //                   ),
                                                                  //                 ],
                                                                  //               ),
                                                                  //             ),
                                                                  //           ),
                                                                  //         ],
                                                                  //       );
                                                                  //     },
                                                                  //     child:
                                                                  //         CustomText(
                                                                  //       text:
                                                                  //           "Assigned Contractor: ${positionsDetails.assignedContractor == null ? "N/A" : getContractorDisplayName(positionsDetails.assignedContractor)}",
                                                                  //       textColor: (positionsDetails.assignedContractor?.isContractorFlagged ?? false)
                                                                  //           ? yelloShade
                                                                  //           : whiteColor,
                                                                  //       textSize:
                                                                  //           10,
                                                                  //       underline:
                                                                  //           true,
                                                                  //     ),
                                                                  //   ),

                                                                  SizedBox(
                                                                    height:
                                                                        0.5.h,
                                                                  ),
                                                                  Column(
                                                                    mainAxisAlignment:
                                                                        MainAxisAlignment
                                                                            .start,
                                                                    children: [
                                                                      Row(
                                                                        mainAxisSize:
                                                                            MainAxisSize.min,
                                                                        mainAxisAlignment:
                                                                            MainAxisAlignment.start,
                                                                        children: [
                                                                          const CustomText(
                                                                              text: 'Terms: ',
                                                                              textColor: pinkColor,
                                                                              textSize: 10),
                                                                          InkWell(
                                                                            onTapDown:
                                                                                (details) {
                                                                              AdminTermsPopupWidget.showSessionTermsDialog(positionsDetails, eventId ?? "", positionsDetails.estimateAppliedRate, terms: eventData.terms, onValueChanged: () {
                                                                                // Re-calculate OT/DT when any term (including half-day toggle) changes
                                                                                if (positionsDetails.savedBy == null || positionsDetails.savedBy!.isEmpty) {
                                                                                  _recalculateOTDT(posId, positionsDetails);
                                                                                }
                                                                                setState(() {});
                                                                              }, onTermsChanged: (halfDayHours, fullDayHours, overTimeHours) {
                                                                                // Fix: savedBy == null means not yet approved (most common case)
                                                                                if (positionsDetails.savedBy == null || positionsDetails.savedBy!.isEmpty) {
                                                                                  updateOTDTValuesAfterTermsChange(allPositions, (halfDayHours ?? 0).toDouble(), (fullDayHours ?? 0).toDouble(), (overTimeHours ?? 0).toDouble());
                                                                                }
                                                                              });
                                                                            },
                                                                            child:
                                                                                CustomText(
                                                                              text: termsString,
                                                                              textColor: whiteColor,
                                                                              textSize: 10,
                                                                              underline: true,
                                                                            ),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                      SizedBox(
                                                                        height:
                                                                            0.5.h,
                                                                      ),
                                                                      const CustomText(
                                                                        text:
                                                                            "Client Hours",
                                                                        textSize:
                                                                            11,
                                                                        textColor:
                                                                            pinkColor,
                                                                      )
                                                                    ],
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                        Visibility(
                                                          visible: isExpanded,
                                                          child: Column(
                                                            children: [
                                                              Divider(
                                                                color:
                                                                    pinkColor,
                                                                height: 2.h,
                                                              ),
                                                              Row(
                                                                children: [
                                                                  SizedBox(
                                                                    width: 2.w,
                                                                  ),
                                                                  Expanded(
                                                                    child:
                                                                        Column(
                                                                      crossAxisAlignment:
                                                                          CrossAxisAlignment
                                                                              .start,
                                                                      children: [
                                                                        const CustomText(
                                                                            maxlines:
                                                                                1,
                                                                            text:
                                                                                "Actual Start: ",
                                                                            textColor:
                                                                                pinkColor,
                                                                            textSize:
                                                                                11,
                                                                            fontWeight:
                                                                                FontWeight.w400),
                                                                        if (showClientFields)
                                                                          GestureDetector(
                                                                            onDoubleTapDown:
                                                                                (tapDown) {
                                                                              if (positionsDetails.assignedContractor == null) {
                                                                                _showAlertDialog(positionsDetails.positionName!);
                                                                              } else {
                                                                                _showActualStartAndEndAssignOption(
                                                                                    tapDown.globalPosition,
                                                                                    posId,
                                                                                    true, // isStart
                                                                                    contractorActualStartControllers[posId]?.text ?? "",
                                                                                    allPositions, (id) {
                                                                                  var p = allPositions.firstWhere((e) => e.sId == id, orElse: () => PositionsDetails());
                                                                                  _updateEditedPosition(id, p);
                                                                                  _recalculateOTDT(id, p, isContractor: true);
                                                                                }, fieldType: showClientFields ? 'contractor' : 'common', californiaContractorPO_SOW: eventData.terms?.californiaContractorPO_SOW ?? false);
                                                                              }
                                                                            },
                                                                            child:
                                                                                CustomTextField(
                                                                              borderColor: yelloShade,
                                                                              height: 4.3.h,
                                                                              onChanged: (p0) {
                                                                                _updateEditedPosition(posId, positionsDetails);
                                                                                _recalculateOTDT(posId, positionsDetails, isContractor: true);
                                                                              },
                                                                              controller: contractorActualStartControllers[posId] ?? TextEditingController(),
                                                                              onTap: () {
                                                                                if (positionsDetails.assignedContractor == null) {
                                                                                  _showAlertDialog(positionsDetails.positionName!);
                                                                                } else if (positionsDetails.contractorType != null && positionsDetails.contractorType == "w2") {
                                                                                  SessionManagementFunction.selectTimeForW2(context, contractorActualStartControllers[posId] ?? TextEditingController(), otherTimeController: contractorActualEndControllers[posId] ?? TextEditingController(), isStartTime: true, timeZone: eventData.eventTimeZone.toString()).then((_) {
                                                                                    _updateEditedPosition(posId, positionsDetails);
                                                                                    _recalculateOTDT(posId, positionsDetails, isContractor: true);
                                                                                  });
                                                                                } else {
                                                                                  SessionManagementFunction.selectTime(
                                                                                    context,
                                                                                    contractorActualStartControllers[posId] ?? TextEditingController(),
                                                                                    posId, // Use position.sId
                                                                                    (posId) {
                                                                                      _updateEditedPosition(posId, positionsDetails);
                                                                                      _recalculateOTDT(posId, positionsDetails, isContractor: true);
                                                                                    },
                                                                                  );
                                                                                }

                                                                                return null;
                                                                              },
                                                                              readOnly: true,
                                                                              hintText: positionsDetails.contractorActualStart == null ? "hh:mm:a" : CustomWidgets.utcToTimezone(positionsDetails.contractorActualStart ?? "", eventData.eventTimeZone ?? ""),
                                                                            ),
                                                                          ),
                                                                        if (showClientFields)
                                                                          SizedBox(
                                                                            height:
                                                                                1.h,
                                                                          ),
                                                                        GestureDetector(
                                                                          onDoubleTapDown:
                                                                              (tapDown) {
                                                                            if (positionsDetails.assignedContractor ==
                                                                                null) {
                                                                              _showAlertDialog(positionsDetails.positionName!);
                                                                            } else {
                                                                              _showActualStartAndEndAssignOption(
                                                                                  tapDown.globalPosition,
                                                                                  posId,
                                                                                  true, // isStart
                                                                                  clientActualStartControllers[posId]?.text ?? "",
                                                                                  allPositions, (id) {
                                                                                var p = allPositions.firstWhere((e) => e.sId == id, orElse: () => PositionsDetails());
                                                                                _updateEditedPosition(id, p);
                                                                                _recalculateOTDT(id, p, isContractor: false);
                                                                              }, fieldType: showClientFields ? 'client' : 'common', californiaContractorPO_SOW: eventData.terms?.californiaContractorPO_SOW ?? false);
                                                                            }
                                                                          },
                                                                          child:
                                                                              CustomTextField(
                                                                            borderColor:
                                                                                pinkColor,
                                                                            height:
                                                                                4.3.h,
                                                                            onChanged:
                                                                                (p0) {
                                                                              _updateEditedPosition(posId, positionsDetails);
                                                                              _recalculateOTDT(posId, positionsDetails, isContractor: false);
                                                                            },
                                                                            controller:
                                                                                clientActualStartControllers[posId] ?? TextEditingController(),
                                                                            onTap:
                                                                                () {
                                                                              if (positionsDetails.assignedContractor == null) {
                                                                                _showAlertDialog(positionsDetails.positionName!);
                                                                              } else if (positionsDetails.contractorType != null && positionsDetails.contractorType == "w2") {
                                                                                SessionManagementFunction.selectTimeForW2(context, clientActualStartControllers[posId] ?? TextEditingController(), otherTimeController: clientActualEndControllers[posId] ?? TextEditingController(), isStartTime: true, timeZone: eventData.eventTimeZone.toString()).then((_) {
                                                                                  _updateEditedPosition(posId, positionsDetails);
                                                                                  _recalculateOTDT(posId, positionsDetails, isContractor: false);
                                                                                });
                                                                              } else {
                                                                                SessionManagementFunction.selectTime(context, clientActualStartControllers[posId] ?? TextEditingController(), posId, (posId) {
                                                                                  _updateEditedPosition(posId, positionsDetails);
                                                                                  _recalculateOTDT(posId, positionsDetails, isContractor: false);
                                                                                });
                                                                              }

                                                                              return null;
                                                                            },
                                                                            readOnly:
                                                                                true,
                                                                            hintText: positionsDetails.actualStart == null
                                                                                ? "hh:mm:a"
                                                                                : CustomWidgets.utcToTimezone(positionsDetails.actualStart ?? "", eventData.eventTimeZone ?? ""),
                                                                          ),
                                                                        )
                                                                      ],
                                                                    ),
                                                                  ),
                                                                  SizedBox(
                                                                    width: 3.w,
                                                                  ),
                                                                  Expanded(
                                                                    child:
                                                                        Column(
                                                                      crossAxisAlignment:
                                                                          CrossAxisAlignment
                                                                              .start,
                                                                      children: [
                                                                        const CustomText(
                                                                          maxlines:
                                                                              1,
                                                                          text:
                                                                              "Actual End: ",
                                                                          textColor:
                                                                              pinkColor,
                                                                          textSize:
                                                                              11,
                                                                          fontWeight:
                                                                              FontWeight.w400,
                                                                        ),
                                                                        if (showClientFields)
                                                                          GestureDetector(
                                                                            onDoubleTapDown:
                                                                                (tapDown) {
                                                                              if (positionsDetails.assignedContractor == null) {
                                                                                _showAlertDialog(positionsDetails.positionName!);
                                                                              } else {
                                                                                _showActualStartAndEndAssignOption(
                                                                                    tapDown.globalPosition,
                                                                                    posId,
                                                                                    false, // isStart
                                                                                    contractorActualEndControllers[posId]?.text ?? "",
                                                                                    allPositions, (id) {
                                                                                  var p = allPositions.firstWhere((e) => e.sId == id, orElse: () => PositionsDetails());
                                                                                  _updateEditedPosition(id, p);
                                                                                  _recalculateOTDT(id, p, isContractor: true);
                                                                                }, fieldType: showClientFields ? 'contractor' : 'common', californiaContractorPO_SOW: eventData.terms?.californiaContractorPO_SOW ?? false);
                                                                              }
                                                                            },
                                                                            child:
                                                                                CustomTextField(
                                                                              height: 4.3.h,
                                                                              onChanged: (p0) {
                                                                                _updateEditedPosition(posId, positionsDetails);
                                                                                _recalculateOTDT(posId, positionsDetails, isContractor: true);
                                                                              },
                                                                              controller: contractorActualEndControllers[posId] ?? TextEditingController(),
                                                                              borderColor: yelloShade,
                                                                              onTap: () {
                                                                                if (positionsDetails.assignedContractor == null) {
                                                                                  _showAlertDialog(positionsDetails.positionName!);
                                                                                } else if (positionsDetails.contractorType != null && positionsDetails.contractorType == "w2") {
                                                                                  SessionManagementFunction.selectTimeForW2(context, contractorActualEndControllers[posId] ?? TextEditingController(), otherTimeController: contractorActualStartControllers[posId], isStartTime: false, data: positionsDetails, timeZone: eventData.eventTimeZone.toString()).then((_) {
                                                                                    _updateEditedPosition(posId, positionsDetails);
                                                                                    _recalculateOTDT(posId, positionsDetails, isContractor: true);
                                                                                  });
                                                                                } else {
                                                                                  SessionManagementFunction.selectTime(
                                                                                    context,
                                                                                    contractorActualEndControllers[posId] ?? TextEditingController(),
                                                                                    posId,
                                                                                    (posId) {
                                                                                      _updateEditedPosition(posId, positionsDetails);
                                                                                      _recalculateOTDT(posId, positionsDetails, isContractor: true);
                                                                                    },
                                                                                  );
                                                                                }
                                                                                return null;
                                                                              },
                                                                              readOnly: true,
                                                                              hintText: positionsDetails.contractorActualEnd == null ? CustomWidgets.utcToTimezone(positionsDetails.contractorActualEnd ?? "hh:mm:a", eventData.eventTimeZone ?? "UTC") : CustomWidgets.utcToTimezone(positionsDetails.contractorActualEnd ?? "", eventData.eventTimeZone ?? ""),
                                                                            ),
                                                                          ),
                                                                        if (showClientFields)
                                                                          SizedBox(
                                                                            height:
                                                                                1.h,
                                                                          ),
                                                                        GestureDetector(
                                                                          onDoubleTapDown:
                                                                              (tapDown) {
                                                                            if (positionsDetails.assignedContractor ==
                                                                                null) {
                                                                              _showAlertDialog(positionsDetails.positionName!);
                                                                            } else {
                                                                              _showActualStartAndEndAssignOption(
                                                                                  tapDown.globalPosition,
                                                                                  posId,
                                                                                  false, // isStart
                                                                                  clientActualEndControllers[posId]?.text ?? "",
                                                                                  allPositions, (id) {
                                                                                var p = allPositions.firstWhere((e) => e.sId == id, orElse: () => PositionsDetails());
                                                                                _updateEditedPosition(id, p);
                                                                                _recalculateOTDT(id, p, isContractor: false);
                                                                              }, fieldType: showClientFields ? 'client' : 'common', californiaContractorPO_SOW: eventData.terms?.californiaContractorPO_SOW ?? false);
                                                                            }
                                                                          },
                                                                          child:
                                                                              CustomTextField(
                                                                            height:
                                                                                4.3.h,
                                                                            onChanged:
                                                                                (p0) {
                                                                              _updateEditedPosition(posId, positionsDetails);
                                                                              _recalculateOTDT(posId, positionsDetails, isContractor: false);
                                                                            },
                                                                            controller:
                                                                                clientActualEndControllers[posId] ?? TextEditingController(),
                                                                            borderColor:
                                                                                pinkColor,
                                                                            onTap:
                                                                                () {
                                                                              if (positionsDetails.assignedContractor == null) {
                                                                                _showAlertDialog(positionsDetails.positionName!);
                                                                              } else if (positionsDetails.contractorType != null && positionsDetails.contractorType == "w2") {
                                                                                SessionManagementFunction.selectTimeForW2(context, clientActualEndControllers[posId] ?? TextEditingController(), otherTimeController: clientActualStartControllers[posId] ?? TextEditingController(), isStartTime: false, data: positionsDetails, timeZone: eventData.eventTimeZone.toString()).then((_) {
                                                                                  _updateEditedPosition(posId, positionsDetails);
                                                                                  _recalculateOTDT(posId, positionsDetails, isContractor: false);
                                                                                });
                                                                              } else {
                                                                                SessionManagementFunction.selectTime(
                                                                                  context,
                                                                                  clientActualEndControllers[posId] ?? TextEditingController(),
                                                                                  posId, // Use position.sId
                                                                                  (posId) {
                                                                                    _updateEditedPosition(posId, positionsDetails);
                                                                                    _recalculateOTDT(posId, positionsDetails, isContractor: false);
                                                                                  },
                                                                                );
                                                                              }
                                                                              return null;
                                                                            },
                                                                            readOnly:
                                                                                true,
                                                                            hintText: positionsDetails.actualEnd == null
                                                                                ? CustomWidgets.utcToTimezone(positionsDetails.actualEnd ?? "hh:mm:a", eventData.eventTimeZone ?? "UTC")
                                                                                : CustomWidgets.utcToTimezone(positionsDetails.actualEnd ?? "", eventData.eventTimeZone ?? ""),
                                                                          ),
                                                                        )
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              if (positionsDetails
                                                                              .contractor_actualStart !=
                                                                          null &&
                                                                      positionsDetails
                                                                          .contractor_actualStart
                                                                          .toString()
                                                                          .isNotEmpty ||
                                                                  positionsDetails
                                                                              .contractor_actualEnd !=
                                                                          null &&
                                                                      positionsDetails
                                                                          .contractor_actualEnd
                                                                          .toString()
                                                                          .isNotEmpty)
                                                                Row(
                                                                  children: [
                                                                    Expanded(
                                                                      child:
                                                                          Row(
                                                                        children: [
                                                                          const CustomText(
                                                                            maxlines:
                                                                                1,
                                                                            text:
                                                                                "Contractor Logs: ",
                                                                            textColor:
                                                                                greenColor,
                                                                            textSize:
                                                                                9.3,
                                                                            fontWeight:
                                                                                FontWeight.w400,
                                                                          ),
                                                                          Expanded(
                                                                            child:
                                                                                CustomText(
                                                                              text: " ${CustomWidgets.utcToTimezone(positionsDetails.contractor_actualStart ?? "N/A", eventData.eventTimeZone ?? "")}",
                                                                              textColor: whiteColor,
                                                                              textSize: 9.3,
                                                                            ),
                                                                          )
                                                                        ],
                                                                      ),
                                                                    ),
                                                                    SizedBox(
                                                                      width:
                                                                          10.w,
                                                                    ),
                                                                    Expanded(
                                                                      child:
                                                                          Row(
                                                                        children: [
                                                                          const CustomText(
                                                                            maxlines:
                                                                                1,
                                                                            text:
                                                                                "",
                                                                            textColor:
                                                                                greenColor,
                                                                            textSize:
                                                                                9.3,
                                                                            fontWeight:
                                                                                FontWeight.w400,
                                                                          ),
                                                                          Expanded(
                                                                            child:
                                                                                CustomText(
                                                                              text: " ${CustomWidgets.utcToTimezone(positionsDetails.contractor_actualEnd ?? "N/A", eventData.eventTimeZone ?? "")}",
                                                                              textColor: whiteColor,
                                                                              textSize: 9.3,
                                                                            ),
                                                                          )
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              Divider(
                                                                color:
                                                                    pinkColor,
                                                                height: 2.h,
                                                              ),
                                                              Row(
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .spaceBetween,
                                                                children: [
                                                                  Expanded(
                                                                    child:
                                                                        Column(
                                                                      crossAxisAlignment:
                                                                          CrossAxisAlignment
                                                                              .start,
                                                                      children: [
                                                                        const CustomText(
                                                                          text:
                                                                              "OT: ",
                                                                          textColor:
                                                                              pinkColor,
                                                                          textSize:
                                                                              11,
                                                                          fontWeight:
                                                                              FontWeight.w400,
                                                                        ),
                                                                        if (showClientFields)
                                                                          GestureDetector(
                                                                            onDoubleTapDown:
                                                                                (tapDown) {
                                                                              if (positionsDetails.assignedContractor == null) {
                                                                                _showAlertDialog(positionsDetails.positionName!);
                                                                              } else {
                                                                                _showFieldValueAssignOption(tapDown.globalPosition, posId, 'contractorOT', contractorOtControllers[posId]?.text ?? "", allPositions, updateEditedPosition, fieldType: 'contractor', californiaContractorPO_SOW: eventData.terms?.californiaContractorPO_SOW ?? false);
                                                                              }
                                                                            },
                                                                            child:
                                                                                CustomTextField(
                                                                              onChanged: (p0) {
                                                                                _updateEditedPosition(posId, positionsDetails);
                                                                              },
                                                                              height: 4.h,
                                                                              controller: contractorOtControllers[posId] ?? TextEditingController(),
                                                                              hintText: "00",
                                                                              borderColor: yelloShade,
                                                                              suffixText: "Hour",
                                                                              textInputAction: TextInputAction.done,
                                                                              textInputType: TextInputType.number,
                                                                            ),
                                                                          ),
                                                                        if (showClientFields)
                                                                          SizedBox(
                                                                            height:
                                                                                1.h,
                                                                          ),
                                                                        GestureDetector(
                                                                          onDoubleTapDown:
                                                                              (tapDown) {
                                                                            if (positionsDetails.assignedContractor ==
                                                                                null) {
                                                                              _showAlertDialog(positionsDetails.positionName!);
                                                                            } else {
                                                                              _showFieldValueAssignOption(tapDown.globalPosition, posId, 'oT', clientOtControllers[posId]?.text ?? "", allPositions, (id) {
                                                                                var p = allPositions.firstWhere((e) => e.sId == id, orElse: () => PositionsDetails());
                                                                                _updateEditedPosition(id, p);
                                                                              }, fieldType: 'client', californiaContractorPO_SOW: eventData.terms?.californiaContractorPO_SOW ?? false);
                                                                            }
                                                                          },
                                                                          child:
                                                                              CustomTextField(
                                                                            height:
                                                                                4.h,
                                                                            onChanged:
                                                                                (p0) {
                                                                              _updateEditedPosition(posId, positionsDetails);
                                                                            },
                                                                            controller:
                                                                                clientOtControllers[posId] ?? TextEditingController(),
                                                                            hintText:
                                                                                "00",
                                                                            borderColor:
                                                                                pinkColor,
                                                                            suffixText:
                                                                                "Hour",
                                                                            textInputAction:
                                                                                TextInputAction.done,
                                                                            textInputType:
                                                                                TextInputType.number,
                                                                          ),
                                                                        )
                                                                      ],
                                                                    ),
                                                                  ),
                                                                  SizedBox(
                                                                    width: 1.h,
                                                                  ),
                                                                  Expanded(
                                                                    child:
                                                                        Column(
                                                                      crossAxisAlignment:
                                                                          CrossAxisAlignment
                                                                              .start,
                                                                      children: [
                                                                        const CustomText(
                                                                          text:
                                                                              "DT: ",
                                                                          textColor:
                                                                              pinkColor,
                                                                          textSize:
                                                                              11,
                                                                          fontWeight:
                                                                              FontWeight.w400,
                                                                        ),
                                                                        if (showClientFields)
                                                                          GestureDetector(
                                                                            onDoubleTapDown:
                                                                                (tapDown) {
                                                                              if (positionsDetails.assignedContractor == null) {
                                                                                _showAlertDialog(positionsDetails.positionName!);
                                                                              } else {
                                                                                _showFieldValueAssignOption(tapDown.globalPosition, posId, 'contractorDT', contractorDtControllers[posId]?.text ?? "", allPositions, (id) {
                                                                                  var p = allPositions.firstWhere((e) => e.sId == id, orElse: () => PositionsDetails());
                                                                                  _updateEditedPosition(id, p);
                                                                                }, fieldType: 'contractor', californiaContractorPO_SOW: eventData.terms?.californiaContractorPO_SOW ?? false);
                                                                              }
                                                                            },
                                                                            child:
                                                                                CustomTextField(
                                                                              height: 4.h,
                                                                              onChanged: (p0) {
                                                                                _updateEditedPosition(posId, positionsDetails);
                                                                              },
                                                                              controller: contractorDtControllers[posId] ?? TextEditingController(),
                                                                              hintText: "00",
                                                                              borderColor: yelloShade,
                                                                              suffixText: "Hour",
                                                                              textInputAction: TextInputAction.done,
                                                                              textInputType: TextInputType.number,
                                                                            ),
                                                                          ),
                                                                        if (showClientFields)
                                                                          SizedBox(
                                                                            height:
                                                                                1.h,
                                                                          ),
                                                                        GestureDetector(
                                                                          onDoubleTapDown:
                                                                              (tapDown) {
                                                                            if (positionsDetails.assignedContractor ==
                                                                                null) {
                                                                              _showAlertDialog(positionsDetails.positionName!);
                                                                            } else {
                                                                              _showFieldValueAssignOption(tapDown.globalPosition, posId, 'dT', clientDtControllers[posId]?.text ?? "", allPositions, (id) {
                                                                                var p = allPositions.firstWhere((e) => e.sId == id, orElse: () => PositionsDetails());
                                                                                _updateEditedPosition(id, p);
                                                                              }, fieldType: 'client', californiaContractorPO_SOW: eventData.terms?.californiaContractorPO_SOW ?? false);
                                                                            }
                                                                          },
                                                                          child:
                                                                              CustomTextField(
                                                                            height:
                                                                                4.h,
                                                                            onChanged:
                                                                                (p0) {
                                                                              _updateEditedPosition(posId, positionsDetails);
                                                                            },
                                                                            controller:
                                                                                clientDtControllers[posId] ?? TextEditingController(),
                                                                            hintText:
                                                                                "00",
                                                                            borderColor:
                                                                                pinkColor,
                                                                            suffixText:
                                                                                "Hour",
                                                                            textInputAction:
                                                                                TextInputAction.done,
                                                                            textInputType:
                                                                                TextInputType.number,
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                  Column(
                                                                    crossAxisAlignment:
                                                                        CrossAxisAlignment
                                                                            .start,
                                                                    // mainAxisAlignment: MainAxisAlignment.end,
                                                                    children: [
                                                                      const CustomText(
                                                                        text:
                                                                            "Meal Penalty: ",
                                                                        textColor:
                                                                            pinkColor,
                                                                        textSize:
                                                                            11,
                                                                        fontWeight:
                                                                            FontWeight.w400,
                                                                      ),
                                                                      if (showClientFields)
                                                                        GestureDetector(
                                                                          onDoubleTapDown:
                                                                              (tapDown) {
                                                                            if (positionsDetails.assignedContractor ==
                                                                                null) {
                                                                              _showAlertDialog(positionsDetails.positionName!);
                                                                            } else {
                                                                              _showFieldValueAssignOption(tapDown.globalPosition, posId, 'contractorMealPenalty', contractorMealPenaltyMap[posId] ?? "", allPositions, (id) {
                                                                                var p = allPositions.firstWhere((e) => e.sId == id, orElse: () => PositionsDetails());
                                                                                _updateEditedPosition(id, p);
                                                                              }, fieldType: 'contractor', californiaContractorPO_SOW: eventData.terms?.californiaContractorPO_SOW ?? false);
                                                                            }
                                                                          },
                                                                          child:
                                                                              Row(
                                                                            mainAxisAlignment:
                                                                                MainAxisAlignment.center,
                                                                            children: [
                                                                              Transform.scale(
                                                                                scale: 0.70,
                                                                                child: Switch(
                                                                                  thumbIcon: WidgetStateProperty.all(const Icon(null)),
                                                                                  value: contractorMealPenaltyMap[posId] == "Yes",
                                                                                  onChanged: (value) {
                                                                                    setState(() {
                                                                                      if (positionsDetails.assignedContractor != null) {
                                                                                        contractorMealPenaltyMap[posId] = value ? "Yes" : "No";

                                                                                        // Mark this position as having unsaved changes
                                                                                        hasUnsavedChangesMap[posId] = true;

                                                                                        // Also call your update function if you have one
                                                                                        _updateEditedPosition(posId, positionsDetails);
                                                                                      }
                                                                                    });
                                                                                  },
                                                                                  activeColor: pinkColor,
                                                                                  activeTrackColor: whiteColor,
                                                                                  inactiveThumbColor: Colors.grey,
                                                                                  inactiveTrackColor: Colors.white,
                                                                                ),
                                                                              ),
                                                                              CustomText(
                                                                                text: contractorMealPenaltyMap[posId] == "Yes" ? "Yes" : "No",
                                                                                textColor: pinkColor,
                                                                                fontWeight: FontWeight.w400,
                                                                                textSize: 12,
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        ),
                                                                      if (showClientFields)
                                                                        SizedBox(
                                                                          height:
                                                                              1.h,
                                                                        ),
                                                                      GestureDetector(
                                                                        onDoubleTapDown:
                                                                            (tapDown) {
                                                                          if (positionsDetails.assignedContractor ==
                                                                              null) {
                                                                            _showAlertDialog(positionsDetails.positionName!);
                                                                          } else {
                                                                            _showFieldValueAssignOption(
                                                                                tapDown.globalPosition,
                                                                                posId,
                                                                                'mealPenalty',
                                                                                clientMealPenaltyMap[posId] ?? "",
                                                                                allPositions, (id) {
                                                                              var p = allPositions.firstWhere((e) => e.sId == id, orElse: () => PositionsDetails());
                                                                              _updateEditedPosition(id, p);
                                                                            }, fieldType: 'client', californiaContractorPO_SOW: eventData.terms?.californiaContractorPO_SOW ?? false);
                                                                          }
                                                                        },
                                                                        child:
                                                                            Row(
                                                                          mainAxisAlignment:
                                                                              MainAxisAlignment.center,
                                                                          children: [
                                                                            Transform.scale(
                                                                              scale: 0.70,
                                                                              child: Switch(
                                                                                thumbIcon: WidgetStateProperty.all(const Icon(null)),
                                                                                value: clientMealPenaltyMap[posId] == "Yes",
                                                                                onChanged: (value) {
                                                                                  setState(() {
                                                                                    if (positionsDetails.assignedContractor != null) {
                                                                                      clientMealPenaltyMap[posId] = value ? "Yes" : "No";

                                                                                      // Mark this position as having unsaved changes
                                                                                      hasUnsavedChangesMap[posId] = true;

                                                                                      // Also call your update function if you have one
                                                                                      _updateEditedPosition(posId, positionsDetails);
                                                                                    }
                                                                                  });
                                                                                },
                                                                                activeColor: pinkColor,
                                                                                activeTrackColor: whiteColor,
                                                                                inactiveThumbColor: Colors.grey,
                                                                                inactiveTrackColor: Colors.white,
                                                                              ),
                                                                            ),
                                                                            CustomText(
                                                                              text: clientMealPenaltyMap[posId] == "Yes" ? "Yes" : "No",
                                                                              textColor: pinkColor,
                                                                              fontWeight: FontWeight.w400,
                                                                              textSize: 12,
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ],
                                                              ),
                                                              Row(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .end,
                                                                children: [
                                                                  // -------- Penalty Hours --------
                                                                  Expanded(
                                                                      flex: 1,
                                                                      child:
                                                                          Column(
                                                                        crossAxisAlignment:
                                                                            CrossAxisAlignment.start,
                                                                        children: [
                                                                          const CustomText(
                                                                            text:
                                                                                "Penalty Hours: ",
                                                                            textColor:
                                                                                pinkColor,
                                                                            textSize:
                                                                                11,
                                                                            fontWeight:
                                                                                FontWeight.w400,
                                                                          ),
                                                                          if (showClientFields)
                                                                            GestureDetector(
                                                                              onDoubleTapDown: (tapDown) {
                                                                                if (positionsDetails.assignedContractor == null) {
                                                                                  _showAlertDialog(positionsDetails.positionName!);
                                                                                } else {
                                                                                  _showFieldValueAssignOption(tapDown.globalPosition, posId, 'contractorPenaltyHours', contractorIsYes ? contractorPenaltyHoursControllers[posId]?.text ?? "" : "", allPositions, (id) {
                                                                                    var p = allPositions.firstWhere((e) => e.sId == id, orElse: () => PositionsDetails());
                                                                                    _updateEditedPosition(id, p);
                                                                                  }, fieldType: 'contractor', californiaContractorPO_SOW: eventData.terms?.californiaContractorPO_SOW ?? false);
                                                                                }
                                                                              },
                                                                              child: CustomTextField(
                                                                                enabled: contractorIsYes,
                                                                                onChanged: (p0) {
                                                                                  _updateEditedPosition(posId, positionsDetails);
                                                                                },
                                                                                height: 4.h,
                                                                                controller: contractorIsYes ? contractorPenaltyHoursControllers[posId] ?? TextEditingController() : TextEditingController(),
                                                                                hintText: "00",
                                                                                borderColor: yelloShade,
                                                                                suffixText: "Hour",
                                                                                textInputAction: TextInputAction.done,
                                                                                textInputType: TextInputType.number,
                                                                              ),
                                                                            ),
                                                                          if (showClientFields)
                                                                            SizedBox(height: 1.h),
                                                                          GestureDetector(
                                                                            onDoubleTapDown:
                                                                                (tapDown) {
                                                                              if (positionsDetails.assignedContractor == null) {
                                                                                _showAlertDialog(positionsDetails.positionName!);
                                                                              } else {
                                                                                _showFieldValueAssignOption(tapDown.globalPosition, posId, 'penaltyHours', clientIsYes ? clientPenaltyHoursControllers[posId]?.text ?? "" : "", allPositions, (id) {
                                                                                  var p = allPositions.firstWhere((e) => e.sId == id, orElse: () => PositionsDetails());
                                                                                  _updateEditedPosition(id, p);
                                                                                }, fieldType: 'client', californiaContractorPO_SOW: eventData.terms?.californiaContractorPO_SOW ?? false);
                                                                              }
                                                                            },
                                                                            child:
                                                                                CustomTextField(
                                                                              enabled: clientIsYes,
                                                                              onChanged: (p0) {
                                                                                _updateEditedPosition(posId, positionsDetails);
                                                                              },
                                                                              height: 4.h,
                                                                              controller: clientIsYes ? clientPenaltyHoursControllers[posId] ?? TextEditingController() : TextEditingController(),
                                                                              hintText: "00",
                                                                              borderColor: pinkColor,
                                                                              suffixText: "Hour",
                                                                              textInputAction: TextInputAction.done,
                                                                              textInputType: TextInputType.number,
                                                                            ),
                                                                          ),
                                                                        ],
                                                                      )),

                                                                  const SizedBox(
                                                                      width:
                                                                          16), // spacing between sections

                                                                  // -------- Midnight OT --------
                                                                  Expanded(
                                                                    flex: 1,
                                                                    child:
                                                                        Column(
                                                                      crossAxisAlignment:
                                                                          CrossAxisAlignment
                                                                              .start,
                                                                      children: [
                                                                        const CustomText(
                                                                          text:
                                                                              "Midnight OT: ",
                                                                          textColor:
                                                                              pinkColor,
                                                                          textSize:
                                                                              11,
                                                                          fontWeight:
                                                                              FontWeight.w400,
                                                                        ),
                                                                        if (showClientFields)
                                                                          GestureDetector(
                                                                            onDoubleTapDown:
                                                                                (tapDown) {
                                                                              if (positionsDetails.assignedContractor == null) {
                                                                                _showAlertDialog(positionsDetails.positionName!);
                                                                              } else {
                                                                                _showFieldValueAssignOption(tapDown.globalPosition, posId, 'contractorMidnightOt', contractorMidnightOtControllers[posId]?.text ?? "", allPositions, (id) {
                                                                                  var p = allPositions.firstWhere((e) => e.sId == id, orElse: () => PositionsDetails());
                                                                                  _updateEditedPosition(id, p);
                                                                                }, fieldType: 'contractor', californiaContractorPO_SOW: eventData.terms?.californiaContractorPO_SOW ?? false);
                                                                              }
                                                                            },
                                                                            child:
                                                                                CustomTextField(
                                                                              height: 4.h,
                                                                              onChanged: (p0) {
                                                                                _updateEditedPosition(posId, positionsDetails);
                                                                              },
                                                                              controller: contractorMidnightOtControllers[posId] ?? TextEditingController(),
                                                                              hintText: "00",
                                                                              borderColor: yelloShade,
                                                                              suffixText: "Hour",
                                                                              textInputAction: TextInputAction.done,
                                                                              textInputType: TextInputType.number,
                                                                            ),
                                                                          ),
                                                                        if (showClientFields)
                                                                          SizedBox(
                                                                              height: 1.h),
                                                                        GestureDetector(
                                                                          onDoubleTapDown:
                                                                              (tapDown) {
                                                                            if (positionsDetails.assignedContractor ==
                                                                                null) {
                                                                              _showAlertDialog(positionsDetails.positionName!);
                                                                            } else {
                                                                              _showFieldValueAssignOption(tapDown.globalPosition, posId, 'midnightOt', clientMidnightOtControllers[posId]?.text ?? "", allPositions, (id) {
                                                                                var p = allPositions.firstWhere((e) => e.sId == id, orElse: () => PositionsDetails());
                                                                                _updateEditedPosition(id, p);
                                                                              }, fieldType: 'client', californiaContractorPO_SOW: eventData.terms?.californiaContractorPO_SOW ?? false);
                                                                            }
                                                                          },
                                                                          child:
                                                                              CustomTextField(
                                                                            height:
                                                                                4.h,
                                                                            onChanged:
                                                                                (p0) {
                                                                              _updateEditedPosition(posId, positionsDetails);
                                                                            },
                                                                            controller:
                                                                                clientMidnightOtControllers[posId] ?? TextEditingController(),
                                                                            hintText:
                                                                                "00",
                                                                            borderColor:
                                                                                pinkColor,
                                                                            suffixText:
                                                                                "Hour",
                                                                            textInputAction:
                                                                                TextInputAction.done,
                                                                            textInputType:
                                                                                TextInputType.number,
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  ),

                                                                  const SizedBox(
                                                                      width:
                                                                          8), // small spacing before icon

                                                                  // -------- Info Icon --------
                                                                  IconButton(
                                                                    onPressed:
                                                                        () {
                                                                      adminSowAndPoController
                                                                          .getRetrievePositionLogsApi(
                                                                        positionsDetails.sId ??
                                                                            "",
                                                                      );
                                                                    },
                                                                    icon:
                                                                        const Icon(
                                                                      Icons
                                                                          .info,
                                                                      size: 30,
                                                                      color:
                                                                          whiteColor,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              Divider(
                                                                color:
                                                                    pinkColor,
                                                                height: 3.h,
                                                              ),
                                                              // if (!showClientFields)
                                                              customBreakWidget(
                                                                breakTitle:
                                                                    "1st Break: ",
                                                                index:
                                                                    allPositionsIndex,
                                                                posId: posId,
                                                                updateEditedPosition:
                                                                    (posId,
                                                                        {bool?
                                                                            isContractor}) {
                                                                  _updateEditedPosition(
                                                                      posId,
                                                                      positionsDetails);
                                                                  _recalculateOTDT(
                                                                      posId,
                                                                      positionsDetails,
                                                                      isContractor:
                                                                          isContractor);
                                                                },
                                                                contractorController:
                                                                    contractorInBreak1Controllers[
                                                                            posId] ??
                                                                        TextEditingController(),
                                                                clientController:
                                                                    clientInBreak1Controllers[
                                                                            posId] ??
                                                                        TextEditingController(),
                                                                contractorController2:
                                                                    contractorOutBreak1Controllers[
                                                                            posId] ??
                                                                        TextEditingController(),
                                                                clientController2:
                                                                    clientOutBreak1Controllers[
                                                                            posId] ??
                                                                        TextEditingController(),
                                                                hint: positionsDetails.contractorFirstBreak ==
                                                                            null ||
                                                                        positionsDetails
                                                                            .contractorFirstBreak
                                                                            .toString()
                                                                            .isEmpty
                                                                    ? "hh:mm:a"
                                                                    : CustomWidgets.utcToTimezone(
                                                                        positionsDetails.contractorFirstBreak ??
                                                                            "",
                                                                        eventData.eventTimeZone ??
                                                                            ""),
                                                                contractorLogTime: positionsDetails.contractor_firstBreak ==
                                                                            null ||
                                                                        positionsDetails
                                                                            .contractor_firstBreak
                                                                            .toString()
                                                                            .isEmpty
                                                                    ? "N/A"
                                                                    : CustomWidgets.utcToTimezone(
                                                                        positionsDetails.contractor_firstBreak ??
                                                                            "",
                                                                        eventData.eventTimeZone ??
                                                                            ""),
                                                                secondHint: positionsDetails.contractorAfterFirstBreakIn ==
                                                                            null ||
                                                                        positionsDetails
                                                                            .contractorAfterFirstBreakIn
                                                                            .toString()
                                                                            .isEmpty
                                                                    ? "hh:mm:a"
                                                                    : CustomWidgets.utcToTimezone(
                                                                        positionsDetails.contractorAfterFirstBreakIn ??
                                                                            "",
                                                                        eventData.eventTimeZone ??
                                                                            ""),
                                                                contractorLogInTime: positionsDetails.contractor_afterFirstBreakIn ==
                                                                            null ||
                                                                        positionsDetails
                                                                            .contractor_afterFirstBreakIn
                                                                            .toString()
                                                                            .isEmpty
                                                                    ? "N/A"
                                                                    : CustomWidgets.utcToTimezone(
                                                                        positionsDetails.contractor_afterFirstBreakIn ??
                                                                            "",
                                                                        eventData.eventTimeZone ??
                                                                            ""),
                                                                positionsDetails:
                                                                    positionsDetails,
                                                                showClientFields:
                                                                    showClientFields,
                                                              ),

                                                              Divider(
                                                                color:
                                                                    pinkColor,
                                                                height: 3.h,
                                                              ),

                                                              customBreakWidget(
                                                                breakTitle:
                                                                    "2nd Break: ",
                                                                index:
                                                                    allPositionsIndex,
                                                                posId: posId,
                                                                updateEditedPosition:
                                                                    (posId,
                                                                        {bool?
                                                                            isContractor}) {
                                                                  _updateEditedPosition(
                                                                      posId,
                                                                      positionsDetails);
                                                                  _recalculateOTDT(
                                                                      posId,
                                                                      positionsDetails,
                                                                      isContractor:
                                                                          isContractor);
                                                                },
                                                                contractorController:
                                                                    contractorInBreak2Controllers[
                                                                            posId] ??
                                                                        TextEditingController(),
                                                                clientController:
                                                                    clientInBreak2Controllers[
                                                                            posId] ??
                                                                        TextEditingController(),
                                                                contractorController2:
                                                                    contractorOutBreak2Controllers[
                                                                            posId] ??
                                                                        TextEditingController(),
                                                                clientController2:
                                                                    clientOutBreak2Controllers[
                                                                            posId] ??
                                                                        TextEditingController(),
                                                                hint: positionsDetails.contractorSecondBreak ==
                                                                            null ||
                                                                        positionsDetails
                                                                            .contractorSecondBreak
                                                                            .toString()
                                                                            .isEmpty
                                                                    ? "hh:mm:a"
                                                                    : CustomWidgets.utcToTimezone(
                                                                        positionsDetails.contractorSecondBreak ??
                                                                            "",
                                                                        eventData.eventTimeZone ??
                                                                            ""),
                                                                secondHint: positionsDetails.contractorAfterSecondBreakIn ==
                                                                            null ||
                                                                        positionsDetails
                                                                            .contractorAfterSecondBreakIn
                                                                            .toString()
                                                                            .isEmpty
                                                                    ? "hh:mm:a"
                                                                    : CustomWidgets.utcToTimezone(
                                                                        positionsDetails.contractorAfterSecondBreakIn ??
                                                                            "",
                                                                        eventData.eventTimeZone ??
                                                                            ""),
                                                                contractorLogTime: positionsDetails.contractor_secondBreak ==
                                                                            null ||
                                                                        positionsDetails
                                                                            .contractor_secondBreak
                                                                            .toString()
                                                                            .isEmpty
                                                                    ? "N/A"
                                                                    : CustomWidgets.utcToTimezone(
                                                                        positionsDetails.contractor_secondBreak ??
                                                                            "",
                                                                        eventData.eventTimeZone ??
                                                                            ""),
                                                                contractorLogInTime: positionsDetails.contractor_afterSecondBreakIn ==
                                                                            null ||
                                                                        positionsDetails
                                                                            .contractor_afterSecondBreakIn
                                                                            .toString()
                                                                            .isEmpty
                                                                    ? "N/A"
                                                                    : CustomWidgets.utcToTimezone(
                                                                        positionsDetails.contractor_afterSecondBreakIn ??
                                                                            "",
                                                                        eventData.eventTimeZone ??
                                                                            ""),
                                                                positionsDetails:
                                                                    positionsDetails,
                                                                showClientFields:
                                                                    showClientFields,
                                                              ),
                                                              Divider(
                                                                color:
                                                                    pinkColor,
                                                                height: 3.h,
                                                              ),
                                                              Row(
                                                                children: [
                                                                  const CustomText(
                                                                    text:
                                                                        "Notes:",
                                                                    textColor:
                                                                        whiteColor,
                                                                    textSize:
                                                                        12,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w500,
                                                                  ),
                                                                  SizedBox(
                                                                    width: 1.h,
                                                                  ),
                                                                  Expanded(
                                                                      child:
                                                                          CustomTextField(
                                                                    height:
                                                                        4.5.h,
                                                                    onChanged:
                                                                        (p0) {
                                                                      updateEditedPosition(
                                                                          posId);
                                                                    },
                                                                    controller:
                                                                        noteControllers[posId] ??
                                                                            TextEditingController(),
                                                                    hintText:
                                                                        "Enter here",
                                                                  ))
                                                                ],
                                                              ),
                                                              Divider(
                                                                color:
                                                                    pinkColor,
                                                                height: 3.h,
                                                              ),

                                                              Row(
                                                                children: [
                                                                  Expanded(
                                                                    child:
                                                                        PoTimeSheetStatusDropdown(
                                                                      positionsDetails:
                                                                          positionsDetails,
                                                                      eventId:
                                                                          eventData.sId ??
                                                                              "",
                                                                      contractorId: positionsDetails.outSourceContractorId !=
                                                                              null
                                                                          ? positionsDetails
                                                                              .outSourceContractorId
                                                                              .id
                                                                          : positionsDetails.assignedContractor?.id ??
                                                                              "",
                                                                    ),
                                                                  ),
                                                                  // SizedBox(width: 1.w),
                                                                  IconButton(
                                                                      onPressed:
                                                                          () {
                                                                        showPoTimeSheetStatus(positionsDetails.latestPODocId?.poStatusTimestamps ??
                                                                            []);
                                                                      },
                                                                      icon:
                                                                          const Icon(
                                                                        Icons
                                                                            .info_rounded,
                                                                        color:
                                                                            whiteColor,
                                                                      ))
                                                                ],
                                                              ),
                                                              Divider(
                                                                color:
                                                                    pinkColor,
                                                                height: 3.h,
                                                              ),
                                                              SizedBox(
                                                                height: 1.5.h,
                                                              ),
                                                              Row(
                                                                children: [
                                                                  Expanded(
                                                                      child: CustomButton(
                                                                          onTap: () async {
                                                                            // Convert actual start and end times to the event timezone
                                                                            String
                                                                                contractorActualStart =
                                                                                CustomWidgets.utcToTimezone(positionsDetails.contractorActualStart?.toString() ?? "", eventData.eventTimeZone!);

                                                                            String
                                                                                clientActualStart =
                                                                                CustomWidgets.utcToTimezone(positionsDetails.actualStart?.toString() ?? "", eventData.eventTimeZone!);

                                                                            String
                                                                                contractorActualEnd =
                                                                                CustomWidgets.utcToTimezone(positionsDetails.contractorActualEnd?.toString() ?? "", eventData.eventTimeZone!);

                                                                            String
                                                                                clientActualEnd =
                                                                                CustomWidgets.utcToTimezone(positionsDetails.actualEnd?.toString() ?? "", eventData.eventTimeZone!);

                                                                            // Get user-entered values
                                                                            String
                                                                                enteredContractorStart =
                                                                                contractorActualStartControllers[posId]?.text ?? "".trim();
                                                                            String
                                                                                enteredClientStart =
                                                                                clientActualStartControllers[posId]?.text ?? "".trim();
                                                                            String
                                                                                enteredContractorEnd =
                                                                                contractorActualEndControllers[posId]?.text ?? "".trim();
                                                                            String
                                                                                enteredClientEnd =
                                                                                clientActualEndControllers[posId]?.text ?? "".trim();
                                                                            String
                                                                                enteredContractorOT =
                                                                                contractorOtControllers[posId]?.text ?? "".trim();
                                                                            String
                                                                                enteredClientOT =
                                                                                clientOtControllers[posId]?.text ?? "".trim();
                                                                            String
                                                                                enteredContractorDT =
                                                                                contractorDtControllers[posId]?.text ?? "".trim();
                                                                            String
                                                                                enteredClientDT =
                                                                                clientDtControllers[posId]?.text ?? "".trim();
                                                                            String
                                                                                enteredContractorMealPenalty =
                                                                                contractorMealPenaltyMap[posId] ?? "".trim();
                                                                            String
                                                                                enteredClientMealPenalty =
                                                                                clientMealPenaltyMap[posId] ?? "".trim();
                                                                            String
                                                                                enteredContractorPenaltyHours =
                                                                                contractorPenaltyHoursControllers[posId]?.text ?? "".trim();
                                                                            String
                                                                                enteredClientPenaltyHours =
                                                                                clientPenaltyHoursControllers[posId]?.text ?? "".trim();
                                                                            String
                                                                                enteredContractorFirstBreak =
                                                                                contractorInBreak1Controllers[posId]?.text ?? "".trim();
                                                                            String
                                                                                enteredClientFirstBreak =
                                                                                clientInBreak1Controllers[posId]?.text ?? "".trim();
                                                                            String
                                                                                enteredContractorInBreak1 =
                                                                                contractorOutBreak1Controllers[posId]?.text ?? "".trim();
                                                                            String
                                                                                enteredClientInBreak1 =
                                                                                clientOutBreak1Controllers[posId]?.text ?? "".trim();
                                                                            String
                                                                                enteredContractorSecondBreak =
                                                                                contractorInBreak2Controllers[posId]?.text ?? "".trim();
                                                                            String
                                                                                enteredClientSecondBreak =
                                                                                clientInBreak2Controllers[posId]?.text ?? "".trim();
                                                                            String
                                                                                enteredContractorInBreak2 =
                                                                                contractorOutBreak2Controllers[posId]?.text ?? "".trim();
                                                                            String
                                                                                enteredClientInBreak2 =
                                                                                clientOutBreak2Controllers[posId]?.text ?? "".trim();
                                                                            String
                                                                                enteredNotes =
                                                                                noteControllers[posId]?.text ?? "".trim();

                                                                            // Get actual values from positionsDetails
                                                                            String
                                                                                actualContractorStart =
                                                                                positionsDetails.contractorActualStart?.toString() ?? "";
                                                                            String
                                                                                actualClientStart =
                                                                                positionsDetails.actualStart?.toString() ?? "";
                                                                            String
                                                                                actualContractorEnd =
                                                                                positionsDetails.contractorActualEnd?.toString() ?? "";
                                                                            String
                                                                                actualClientEnd =
                                                                                positionsDetails.actualEnd?.toString() ?? "";
                                                                            String
                                                                                actualContractorOT =
                                                                                positionsDetails.contractorOT?.toString() ?? "";
                                                                            String
                                                                                actualClientOT =
                                                                                positionsDetails.oT?.toString() ?? "";
                                                                            String
                                                                                actualContractorDT =
                                                                                positionsDetails.contractorDT?.toString() ?? "";
                                                                            String
                                                                                actualClientDT =
                                                                                positionsDetails.dT?.toString() ?? "";
                                                                            String
                                                                                actualContractorMealPenalty =
                                                                                positionsDetails.contractorMealPenalty?.toString() ?? "";
                                                                            String
                                                                                actualClientMealPenalty =
                                                                                positionsDetails.mealPenalty?.toString() ?? "";
                                                                            String
                                                                                contractorPenaltyHours =
                                                                                positionsDetails.contractorMealPenaltyHours?.toString() ?? "";
                                                                            String
                                                                                clientPenaltyHours =
                                                                                positionsDetails.mealPenaltyHours?.toString() ?? "";
                                                                            String
                                                                                actualContractorFirstBreak =
                                                                                positionsDetails.contractorFirstBreak?.toString() ?? "";
                                                                            String
                                                                                actualClientFirstBreak =
                                                                                positionsDetails.firstBreak?.toString() ?? "";
                                                                            String
                                                                                actualContractorInBreak1 =
                                                                                positionsDetails.contractorAfterFirstBreakIn?.toString() ?? "";
                                                                            String
                                                                                actualClientInBreak1 =
                                                                                positionsDetails.afterFirstBreakIn?.toString() ?? "";
                                                                            String
                                                                                actualContractorSecondBreak =
                                                                                positionsDetails.contractorSecondBreak?.toString() ?? "";
                                                                            String
                                                                                actualClientSecondBreak =
                                                                                positionsDetails.secondBreak?.toString() ?? "";
                                                                            String
                                                                                actualContractorInBreak2 =
                                                                                positionsDetails.contractorAfterSecondBreakIn?.toString() ?? "";
                                                                            String
                                                                                actualClientInBreak2 =
                                                                                positionsDetails.afterSecondBreakIn?.toString() ?? "";
                                                                            String
                                                                                actualNotes =
                                                                                positionsDetails.notes?.toString() ?? "";

                                                                            if (positionsDetails.contractorActualStart == null &&
                                                                                positionsDetails.contractorActualEnd == null &&
                                                                                positionsDetails.actualStart == null &&
                                                                                positionsDetails.actualEnd == null) {
                                                                              hitUpdatePositionApi(positionsDetails.positionId!, positionsDetails.sId!, positionsDetails.positionName!, posId, positionsDetails, "");
                                                                              hasUnsavedChangesMap[posId] = false;
                                                                            } // Check if ANY value has changed
                                                                            else if (contractorActualStart != enteredContractorStart ||
                                                                                clientActualStart != enteredClientStart ||
                                                                                contractorActualEnd != enteredContractorEnd ||
                                                                                clientActualEnd != enteredClientEnd ||
                                                                                actualContractorOT != enteredContractorOT ||
                                                                                actualClientOT != enteredClientOT ||
                                                                                actualContractorDT != enteredContractorDT ||
                                                                                actualClientDT != enteredClientDT ||
                                                                                actualContractorMealPenalty != enteredContractorMealPenalty ||
                                                                                actualClientMealPenalty != enteredClientMealPenalty ||
                                                                                contractorPenaltyHours != enteredContractorPenaltyHours ||
                                                                                clientPenaltyHours != enteredClientPenaltyHours ||
                                                                                actualContractorFirstBreak != enteredContractorFirstBreak ||
                                                                                actualClientFirstBreak != enteredClientFirstBreak ||
                                                                                actualContractorInBreak1 != enteredContractorInBreak1 ||
                                                                                actualClientInBreak1 != enteredClientInBreak1 ||
                                                                                actualContractorSecondBreak != enteredContractorSecondBreak ||
                                                                                actualClientSecondBreak != enteredClientSecondBreak ||
                                                                                actualContractorInBreak2 != enteredContractorInBreak2 ||
                                                                                actualClientInBreak2 != enteredClientInBreak2 ||
                                                                                actualNotes != enteredNotes) {
                                                                              Get.find<AdminApprovedEventAndPositionsController>().reasonController.clear();
                                                                              hitUpdatePositionApi(positionsDetails.positionId!, positionsDetails.sId!, positionsDetails.positionName!, posId, positionsDetails, Get.find<AdminApprovedEventAndPositionsController>().reasonController.text);
                                                                              hasUnsavedChangesMap[posId] = false;
                                                                              // if (userModel?.userRole == 'admin' ||
                                                                              //     userModel?.userRole == 'superAdmin') {
                                                                              //   hitUpdatePositionApi(positionsDetails.positionId!, positionsDetails.sId!, positionsDetails.positionName!, posId, positionsDetails, Get.find<AdminApprovedEventAndPositionsController>().reasonController.text);
                                                                              //   hasUnsavedChangesMap[posId] = false;
                                                                              // } else {
                                                                              //   // _showReasonDialog(index: allPositionsIndex, positionsDetails: positionsDetails);
                                                                              // }
                                                                            }
                                                                          },
                                                                          color: pinkColor,
                                                                          title: "Save Edits")),
                                                                  SizedBox(
                                                                    width: 2.w,
                                                                  ),
                                                                  Expanded(
                                                                    child:
                                                                        CustomButton(
                                                                      isEnabled:
                                                                          true,
                                                                      onTap:
                                                                          () {
                                                                        List<String>
                                                                            reasons =
                                                                            [];
                                                                        bool isPoEnabled = CustomWidgets.isPoEnable(
                                                                            positionsDetails.timeIn ??
                                                                                '',
                                                                            positionsDetails.timeOut ??
                                                                                '',
                                                                            eventData.eventTimeZone ??
                                                                                '');
                                                                        bool
                                                                            hasActualTimes =
                                                                            (positionsDetails.actualStart != null && positionsDetails.actualEnd != null) ||
                                                                                (positionsDetails.contractorActualStart != null && positionsDetails.contractorActualEnd != null);
                                                                        bool
                                                                            hasContractor =
                                                                            positionsDetails.assignedContractor !=
                                                                                null;
                                                                        bool
                                                                            isAgreementAccepted =
                                                                            positionsDetails.assignedContractor?.isAgreementAccepted ??
                                                                                false;

                                                                        bool
                                                                            isGustoApproved =
                                                                            positionsDetails.assignedContractor?.isGustoApproved ??
                                                                                false;
                                                                        bool
                                                                            hasUnsavedChanges =
                                                                            hasUnsavedChangesMap[posId] ??
                                                                                false;

                                                                        if (!hasContractor) {
                                                                          reasons
                                                                              .add("No contractor is assigned to this position.");
                                                                        }
                                                                        if (!isPoEnabled) {
                                                                          reasons
                                                                              .add("The shift has not ended yet. You can only generate the PO/TimeSheet after the shift is completed.");
                                                                        }
                                                                        if (!hasActualTimes) {
                                                                          reasons
                                                                              .add("Actual start and end times are required to generate the PO/TimeSheet.");
                                                                        }
                                                                        if (hasContractor &&
                                                                            !isAgreementAccepted) {
                                                                          reasons
                                                                              .add("The contractor has not accepted the required agreements.");
                                                                        }

                                                                        if (hasUnsavedChanges) {
                                                                          reasons
                                                                              .add("There are unsaved changes. Please save your changes before generating the PO/TimeSheet.");
                                                                        }

                                                                        if (hasContractor &&
                                                                            !isGustoApproved) {
                                                                          reasons
                                                                              .add("Contractor is not HR approved.");
                                                                        }

                                                                        if (reasons
                                                                            .isNotEmpty) {
                                                                          showDisabledReasonDialog(
                                                                              reasons);
                                                                          return;
                                                                        }

                                                                        // Original onTap logic
                                                                        void
                                                                            performGeneratePoAction() {
                                                                          // Block if contractor hasn't accepted agreements
                                                                          final contractor =
                                                                              positionsDetails.assignedContractor;
                                                                          if (contractor != null &&
                                                                              contractor.isAgreementAccepted == false) {
                                                                            CustomWidgets.errorSnackBar(content: "Contractor has not accepted the required agreements yet.");
                                                                            return;
                                                                          }

                                                                          // Determine if the contractor is third-party
                                                                          // Determine contractor type
                                                                          final contractorType = positionsDetails.outSourceContractorId != null
                                                                              ? positionsDetails.outSourceContractorId?.contractorType
                                                                              : positionsDetails.assignedContractor?.contractorType;
                                                                          debugPrint(
                                                                              'Contractor Type: $contractorType');
                                                                          debugPrint(
                                                                              'Assigned Contractor: ${positionsDetails.assignedContractor}');
                                                                          debugPrint(
                                                                              'Outsource Contractor ID: ${positionsDetails.outSourceContractorId}');

                                                                          // Check if contractor is thirdParty or outSource
                                                                          final isThirdParty =
                                                                              contractorType == 'thirdParty';
                                                                          final isOutSource =
                                                                              contractorType == 'outSource';
                                                                          if (positionsDetails.outSourceContractorId != null
                                                                              ? positionsDetails.outSourceContractorId?.isProvisionalContractor ?? false
                                                                              : positionsDetails.assignedContractor?.isProvisionalContractor ?? false) {
                                                                            CustomAlertDialog.showAlertDialog(
                                                                                onTap: () {
                                                                                  Get.back();
                                                                                },
                                                                                title: "Alert",
                                                                                btnText: "OK",
                                                                                color: pinkColor,
                                                                                subTitle: "The assigned contractor have some missing details, please fill those before generating a Purchase order.");
                                                                            return;
                                                                          }

                                                                          debugPrint(
                                                                              'isThirdParty: $isThirdParty, isOutSource: $isOutSource');

                                                                          // Determine if contractor needs onboarding/approval
                                                                          final bool requiresAction = isThirdParty
                                                                              ? !(positionsDetails.assignedContractor?.isOnBoarding ?? false)
                                                                              : isOutSource
                                                                                  ? !(positionsDetails.assignedContractor?.isOnBoarding ?? false)
                                                                                  : !(positionsDetails.assignedContractor?.isGustoApproved ?? false);
                                                                          debugPrint(
                                                                              'requiresAction: $requiresAction');
                                                                          if (requiresAction) {
                                                                            if (userModel?.userRole == 'admin' ||
                                                                                userModel?.userRole == 'superAdmin') {
                                                                              // 🔹 Admin or SuperAdmin
                                                                              String subTitle = '';
                                                                              String btnText = '';

                                                                              if (isThirdParty) {
                                                                                subTitle = "Contractor ${getContractorDisplayName(positionsDetails.assignedContractor)} is a third-party contractor and has not been onboarded yet. Please onboard this contractor before generating a Purchase Order.";
                                                                                btnText = "Onboard Contractor";
                                                                              } else if (isOutSource) {
                                                                                subTitle = "Contractor ${getContractorDisplayName(positionsDetails.outSourceContractorId)} is associated with third-party contractor ${getContractorDisplayName(positionsDetails.assignedContractor)}, who is not yet onboarded. Please onboard the third-party contractor before generating a Purchase Order.";
                                                                                btnText = "Onboard Contractor";
                                                                              }

                                                                              CustomAlertDialog.showAlertDialog(
                                                                                onTap: () {
                                                                                  Get.back();
                                                                                  Get.toNamed(Routes.adminContractor);
                                                                                },
                                                                                btnText: btnText,
                                                                                title: "Alert",
                                                                                subTitle: subTitle,
                                                                              );
                                                                            } else {
                                                                              // 🔹 Non-admin case
                                                                              String subTitle = '';

                                                                              if (isThirdParty) {
                                                                                subTitle = "Contractor ${getContractorDisplayName(positionsDetails.assignedContractor)} is a third-party contractor and has not been onboarded yet. Please contact admin to onboard.";
                                                                              } else if (isOutSource) {
                                                                                subTitle = "Contractor ${getContractorDisplayName(positionsDetails.assignedContractor)} is associated with third-party contractor ${positionsDetails.assignedContractor?.thirdPartyContractorName}, who is not yet onboarded. Please contact admin to onboard.";
                                                                              } else {
                                                                                subTitle = "Contractor ${getContractorDisplayName(positionsDetails.assignedContractor)} is not HR approved. Please contact admin to approve contractor.";
                                                                              }

                                                                              CustomAlertDialog.showAlertDialog(
                                                                                onTap: () {
                                                                                  Get.back();
                                                                                },
                                                                                btnText: "Ok",
                                                                                title: "Alert",
                                                                                subTitle: subTitle,
                                                                              );
                                                                            }
                                                                            return;
                                                                          }

                                                                          if (positionsDetails.isGustoApproved ==
                                                                              true) {
                                                                            CustomAlertDialog.showAlertDialog(
                                                                                onTap: () {
                                                                                  Get.back();
                                                                                  Get.toNamed(Routes.adminContractor);
                                                                                },
                                                                                title: "Alert",
                                                                                subTitle: "Contractor ${getContractorDisplayName(positionsDetails.assignedContractor)} is not approved. Please approve contractor first.",
                                                                                btnText: "Approve Contractor");
                                                                            return;
                                                                          } else {
                                                                            adminSowAndPoController.sessionId.value =
                                                                                id ?? "";
                                                                            adminSowAndPoController.eventId.value =
                                                                                eventId ?? "";
                                                                            adminSowAndPoController.positionId.value =
                                                                                positionsDetails.sId ?? "";

                                                                            if (positionsDetails.assignedContractor != null &&
                                                                                positionsDetails.timeIn != null &&
                                                                                positionsDetails.timeOut != null) {
                                                                              DateTime? timeIn = DateTime.tryParse(positionsDetails.timeIn!);
                                                                              DateTime? timeOut = DateTime.tryParse(positionsDetails.timeOut!);

                                                                              addPositionsActualStartEndTime(positionsDetails.sId, id);

                                                                              if (timeOut != null) {
                                                                                if (CustomWidgets.isAfterTimeOutInTimeZone(timeOut, eventData.eventTimeZone ?? '')) {
                                                                                  Get.toNamed(Routes.adminSowAndPoGenerateScreen, arguments: {
                                                                                    "isFromFrom": false,
                                                                                    "assignedContractor": positionsDetails.assignedContractor?.id,
                                                                                    "isShowMessage": (positionsDetails.isContractorChanged ?? false) || (positionsDetails.isShiftEditedAfterPOSent ?? false),
                                                                                  })?.then((_) {
                                                                                    List<dynamic> selectedPositions = buildYourEventController.positionsSelection.toList();

                                                                                    _updateSelectedPositionsWithFreshData(selectedPositions);
                                                                                  });
                                                                                }
                                                                              } else {
                                                                                Get.toNamed(Routes.adminSowAndPoGenerateScreen, arguments: {
                                                                                  "isFromFrom": false,
                                                                                  "assignedContractor": positionsDetails.assignedContractor?.id,
                                                                                  "isShowMessage": (positionsDetails.isContractorChanged ?? false) || (positionsDetails.isShiftEditedAfterPOSent ?? false),
                                                                                })?.then((_) {
                                                                                  List<dynamic> selectedPositions = buildYourEventController.positionsSelection.toList();

                                                                                  _updateSelectedPositionsWithFreshData(selectedPositions);
                                                                                });
                                                                              }
                                                                            }
                                                                          }
                                                                        }

                                                                        if (editedPositions
                                                                            .isNotEmpty) {
                                                                          showUnsavedChangesDialog(
                                                                              onDiscard: performGeneratePoAction);
                                                                          return;
                                                                        }

                                                                        performGeneratePoAction();
                                                                      },
                                                                      color: (positionsDetails.assignedContractor == null ||
                                                                              positionsDetails.assignedContractor?.isAgreementAccepted == false ||
                                                                              positionsDetails.assignedContractor?.isGustoApproved == false)
                                                                          ? Colors.grey
                                                                          : CustomWidgets.isPoEnable(positionsDetails.timeIn ?? '', positionsDetails.timeOut ?? '', eventData.eventTimeZone ?? '') && ((positionsDetails.actualStart != null && positionsDetails.actualEnd != null) || (positionsDetails.contractorActualStart != null && positionsDetails.contractorActualEnd != null)) && !(hasUnsavedChangesMap[posId] ?? false)
                                                                              ? greenColor
                                                                              : Colors.grey,
                                                                      title:
                                                                          "Generate PO/TimeSheet",
                                                                    ),
                                                                  ),
                                                                  IconButton(
                                                                    padding:
                                                                        const EdgeInsets
                                                                            .all(
                                                                            0),
                                                                    alignment:
                                                                        Alignment
                                                                            .center,
                                                                    icon: const Icon(
                                                                        Icons
                                                                            .history,
                                                                        color:
                                                                            pinkColor,
                                                                        size:
                                                                            25),
                                                                    onPressed:
                                                                        () {
                                                                      if (positionsDetails
                                                                              .assignedContractor
                                                                              ?.id !=
                                                                          null) {
                                                                        showDialog(
                                                                          context:
                                                                              context,
                                                                          builder: (context) =>
                                                                              POHistoryDialog(
                                                                            eventId:
                                                                                eventData.sId ?? "",
                                                                            contractorId:
                                                                                positionsDetails.assignedContractor!.id!,
                                                                          ),
                                                                        );
                                                                      } else {
                                                                        CustomWidgets.errorSnackBar(
                                                                            content:
                                                                                "No contractor assigned to this position.");
                                                                      }
                                                                    },
                                                                  ),
                                                                ],
                                                              ),
                                                              SizedBox(
                                                                  height: 1.h),
                                                              if ((positionsDetails
                                                                          .isClientApproved ??
                                                                      false) &&
                                                                  (positionsDetails
                                                                          .isClientReApproved ??
                                                                      false))
                                                                const CustomText(
                                                                  text:
                                                                      "Client Approved",
                                                                  textColor:
                                                                      greenColor,
                                                                  textSize: 12,
                                                                ),
                                                              SizedBox(
                                                                  height: 1.h),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  SizedBox(height: 1.h),
                                                  Container(
                                                    width: double.infinity,
                                                    // height: 4.h,
                                                    decoration:
                                                        const BoxDecoration(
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
                                                        setState(() {
                                                          expandedListMap[
                                                                  posId] =
                                                              !(expandedListMap[
                                                                      posId] ??
                                                                  false);
                                                        });
                                                      },
                                                      child: Center(
                                                        child: Icon(
                                                          isExpanded
                                                              ? Icons
                                                                  .keyboard_arrow_up
                                                              : Icons
                                                                  .keyboard_arrow_down,
                                                          color: Colors.black,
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
                                );
                              }),
                        ],
                      ),
                    ),
                  ),
                  if (editedPositions.length > 1)

                    // log("editedPositions $editedPositions");
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 15.0),
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width * 0.6,
                          child: CustomButton(
                            onTap: () async {
                              if (editedPositions.isNotEmpty) {
                                await updateMulSessionsPositionApi(
                                    editedPositions,
                                    allPositions,
                                    sessionData.sId ?? "");
                                editedPositions.clear();
                              } else {
                                CustomWidgets.errorSnackBar(
                                    content: "No changes detected");
                              }
                            },
                            color: pinkColor,
                            title: "Save All Changes",
                          ),
                        ),
                      ),
                    )
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  // Add these helper methods for field name conversions
  String convertNormalToContractorFieldName(String normalFieldName) {
    Map<String, String> fieldMappings = {
      'actualStart': 'contractorActualStart',
      'actualEnd': 'contractorActualEnd',
      'oT': 'contractorOT',
      'dT': 'contractorDT',
      'firstBreak': 'contractorFirstBreak',
      'afterFirstBreakIn': 'contractorAfterFirstBreakIn',
      'secondBreak': 'contractorSecondBreak',
      'afterSecondBreakIn': 'contractorAfterSecondBreakIn',
      'mealPenalty': 'contractorMealPenalty',
      'mealPenaltyHours': 'contractorMealPenaltyHours',
      'actualMidnightOT': 'contractorActualMidnightOT',
    };
    return fieldMappings[normalFieldName] ?? normalFieldName;
  }

  String convertContractorToNormalFieldName(String contractorFieldName) {
    Map<String, String> fieldMappings = {
      'contractorActualStart': 'actualStart',
      'contractorActualEnd': 'actualEnd',
      'contractorOT': 'oT',
      'contractorDT': 'dT',
      'contractorFirstBreak': 'firstBreak',
      'contractorAfterFirstBreakIn': 'afterFirstBreakIn',
      'contractorSecondBreak': 'secondBreak',
      'contractorAfterSecondBreakIn': 'afterSecondBreakIn',
      'contractorMealPenalty': 'mealPenalty',
      'contractorMealPenaltyHours': 'mealPenaltyHours',
      'contractorActualMidnightOT': 'actualMidnightOT',
    };
    return fieldMappings[contractorFieldName] ?? contractorFieldName;
  }

  bool isContractorField(String fieldName) {
    return fieldName.startsWith('contractor') ||
        fieldName == 'contractorActualStart' ||
        fieldName == 'contractorActualEnd' ||
        fieldName == 'contractorOT' ||
        fieldName == 'contractorDT' ||
        fieldName == 'contractorFirstBreak' ||
        fieldName == 'contractorAfterFirstBreakIn' ||
        fieldName == 'contractorSecondBreak' ||
        fieldName == 'contractorAfterSecondBreakIn' ||
        fieldName == 'contractorMealPenalty' ||
        fieldName == 'contractorMealPenaltyHours' ||
        fieldName == 'contractorActualMidnightOT';
  }

  List<String> get timeFields => [
        'actualStart',
        'actualEnd',
        'contractorActualStart',
        'contractorActualEnd',
        'firstBreak',
        'afterFirstBreakIn',
        'secondBreak',
        'afterSecondBreakIn',
        'contractorFirstBreak',
        'contractorAfterFirstBreakIn',
        'contractorSecondBreak',
        'contractorAfterSecondBreakIn'
      ];

  // Update the _applyCopyAction method with improved logic from JS code
  void _applyCopyAction(
      {required String applyMode,
      required String copyMode,
      required String currentId,
      required bool isStart,
      required String value,
      required List allPositions,
      required dynamic updateEditedPosition,
      required bool californiaContractorPO_SOW}) {
    // Determine field names based on which this is start time or end time
    String clientField = isStart ? 'actualStart' : 'actualEnd';
    String contractorField =
        isStart ? 'contractorActualStart' : 'contractorActualEnd';

    // Find the index of the current position for above/below comparisons
    int currentIndex = allPositions.indexWhere((pos) => pos.sId == currentId);

    for (int i = 0; i < allPositions.length; i++) {
      PositionsDetails position = allPositions[i] as PositionsDetails;
      String id = position.sId ?? '';
      if (id.isEmpty) continue;

      // Skip positions without assigned contractors
      if (position.assignedContractor == null) continue;

      // Handle ABOVE/BELOW/SELECTED filtering logic
      if (applyMode == 'above') {
        if (i >= currentIndex) continue; // Skip current and later positions
      } else if (applyMode == 'below') {
        if (i <= currentIndex) continue; // Skip current and earlier positions
      } else if (applyMode == 'selected') {
        if (!(selectedPositionsMap[id] ?? false))
          continue; // Skip non-selected positions
      }

      bool isSplit = isClientAndConPosTermsDifferent(
          pos: position, isCalifornia: californiaContractorPO_SOW);

      // Handle different copy modes with respect to split rows
      switch (copyMode) {
        case 'contractor':
        case 'copy_contractor_only':
          if (isSplit) {
            if (isStart) {
              contractorActualStartControllers[id]!.text = value;
            } else {
              contractorActualEndControllers[id]!.text = value;
            }
          }
          break;

        case 'copy_contractor_common':
          if (isStart) {
            contractorActualStartControllers[id]!.text = value;
            if (!isSplit) {
              clientActualStartControllers[id]!.text = value;
            }
          } else {
            contractorActualEndControllers[id]!.text = value;
            if (!isSplit) {
              clientActualEndControllers[id]!.text = value;
            }
          }
          break;

        case 'client':
        case 'copy_client_only':
          if (isSplit) {
            if (isStart) {
              clientActualStartControllers[id]!.text = value;
            } else {
              clientActualEndControllers[id]!.text = value;
            }
          }
          break;

        case 'copy_client_common':
          if (isStart) {
            clientActualStartControllers[id]!.text = value;
            if (!isSplit) {
              contractorActualStartControllers[id]!.text = value;
            }
          } else {
            clientActualEndControllers[id]!.text = value;
            if (!isSplit) {
              contractorActualEndControllers[id]!.text = value;
            }
          }
          break;

        case 'common':
        case 'copy_common_only':
          if (!isSplit) {
            if (isStart) {
              contractorActualStartControllers[id]!.text = value;
              clientActualStartControllers[id]!.text = value;
            } else {
              contractorActualEndControllers[id]!.text = value;
              clientActualEndControllers[id]!.text = value;
            }
          }
          break;

        case 'copy_common_client':
          if (isStart) {
            clientActualStartControllers[id]!.text = value;
            if (!isSplit) {
              contractorActualStartControllers[id]!.text = value;
            }
          } else {
            clientActualEndControllers[id]!.text = value;
            if (!isSplit) {
              contractorActualEndControllers[id]!.text = value;
            }
          }
          break;

        case 'copy_common_contractor':
          if (isStart) {
            contractorActualStartControllers[id]!.text = value;
            if (!isSplit) {
              clientActualStartControllers[id]!.text = value;
            }
          } else {
            contractorActualEndControllers[id]!.text = value;
            if (!isSplit) {
              clientActualEndControllers[id]!.text = value;
            }
          }
          break;

        case 'copy_all':
          // Apply to both contractor and client fields regardless of split status
          if (isStart) {
            contractorActualStartControllers[id]!.text = value;
            clientActualStartControllers[id]!.text = value;
          } else {
            contractorActualEndControllers[id]!.text = value;
            clientActualEndControllers[id]!.text = value;
          }
          break;
      }

      // Mark the position as edited
      updateEditedPosition(id);
    }
  }

  _showActualStartAndEndAssignOption(dynamic offset, String posId, bool isStart,
      String currentValue, List allPositions, dynamic updateEditedPosition,
      {required String fieldType, required bool californiaContractorPO_SOW}) {
    // Calculate fieldName for generalization (though not fully used here, for future)
    String fieldName = isStart
        ? (fieldType == 'contractor' ? 'contractorActualStart' : 'actualStart')
        : (fieldType == 'contractor' ? 'contractorActualEnd' : 'actualEnd');

    bool hasSplitRows = hasAnySplitRows(allPositions.cast<PositionsDetails>());

    List<PopupMenuEntry<String>> menuItems = [
      const PopupMenuItem<String>(
        value: 'all',
        child: CustomText(
          text: 'Apply to all',
          textSize: 10,
          textColor: whiteColor,
          fontWeight: FontWeight.w400,
        ),
      ),
      const PopupMenuItem<String>(
        value: 'below',
        child: CustomText(
          text: 'Apply to below',
          textSize: 10,
          textColor: whiteColor,
          fontWeight: FontWeight.w400,
        ),
      ),
      const PopupMenuItem<String>(
        value: 'above',
        child: CustomText(
          text: 'Apply to above',
          textSize: 10,
          textColor: whiteColor,
          fontWeight: FontWeight.w400,
        ),
      ),
      const PopupMenuItem<String>(
        value: 'selected',
        child: CustomText(
          text: 'Apply to selected',
          textSize: 10,
          textColor: whiteColor,
          fontWeight: FontWeight.w400,
        ),
      ),
    ];

    if (hasSplitRows) {
      menuItems.add(const PopupMenuDivider());

      String defaultCopy = '';
      if (fieldType == 'contractor') {
        defaultCopy = 'copy_contractor_only';
      } else if (fieldType == 'client') {
        defaultCopy = 'copy_client_only';
      } else if (fieldType == 'common') {
        defaultCopy = 'copy_common_only';
      }

      if (fieldType == 'contractor') {
        menuItems.addAll([
          PopupMenuItem<String>(
            value: 'copy_contractor_only',
            child: _buildPopupTile('Copy to contractor only rows',
                'copy_contractor_only' == defaultCopy),
          ),
          PopupMenuItem<String>(
            value: 'copy_contractor_common',
            child: _buildPopupTile('Copy to contractor & common rows only',
                'copy_contractor_common' == defaultCopy),
          ),
          PopupMenuItem<String>(
            value: 'copy_all',
            child:
                _buildPopupTile('Copy to all rows', 'copy_all' == defaultCopy),
          ),
        ]);
      } else if (fieldType == 'client') {
        menuItems.addAll([
          PopupMenuItem<String>(
            value: 'copy_client_only',
            child: _buildPopupTile(
                'Copy to client only rows', 'copy_client_only' == defaultCopy),
          ),
          PopupMenuItem<String>(
            value: 'copy_client_common',
            child: _buildPopupTile('Copy to client & common rows only',
                'copy_client_common' == defaultCopy),
          ),
          PopupMenuItem<String>(
            value: 'copy_all',
            child:
                _buildPopupTile('Copy to all rows', 'copy_all' == defaultCopy),
          ),
        ]);
      } else if (fieldType == 'common') {
        menuItems.addAll([
          PopupMenuItem<String>(
            value: 'copy_common_only',
            child: _buildPopupTile(
                'Copy to common rows only', 'copy_common_only' == defaultCopy),
          ),
          PopupMenuItem<String>(
            value: 'copy_all',
            child:
                _buildPopupTile('Copy to all rows', 'copy_all' == defaultCopy),
          ),
          PopupMenuItem<String>(
            value: 'copy_common_client',
            child: _buildPopupTile('Copy to common & client rows',
                'copy_common_client' == defaultCopy),
          ),
          PopupMenuItem<String>(
            value: 'copy_common_contractor',
            child: _buildPopupTile('Copy to common & contractor rows',
                'copy_common_contractor' == defaultCopy),
          ),
        ]);
      }
    }

    showMenu<String>(
      color: blackColor,
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: pinkColor),
      ),
      position:
          RelativeRect.fromLTRB(offset.dx, offset.dy, offset.dx, offset.dy),
      items: menuItems,
    ).then((String? result) {
      if (result == null) return;

      String? applyMode;
      String? copyMode;

      if (['all', 'below', 'above', 'selected'].contains(result)) {
        applyMode = result;
        copyMode = fieldType;
        _applyCopyAction(
            applyMode: applyMode,
            copyMode: copyMode,
            currentId: posId,
            isStart: isStart,
            value: currentValue,
            allPositions: allPositions,
            updateEditedPosition: updateEditedPosition,
            californiaContractorPO_SOW: californiaContractorPO_SOW);
      } else {
        copyMode = result;
        _showApplyOptionsMenu(offset).then((String? applyResult) {
          if (applyResult != null) {
            _applyCopyAction(
                applyMode: applyResult,
                copyMode: copyMode ?? "",
                currentId: posId,
                isStart: isStart,
                value: currentValue,
                allPositions: allPositions,
                updateEditedPosition: updateEditedPosition,
                californiaContractorPO_SOW: californiaContractorPO_SOW);
          }
        });
      }
    });
  }

  void _showFieldValueAssignOption(
      dynamic offset,
      String posId,
      String fieldName,
      String currentValue,
      List allPositions,
      dynamic updateEditedPosition,
      {required String fieldType,
      required bool californiaContractorPO_SOW}) {
    bool hasSplitRows = hasAnySplitRows(allPositions.cast<PositionsDetails>());

    List<PopupMenuEntry<String>> menuItems = [
      const PopupMenuItem<String>(
        value: 'all',
        child: CustomText(
          text: 'Apply to all',
          textSize: 10,
          textColor: whiteColor,
          fontWeight: FontWeight.w400,
        ),
      ),
      const PopupMenuItem<String>(
        value: 'below',
        child: CustomText(
          text: 'Apply to below',
          textSize: 10,
          textColor: whiteColor,
          fontWeight: FontWeight.w400,
        ),
      ),
      const PopupMenuItem<String>(
        value: 'above',
        child: CustomText(
          text: 'Apply to above',
          textSize: 10,
          textColor: whiteColor,
          fontWeight: FontWeight.w400,
        ),
      ),
      const PopupMenuItem<String>(
        value: 'selected',
        child: CustomText(
          text: 'Apply to selected',
          textSize: 10,
          textColor: whiteColor,
          fontWeight: FontWeight.w400,
        ),
      ),
    ];

    // Add the split row options if needed (similar to _showActualStartAndEndAssignOption)
    if (hasSplitRows) {
      menuItems.add(const PopupMenuDivider());

      String defaultCopy = '';
      if (fieldType == 'contractor') {
        defaultCopy = 'copy_contractor_only';
      } else if (fieldType == 'client') {
        defaultCopy = 'copy_client_only';
      } else if (fieldType == 'common') {
        defaultCopy = 'copy_common_only';
      }

      if (fieldType == 'contractor') {
        menuItems.addAll([
          PopupMenuItem<String>(
            value: 'copy_contractor_only',
            child: _buildPopupTile('Copy to contractor only rows',
                'copy_contractor_only' == defaultCopy),
          ),
          PopupMenuItem<String>(
            value: 'copy_contractor_common',
            child: _buildPopupTile('Copy to contractor & common rows only',
                'copy_contractor_common' == defaultCopy),
          ),
          PopupMenuItem<String>(
            value: 'copy_all',
            child:
                _buildPopupTile('Copy to all rows', 'copy_all' == defaultCopy),
          ),
        ]);
      } else if (fieldType == 'client') {
        menuItems.addAll([
          PopupMenuItem<String>(
            value: 'copy_client_only',
            child: _buildPopupTile(
                'Copy to client only rows', 'copy_client_only' == defaultCopy),
          ),
          PopupMenuItem<String>(
            value: 'copy_client_common',
            child: _buildPopupTile('Copy to client & common rows only',
                'copy_client_common' == defaultCopy),
          ),
          PopupMenuItem<String>(
            value: 'copy_all',
            child:
                _buildPopupTile('Copy to all rows', 'copy_all' == defaultCopy),
          ),
        ]);
      } else if (fieldType == 'common') {
        menuItems.addAll([
          PopupMenuItem<String>(
            value: 'copy_common_only',
            child: _buildPopupTile(
                'Copy to common rows only', 'copy_common_only' == defaultCopy),
          ),
          PopupMenuItem<String>(
            value: 'copy_all',
            child:
                _buildPopupTile('Copy to all rows', 'copy_all' == defaultCopy),
          ),
          PopupMenuItem<String>(
            value: 'copy_common_client',
            child: _buildPopupTile('Copy to common & client rows',
                'copy_common_client' == defaultCopy),
          ),
          PopupMenuItem<String>(
            value: 'copy_common_contractor',
            child: _buildPopupTile('Copy to common & contractor rows',
                'copy_common_contractor' == defaultCopy),
          ),
        ]);
      }
    }

    showMenu<String>(
      color: blackColor,
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: pinkColor),
      ),
      position:
          RelativeRect.fromLTRB(offset.dx, offset.dy, offset.dx, offset.dy),
      items: menuItems,
    ).then((String? result) {
      if (result == null) return;

      String? applyMode;
      String? copyMode;

      if (['all', 'below', 'above', 'selected'].contains(result)) {
        applyMode = result;
        copyMode = fieldType;
        applyFieldValueToPositions(
            applyMode: applyMode,
            copyMode: copyMode,
            currentId: posId,
            fieldName: fieldName,
            fieldValue: currentValue,
            allPositions: allPositions,
            updateEditedPosition: updateEditedPosition,
            californiaContractorPO_SOW: californiaContractorPO_SOW);
      } else {
        copyMode = result;
        _showApplyOptionsMenu(offset).then((String? applyResult) {
          if (applyResult != null) {
            applyFieldValueToPositions(
                applyMode: applyResult,
                copyMode: copyMode ?? "",
                currentId: posId,
                fieldName: fieldName,
                fieldValue: currentValue,
                allPositions: allPositions,
                updateEditedPosition: updateEditedPosition,
                californiaContractorPO_SOW: californiaContractorPO_SOW);
          }
        });
      }
    });
  }

  Widget _buildPopupTile(String title, bool isSelected) {
    return ListTile(
      dense: true,
      minTileHeight: 40,
      tileColor: isSelected ? pinkColor : Colors.transparent,
      contentPadding: EdgeInsets.zero,
      title: Padding(
        padding: const EdgeInsets.only(left: 8.0),
        child: CustomText(
          text: title,
          textSize: 10,
          textColor: whiteColor,
        ),
      ),
    );
  }

  void applyFieldValueToPositions(
      {required String applyMode,
      required String copyMode,
      required String currentId,
      required String fieldName,
      required dynamic fieldValue,
      required List allPositions,
      required dynamic updateEditedPosition,
      required bool californiaContractorPO_SOW}) {
    bool isContractor = this.isContractorField(fieldName);
    bool isTimeField = timeFields.contains(fieldName);
    int currentIndex = allPositions.indexWhere((pos) => pos.sId == currentId);
    for (int i = 0; i < allPositions.length; i++) {
      PositionsDetails position = allPositions[i] as PositionsDetails;
      String id = position.sId ?? '';
      if (id.isEmpty) continue;
      if (allPositions[i].assignedContractor == null) continue;

      if (applyMode == 'above') {
        if (i >= currentIndex) continue; // Skip current and later positions
      } else if (applyMode == 'below') {
        if (i <= currentIndex) continue; // Skip current and earlier positions
      } else if (applyMode == 'selected') {
        if (!(selectedPositionsMap[id] ?? false))
          continue; // Skip non-selected positions
      }

      bool isSplit = isClientAndConPosTermsDifferent(
          pos: position, isCalifornia: californiaContractorPO_SOW);

      switch (copyMode) {
        case 'contractor':
        case 'copy_contractor_only':
          if (isSplit && isContractor) {
            _setPositionFieldValue(
                id, position, fieldName, fieldValue, isTimeField);
          }
          break;

        case 'copy_contractor_common':
          if (isContractor) {
            _setPositionFieldValue(
                id, position, fieldName, fieldValue, isTimeField);
            if (!isSplit) {
              String clientFieldName =
                  convertContractorToNormalFieldName(fieldName);
              _setPositionFieldValue(
                  id, position, clientFieldName, fieldValue, isTimeField);
            }
          }
          break;

        case 'client':
        case 'copy_client_only':
          if (isSplit && !isContractor) {
            _setPositionFieldValue(
                id, position, fieldName, fieldValue, isTimeField);
          }
          break;

        case 'copy_client_common':
          if (!isContractor) {
            _setPositionFieldValue(
                id, position, fieldName, fieldValue, isTimeField);
            if (!isSplit) {
              String contractorFieldName =
                  convertNormalToContractorFieldName(fieldName);
              _setPositionFieldValue(
                  id, position, contractorFieldName, fieldValue, isTimeField);
            }
          }
          break;

        case 'common':
        case 'copy_common_only':
          if (!isSplit) {
            _setPositionFieldValue(
                id, position, fieldName, fieldValue, isTimeField);
            if (isContractor) {
              String clientFieldName =
                  convertContractorToNormalFieldName(fieldName);
              _setPositionFieldValue(
                  id, position, clientFieldName, fieldValue, isTimeField);
            } else {
              String contractorFieldName =
                  convertNormalToContractorFieldName(fieldName);
              _setPositionFieldValue(
                  id, position, contractorFieldName, fieldValue, isTimeField);
            }
          }
          break;

        case 'copy_common_client':
          if (!isContractor) {
            _setPositionFieldValue(
                id, position, fieldName, fieldValue, isTimeField);
            if (!isSplit) {
              String contractorFieldName =
                  convertNormalToContractorFieldName(fieldName);
              _setPositionFieldValue(
                  id, position, contractorFieldName, fieldValue, isTimeField);
            }
          }
          break;

        case 'copy_common_contractor':
          if (isContractor) {
            _setPositionFieldValue(
                id, position, fieldName, fieldValue, isTimeField);
            if (!isSplit) {
              String clientFieldName =
                  convertContractorToNormalFieldName(fieldName);
              _setPositionFieldValue(
                  id, position, clientFieldName, fieldValue, isTimeField);
            }
          }
          break;

        case 'copy_all':
          _setPositionFieldValue(
              id, position, fieldName, fieldValue, isTimeField);
          if (!isSplit) {
            if (isContractor) {
              String clientFieldName =
                  convertContractorToNormalFieldName(fieldName);
              _setPositionFieldValue(
                  id, position, clientFieldName, fieldValue, isTimeField);
            } else {
              String contractorFieldName =
                  convertNormalToContractorFieldName(fieldName);
              _setPositionFieldValue(
                  id, position, contractorFieldName, fieldValue, isTimeField);
            }
          }
          break;
      }

      updateEditedPosition(id);
    }
  }

  // Helper method to set a field value on a position
  void _setPositionFieldValue(String index, PositionsDetails position,
      String fieldName, dynamic value, bool isTimeField) {
    // Handle time fields specially
    if (isTimeField) {
      switch (fieldName) {
        case 'actualStart':
          clientActualStartControllers[index]?.text = value;
          break;
        case 'actualEnd':
          clientActualEndControllers[index]?.text = value;
          break;
        case 'contractorActualStart':
          contractorActualStartControllers[index]?.text = value;
          break;
        case 'contractorActualEnd':
          contractorActualEndControllers[index]?.text = value;
          break;
        case 'firstBreak':
          clientInBreak1Controllers[index]?.text = value;
          break;
        case 'afterFirstBreakIn':
          clientOutBreak1Controllers[index]?.text = value;
          break;
        case 'secondBreak':
          clientInBreak2Controllers[index]?.text = value;
          break;
        case 'afterSecondBreakIn':
          clientOutBreak2Controllers[index]?.text = value;
          break;
        case 'contractorFirstBreak':
          contractorInBreak1Controllers[index]?.text = value;
          break;
        case 'contractorAfterFirstBreakIn':
          contractorOutBreak1Controllers[index]?.text = value;
          break;
        case 'contractorSecondBreak':
          contractorInBreak2Controllers[index]?.text = value;
          break;
        case 'contractorAfterSecondBreakIn':
          contractorOutBreak2Controllers[index]?.text = value;
          break;
      }
    } else {
      // Handle non-time fields
      switch (fieldName) {
        case 'contractorOT':
          contractorOtControllers[index]?.text = value;
          break;
        case 'oT':
          clientOtControllers[index]?.text = value;
          break;
        case 'contractorDT':
          contractorDtControllers[index]?.text = value;
          break;
        case 'dT':
          clientDtControllers[index]?.text = value;
          break;
        case 'contractorMealPenalty':
          contractorMealPenaltyMap[index] = value;
          break;
        case 'mealPenalty':
          clientMealPenaltyMap[index] = value;
          break;
        case 'contractorMealPenaltyHours':
          contractorPenaltyHoursControllers[index]?.text = value;
          break;
        case 'mealPenaltyHours':
          clientPenaltyHoursControllers[index]?.text = value;
          break;
        case 'contractorActualMidnightOT':
          contractorMidnightOtControllers[index]?.text = value;
          break;
        case 'actualMidnightOT':
          clientMidnightOtControllers[index]?.text = value;
          break;
        case 'notes':
          noteControllers[index]?.text = value;
          break;
      }
    }
  }

  // Generic method for showing apply options menu
  Future<String?> _showApplyOptionsMenu(dynamic offset) async {
    return await showMenu<String>(
      color: blackColor,
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: pinkColor),
      ),
      position:
          RelativeRect.fromLTRB(offset.dx, offset.dy, offset.dx, offset.dy),
      items: const [
        PopupMenuItem<String>(
          value: 'all',
          child: CustomText(
            text: 'Apply to all',
            textSize: 10,
            textColor: whiteColor,
            fontWeight: FontWeight.w400,
          ),
        ),
        PopupMenuItem<String>(
          value: 'below',
          child: CustomText(
            text: 'Apply to below',
            textSize: 10,
            textColor: whiteColor,
            fontWeight: FontWeight.w400,
          ),
        ),
        PopupMenuItem<String>(
          value: 'above',
          child: CustomText(
            text: 'Apply to above',
            textSize: 10,
            textColor: whiteColor,
            fontWeight: FontWeight.w400,
          ),
        ),
        PopupMenuItem<String>(
          value: 'selected',
          child: CustomText(
            text: 'Apply to selected',
            textSize: 10,
            textColor: whiteColor,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  _showSessionCalenderFilterOption(dynamic offset) {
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
                      heading: "Start Date  ",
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

  generatePO(PositionsDetails data) async {
    CustomWidgets.showLoader();
    await DioClient().patch(
        "${ApiUrls.POGenerated}?eventId=${eventId!}&contractorId=${data.assignedContractor}",
        {}).then((value) async {
      Get.back();
      if (value != null) {
        await adminSowAndPoController.hitPoDetailApi(data.assignedContractor);
        addPositionsActualStartEndTime(data.sId, id);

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
        Get.toNamed(Routes.adminSowAndPoGenerateScreen, arguments: {
          "isFromFrom": false,
          "assignedContractor": data.assignedContractor
        });
      }
    });
  }

  addPositionsActualStartEndTime(pId, sessionId) async {
    // CustomWidgets.showLoader();
    await DioClient().put(
        "${ApiUrls.addPositionsActualStartEndTime}?sessionId=${sessionId!}&id=$pId",
        {}).then((value) {
      // Get.back();
      if (value != null) {}
    });
  }

  // hitPoDetailApi(contractorId) async {
  //   CustomWidgets.showLoader();
  //   await DioClient()
  //       .get(
  //           "${ApiUrls.getEventContractorDetailsForPo}?eventId=${eventId!}&contractorId=$contractorId")
  //       .then((value) {
  //     Get.back();
  //     if (value != null) {
  //       var response = SingleResponse<SowDetailModel>.fromJson(
  //           value.data, (json) => SowDetailModel.fromJson(json));
  //       adminSowAndPoController.sowDetailModel.value =
  //           response.data ?? SowDetailModel();
  //       adminSowAndPoController.positionData.clear();
  //       for (PositionDataModel positionDatas
  //           in (adminSowAndPoController.sowDetailModel.value.positionData ??
  //               [])) {
  //         adminSowAndPoController.isPOAccepted.value =
  //             positionDatas.isPoAccepted!;
  //         adminSowAndPoController.isPoLinkSend.value =
  //             positionDatas.isPoLinkSend!;

  //         adminSowAndPoController.isPoAutoAccepted.value =
  //             positionDatas.isPoAutoAccepted!;
  //         adminSowAndPoController.isPORejected.value =
  //             positionDatas.isPoRejected!;
  //         adminSowAndPoController.isPORegenerated.value =
  //             positionDatas.isPORegenerated!;
  //         adminSowAndPoController.positionData.add(positionDatas);
  //       }
  //       Get.toNamed(Routes.adminSowAndPoGenerateScreen, arguments: {
  //         "isFromFrom": false,
  //         "assignedContractor": contractorId
  //       });
  //     }
  //   });
  // }

  void _showAlertDialog(String positionName) {
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          height: 25.h,
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              const CustomText(
                text: "Alert",
                textColor: whiteColor,
              ),
              SizedBox(
                height: 2.h,
              ),
              CustomText(
                text:
                    "Please assign a contractor to the position $positionName",
                textColor: whiteColor,
                textAlign: TextAlign.center,
                textSize: 12,
              ),
              SizedBox(
                height: 2.5.h,
              ),
              Row(
                children: [
                  SizedBox(
                    width: 4.w,
                  ),
                  Expanded(
                      child: CustomStrokeBtn(
                          onTap: () {
                            Get.back();
                          },
                          title: "Cancel"))
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  hitUpdatePositionApi(
      String positionId,
      String sId,
      String positionName,
      String index,
      PositionsDetails positionsDetails,
      String reasonText) async {
    print("update api called $index");
    bool showSplitFields = isClientAndConPosTermsDifferent(
      pos: positionsDetails,
      isCalifornia: Get.find<AdminApprovedEventAndPositionsController>()
              .newRequestDetailModel
              .value
              .eventData
              ?.terms
              ?.californiaContractorPO_SOW ??
          false,
    );
    // Check if all required fields are filled
    if (showSplitFields) {
      // For split fields, we need to validate client fields separately
      if (clientActualStartControllers[index] == null ||
          clientActualStartControllers[index]!.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please select actual start time");
        return;
      }
      if (clientActualEndControllers[index] == null ||
          clientActualEndControllers[index]!.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please select actual end time");
        return;
      }
      // Contractor fields are validated separately only if contractor is assigned
      if (positionsDetails.assignedContractor != null) {
        if (contractorActualStartControllers[index] == null ||
            contractorActualStartControllers[index]!.text.trim().isEmpty) {
          CustomWidgets.errorSnackBar(
              content: "Please select actual start time");
          return;
        }
        if (contractorActualEndControllers[index] == null ||
            contractorActualEndControllers[index]!.text.trim().isEmpty) {
          CustomWidgets.errorSnackBar(content: "Please select actual end time");
          return;
        }
      }
    } else {
      // For common fields, we validate client fields only (since they're the same as contractor fields)
      if (clientActualStartControllers[index] == null ||
          clientActualStartControllers[index]!.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please select actual start time");
        return;
      }
      if (clientActualEndControllers[index] == null ||
          clientActualEndControllers[index]!.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please select actual end time");
        return;
      }
    }
    // if (contractorOtControllers[index].text.trim().isEmpty || clientOtControllers[index].text.trim().isEmpty) {
    //   CustomWidgets.errorSnackBar(content: "Please select OT time");
    //   return;
    // }
    // if (contractorDtControllers[index].text.trim().isEmpty || clientDtControllers[index].text.trim().isEmpty) {
    //   CustomWidgets.errorSnackBar(content: "Please select DT time");
    //   return;
    // }

    // Create a map to store the updated position data including new additional details
    var now = DateTime.parse(positionsDetails.startDate!);
    // log("Date: $now");
    // final timeFormat = DateFormat.jm();

    var map = {
      "positions": [
        {
          "id": sId ?? "",
          "sessionId": id ?? "",
          "positionId": positionId ?? "",
          // "positionName": positionName ?? "",
          // if (showSplitFields)
          "contractorMealPenalty":
              showSplitFields ? contractorMealPenaltyMap[index] : null,
          "mealPenalty": clientMealPenaltyMap[index],
          // if (showSplitFields)
          "contractorMealPenaltyHours": showSplitFields
              ? contractorMealPenaltyMap[index] == 'Yes'
                  ? contractorPenaltyHoursControllers[index]?.text
                  : ''
              : null,
          "mealPenaltyHours": clientMealPenaltyMap[index] == 'Yes'
              ? clientPenaltyHoursControllers[index]?.text
              : '',
          // if (showSplitFields)
          "contractorActualStart": showSplitFields
              ? CustomWidgets.convertToUtc(
                  contractorActualStartControllers[index]?.text ?? "",
                  now,
                  Get.find<AdminApprovedEventAndPositionsController>()
                      .newRequestDetailModel
                      .value
                      .eventData!
                      .eventTimeZone!)
              : null,
          "actualStart": CustomWidgets.convertToUtc(
              clientActualStartControllers[index]?.text ?? "",
              now,
              Get.find<AdminApprovedEventAndPositionsController>()
                  .newRequestDetailModel
                  .value
                  .eventData!
                  .eventTimeZone!),
          // if (showSplitFields)
          "contractorActualEnd": showSplitFields
              ? CustomWidgets.convertToUtc(
                  contractorActualEndControllers[index]?.text ?? "",
                  now,
                  Get.find<AdminApprovedEventAndPositionsController>()
                      .newRequestDetailModel
                      .value
                      .eventData!
                      .eventTimeZone!)
              : null,
          "actualEnd": CustomWidgets.convertToUtc(
              clientActualEndControllers[index]?.text ?? "",
              now,
              Get.find<AdminApprovedEventAndPositionsController>()
                  .newRequestDetailModel
                  .value
                  .eventData!
                  .eventTimeZone!),
          // if (showSplitFields)
          "contractorOT": showSplitFields
              ? contractorOtControllers[index]?.text.trim()
              : null,
          "oT": clientOtControllers[index]?.text.trim(),
          // if (showSplitFields)
          "contractorDT": showSplitFields
              ? contractorDtControllers[index]?.text.trim()
              : null,
          "dT": clientDtControllers[index]?.text.trim(),
          "actualMidnightOT": clientMidnightOtControllers[index]?.text.trim(),
          // if (showSplitFields)
          "contractorActualMidnightOT": showSplitFields
              ? contractorMidnightOtControllers[index]?.text.trim()
              : null,
          // if (showSplitFields)
          "contractorAfterFirstBreakIn": showSplitFields
              ? contractorOutBreak1Controllers[index]?.text.trim().isEmpty ??
                      true
                  ? ""
                  : CustomWidgets.convertToUtc(
                      contractorOutBreak1Controllers[index]?.text.trim() ?? "",
                      now,
                      Get.find<AdminApprovedEventAndPositionsController>()
                          .newRequestDetailModel
                          .value
                          .eventData!
                          .eventTimeZone!)
              : null,
          "afterFirstBreakIn":
              clientOutBreak1Controllers[index]?.text.trim().isEmpty ?? true
                  ? ""
                  : CustomWidgets.convertToUtc(
                      clientOutBreak1Controllers[index]?.text.trim() ?? "",
                      now,
                      Get.find<AdminApprovedEventAndPositionsController>()
                          .newRequestDetailModel
                          .value
                          .eventData!
                          .eventTimeZone!),
          // if (showSplitFields)
          "contractorFirstBreak": showSplitFields
              ? contractorInBreak1Controllers[index]?.text.trim().isEmpty ??
                      true
                  ? ""
                  : CustomWidgets.convertToUtc(
                      contractorInBreak1Controllers[index]?.text.trim() ?? "",
                      now,
                      Get.find<AdminApprovedEventAndPositionsController>()
                          .newRequestDetailModel
                          .value
                          .eventData!
                          .eventTimeZone!)
              : null,
          "firstBreak":
              clientInBreak1Controllers[index]?.text.trim().isEmpty ?? true
                  ? ""
                  : CustomWidgets.convertToUtc(
                      clientInBreak1Controllers[index]?.text.trim() ?? "",
                      now,
                      Get.find<AdminApprovedEventAndPositionsController>()
                          .newRequestDetailModel
                          .value
                          .eventData!
                          .eventTimeZone!),
          // if (showSplitFields)
          "contractorAfterSecondBreakIn": showSplitFields
              ? contractorOutBreak2Controllers[index]?.text.trim().isEmpty ??
                      true
                  ? ""
                  : CustomWidgets.convertToUtc(
                      contractorOutBreak2Controllers[index]?.text.trim() ?? "",
                      now,
                      Get.find<AdminApprovedEventAndPositionsController>()
                          .newRequestDetailModel
                          .value
                          .eventData!
                          .eventTimeZone!)
              : null,
          "afterSecondBreakIn":
              clientOutBreak2Controllers[index]?.text.trim().isEmpty ?? true
                  ? ""
                  : CustomWidgets.convertToUtc(
                      clientOutBreak2Controllers[index]?.text.trim() ?? "",
                      now,
                      Get.find<AdminApprovedEventAndPositionsController>()
                          .newRequestDetailModel
                          .value
                          .eventData!
                          .eventTimeZone!),
          // if (showSplitFields)
          "contractorSecondBreak": showSplitFields
              ? contractorInBreak2Controllers[index]?.text.trim().isEmpty ??
                      true
                  ? ""
                  : CustomWidgets.convertToUtc(
                      contractorInBreak2Controllers[index]?.text.trim() ?? "",
                      now,
                      Get.find<AdminApprovedEventAndPositionsController>()
                          .newRequestDetailModel
                          .value
                          .eventData!
                          .eventTimeZone!)
              : null,
          "secondBreak":
              clientInBreak2Controllers[index]?.text.trim().isEmpty ?? true
                  ? ""
                  : CustomWidgets.convertToUtc(
                      clientInBreak2Controllers[index]?.text.trim() ?? "",
                      now,
                      Get.find<AdminApprovedEventAndPositionsController>()
                          .newRequestDetailModel
                          .value
                          .eventData!
                          .eventTimeZone!),
          "notes": noteControllers[index]?.text.trim(),
        }
      ]
    };
    // if (reasonText.isNotEmpty) {
    //   map['reason'] = reasonText;
    // }
    log("Data Loaded: $map");

    CustomWidgets.showLoader();

    // Make a PUT request to the API to update the position data
    await DioClient()
        .put(
      "${ApiUrls.updateMulSessionsPosition}?eventId=$eventId",
      map,
    )
        .then((value) async {
      // Hide the loader
      CustomWidgets.hideLoader();

      // Check if the update was successful
      if (value != null) {
        // Add log entries to track changes made to the position data
        UserModel userModel = Get.find<Storage>().restoreUserData();
        Map<String, dynamic> previous = {
          "contractorActualStart": positionsDetails.contractorActualStart,
          "actualStart": positionsDetails.actualStart,
          "contractorActualEnd": positionsDetails.contractorActualEnd,
          "actualEnd": positionsDetails.actualEnd,
          "contractorOT": positionsDetails.contractorOT,
          "oT": positionsDetails.oT,
          "contractorDT": positionsDetails.contractorDT,
          "dT": positionsDetails.dT,
          "contractorAfterFirstBreakIn":
              positionsDetails.contractorAfterFirstBreakIn,
          "afterFirstBreakIn": positionsDetails.afterFirstBreakIn,
          "contractorMealPenaltyHours":
              positionsDetails.contractorMealPenaltyHours,
          "mealPenaltyHours": positionsDetails.mealPenaltyHours,
          "contractorFirstBreak": positionsDetails.contractorFirstBreak,
          "firstBreak": positionsDetails.firstBreak,
          "contractorAfterSecondBreakIn":
              positionsDetails.contractorAfterSecondBreakIn,
          "afterSecondBreakIn": positionsDetails.afterSecondBreakIn,
          "contractorSecondBreak": positionsDetails.contractorSecondBreak,
          "secondBreak": positionsDetails.secondBreak,
          "notes": positionsDetails.notes,
        };
        Map<String, dynamic> updated = {
          // if (showSplitFields)
          "contractorActualStart": showSplitFields
              ? CustomWidgets.convertToUtc(
                  contractorActualStartControllers[index]?.text.trim() ?? "",
                  now,
                  Get.find<AdminApprovedEventAndPositionsController>()
                      .newRequestDetailModel
                      .value
                      .eventData!
                      .eventTimeZone!)
              : null,
          "actualStart": CustomWidgets.convertToUtc(
              clientActualStartControllers[index]?.text.trim() ?? "",
              now,
              Get.find<AdminApprovedEventAndPositionsController>()
                  .newRequestDetailModel
                  .value
                  .eventData!
                  .eventTimeZone!),
          // if (showSplitFields)
          "contractorActualEnd": showSplitFields
              ? CustomWidgets.convertToUtc(
                  contractorActualEndControllers[index]?.text.trim() ?? "",
                  now,
                  Get.find<AdminApprovedEventAndPositionsController>()
                      .newRequestDetailModel
                      .value
                      .eventData!
                      .eventTimeZone!)
              : null,
          "actualEnd": CustomWidgets.convertToUtc(
              clientActualEndControllers[index]?.text.trim() ?? "",
              now,
              Get.find<AdminApprovedEventAndPositionsController>()
                  .newRequestDetailModel
                  .value
                  .eventData!
                  .eventTimeZone!),
          "contractorOT": contractorOtControllers[index]?.text.trim() ?? "",
          "oT": clientOtControllers[index]?.text.trim(),
          "contractorDT": contractorDtControllers[index]?.text.trim(),
          "dT": clientDtControllers[index]?.text.trim(),
          "actualMidnightOT": clientMidnightOtControllers[index]?.text.trim(),
          "contractorActualMidnightOT":
              contractorMidnightOtControllers[index]?.text.trim(),
          if (contractorMealPenaltyMap[index] == 'Yes')
            "contractorMealPenaltyHours":
                contractorPenaltyHoursControllers[index]?.text.trim(),
          if (clientMealPenaltyMap[index] == 'Yes')
            "mealPenaltyHours":
                clientPenaltyHoursControllers[index]?.text.trim(),
          // if (showSplitFields)
          "contractorAfterFirstBreakIn": showSplitFields
              ? contractorOutBreak1Controllers[index]?.text.trim().isEmpty ??
                      true
                  ? ""
                  : CustomWidgets.convertToUtc(
                      contractorOutBreak1Controllers[index]?.text.trim() ?? "",
                      now,
                      Get.find<AdminApprovedEventAndPositionsController>()
                          .newRequestDetailModel
                          .value
                          .eventData!
                          .eventTimeZone!)
              : null,
          "afterFirstBreakIn":
              clientOutBreak1Controllers[index]?.text.trim().isEmpty ?? true
                  ? ""
                  : CustomWidgets.convertToUtc(
                      clientOutBreak1Controllers[index]?.text.trim() ?? "",
                      now,
                      Get.find<AdminApprovedEventAndPositionsController>()
                          .newRequestDetailModel
                          .value
                          .eventData!
                          .eventTimeZone!),
          // if (showSplitFields)
          "contractorFirstBreak": showSplitFields
              ? contractorInBreak1Controllers[index]?.text.trim().isEmpty ??
                      true
                  ? ""
                  : CustomWidgets.convertToUtc(
                      contractorInBreak1Controllers[index]?.text.trim() ?? "",
                      now,
                      Get.find<AdminApprovedEventAndPositionsController>()
                          .newRequestDetailModel
                          .value
                          .eventData!
                          .eventTimeZone!)
              : null,
          "firstBreak":
              clientInBreak1Controllers[index]?.text.trim().isEmpty ?? true
                  ? ""
                  : CustomWidgets.convertToUtc(
                      clientInBreak1Controllers[index]?.text.trim() ?? "",
                      now,
                      Get.find<AdminApprovedEventAndPositionsController>()
                          .newRequestDetailModel
                          .value
                          .eventData!
                          .eventTimeZone!),
          // if (showSplitFields)
          "contractorAfterSecondBreakIn": showSplitFields
              ? contractorOutBreak2Controllers[index]?.text.trim().isEmpty ??
                      true
                  ? ""
                  : CustomWidgets.convertToUtc(
                      contractorOutBreak2Controllers[index]?.text.trim() ?? "",
                      now,
                      Get.find<AdminApprovedEventAndPositionsController>()
                          .newRequestDetailModel
                          .value
                          .eventData!
                          .eventTimeZone!)
              : null,
          "afterSecondBreakIn":
              clientOutBreak2Controllers[index]?.text.trim().isEmpty ?? true
                  ? ""
                  : CustomWidgets.convertToUtc(
                      clientOutBreak2Controllers[index]?.text.trim() ?? "",
                      now,
                      Get.find<AdminApprovedEventAndPositionsController>()
                          .newRequestDetailModel
                          .value
                          .eventData!
                          .eventTimeZone!),
          // if (showSplitFields)
          "contractorSecondBreak": showSplitFields
              ? contractorInBreak2Controllers[index]?.text.trim().isEmpty ??
                      true
                  ? ""
                  : CustomWidgets.convertToUtc(
                      contractorInBreak2Controllers[index]?.text.trim() ?? "",
                      now,
                      Get.find<AdminApprovedEventAndPositionsController>()
                          .newRequestDetailModel
                          .value
                          .eventData!
                          .eventTimeZone!)
              : null,
          "secondBreak":
              clientInBreak2Controllers[index]?.text.trim().isEmpty ?? true
                  ? ""
                  : CustomWidgets.convertToUtc(
                      clientInBreak2Controllers[index]?.text.trim() ?? "",
                      now,
                      Get.find<AdminApprovedEventAndPositionsController>()
                          .newRequestDetailModel
                          .value
                          .eventData!
                          .eventTimeZone!),
          "notes": noteControllers[index]?.text.trim(),
        };
        Map<String, dynamic> changedFields =
            getChangedFields(previous: previous, updated: updated);
        changedFields['previousValues']["id"] = sId;
        changedFields['previousValues']["sessionId"] =
            Get.find<AdminApprovedEventAndPositionsController>()
                .sessionId
                .value;
        changedFields['previousValues']["name"] = positionName;
        changedFields['updatedValues']["id"] = sId;
        changedFields['updatedValues']["name"] = positionName;
        changedFields['updatedValues']["sessionId"] =
            Get.find<AdminApprovedEventAndPositionsController>()
                .sessionId
                .value;
        Map updatedValues = {
          "contractorActualStart":
              contractorActualStartControllers[index]?.text.trim(),
          "actualStart": clientActualStartControllers[index]?.text.trim(),
          "contractorActualEnd":
              contractorActualEndControllers[index]?.text.trim(),
          "actualEnd": clientActualEndControllers[index]?.text.trim(),
          "contractorOT": contractorOtControllers[index]?.text.trim(),
          "oT": clientOtControllers[index]?.text.trim(),
          "contractorDT": contractorDtControllers[index]?.text.trim(),
          "dT": clientDtControllers[index]?.text.trim(),
          "actualMidnightOT": clientMidnightOtControllers[index]?.text.trim(),
          "contractorActualMidnightOT":
              contractorMidnightOtControllers[index]?.text.trim(),
          "contractorAfterFirstBreakIn":
              contractorInBreak1Controllers[index]?.text.trim(),
          "afterFirstBreakIn": clientInBreak1Controllers[index]?.text.trim(),
          "contractorMealPenaltyHours":
              contractorPenaltyHoursControllers[index]?.text.trim(),
          "mealPenaltyHours": clientPenaltyHoursControllers[index]?.text.trim(),
          "contractorFirstBreak":
              contractorOutBreak1Controllers[index]?.text.trim(),
          "firstBreak": clientOutBreak1Controllers[index]?.text.trim(),
          "contractorAfterSecondBreakIn":
              contractorInBreak2Controllers[index]?.text.trim(),
          "afterSecondBreakIn": clientInBreak2Controllers[index]?.text.trim(),
          "contractorSecondBreak":
              contractorOutBreak2Controllers[index]?.text.trim(),
          "secondBreak": clientOutBreak2Controllers[index]?.text.trim(),
          "notes": noteControllers[index]?.text.trim(),
          "actionById": userModel.id,
          "sessionId": Get.find<AdminApprovedEventAndPositionsController>()
              .sessionId
              .value,
          "description":
              "${Get.find<AdminApprovedEventAndPositionsController>().sessionName.value} session is deleted",
        };
        CustomWidgets.successSnackBar(content: "Position updated successfully");
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          await Get.find<AdminApprovedEventAndPositionsController>()
              .hitGetActionRequiredDetailApi(eventId ?? '', isEventsTab: true);
          // Get.back();
        });
        editedPositions.remove(positionsDetails);
        hasUnsavedChangesMap[index] = false;
        await Get.find<AdminApprovedEventAndPositionsController>()
            .fetchSessionPositions(eventIds: eventId ?? '');

        if (changedFields["previousValues"].isNotEmpty) {
          await DioClient().put("${ApiUrls.addEditLogV2}/$eventId", {
            "logData": [
              {
                "actionById": userModel.id,
                "description": "$positionName is edited",
                "eventId": eventId,
                "positionId": positionsDetails.sId,
                ...changedFields, // includes previousValues and updatedValues
              }
            ]
          });
        }
        // Log API call to record the updates
        await DioClient().put(
          "${ApiUrls.addLog}/$eventId",
          updatedValues,
        );

        // Update the event status to reflect changes
        var eventMap = {
          "isEventEditedAfterEstimate": true,
        };
        await DioClient()
            .patch("${ApiUrls.isEventEditedAfterEstimate}/$eventId", eventMap)
            .then((value) {});

        // Display success message
        // submittedEventsController.hitGetSessionPositions(id ?? '');
      }
    });
  }

  Map<String, dynamic> getChangedFields({
    required Map<String, dynamic> previous,
    required Map<String, dynamic> updated,
  }) {
    Map<String, dynamic> previousChanges = {};
    Map<String, dynamic> updatedChanges = {};

    final displayFormat = DateFormat('hh:mm a');

    updated.forEach((key, newValue) {
      final oldValue = previous[key];
      if (newValue == null || (newValue is String && newValue.trim().isEmpty)) {
        return;
      }

      // Check if the value is a UTC timestamp
      if (key.contains("actual") ||
          key.contains("Break") ||
          key.contains("In") ||
          key.contains("Out") ||
          key.contains("contractor")) {
        // If both are not empty
        if ((oldValue?.toString().isNotEmpty ?? false) &&
            (newValue?.toString().isNotEmpty ?? false)) {
          try {
            DateTime? oldDateTime =
                DateTime.tryParse(oldValue?.toString() ?? "");
            DateTime? newDateTime =
                DateTime.tryParse(newValue?.toString() ?? "");

            if (oldDateTime != null && newDateTime != null) {
              final oldFormatted = displayFormat.format(oldDateTime);
              final newFormatted = displayFormat.format(newDateTime);

              if (oldFormatted != newFormatted) {
                previousChanges[key] = oldValue;
                updatedChanges[key] = newValue;
              }
            } else {
              // If either couldn't be parsed as a date, compare as strings
              if (oldValue != newValue) {
                previousChanges[key] = oldValue;
                updatedChanges[key] = newValue;
              }
            }
          } catch (e) {
            // If parsing fails, fall back to string comparison
            if (oldValue != newValue) {
              previousChanges[key] = oldValue;
              updatedChanges[key] = newValue;
            }
          }
        } else if (oldValue != newValue) {
          // One is null/empty, one is not
          previousChanges[key] = oldValue;
          updatedChanges[key] = newValue;
        }
      } else {
        // Non-time fields (like OT, DT, notes, etc.)
        if (_areValuesDifferent(oldValue, newValue)) {
          previousChanges[key] = oldValue;
          updatedChanges[key] = newValue;
        }
      }
    });

    return {
      "previousValues": previousChanges,
      "updatedValues": updatedChanges,
    };
  }

  bool _areValuesDifferent(dynamic oldValue, dynamic newValue) {
    if (oldValue == null || newValue == null) {
      return oldValue != newValue;
    }

    // Compare dates using UTC normalized time
    if (oldValue is String && newValue is String) {
      DateTime? oldDate = DateTime.tryParse(oldValue);
      DateTime? newDate = DateTime.tryParse(newValue);

      if (oldDate != null && newDate != null) {
        return oldDate.compareTo(newDate) != 0;
      }
    }

    // Regular comparison
    return oldValue != newValue;
  }

  updateMulSessionsPositionApi(
    List<PositionsDetails> editedPositions,
    List allPositions,
    String sessionId,
    // PositionsDetails positionsDetails,
  ) async {
    if (editedPositions.isEmpty) {
      CustomWidgets.errorSnackBar(content: "No changes detected");
      return;
    }
    //  bool showSplitFields = isClientAndConPosTermsDifferent(
    //   pos: positionsDetails,
    //   isCalifornia: Get.find<AdminApprovedEventAndPositionsController>()
    //           .newRequestDetailModel
    //           .value
    //           .eventData
    //           ?.terms
    //           ?.californiaContractorPO_SOW ??
    //       false,
    // );

    List<Map<String, dynamic>> positionsList = [];

    for (var position in editedPositions) {
      String id = position.sId ?? '';
      if (id.isEmpty) continue;

      // Check if terms are different for this position
      bool showSplitFields = isClientAndConPosTermsDifferent(
        pos: position,
        isCalifornia: Get.find<AdminApprovedEventAndPositionsController>()
                .newRequestDetailModel
                .value
                .eventData
                ?.terms
                ?.californiaContractorPO_SOW ??
            false,
      );

      // int index = allPositions.indexOf(position);
      DateTime now;
      try {
        now = DateTime.parse(position.startDate!);
      } catch (e) {
        log("Invalid date format: ${position.startDate}");
        // Handle gracefully or reformat string before parsing
        now = DateTime.now(); // fallback
      }
      String timezone = Get.find<AdminApprovedEventAndPositionsController>()
          .newRequestDetailModel
          .value
          .eventData!
          .eventTimeZone!;

      positionsList.add({
        "id": position.sId ?? "",
        "sessionId": sessionId,
        "positionId": position.positionId ?? "",
        "contractorMealPenalty":
            showSplitFields ? contractorMealPenaltyMap[id] : null,
        "mealPenalty": clientMealPenaltyMap[id],
        "contractorMealPenaltyHours": showSplitFields
            ? contractorMealPenaltyMap[id] == 'Yes'
                ? contractorPenaltyHoursControllers[id]?.text
                : ''
            : null,
        "mealPenaltyHours": clientMealPenaltyMap[id] == 'Yes'
            ? clientPenaltyHoursControllers[id]?.text
            : '',
        "contractorActualStart": showSplitFields
            ? CustomWidgets.convertToUtc(
                contractorActualStartControllers[id]?.text ?? "", now, timezone)
            : null,
        "actualStart": CustomWidgets.convertToUtc(
            clientActualStartControllers[id]?.text ?? "", now, timezone),
        "contractorActualEnd": showSplitFields
            ? CustomWidgets.convertToUtc(
                contractorActualEndControllers[id]?.text ?? "", now, timezone)
            : null,
        "actualEnd": CustomWidgets.convertToUtc(
            clientActualEndControllers[id]?.text ?? "", now, timezone),
        "contractorOT": showSplitFields
            ? contractorOtControllers[id]?.text.trim() ?? ""
            : null,
        "oT": clientOtControllers[id]?.text.trim() ?? "",
        "contractorDT": showSplitFields
            ? contractorDtControllers[id]?.text.trim() ?? ""
            : null,
        "dT": clientDtControllers[id]?.text.trim() ?? "",
        "actualMidnightOT": clientMidnightOtControllers[id]?.text.trim() ?? "",
        "contractorActualMidnightOT": showSplitFields
            ? contractorMidnightOtControllers[id]?.text.trim() ?? ""
            : null,
        "contractorAfterFirstBreakIn": showSplitFields
            ? contractorOutBreak1Controllers[id]?.text.trim().isEmpty ?? true
                ? ""
                : CustomWidgets.convertToUtc(
                    contractorOutBreak1Controllers[id]?.text.trim() ?? "",
                    now,
                    timezone)
            : null,
        "afterFirstBreakIn":
            clientOutBreak1Controllers[id]?.text.trim().isEmpty ?? true
                ? ""
                : CustomWidgets.convertToUtc(
                    clientOutBreak1Controllers[id]?.text.trim() ?? "",
                    now,
                    timezone),
        "contractorFirstBreak": showSplitFields
            ? contractorInBreak1Controllers[id]?.text.trim().isEmpty ?? true
                ? ""
                : CustomWidgets.convertToUtc(
                    contractorInBreak1Controllers[id]?.text.trim() ?? "",
                    now,
                    timezone)
            : null,
        "firstBreak": clientInBreak1Controllers[id]?.text.trim().isEmpty ?? true
            ? ""
            : CustomWidgets.convertToUtc(
                clientInBreak1Controllers[id]?.text.trim() ?? "",
                now,
                timezone),
        "contractorAfterSecondBreakIn": showSplitFields
            ? contractorOutBreak2Controllers[id]?.text.trim().isEmpty ?? true
                ? ""
                : CustomWidgets.convertToUtc(
                    contractorOutBreak2Controllers[id]?.text.trim() ?? "",
                    now,
                    timezone)
            : null,
        "afterSecondBreakIn":
            clientOutBreak2Controllers[id]?.text.trim().isEmpty ?? true
                ? ""
                : CustomWidgets.convertToUtc(
                    clientOutBreak2Controllers[id]?.text.trim() ?? "",
                    now,
                    timezone),
        "contractorSecondBreak": showSplitFields
            ? contractorInBreak2Controllers[id]?.text.trim().isEmpty ?? true
                ? ""
                : CustomWidgets.convertToUtc(
                    contractorInBreak2Controllers[id]?.text.trim() ?? "",
                    now,
                    timezone)
            : null,
        "secondBreak":
            clientInBreak2Controllers[id]?.text.trim().isEmpty ?? true
                ? ""
                : CustomWidgets.convertToUtc(
                    clientInBreak2Controllers[id]?.text.trim() ?? "",
                    now,
                    timezone),
        "notes": noteControllers[id]?.text.trim() ?? "",
      });
    }

    Map<String, dynamic> requestBody = {"positions": positionsList};
    log("Sending Data: $requestBody");

    CustomWidgets.showLoader();

    try {
      var response = await DioClient().put(
        "${ApiUrls.updateMulSessionsPosition}?eventId=$eventId",
        requestBody,
      );

      CustomWidgets.hideLoader();
      // Get.back(); // remove loader

      if (response != null) {
        UserModel userModel = Get.find<Storage>().restoreUserData();
        String timezone = Get.find<AdminApprovedEventAndPositionsController>()
            .newRequestDetailModel
            .value
            .eventData!
            .eventTimeZone!;

        List<Map<String, dynamic>> logPayload = [];

        for (var position in editedPositions) {
          // int index = allPositions.indexOf(position);
          String id = position.sId ?? '';
          if (id.isEmpty) continue;
          DateTime now;
          try {
            now = DateTime.parse(position.startDate!);
          } catch (e) {
            log("Invalid date format: ${position.startDate}");
            // Handle gracefully or reformat string before parsing
            now = DateTime.now(); // fallback
          }

          Map<String, dynamic> previous = {
            "contractorActualStart": position.contractorActualStart,
            "actualStart": position.actualStart,
            "contractorActualEnd": position.contractorActualEnd,
            "actualEnd": position.actualEnd,
            "contractorOT": position.contractorOT,
            "oT": position.oT,
            "contractorDT": position.contractorDT,
            "actualMidnightOT": position.actualMidnightOT,
            "contractorActualMidnightOT": position.contractorActualMidnightOT,
            "contractorAfterFirstBreakIn": position.contractorAfterFirstBreakIn,
            "afterFirstBreakIn": position.afterFirstBreakIn,
            "contractorMealPenaltyHours": position.contractorMealPenaltyHours,
            "mealPenaltyHours": position.mealPenaltyHours,
            "contractorFirstBreak": position.contractorFirstBreak,
            "firstBreak": position.firstBreak,
            "contractorAfterSecondBreakIn":
                position.contractorAfterSecondBreakIn,
            "afterSecondBreakIn": position.afterSecondBreakIn,
            "contractorSecondBreak": position.contractorSecondBreak,
            "secondBreak": position.secondBreak,
            "notes": position.notes,
          };
          Map<String, dynamic> updated = {
            // if (showSplitFields)
            "contractorActualStart": CustomWidgets.convertToUtc(
                contractorActualStartControllers[id]?.text.trim() ?? "",
                now,
                Get.find<AdminApprovedEventAndPositionsController>()
                    .newRequestDetailModel
                    .value
                    .eventData!
                    .eventTimeZone!),
            "actualStart": CustomWidgets.convertToUtc(
                clientActualStartControllers[id]?.text.trim() ?? "",
                now,
                Get.find<AdminApprovedEventAndPositionsController>()
                    .newRequestDetailModel
                    .value
                    .eventData!
                    .eventTimeZone!),
            // if (showSplitFields)
            "contractorActualEnd": CustomWidgets.convertToUtc(
                contractorActualEndControllers[id]?.text.trim() ?? "",
                now,
                Get.find<AdminApprovedEventAndPositionsController>()
                    .newRequestDetailModel
                    .value
                    .eventData!
                    .eventTimeZone!),
            "actualEnd": CustomWidgets.convertToUtc(
                clientActualEndControllers[id]?.text.trim() ?? "",
                now,
                Get.find<AdminApprovedEventAndPositionsController>()
                    .newRequestDetailModel
                    .value
                    .eventData!
                    .eventTimeZone!),
            "contractorOT": contractorOtControllers[id]?.text.trim() ?? "",
            "oT": clientOtControllers[id]?.text.trim(),
            "contractorDT": contractorDtControllers[id]?.text.trim(),
            "dT": clientDtControllers[id]?.text.trim(),
            "actualMidnightOT": clientMidnightOtControllers[id]?.text.trim(),
            "contractorActualMidnightOT":
                contractorMidnightOtControllers[id]?.text.trim(),
            if (contractorMealPenaltyMap[id] == 'Yes')
              "contractorMealPenaltyHours":
                  contractorPenaltyHoursControllers[id]?.text.trim(),
            if (clientMealPenaltyMap[id] == 'Yes')
              "mealPenaltyHours":
                  clientPenaltyHoursControllers[id]?.text.trim(),
            // if (showSplitFields)
            "contractorAfterFirstBreakIn":
                contractorOutBreak1Controllers[id]?.text.trim().isEmpty ?? true
                    ? ""
                    : CustomWidgets.convertToUtc(
                        contractorOutBreak1Controllers[id]?.text.trim() ?? "",
                        now,
                        Get.find<AdminApprovedEventAndPositionsController>()
                            .newRequestDetailModel
                            .value
                            .eventData!
                            .eventTimeZone!),
            "afterFirstBreakIn":
                clientOutBreak1Controllers[id]?.text.trim().isEmpty ?? true
                    ? ""
                    : CustomWidgets.convertToUtc(
                        clientOutBreak1Controllers[id]?.text.trim() ?? "",
                        now,
                        Get.find<AdminApprovedEventAndPositionsController>()
                            .newRequestDetailModel
                            .value
                            .eventData!
                            .eventTimeZone!),
            // if (showSplitFields)
            "contractorFirstBreak":
                contractorInBreak1Controllers[id]?.text.trim().isEmpty ?? true
                    ? ""
                    : CustomWidgets.convertToUtc(
                        contractorInBreak1Controllers[id]?.text.trim() ?? "",
                        now,
                        Get.find<AdminApprovedEventAndPositionsController>()
                            .newRequestDetailModel
                            .value
                            .eventData!
                            .eventTimeZone!),
            "firstBreak":
                clientInBreak1Controllers[id]?.text.trim().isEmpty ?? true
                    ? ""
                    : CustomWidgets.convertToUtc(
                        clientInBreak1Controllers[id]?.text.trim() ?? "",
                        now,
                        Get.find<AdminApprovedEventAndPositionsController>()
                            .newRequestDetailModel
                            .value
                            .eventData!
                            .eventTimeZone!),
            // if (showSplitFields)
            "contractorAfterSecondBreakIn":
                contractorOutBreak2Controllers[id]?.text.trim().isEmpty ?? true
                    ? ""
                    : CustomWidgets.convertToUtc(
                        contractorOutBreak2Controllers[id]?.text.trim() ?? "",
                        now,
                        Get.find<AdminApprovedEventAndPositionsController>()
                            .newRequestDetailModel
                            .value
                            .eventData!
                            .eventTimeZone!),
            "afterSecondBreakIn":
                clientOutBreak2Controllers[id]?.text.trim().isEmpty ?? true
                    ? ""
                    : CustomWidgets.convertToUtc(
                        clientOutBreak2Controllers[id]?.text.trim() ?? "",
                        now,
                        Get.find<AdminApprovedEventAndPositionsController>()
                            .newRequestDetailModel
                            .value
                            .eventData!
                            .eventTimeZone!),
            // if (showSplitFields)
            "contractorSecondBreak":
                contractorInBreak2Controllers[id]?.text.trim().isEmpty ?? true
                    ? ""
                    : CustomWidgets.convertToUtc(
                        contractorInBreak2Controllers[id]?.text.trim() ?? "",
                        now,
                        Get.find<AdminApprovedEventAndPositionsController>()
                            .newRequestDetailModel
                            .value
                            .eventData!
                            .eventTimeZone!),
            "secondBreak":
                clientInBreak2Controllers[id]?.text.trim().isEmpty ?? true
                    ? ""
                    : CustomWidgets.convertToUtc(
                        clientInBreak2Controllers[id]?.text.trim() ?? "",
                        now,
                        Get.find<AdminApprovedEventAndPositionsController>()
                            .newRequestDetailModel
                            .value
                            .eventData!
                            .eventTimeZone!),
            "notes": noteControllers[id]?.text.trim(),
          };

          Map<String, dynamic> changedFields =
              getChangedFields(previous: previous, updated: updated);

          if (changedFields['previousValues'].isNotEmpty) {
            changedFields['previousValues']['id'] = position.sId;
            changedFields['previousValues']['sessionId'] = sessionId;
            changedFields['previousValues']['name'] = position.positionName;

            changedFields['updatedValues']['id'] = position.sId;
            changedFields['updatedValues']['sessionId'] = sessionId;
            changedFields['updatedValues']['name'] = position.positionName;

            logPayload.add({
              "actionById": userModel.id,
              "description": "${position.positionName} is edited",
              "eventId": eventId,
              "positionId": position.sId,
              ...changedFields,
            });
          }
        }

        if (logPayload.isNotEmpty) {
          await DioClient().put("${ApiUrls.addEditLogV2}/$eventId", {
            "logData": logPayload,
          });
        }

        CustomWidgets.successSnackBar(
            content: "Positions updated successfully");
        editedPositions.clear();
        hasUnsavedChangesMap.clear();
        await Get.find<AdminApprovedEventAndPositionsController>()
            .fetchSessionPositions(eventIds: eventId ?? '');
        // Refresh session details
        // Get.find<AdminApprovedEventAndPositionsController>()
        //     .hitGetActionRequiredDetailApi(
        //   eventId ?? '',
        //   isEventsTab: false,
        // );
        // Get.back();
      }
    } catch (e) {
      CustomWidgets.hideLoader();

      // Get.back(); // remove loader
      CustomWidgets.errorSnackBar(content: "Error updating positions");
      log("Error: $e");
    }
  }

  Widget customBreakWidget(
      {required String breakTitle,
      required String hint,
      required String secondHint,
      String? contractorLogTime,
      String? contractorLogInTime,
      required PositionsDetails positionsDetails,
      required TextEditingController contractorController,
      required TextEditingController clientController,
      required TextEditingController contractorController2,
      required TextEditingController clientController2,
      int? index,
      String? posId,
      dynamic updateEditedPosition,
      bool? showClientFields}) {
    // Determine field names based on which break this is
    String contractorBreakField = breakTitle.contains("1st")
        ? 'contractorFirstBreak'
        : 'contractorSecondBreak';
    String clientBreakField =
        breakTitle.contains("1st") ? 'firstBreak' : 'secondBreak';
    String contractorInField = breakTitle.contains("1st")
        ? 'contractorAfterFirstBreakIn'
        : 'contractorAfterSecondBreakIn';
    String clientInField =
        breakTitle.contains("1st") ? 'afterFirstBreakIn' : 'afterSecondBreakIn';

    EventData eventData = Get.find<AdminApprovedEventAndPositionsController>()
        .newRequestDetailModel
        .value
        .eventData!;

    bool californiaContractorPO_SOW =
        eventData.terms?.californiaContractorPO_SOW ?? false;

    // Always show contractor fields if California terms are used
    bool shouldShowContractorFields =
        (showClientFields ?? false) || californiaContractorPO_SOW;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomText(
                text: breakTitle,
                textColor: pinkColor,
                textSize: 11,
                fontWeight: FontWeight.w400,
              ),
              const SizedBox(height: 4.0),
              if (shouldShowContractorFields)
                GestureDetector(
                  onDoubleTapDown: (tapDown) {
                    if (positionsDetails.assignedContractor == null) {
                      _showAlertDialog(positionsDetails.positionName!);
                    } else {
                      _showFieldValueAssignOption(
                          tapDown.globalPosition,
                          posId!,
                          contractorBreakField,
                          contractorController.text,
                          Get.find<AdminApprovedEventAndPositionsController>()
                                      .sessionPositions[
                                  positionsDetails.sessionId] ??
                              [],
                          (id) => updateEditedPosition(id, isContractor: true),
                          fieldType: 'contractor',
                          californiaContractorPO_SOW:
                              californiaContractorPO_SOW);
                    }
                  },
                  child: CustomTextField(
                    height: 4.3.h,
                    borderColor: yelloShade,
                    controller: contractorController,
                    onTap: () {
                      if (positionsDetails.assignedContractor == null) {
                        _showAlertDialog(positionsDetails.positionName!);
                      } else {
                        SessionManagementFunction.selectTime(
                          context,
                          contractorController,
                          posId ?? "",
                          (posId) =>
                              updateEditedPosition(posId, isContractor: true),
                        );
                      }
                      return null;
                    },
                    readOnly: true,
                    hintText: hint,
                  ),
                ),
              if (shouldShowContractorFields) SizedBox(height: 1.h),
              GestureDetector(
                onDoubleTapDown: (tapDown) {
                  if (positionsDetails.assignedContractor == null) {
                    _showAlertDialog(positionsDetails.positionName!);
                  } else {
                    _showFieldValueAssignOption(
                        tapDown.globalPosition,
                        posId!,
                        clientBreakField,
                        clientController.text,
                        Get.find<AdminApprovedEventAndPositionsController>()
                                .sessionPositions[positionsDetails.sessionId] ??
                            [],
                        (id) => updateEditedPosition(id, isContractor: false),
                        fieldType:
                            shouldShowContractorFields ? 'client' : 'common',
                        californiaContractorPO_SOW: californiaContractorPO_SOW);
                  }
                },
                child: CustomTextField(
                  height: 4.3.h,
                  borderColor: pinkColor,
                  controller: clientController,
                  onTap: () {
                    if (positionsDetails.assignedContractor == null) {
                      _showAlertDialog(positionsDetails.positionName!);
                    } else {
                      SessionManagementFunction.selectTime(
                        context,
                        clientController,
                        posId!, // Use position.sId
                        (posId) =>
                            updateEditedPosition(posId, isContractor: false),
                      );
                    }
                    return null;
                  },
                  readOnly: true,
                  hintText: hint,
                ),
              ),
              if (positionsDetails.contractor_actualStart != null)
                CustomText(
                  text: contractorLogTime ?? 'N/A',
                  textColor: greenColor,
                  textSize: 11,
                  fontWeight: FontWeight.w400,
                ),
            ],
          ),
        ),
        SizedBox(width: 1.5.h),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CustomText(
                text: "In: ",
                textColor: pinkColor,
                textSize: 11,
                fontWeight: FontWeight.w400,
              ),
              const SizedBox(height: 4.0),
              if (shouldShowContractorFields)
                GestureDetector(
                  onDoubleTapDown: (tapDown) {
                    if (positionsDetails.assignedContractor == null) {
                      _showAlertDialog(positionsDetails.positionName!);
                    } else {
                      _showFieldValueAssignOption(
                          tapDown.globalPosition,
                          posId!,
                          contractorInField,
                          contractorController2.text,
                          Get.find<AdminApprovedEventAndPositionsController>()
                                      .sessionPositions[
                                  positionsDetails.sessionId] ??
                              [],
                          (id) => updateEditedPosition(id, isContractor: true),
                          fieldType: 'contractor',
                          californiaContractorPO_SOW:
                              californiaContractorPO_SOW);
                    }
                  },
                  child: CustomTextField(
                    height: 4.3.h,
                    controller: contractorController2,
                    borderColor: yelloShade,
                    onTap: () {
                      if (positionsDetails.assignedContractor == null) {
                        _showAlertDialog(positionsDetails.positionName!);
                      } else {
                        SessionManagementFunction.selectTime(
                          context,
                          contractorController2,
                          posId!, // Use position.sId
                          (posId) =>
                              updateEditedPosition(posId, isContractor: true),
                        );
                      }
                      return null;
                    },
                    readOnly: true,
                    hintText: secondHint,
                  ),
                ),
              if (shouldShowContractorFields) SizedBox(height: 1.h),
              GestureDetector(
                onDoubleTapDown: (tapDown) {
                  if (positionsDetails.assignedContractor == null) {
                    _showAlertDialog(positionsDetails.positionName!);
                  } else {
                    _showFieldValueAssignOption(
                        tapDown.globalPosition,
                        posId!,
                        clientInField,
                        clientController2.text,
                        Get.find<AdminApprovedEventAndPositionsController>()
                                .sessionPositions[positionsDetails.sessionId] ??
                            [],
                        (id) => updateEditedPosition(id, isContractor: false),
                        fieldType:
                            shouldShowContractorFields ? 'client' : 'common',
                        californiaContractorPO_SOW: californiaContractorPO_SOW);
                  }
                },
                child: CustomTextField(
                  height: 4.3.h,
                  controller: clientController2,
                  borderColor: pinkColor,
                  onTap: () {
                    if (positionsDetails.assignedContractor == null) {
                      _showAlertDialog(positionsDetails.positionName!);
                    } else {
                      SessionManagementFunction.selectTime(
                          context,
                          clientController2,
                          posId!,
                          (posId) =>
                              updateEditedPosition(posId, isContractor: false));
                    }
                    return null;
                  },
                  readOnly: true,
                  hintText: secondHint,
                ),
              ),
              if (positionsDetails.contractor_actualStart != null)
                CustomText(
                  text: contractorLogInTime ?? 'N/A',
                  textColor: greenColor,
                  textSize: 11,
                  fontWeight: FontWeight.w400,
                ),
            ],
          ),
        ),
      ],
    );
  }

  void _showReasonDialog({index, positionsDetails}) {
    // TextEditingController controller = TextEditingController();

    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          height: 38.h,
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              const CustomText(
                text: "Reason for the changes",
                textColor: whiteColor,
              ),
              SizedBox(
                height: 2.h,
              ),
              CustomTextField(
                controller: Get.find<AdminApprovedEventAndPositionsController>()
                    .reasonController,
                heading: "Please enter your reason:",
                hintText: "State your reason here, within 200 characters",
                maxLines: 4,
              ),
              SizedBox(
                height: 2.5.h,
              ),
              Row(
                children: [
                  Expanded(
                      child: CustomButton(
                          onTap: () {
                            if (Get.find<
                                    AdminApprovedEventAndPositionsController>()
                                .reasonController
                                .text
                                .trim()
                                .isEmpty) {
                              CustomWidgets.errorSnackBar(
                                  content: "Reason is Required");
                              return;
                            } else {
                              Get.back();
                              hitUpdatePositionApi(
                                  positionsDetails.positionId!,
                                  positionsDetails.sId!,
                                  positionsDetails.positionName!,
                                  index,
                                  positionsDetails,
                                  Get.find<
                                          AdminApprovedEventAndPositionsController>()
                                      .reasonController
                                      .text);
                            }
                          },
                          color: pinkColor,
                          title: "Save")),
                  SizedBox(
                    width: 2.w,
                  ),
                  Expanded(
                      child: CustomStrokeBtn(
                          onTap: () {
                            Get.back();
                          },
                          title: "Cancel"))
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  void _updateSelectedPositionsWithFreshData(
      List<dynamic> oldSelectedPositions) {
    List<PositionsDetails> freshPositions =
        Get.find<AdminApprovedEventAndPositionsController>()
                .filteredSessionPositions[id] ??
            [];

    Set<String> selectedIds = oldSelectedPositions
        .map((p) => p.sId as String? ?? '')
        .where((id) => id.isNotEmpty)
        .toSet();

    buildYourEventController.positionsSelection.clear();

    for (var freshPosition in freshPositions) {
      if (selectedIds.contains(freshPosition.sId)) {
        buildYourEventController.positionsSelection.add(freshPosition);
      }
    }

    buildYourEventController.isAllPositionEnable.value =
        buildYourEventController.positionsSelection.length ==
            freshPositions.length;

    setState(() {});
  }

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

  hitDeletePositionApi(dynamic selectedPositions) async {
    List positions = [];
    List positionsId = [];

    for (int index = 0; index < selectedPositions.length; index++) {
      var item = selectedPositions[index];
      positions.add({
        "id": item.sId ?? "",
        "sessionId": id ?? "",
      });
      positionsId.add(item.sId ?? "");
    }

    final positionCounts = <String, int>{};
    for (final pos in selectedPositions) {
      final name = pos.positionName;
      positionCounts[name] = (positionCounts[name] ?? 0) + 1;
    }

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

    CustomWidgets.showLoader();
    Get.find<AdminApprovedEventAndPositionsController>().eventId.value =
        eventId!;
    await DioClient()
        .put("${ApiUrls.deleteMultiplePositions}?eventId=$eventId", map)
        .then((value) async {
      CustomWidgets.hideLoader();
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
              CustomWidgets.showLoader();
              var map = {"positions": positions, "anyway": true};
              await DioClient()
                  .put("${ApiUrls.deleteMultiplePositions}?eventId=$eventId",
                      map)
                  .then((value) async {
                CustomWidgets.hideLoader();
                var response = SingleResponse<PositionsInfoModel>.fromJson(
                  value?.data,
                  (json) => PositionsInfoModel.fromJson(json),
                );
                if (response.success ?? false) {
                  UserModel userModel = Get.find<Storage>().restoreUserData();
                  await DioClient().put(
                      "${ApiUrls.addLog}/${Get.find<AdminApprovedEventAndPositionsController>().eventId.value}",
                      {
                        "actionById": userModel.id,
                        "description": description,
                        "positionIds": positionsId
                      });

                  Get.back();
                  CustomWidgets.successSnackBar(content: "Position Deleted");
                  buildYourEventController.positionsSelection.clear();
                  buildYourEventController.isAllPositionEnable(false);

                  await Get.find<AdminApprovedEventAndPositionsController>()
                      .hitGetActionRequiredDetailApi(eventId ?? '',
                          isEventsTab: true);
                  await Get.find<AdminApprovedEventAndPositionsController>()
                      .fetchSessionPositions(eventIds: eventId ?? "");
                } else {
                  CustomWidgets.errorSnackBar(
                      content: response.message.toString());
                  CustomWidgets.hideLoader();
                }
              });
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
              "${ApiUrls.addLog}/${Get.find<AdminApprovedEventAndPositionsController>().eventId.value}",
              {
                "actionById": userModel.id,
                "description": description,
                "positionIds": positionsId
              });

          Get.back();
          CustomWidgets.successSnackBar(content: "Position Deleted");
          buildYourEventController.positionsSelection.clear();
          buildYourEventController.isAllPositionEnable(false);

          await Get.find<AdminApprovedEventAndPositionsController>()
              .hitGetActionRequiredDetailApi(eventId ?? '', isEventsTab: true);
          await Get.find<AdminApprovedEventAndPositionsController>()
              .fetchSessionPositions(eventIds: eventId ?? "");
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
          CustomWidgets.hideLoader();
        }
      }
    });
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

  TimeOfDay selectedTime = TimeOfDay.now();
  TimeOfDay? selectedTimeIn;
  TimeOfDay? selectedTimeOut;
  var isTimeValid = false.obs;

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

  // Add these helper methods to your _AdminSessionManagementScreenState class

  // Add these helper methods to your _AdminSessionManagementScreenState class

  bool _hasVisiblePositions(
      String date, Map<String, List<PositionsDetails>> groupedPositions) {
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
        adminSowAndPoController.filterPositionName.value.isEmpty ||
            positionsDetails.positionName ==
                adminSowAndPoController.filterPositionName.value;

    // Contractor filtering
    bool matchesContractor =
        adminSowAndPoController.filterContractorName.value.isEmpty ||
            (positionsDetails.assignedContractor != null &&
                getContractorDisplayName(positionsDetails.assignedContractor) ==
                    adminSowAndPoController.filterContractorName.value);

    // Combined filter logic
    if (adminSowAndPoController.filterPositionName.value.isNotEmpty &&
        adminSowAndPoController.filterContractorName.value.isNotEmpty) {
      return matchesPosition && matchesContractor && matchesDate;
    } else if (adminSowAndPoController.filterPositionName.value.isNotEmpty) {
      return matchesPosition && matchesDate;
    } else if (adminSowAndPoController.filterContractorName.value.isNotEmpty) {
      return matchesContractor && matchesDate;
    } else {
      return matchesDate;
    }
  }
}
