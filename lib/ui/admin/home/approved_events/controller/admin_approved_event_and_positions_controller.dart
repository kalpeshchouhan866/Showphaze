import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:isolate';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:csv/csv.dart';
import 'package:excel/excel.dart' hide Border;
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/assigned_contractors.dart';
import 'package:showphaze/network/model/admin_model/non_taxable_charge_model.dart';
import 'package:showphaze/network/model/event_freelancer_model.dart';
import 'package:showphaze/utils/calculationInbackgroundTask.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/configured_estimate_model.dart';
import 'package:showphaze/network/model/event_estimate_model.dart' hide Terms;
import 'package:showphaze/network/model/get_unsubmitted_model.dart';
import 'package:showphaze/network/model/invoice_submitted_model.dart'
    hide Terms;
import 'package:showphaze/network/model/new_request_detail_model.dart'
    hide Terms;
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/network/model/session_positions_model.dart'
    hide Terms;
import 'package:showphaze/network/model/submitted_estimate_model.dart';
import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import '../../../../../services/js_calculator_service.dart';
import 'admin_approved_event_controller.dart';
import 'package:showphaze/network/model/po_history_model.dart';
import 'package:showphaze/ui/admin/widget/bulk_edit_results_dialog.dart';

class ParsedSessionResult {
  final List<SessionPositionsNewModel> sessionsWithoutPositions;
  final Map<String, List<PositionsDetails>> sessionPositionsMap;

  ParsedSessionResult({
    required this.sessionsWithoutPositions,
    required this.sessionPositionsMap,
  });
}

void sessionProcessingIsolate(SendPort sendPort) async {
  final ReceivePort receivePort = ReceivePort();
  sendPort.send(receivePort.sendPort);

  await for (var message in receivePort) {
    final Map<String, dynamic> data = message['data'];
    final SendPort replyPort = message['sendPort'];

    try {
      var singleResponse = ListResponse<SessionPositionsNewModel>.fromJson(
        data,
        (json) => SessionPositionsNewModel.fromJson(json),
      );

      List<SessionPositionsNewModel> sessionsWithoutPositions = [];
      Map<String, List<PositionsDetails>> positionsMap = {};

      if (singleResponse.success ?? false) {
        List<SessionPositionsNewModel> sessions = singleResponse.data ?? [];

        for (var session in sessions) {
          final sessionId = session.sId ?? '';

          // Store positions
          positionsMap[sessionId] = session.positionDataUniqe ?? [];

          // Strip positions
          session.positionDataUniqe = [];
          sessionsWithoutPositions.add(session);
        }
      }

      final result = ParsedSessionResult(
        sessionsWithoutPositions: sessionsWithoutPositions,
        sessionPositionsMap: positionsMap,
      );

      replyPort.send(result);
    } catch (e) {
      replyPort.send(ParsedSessionResult(
        sessionsWithoutPositions: [],
        sessionPositionsMap: {},
      ));
    }
  }
}

Future<ParsedSessionResult> runSessionParsingInIsolate(
    dynamic responseData) async {
  final ReceivePort receivePort = ReceivePort();

  // Start isolate
  final Isolate isolate = await Isolate.spawn(
    sessionProcessingIsolate,
    receivePort.sendPort,
  );

  // Get the SendPort of the isolate
  final SendPort isolateSendPort = await receivePort.first;

  final responsePort = ReceivePort();

  // Send data to isolate
  isolateSendPort
      .send({'data': responseData, 'sendPort': responsePort.sendPort});

  // Wait for result from isolate
  final ParsedSessionResult result = await responsePort.first;

  // Cleanup
  receivePort.close();
  responsePort.close();
  isolate.kill(priority: Isolate.immediate); // Kill the isolate immediately

  return result;
}

// Top-level function to serve as isolate entry point
void _performHeavyCalculationWrapper(_IsolateMessage message) {
  try {
    // Perform the heavy calculation (assuming performHeavyCalculationWrapper exists)
    final result = performHeavyCalculationWrapper(message.jsonParams);
    message.sendPort.send(result);
  } catch (e, stack) {
    message.sendPort.send({'error': e.toString(), 'stack': stack.toString()});
  } finally {
    Isolate.exit(); // Explicitly terminate the isolate
  }
}

class AdminApprovedEventAndPositionsController extends GetxController {
  // Multi-select state for bulk edit
  RxSet<String> selectedContractorIds = <String>{}.obs;
  RxBool isMultiSelectMode = false.obs;

  // Data Lists
  var poHistoryList = <POHistoryModel>[].obs;
  var isPOHistoryLoading = false.obs;

  Future<void> getPOHistory(
      {required String eventId, required String contractorId}) async {
    isPOHistoryLoading.value = true;
    try {
      final response = await DioClient().get(
          "${ApiUrls.getSavedPOHistory}?eventId=$eventId&contractorId=$contractorId");
      if (response != null && response.statusCode == 200) {
        if (response.data['success'] == true) {
          poHistoryList.value = (response.data['data'] as List)
              .map((e) => POHistoryModel.fromJson(e))
              .toList();
        } else {
          poHistoryList.clear();
        }
      }
    } catch (e) {
      log("Error fetching PO History: $e");
      poHistoryList.clear();
    } finally {
      isPOHistoryLoading.value = false;
    }
  }

  Future<Map<String, dynamic>?> hitBulkUpdatePOStatusApi({
    required String eventId,
    required List<String> contractorIds,
    required String status,
    bool showResultDialog = true,
    bool showLoader = true,
  }) async {
    if (showLoader) CustomWidgets.showLoader();
    try {
      final poPayload = contractorIds
          .map((id) =>
              {"eventId": eventId, "contractorId": id, "status": status})
          .toList();

      final response = await DioClient().put(
        ApiUrls.bulkUpdatePOStatus,
        {"poPayload": poPayload},
      );

      if (showLoader) CustomWidgets.hideLoader();

      if (response != null && response.data != null) {
        if (response.data['success'] == true) {
          isMultiSelectMode.value = false;
          selectedContractorIds.clear();
          if (showResultDialog) {
            await BulkEditResultsDialog.show(response.data);
            hitGetAssignedContractorsForEventApi(eventId);
          }
          return response.data as Map<String, dynamic>;
        } else {
          CustomWidgets.errorSnackBar(
              content: response.data['message'] ?? "Something went wrong");
        }
      } else {
        CustomWidgets.errorSnackBar(content: "Failed to update PO status");
      }
    } catch (error) {
      if (showLoader) Get.back();
      CustomWidgets.errorSnackBar(content: "Error: ${error.toString()}");
    }
    return null;
  }

  // Data Lists
  var sessionPositions = <String, List<PositionsDetails>>{}.obs;
  var filteredSessionPositions = <String, List<PositionsDetails>>{}.obs;
  var getUnSubmittedEditedPositions = GetUnSubmittedEditedPositionsModel().obs;
  var getSessionListForSubmittedEstimate = <Session>[].obs;
  var submittedEstimateData = EstimateData().obs;
  var assignedContractor = AssignedContractors().obs;
  var eventFreelancers = <EventFreelancerModel>[].obs;

  var expandedList = <String, List<bool>>{}.obs;
  var sessionsList = <SessionPositionsNewModel>[].obs;
  var newRequestDetailModel = NewRequestDetailModel().obs;
  Rx<CalculationResult?> result = Rx<CalculationResult?>(null);
  var submittedEstimateTerms = Rx<TermsSubmitted?>(null);

  // State variables and observables
  bool _isCalculating = false;
  var isSubmittedEstimateAvailable = false.obs;
  var isRevisedEstimateGenerated = false.obs;
  var isContractorPrivacyEnabled = false.obs;
  var eventTimezone = "America/Denver".obs;
  var isSameAddressAsEvent = true.obs;
  var showOTDTSeparately = false.obs;
  var eventId = "".obs;
  var sessionId = "".obs;
  var sessionName = "".obs;
  var lat = "0.0".obs;
  var long = "0.0".obs;
  var place = const Placemark().obs;
  var isAllSessionEnable = false.obs;
  RxBool isChecked = false.obs;
  RxBool isDataModifiedInEstimateScreen = false.obs;
  var isTBDEnable = false.obs;
  var isPickTimeEnable = true.obs;
  var estimateValue = 0.0.obs;

  //Terms Text Controllers
  final halfdayHoursController = TextEditingController().obs;
  final fulldayHoursController = TextEditingController().obs;
  final overTimeHoursController = TextEditingController().obs;
  final taxNameController = TextEditingController().obs;
  final taxController = TextEditingController().obs;
  final TextEditingController reasonController = TextEditingController();

  final BuildYourEventController buildYourEventController =
      Get.put(BuildYourEventController());

  // Loader counter to manage multiple API calls
  int _loaderCount = 0;

  void _updateLoader() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_loaderCount > 0) {
        log('Showing loader: $_loaderCount active calls');
        // CustomWidgets.showLoader();
      } else {
        log('Hiding loader: No active calls');
        CustomWidgets.hideLoader();
      }
    });
  }

  void _startLoading() {
    _loaderCount++;
    _updateLoader();
  }

  void _stopLoading() {
    _loaderCount--;
    if (_loaderCount < 0) _loaderCount = 0;
    _updateLoader();
  }

  // Update applied rate for a specific position
  void updateAppliedRate(
      String positionSId, double effectiveAppliedRate, String sessionId) {
    // Update in the raw sessionPositions list
    var sessionData = sessionPositions[sessionId];
    if (sessionData != null) {
      var position = sessionData.firstWhereOrNull((p) => p.sId == positionSId);
      if (position != null) {
        position.estimateAppliedRate = effectiveAppliedRate;
      }
    }
    // Update in the filtered list (same object reference, but be safe)
    var filteredList = filteredSessionPositions[sessionId];
    if (filteredList != null) {
      var filteredPosition =
          filteredList.firstWhereOrNull((p) => p.sId == positionSId);
      if (filteredPosition != null) {
        filteredPosition.estimateAppliedRate = effectiveAppliedRate;
      }
    }
    calculateTotals();
    update();
  }

  // Update applied contractor rate for a specific position
  void updateAppliedContractorRate(String positionSId,
      double effectiveAppliedContractorRate, String sessionId) {
    // Update in the raw sessionPositions list
    var sessionData = sessionPositions[sessionId];
    if (sessionData != null) {
      var position = sessionData.firstWhereOrNull((p) => p.sId == positionSId);
      if (position != null) {
        position.updatedContractorRate = effectiveAppliedContractorRate;
      }
    }
    // Update in the filtered list
    var filteredList = filteredSessionPositions[sessionId];
    if (filteredList != null) {
      var filteredPosition =
          filteredList.firstWhereOrNull((p) => p.sId == positionSId);
      if (filteredPosition != null) {
        filteredPosition.updatedContractorRate = effectiveAppliedContractorRate;
      }
    }
    calculateTotals();
    update();
  }

  // Update filtered positions with sorting and filtering logic
  void updateFilteredPositions(String sessionId) {
    List<PositionsDetails> positions = sessionPositions[sessionId] ?? [];
    bool isCrewLeadIncluded = false;

    filteredSessionPositions[sessionId] = positions.where((position) {
      // Include Crew Lead only once across all sessions
      if (position.positionName == "Crew Lead" ||
          position.positionName == "Crew Steward") {
        if (isCrewLeadIncluded) {
          return false;
        } else {
          isCrewLeadIncluded = true;
          return true;
        }
      }
      return true;
    }).toList()
      ..sort((a, b) {
        // Sort by Date part only first (to keep items of the same day together)
        String dateA = (a.startDate ?? '').length >= 10
            ? a.startDate!.substring(0, 10)
            : (a.startDate ?? '');
        String dateB = (b.startDate ?? '').length >= 10
            ? b.startDate!.substring(0, 10)
            : (b.startDate ?? '');
        int dateCompOnly = dateA.compareTo(dateB);
        if (dateCompOnly != 0) return dateCompOnly;

        // Then group by Name
        int nameComp = (a.positionName ?? '').compareTo(b.positionName ?? '');
        if (nameComp != 0) return nameComp;

        return (a.positionOrder ?? 0).compareTo(b.positionOrder ?? 0);
      });
    filteredSessionPositions.refresh();
    // log("Filtered Positions for Session $sessionId: ${filteredSessionPositions[sessionId]?.map((p) => p.positionName).toList()}");
    update();
  }

  // Add positions to a session
  void addPositionsToSession({
    required String sessionId,
    List<PositionsDetails>? positions,
  }) {
    if (positions != null && positions.isNotEmpty) {
      if (!sessionPositions.containsKey(sessionId)) {
        sessionPositions[sessionId] = [];
      }

      List<PositionsDetails> existingPositions = sessionPositions[sessionId]!;
      for (var position in positions) {
        if (!existingPositions
            .any((existing) => existing.sId == position.sId)) {
          existingPositions.add(position);
        }
      }

      // Ensure the positions are properly updated in the map
      sessionPositions[sessionId] = existingPositions;
      sessionPositions.refresh();

      updateFilteredPositions(sessionId);
      calculateTotals();
    }
  }

  hitReviseEstimateApi(
      List<dynamic> sessionData,
      EventData data,
      contactInformation,
      configurationId,
      Rx<ConfiguredEstimate> configuredEstimate,
      {bool? isMasterConfig = false,
      String? PoNumber,
      Map<String, dynamic>? additionalData,
      required bool showHourlyRateForClient,
      required bool showHourlyRateForContractor,
      required bool showHalfDayForClient,
      required bool showHalfDayForContractor}) async {
    // CustomWidgets.showLoader();
    var config = configuredEstimate;
    List<Map<String, dynamic>> estimateData = [];
    List<Map<String, dynamic>> sessions = [];
    List<PositionsDetails> positions = [];

    for (SessionData session in sessionData) {
      positions = sessionPositions[session.sId] ?? [];
      sessions.add({
        "_id": session.sId,
        "eventId": data.sId,
        "sessionName": session.sessionName,
        "sessionStart": session.sessionStart,
        "sessionEnd": session.sessionEnd,
        "sessionContactPoint": session.sessionContactPoint,
        "mobile": (session.mobile ?? "").replaceAll("-", "").trim(),
        "meetingLocation": session.meetingLocation,
        "isDeleted": session.isDeleted,
        "sameLocAsEvent": false,
        "positions": positions,
      });
    }

    for (var session in sessionData) {
      estimateData.add({
        "sessionId": session.sId,
        "estimateSession": result.value?.positionEachSessionTotals?[session.sId]
            ?['regular'],
      });
    }

    var reviseEstimatedmap = {
      "terms": {
        "halfDayHours": int.parse(halfdayHoursController.value.text),
        "fullDayHours": int.parse(fulldayHoursController.value.text),
        "overTimeHours": int.parse(overTimeHoursController.value.text),
        "contractorHourlyRate": showHourlyRateForContractor,
        "clientHourlyRate": showHourlyRateForClient,
        "contractorHalfDayInc": showHalfDayForContractor,
        "clientHalfDayInc": showHalfDayForClient,
      },
      "tax": {
        "taxName": taxNameController.value.text ?? "",
        "taxValue": double.tryParse(taxController.value.text) ?? 0,
      },
      "estimate": estimateData,
      "estimatedProfit": result.value?.estimatedProfit,
      "grandTotalEstimate": result.value?.grandTotal,
      "isEstimateGenerated": true,
      "isEventEditedAfterEstimate": false,
      "isNewEstimateRequest": false,
      if (isMasterConfig ?? false) "isMasterConfig": isMasterConfig,
      "PONumber": PoNumber ?? "",
      "isRevisedEstimateGenerated": true,
      "clientEmails": additionalData?["clientEmails"],
      "clientIds": additionalData?["clientIds"],
      "estimateEmails": additionalData?["estimateEmails"],
    };
    await DioClient()
        .patch(
      "${ApiUrls.revisedEventEstimateGenerated}?id=${data.sId}&configurationId=$configurationId",
      reviseEstimatedmap,
    )
        .then((value) async {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = SingleResponse<EventEstimateModel>.fromJson(
          value.data,
          (json) => EventEstimateModel.fromJson(json),
        );

        if (response.success ?? false) {
          CustomWidgets.successSnackBar(content: response.message.toString());

          Future.delayed(const Duration(milliseconds: 700), () {});

          // await submitEstimateAfterRevision(
          //   data: data,
          //   contactInformation: contactInformation,
          //   configuredEstimate: configuredEstimate,
          //   estimateData: estimateData,
          //   sessions: sessions,
          // );

          Get.back();
          // hitGetApprovedEventsApi();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitUpdateClientContractorRatesApi({
    required String configId,
    bool? isAppliedRateUpdate,
    Map<String, dynamic>? data,
  }) async {
    isDataModifiedInEstimateScreen.value = true;
    try {
      // Build payload
      List<Map<String, dynamic>> ids = [];

      // Get configuration from adminApprovedEventController
      final adminController = Get.find<AdminApprovedEventController>();
      final currentConfig = adminController.currentConfig;

      if (currentConfig == null) {
        log('No current configuration found');
        return false;
      }

      // Iterate through current config sessions
      currentConfig.sessionId?.forEach((sessionId) {
        final positions = sessionPositions[sessionId] ?? [];

        for (var position in positions) {
          // Only add positions that have valid IDs
          if (position.sId != null && position.sId!.isNotEmpty) {
            ids.add({
              "Id": position.sId,
              "updatedContractorRate":
                  (position.updatedContractorRate ?? position.contractorRate)
                          ?.toDouble() ??
                      0.0,
              "estimateAppliedRate":
                  (position.estimateAppliedRate ?? position.defaultRate)
                          ?.toDouble() ??
                      0.0,
              "isClientDefaultRate": false,
              "isContractorDefaultRate": false,
            });
          }
        }
      });

      // Skip API call if no positions
      if (ids.isEmpty) {
        log('No positions to update rates for');
        return true;
      }

      final payload = {"Ids": ids};

      log("Updating client/contractor rates with payload: $payload");

      if (isAppliedRateUpdate == true) {
        isAppliedRateLoading.value = true;
      } else {
        CustomWidgets.showLoader();
      }
      final response = await DioClient().put(
        ApiUrls.addUpdateClientContractorRates,
        payload,
      );

      if (isAppliedRateUpdate == true) {
        isAppliedRateLoading.value = false;
      } else {
        CustomWidgets.hideLoader();
      }

      if (response != null && response.data['success'] == true) {
        log('Successfully updated client/contractor rates');
        return true;
      } else {
        CustomWidgets.errorSnackBar(
            content: response?.data['message'] ?? "Failed to update rates");
        return false;
      }
    } catch (e) {
      if (isAppliedRateUpdate == true) {
        isAppliedRateLoading.value = false;
      } else {
        CustomWidgets.hideLoader();
      }
      log('Error updating client/contractor rates: $e');
      CustomWidgets.errorSnackBar(content: "Failed to update rates: $e");
      return false;
    }
  }

  Future<void> hitToggleADP(
      {required String contractorId, required String eventId}) async {
    CustomWidgets.showLoader();
    try {
      final response = await DioClient().put(
        "${ApiUrls.toggleADP}?contractorId=$contractorId",
        {},
      );

      CustomWidgets.hideLoader();

      if (response != null && response.data != null) {
        if (response.data['success'] == true) {
          CustomWidgets.successSnackBar(
              content: response.data['message'] ?? "");
          // Refresh the assigned contractors list
          hitGetAssignedContractorsForEventApi(eventId);
        } else {
          CustomWidgets.errorSnackBar(content: response.data['message']);
        }
      }
    } catch (error) {
      CustomWidgets.hideLoader();
      log("Error toggling ADP: $error");
      CustomWidgets.errorSnackBar(content: "Error: ${error.toString()}");
    }
  }

  submitEstimateAfterRevision({
    required EventData data,
    required dynamic contactInformation,
    required Rx<ConfiguredEstimate> configuredEstimate,
    required List<dynamic> sessionData,
    required isMasterConfig,
    String? PoNumber,
    String? configId,
    required bool showHourlyRateForClient,
    required bool showHourlyRateForContractor,
    required bool showHalfDayForClient,
    required bool showHalfDayForContractor,
    required List<NonTaxableChargeModel> nonTaxableCharges,
  }) async {
    try {
      // CustomWidgets.showLoader();
      var config = configuredEstimate;
      List<Map<String, dynamic>> estimateData = [];
      List<Map<String, dynamic>> sessions = [];

      for (SessionData session in sessionData) {
        final sessionId = session.sId;
        final positions = sessionPositions[sessionId] ?? [];

        if (positions.isEmpty) {
          log("No position data for session ID: $sessionId");
          continue;
        }

        // Add session data to the estimateData list
        estimateData.add({
          "sessionId": session.sId,
          "estimateSession": result.value?.positionEachSessionTotals?[sessionId]
              ?['regular'],
        });

        // Build session with positions
        sessions.add({
          "_id": session.sId,
          // "eventId": session.eventId,
          "sessionName": session.sessionName,
          "sessionStart": session.sessionStart,
          "sessionEnd": session.sessionEnd,
          "sessionTimeMetaData": {
            "session_OT_DT":
                "${result.value?.positionEachSessionTotals?[sessionId]?['totalOTDT'] ?? 0}",
            "session_estimateIncOT_DT":
                "${result.value?.positionEachSessionTotals?[sessionId]?['totalIncOTDT'] ?? 0}",
            "session_estimateExcOT_DT":
                "${result.value?.positionEachSessionTotals?[sessionId]?['totalExcOTDT'] ?? 0}"
          },
          "sessionContactPoint": session.sessionContactPoint,
          "mobile": (session.mobile ?? "").replaceAll("-", "").trim(),
          "meetingLocation": session.meetingLocation,
          "isDeleted": session.isDeleted,
          "venue": session.venue ?? "",
          "venueAddressLine1": session.venueAddressLine1 ?? "",
          "venueAddressLine2": session.venueAddressLine2 ?? "",
          "venueCity": session.venueCity ?? "",
          "venueState": session.venueState ?? "",
          "venueZipCode": session.venueZipCode ?? "",
          "sameLocAsEvent": session.sameLocAsEvent ?? false,
          // "createdAt": session.createdAt,
          // "updatedAt": session.updatedAt,
          // "__v": session.iV,
          "positions": positions.map((pos) {
            // Create position key for accessing calculation data
            String positionKey = "${sessionId}_${pos.sId}";

            // Get calculation data for this position
            Map<String, dynamic>? positionCalcData =
                result.value?.positionWiseOTDTData[positionKey];

            return {
              "positionId": pos.positionId,
              "afterFirstBreakIn": pos.afterFirstBreakIn,
              "firstBreak": pos.firstBreak,
              "positionName": pos.positionName,
              "positionOrder": pos.positionOrder,
              "startDate": pos.startDate,
              "timeIn": pos.timeIn,
              "timeOut": pos.timeOut,
              "traveldayId": pos.traveldayDetails,
              "quantity": pos.quantity,
              "complexity": pos.complexity,
              "selectOption": pos.selectOption,
              "attire": pos.attire,
              "isDeleted": pos.isDeleted,
              "isAutoAddedCrew": pos.isAutoAddedCrew,
              "isPoAutoAccepted": pos.isPoAutoAccepted,
              "isPORegenerated": pos.isPORegenerated,
              "PoReGenStatus": pos.poReGenStatus,
              "POReGenCount": pos.poReGenCount,
              "isClientApproved": pos.isClientApproved,
              "isClientReApproved": pos.isClientReApproved,
              "additionalComments": pos.additionalComments,
              "isGeneratedSow": pos.isGeneratedSow,
              "isGeneratedPo": pos.isGeneratedPo,
              "isPoAccepted": pos.isPoAccepted,
              "isPoRejected": pos.isPoRejected,
              "isPoLinkSend": pos.isPoLinkSend,
              "isSowLinkSend": pos.isSowLinkSend,
              "reportedIssues": pos.reportedIssues,
              "lastUpdatedBy": pos.lastUpdatedBy,
              "createdAt": pos.createdAt,
              "updatedAt": pos.updatedAt,
              "estimateAppliedRate": pos.estimateAppliedRate,
              "reImbursement": pos.isClientReApproved,
              "savedBy": pos.savedBy,
              "numberOfHours": pos.numberOfHours,
              "isPoDeduct": pos.isPoDeduct ?? false,
              "overNightShift": pos.overNightShift ?? false,
              "isOpportunitySent": pos.isOpportunitySent ?? false,
              "isHalfdayHours": pos.isHalfdayHours?.value ?? false,
              "isHalfDayManualOverride":
                  pos.isHalfDayManualOverride?.value ?? false,
              "isCrewManuallyRemoved": pos.isCrewManuallyRemoved ?? false,
              "isCaliforniaPositionDailyRate":
                  pos.isCaliforniaPositionDailyRate ?? false,
              "isFreelanceEC": pos.isFreelanceEC ?? false,
              "contractorActualStart": pos.contractorActualStart,
              "contractorFirstBreak": pos.contractorFirstBreak,
              "contractorAfterFirstBreakIn": pos.contractorAfterFirstBreakIn,
              "contractorSecondBreak": pos.contractorSecondBreak,
              "contractorAfterSecondBreakIn": pos.contractorAfterSecondBreakIn,
              "contractorActualEnd": pos.contractorActualEnd,
              "contractorOT": pos.contractorOT,
              "contractorDT": pos.contractorDT,
              "contractorActualMidnightOT": pos.contractorActualMidnightOT,
              "contractorMealPenalty": pos.contractorMealPenalty,
              "contractorMealPenaltyHours": pos.contractorMealPenaltyHours,
              if (pos.positionTermsId != null)
                "positionTermsId": pos.positionTermsId,
              if (pos.californiaContractorRate != null)
                "californiaContractorRate": pos.californiaContractorRate,
              if (pos.positionTerms != null) "positionTerms": pos.positionTerms,
              "session": {
                "_id": session.sId,
                "sessionName": session.sessionName
              },
              "oT": pos.oT,
              "dT": pos.dT,
              "actualMidnightOT": pos.actualMidnightOT,
              // Corrected timeCalculationMetaData with proper null safety
              "timeCalculationMetaData": {
                "OT_DT": positionCalcData?['OT_DT'] ?? 0.0,
                "doubleTime": positionCalcData?['doubleTime'] ?? 0.0,
                "estimateExcOT_DT":
                    positionCalcData?['estimateExcOT_DT'] ?? 0.0,
                "estimateIncOT_DT":
                    positionCalcData?['estimateIncOT_DT'] ?? 0.0,
                "fullTime": positionCalcData?['fullTime'] ?? 0.0,
                "midNightHours": positionCalcData?['midNightHours'] ?? 0.0,
                "overTime": positionCalcData?['overTime'] ?? 0.0
              },
              "positionData": {
                "id": pos.sId,
                "isFullDay": pos.isFullDay,
                "positionName": pos.positionName,
                "positionOrder": pos.positionOrder,
                "positionDescription": pos.positionDescription,
                "positionBrief": pos.positionBrief,
                "defaultRate": pos.defaultRate,
                "contractorRate": pos.contractorRate,
                "equipmentRequired": pos.equipmentRequired,
                "tag": pos.tag,
                "isActive": pos.isActive
              }
            };
          }).toList(),
        });
      }

      var submittedEstimateMap = {
        "eventId": data.sId,
        "terms": {
          "halfDayHours": halfdayHoursController.value.text,
          "fullDayHours": fulldayHoursController.value.text,
          "overTimeHours": overTimeHoursController.value.text,
          "contractorHourlyRate": showHourlyRateForContractor,
          "clientHourlyRate": showHourlyRateForClient,
          "contractorHalfDayInc": showHalfDayForContractor,
          "clientHalfDayInc": showHalfDayForClient,
        },
        "contactInformation": contactInformation,
        "nonTaxableCharges": nonTaxableCharges,
        "configurationIds": [
          {"id": configId}
        ],
        "tax": {
          "taxName": taxNameController.value.text ?? "",
          "taxValue": int.tryParse(
                  taxController.value.text.replaceAll("%", '').trim()) ??
              0
        },
        "estimate": estimateData,
        "estimatedProfit": result.value?.estimatedProfit,
        "grandTotalEstimate": result.value?.grandTotal,
        "isEstimateGenerated": true,
        "eventTimeCalMetaData": {
          "event_OT_DT": result.value?.totalOTDT,
          "event_estimateIncOT_DT": result.value?.totalIncOTDT,
          "event_estimateExcOT_DT": "${result.value?.totalExcOTDT}"
        },
        "isEventEditedAfterEstimate": false,
        "isNewEstimateRequest": false,
        "isRevisedEstimateGenerated": true,
        "PONumber": PoNumber,
        "invoicePONumber": PoNumber,
        if (isMasterConfig) "isMasterConfig": isMasterConfig,
        "sessions": sessions,
      };

      log("Sending Revised Estimate Data: $submittedEstimateMap");
      log("Sending Session Data: ${submittedEstimateMap['sessions']}");

      await DioClient()
          .post(ApiUrls.submittedEstimate, submittedEstimateMap)
          .then((value) async {
        if (value != null) {
          var response = SingleResponse<EstimateData>.fromJson(
            value.data,
            (json) => EstimateData.fromJson(json),
          );
          if (value.data['message'] ==
              "Submitted Estimate created successfully") {
            Future.delayed(const Duration(milliseconds: 600), () {});
          } else {
            CustomWidgets.errorSnackBar(content: response.message.toString());
          }
        }
        CustomWidgets.hideLoader();
      });
    } catch (e) {
      CustomWidgets.hideLoader();
      log("Error in submitEstimateAfterRevision: $e");
      CustomWidgets.errorSnackBar(
          content: "Error submitting revised estimate: $e");
    }
  }

  hitGetAssignedContractorsForEventApi(eventIds,
      {bool isLoading = false}) async {
    isContractorListLoading.value = true;
    if (isLoading) {
      // CustomWidgets.showLoader();
    }
    await DioClient()
        .get(
            "${ApiUrls.getAssignedContractorsForEvent}?eventId=${eventIds.toString()}")
        .then((value) async {
      if (isLoading) {
        // CustomWidgets.hideLoader();
      }
      if (value != null) {
        var response = SingleResponse<AssignedContractors>.fromJson(
          value.data,
          (json) => AssignedContractors.fromJson(json),
        );
        if (response.success ?? false) {
          assignedContractor.value = response.data!;
          assignedContractor.refresh();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
    isContractorListLoading.value = false;
  }

  // Optimized hitGetActionRequiredDetailApi
  Future<void> hitGetActionRequiredDetailApi(
    String eventId, {
    bool hideLoader = false,
    bool isEventsTab = false,
  }) async {
    if (!hideLoader) {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        if (WidgetsBinding.instance.framesEnabled) {
          CustomWidgets.showLoader();
        }
      });
    }

    try {
      final response = await DioClient()
          .get("${ApiUrls.getEventInformation}/$eventId")
          .timeout(const Duration(seconds: 30));

      if (response?.statusCode == 200) {
        final responseData = SingleResponse<NewRequestDetailModel>.fromJson(
          response?.data,
          (json) => NewRequestDetailModel.fromJson(json),
        );

        if (responseData.success ?? false) {
          // Update event data
          newRequestDetailModel.value =
              responseData.data ?? NewRequestDetailModel();
          isContractorPrivacyEnabled.value =
              responseData.data?.eventData?.showContractorInitials ?? false;

          // Process session points of contact
          final sessionData = newRequestDetailModel.value.sessionData ?? [];
          for (var session in sessionData) {
            buildYourEventController.addSessionPointOfContact(
              session.sessionContactPoint ?? "",
              session.mobile ?? "",
            );
          }

          // Add event contact information
          final contactInfo =
              newRequestDetailModel.value.contactInformationData;
          if (contactInfo != null) {
            buildYourEventController.addSessionPointOfContact(
              "${contactInfo.firstName ?? ""} ${contactInfo.lastName ?? ""}"
                  .trim(),
              contactInfo.mobile ?? "",
            );
          }

          // Handle session data for events tab
          if (isEventsTab) {
            result.value = null;
            sessionsList.clear();

            sessionsList.addAll(
              sessionData
                  .map((data) =>
                      SessionPositionsNewModel.fromJson(data.toJson()))
                  .toList(),
            );
            await fetchSessionPositions(eventIds: eventId, hideLoader: true);
          }
          // if (!hideLoader) CustomWidgets.hideLoader();

          log('hitGetActionRequiredDetailApi: Successfully fetched details for event $eventId');
        } else {
          CustomWidgets.errorSnackBar(
              content: responseData.message ?? "Failed to fetch event details");
        }
      } else {
        CustomWidgets.errorSnackBar(
            content: "Server error: ${response?.statusCode}");
      }
    } catch (e, stackTrace) {
      CustomWidgets.hideLoader();
      log('hitGetActionRequiredDetailApi: Error fetching details for event $eventId: $e\n$stackTrace');
      CustomWidgets.errorSnackBar(content: "Failed to fetch event details: $e");
    } finally {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        if (WidgetsBinding.instance.framesEnabled) {
          CustomWidgets.hideLoader();
        }
      });
      CustomWidgets.hideLoader();
    }
  }

  // Fetch session positions for an event
  Future<void> fetchSessionPositions({
    required String eventIds,
    bool hideLoader = false,
  }) async {
    if (!hideLoader) {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        if (WidgetsBinding.instance.framesEnabled) {
          CustomWidgets.showLoader();
        }
      });
    }

    try {
      final response = await DioClient()
          .get("${ApiUrls.getSessionsOfSpecificEventV4}/$eventIds");
      sessionPositions.clear();

      if (response != null && response.statusCode == 200) {
        // Run in custom isolate: parsing + stripping
        final parsedResult = await runSessionParsingInIsolate(response.data);

        sessionsList.value = parsedResult.sessionsWithoutPositions;
        parsedResult.sessionPositionsMap.forEach((sessionId, positions) {
          addPositionsToSession(sessionId: sessionId, positions: positions);
        });

        await recalculate();
        if (!hideLoader) {
          WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
            CustomWidgets.hideLoader();
          });
        }
      } else {
        CustomWidgets.errorSnackBar(content: "Failed to load sessions.");
      }
    } catch (e) {
      log('Error fetching sessions for event $eventIds: $e');
      CustomWidgets.errorSnackBar(content: "Error fetching sessions: $e");
    } finally {
      if (!hideLoader) {
        WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
          CustomWidgets.hideLoader();
        });
      }
    }
  }

  // Fetch positions for a specific session
  Future<void> hitGetSessionApprovedEstimatePositions(String sessionId,
      {bool hideLoader = false}) async {
    if (!hideLoader) _startLoading();
    try {
      final response = await DioClient()
          .get("${ApiUrls.getSessionPositionsV3}/$sessionId")
          .timeout(const Duration(seconds: 30));

      if (response != null && response.statusCode == 200) {
        var responseData = SingleResponse<RequestPositionData>.fromJson(
          response.data,
          (json) => RequestPositionData.fromJson(json),
        );

        if (responseData.success ?? false) {
          addPositionsToSession(
              sessionId: sessionId,
              positions: responseData.data?.positions ?? []);
          sessionPositions.refresh();
          eventTimezone.value = responseData.eventTimezone ?? "UTC";
          updateFilteredPositions(sessionId);
          update();
          log('hitGetSessionApprovedEstimatePositions: Successfully fetched positions for session $sessionId');
        } else {
          CustomWidgets.errorSnackBar(content: responseData.message.toString());
        }
      } else {
        CustomWidgets.errorSnackBar(content: "Something went wrong");
      }
    } catch (e) {
      log('hitGetSessionApprovedEstimatePositions: Error for session $sessionId: $e');
      CustomWidgets.errorSnackBar(
          content: "Failed to fetch session positions: $e");
    } finally {
      if (!hideLoader) _stopLoading();
    }
  }

  // Fetch all positions for an event
  Future<void> hitGetAllSessionPositions(String eventId) async {
    _startLoading();
    try {
      final response = await DioClient()
          .get("${ApiUrls.getAllPositionOfEvent}?eventId=$eventId")
          .timeout(const Duration(seconds: 30));

      if (response != null && response.statusCode == 200) {
        var responseData = ListResponse<PositionsDetails>.fromJson(
          response.data,
          (json) => PositionsDetails.fromJson(json),
        );
        if (responseData.success ?? false) {
          newRequestPositionDetailsList.clear();
          newRequestPositionDetailsList.value = responseData.data ?? [];
          sortPositionsByDate();
          update();
          log('hitGetAllSessionPositions: Successfully fetched all positions for event $eventId');
        } else {
          CustomWidgets.errorSnackBar(content: responseData.message.toString());
        }
      } else {
        CustomWidgets.errorSnackBar(content: "Something went wrong");
      }
    } catch (e) {
      log('hitGetAllSessionPositions: Error for event $eventId: $e');
      CustomWidgets.errorSnackBar(content: "Failed to fetch all positions: $e");
    } finally {
      _stopLoading();
    }
  }

  // Fetch positions for a specific session
  Future<void> hitGetSessionPositions(String sessionId) async {
    _startLoading();
    try {
      final response = await DioClient()
          .get("${ApiUrls.getSessionPositionsV3}/$sessionId")
          .timeout(const Duration(seconds: 30));

      if (response != null && response.statusCode == 200) {
        var responseData = SingleResponse<RequestPositionData>.fromJson(
          response.data,
          (json) => RequestPositionData.fromJson(json),
        );

        if (responseData.success ?? false) {
          newRequestPositionDetailsList.clear();
          eventTimezone.value = responseData.eventTimezone ?? "UTC";
          newRequestPositionDetailsList.value =
              responseData.data?.positions ?? [];
          // sortPositionsByDate();
          update();
          log('hitGetSessionPositions: Successfully fetched positions for session $sessionId');
        } else {
          CustomWidgets.errorSnackBar(content: responseData.message.toString());
        }
      } else {
        CustomWidgets.errorSnackBar(content: "Something went wrong");
      }
    } catch (e) {
      log('hitGetSessionPositions: Error for session $sessionId: $e');
      // CustomWidgets.errorSnackBar(
      //     content: "Failed to fetch session positions: $e");
    } finally {
      _stopLoading();
    }
  }

  Future<void> getAssignedFreelancersEcForEvent(String eventId) async {
    _startLoading();
    try {
      final response = await DioClient()
          .get("${ApiUrls.getAssignedFreelancersEcForEvent}?eventId=$eventId");

      if (response != null && response.statusCode == 200) {
        var responseData = response.data["freelancers"];
        if (responseData != null) {
          eventFreelancers.value = (responseData as List)
              .map((e) => EventFreelancerModel.fromJson(e))
              .toList();
        }
      } else {
        CustomWidgets.errorSnackBar(content: "Something went wrong");
      }
    } catch (e) {
      log('getAssignedFreelancersEcForEvent: Error for event $eventId: $e');
      // CustomWidgets.errorSnackBar(
      //     content: "Failed to fetch assigned freelancers: $e");
    } finally {
      _stopLoading();
    }
  }

  // Dispose expanded list for a session
  void disposeSessionState(String sessionId) {
    expandedList.remove(sessionId);
  }

  // Sort positions by date
  void sortPositionsByDate() {
    newRequestPositionDetailsList.sort((a, b) {
      final aDate = a.startDate;
      final bDate = b.startDate;
      if (aDate == null && bDate == null) return 0;
      if (aDate == null) return 1;
      if (bDate == null) return -1;
      return aDate.compareTo(bDate);
    });
    update();
  }

  var isAppliedRateLoading = false.obs;
  var isContractorListLoading = false.obs;

  // Update estimated applied rate via API
  Future<bool?> hitEstimatedAppliedRateApi({
    required double estimatedAppliedRate, // Change from int to double
    required String sessionId,
    required String documentId,
    bool? isAppliedRateUpdate = false,
  }) async {
    isDataModifiedInEstimateScreen.value = true;
    if (isAppliedRateUpdate == true) {
      isAppliedRateLoading.value = true;
    } else {
      _startLoading();
    }
    try {
      final response = await DioClient().put(
        "${ApiUrls.updatePositionForAppliedRate}?sessionId=$sessionId",
        {
          "id": documentId,
          "estimateAppliedRate": estimatedAppliedRate
        }, // Send as double
      );
      if (response != null &&
          response.data['message'] ==
              "Position Data document updated successfully") {
        log('hitEstimatedAppliedRateApi: Successfully updated rate for document $documentId');
        return true;
      } else {
        CustomWidgets.errorSnackBar(
            content: response?.data['message'] ?? "Failed to update rate");
        return false;
      }
    } catch (e) {
      log('hitEstimatedAppliedRateApi: Error for document $documentId: $e');
      CustomWidgets.errorSnackBar(content: "Failed to update rate: $e");
    } finally {
      if (isAppliedRateUpdate == true) {
        isAppliedRateLoading.value = false;
      } else {
        _stopLoading();
      }
    }
  }

  // Update applied contractor rate via API
  Future<void> hitEstimatedAppliedContractorRateApi({
    required double updatedContractorRate, // Change from int to double
    required String sessionId,
    required String documentId,
    double? californiaContractorRate,
  }) async {
    isDataModifiedInEstimateScreen.value = true;
    _startLoading();
    try {
      // Prepare the request body - NO "id" field in body since it's in URL
      Map<String, dynamic> requestBody = {
        // "id": documentId,
        "updatedContractorRate":
            updatedContractorRate.toString(), // Already string
      };

      // Add californiaContractorRate if provided
      if (californiaContractorRate != null) {
        requestBody["californiaContractorRate"] =
            californiaContractorRate.toString();
      }
      print("requestBody: $requestBody");
      // Update URL to include both sessionId and id parameters
      final response = await DioClient().put(
        "${ApiUrls.updateContractorRateForSowV1}?sessionId=$sessionId&id=$documentId",
        requestBody,
      );

      if (response != null && response.statusCode == 200) {
        log('hitEstimatedAppliedContractorRateApi: Successfully updated contractor rate for document $documentId');
      } else {
        CustomWidgets.errorSnackBar(
            content: response?.data['message'] ??
                "Failed to update contractor rate");
      }
    } catch (e) {
      log('hitEstimatedAppliedContractorRateApi: Error for document $documentId: $e');
      CustomWidgets.errorSnackBar(
          content: "Failed to update contractor rate: $e");
    } finally {
      _stopLoading();
    }
  }

  hitGetSubmittedEstimateApi({String? eventId, bool hideLoader = false}) async {
    if (!hideLoader) {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        if (WidgetsBinding.instance.framesEnabled) {
          // CustomWidgets.showLoader();
        }
      });
    }
    String url = ApiUrls.getSubmittedEstimatev3;
    if (eventId != null) {
      url = "$url?eventId=$eventId";
    }

    await DioClient().get(url).then((value) {
      if (!hideLoader) {
        CustomWidgets.hideLoader();
      }
      if (value != null) {
        var response = SingleResponse<EstimateData>.fromJson(
          value.data,
          (json) => EstimateData.fromJson(json),
        );

        if (response.success ?? false) {
          isSubmittedEstimateAvailable.value = true;
          getSessionListForSubmittedEstimate.value =
              response.data!.sessions ?? [];

          submittedEstimateData.value = response.data!;
          submittedEstimateTerms.value = response.data!.terms;
          // Access the nested `data` model from the response
          final estimateData = response.data;

          isRevisedEstimateGenerated.value =
              estimateData?.isRevisedEstimateGenerated ?? false;
          final estimateId = estimateData?.id ?? '';
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      } else {
        // //CustomWidgets.errorSnackBar(content: "Something went wrong");
        isSubmittedEstimateAvailable(false);
      }
    }).whenComplete(CustomWidgets.hideLoader);
  }

  hitGetUnsubmittedEditedPositionsApi({String? eventId}) async {
    // CustomWidgets.showLoader();
    String url = ApiUrls.getUnSubmittedEditedPositions;
    if (eventId != null) {
      url = "$url?eventId=$eventId";
    }

    await DioClient().get(url).then((value) async {
      // Get.back();
      if (value != null && value.statusCode == 200) {
        var response =
            SingleResponse<GetUnSubmittedEditedPositionsModel>.fromJson(
          value.data,
          (json) => GetUnSubmittedEditedPositionsModel.fromJson(value.data),
        );

        if (response.success ?? false) {
          getUnSubmittedEditedPositions.value = response.data!;

          // await DioClient().patch(
          //   "${ApiUrls.approveSubmittedEstimate}?Id=${estimateId ?? ""}",
          //   {},
          // );
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      } else {
        // //CustomWidgets.errorSnackBar(content: "Something went wrong");
      }
    });
  }

  hitSubmitInvoiceApi(
      List<dynamic> sessionData,
      EventData data,
      contactInformation,
      Rx<ConfiguredEstimate> configuredEstimate,
      double profit,
      double grandTotalEstimate,
      double grandTotalInvoice,
      String invoiceType,
      List<dynamic> reimbursementAmountList,
      String userId,
      {required bool isMasterConfig,
      String? PONumber,
      String? configId,
      Map<String, dynamic>? additionalData}) async {
    var config = configuredEstimate;
    List<Map<String, dynamic>> sessions = [];
    List<PositionsDetails> positions = [];

    for (SessionData session in sessionData) {
      positions = sessionPositions[session.sId] ?? [];
      sessions.add({
        "_id": session.sId,
        "eventId": data.sId,
        "sessionName": session.sessionName,
        "sessionStart": session.sessionStart,
        "sessionEnd": session.sessionEnd,
        "sessionContactPoint": session.sessionContactPoint,
        "mobile": (session.mobile ?? "").replaceAll("-", "").trim(),
        "meetingLocation": session.meetingLocation,
        "isDeleted": session.isDeleted,
        "sameLocAsEvent": false,
        "positions": positions,
      });
    }

    var invoiceMap = {
      "configurationIds": [
        {"id": configId}
      ],
      "contactInformation": contactInformation,
      "terms": {
        "halfDayHours": int.parse(data.terms?.halfDayHours.toString() ?? ""),
        "fullDayHours": int.parse(data.terms?.fullDayHours.toString() ?? ""),
        "overTimeHours": int.parse(data.terms?.overTimeHours.toString() ?? ""),
      },
      "tax": {
        "taxName": data.tax?.taxName ?? "Tax",
        "taxValue": int.tryParse(data.tax?.taxValue?.toString() ?? "") ?? 0,
      },
      "estimatedProfit": profit,
      "grandTotalEstimate": grandTotalEstimate,
      "grandTotalInvoice": "$grandTotalInvoice",
      "invoiceType": invoiceType,
      "eventId": data.sId,
      "reimbursementCategoryTotals": reimbursementAmountList,
      "userId": userId,
      if (isMasterConfig) "isMasterConfig": isMasterConfig,
      if (PONumber?.isNotEmpty ?? false) "PONumber": PONumber,
      "sessions": sessions,
      "secUserIds": newRequestDetailModel.value.secClientData
              ?.map((e) => e.id.toString())
              .toList() ??
          [],
      "clientEmails": additionalData?["clientEmails"],
      "clientIds": additionalData?["clientIds"],
      "estimateEmails": additionalData?["estimateEmails"],
    };
    log("Invoice Map: $invoiceMap");
    CustomWidgets.showLoader();
    await DioClient()
        .post(ApiUrls.submitInvoice, invoiceMap)
        .then((value) async {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = SingleResponse<InvoiceSubmitted>.fromJson(
          value.data,
          (json) => InvoiceSubmitted.fromJson(json),
        );

        if (response.success ?? false) {
          CustomWidgets.successSnackBar(content: response.message.toString());

          Future.delayed(const Duration(milliseconds: 700), () {});

          // Get.back();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  Future<void> hitExportExcelSheetSessionApi({
    required String eventId,
  }) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    try {
      final response = await DioClient().post(
        ApiUrls.exportExcelSheetWithData,
        {
          "eventId": eventId,
        },
        option: ResponseType.bytes,
      );

      Get.back();

      if (response?.statusCode == 200) {
        Directory? dir;
        if (Platform.isAndroid) {
          dir = Directory('/storage/emulated/0/Download');
        } else if (Platform.isIOS) {
          dir = await getApplicationDocumentsDirectory();
        }

        if (dir != null) {
          String newPath = "${dir.path}/ShowPhaze";
          final myDir = Directory(newPath);
          if (!await myDir.exists()) {
            await myDir.create(recursive: true);
          }

          // Extract filename from headers
          String? contentDisposition =
              response?.headers['content-disposition']?.first;
          String fileName = "session_sheet.xlsx"; // Default file name

          if (contentDisposition != null) {
            RegExp regExp =
                RegExp("filename\\*?=(?:UTF-8''|UTF-8')?[\"']?([^\"']+)[\"']?");
            Match? match = regExp.firstMatch(contentDisposition);
            if (match != null) {
              fileName = Uri.decodeFull(match.group(1)!);
            }
          }

          String filePath = '${myDir.path}/$fileName';

          // Check for duplicate filenames
          int fileIndex = 1;
          String baseName = fileName.split('.').first;
          String extension = fileName.split('.').last;

          while (File(filePath).existsSync()) {
            filePath = '${myDir.path}/$baseName($fileIndex).$extension';
            fileIndex++;
          }

          final file = File(filePath);
          await file.writeAsBytes(response?.data as Uint8List);

          CustomWidgets.successSnackBar(
              content: "File downloaded successfully: $fileName");
          _shareFile(filePath);
        } else {
          CustomWidgets.errorSnackBar(content: "Error downloading file");
        }
      } else {
        CustomWidgets.errorSnackBar(content: "Error downloading file");
      }
    } catch (e) {
      Get.back();
      CustomWidgets.errorSnackBar(content: "An error occurred: $e");
    }
  }

  void _shareFile(String filePath) {
    Share.shareXFiles([XFile(filePath)],
        text: "Here is the exported session sheet.");
  }

  Future<void> hitExportConsolidatedPayrollApi({
    required String eventId,
    String? filter,
    String? contractorType,
  }) async {
    // WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
    CustomWidgets.showLoader();
    // });

    try {
      final response = await DioClient().get(
        "${ApiUrls.exportConsolidatedEventPayroll}?eventId=$eventId${filter?.isNotEmpty ?? false ? "&status=$filter" : ""}${contractorType?.isNotEmpty ?? false ? "&contractorType=$contractorType" : ""}",
      );

      if (response?.statusCode == 200) {
        // Parse CSV data - handle both JSON and direct CSV responses
        String csvData = "";

        // Check if response is JSON or direct CSV
        var responseData = response?.data;
        log("Response type: ${responseData.runtimeType}");
        log("Response data: $responseData");

        if (responseData is Map) {
          // If it's a JSON response, extract CSV data
          csvData = responseData['data']?.toString() ?? responseData.toString();
        } else {
          // Direct CSV string
          csvData = responseData.toString();
        }

        // Log the raw CSV data for debugging
        log("Raw CSV Data length: ${csvData.length}");
        log("First 500 chars: ${csvData.length > 500 ? csvData.substring(0, 500) : csvData}");

        // Parse CSV with proper configuration
        List<List<dynamic>> rows = const CsvToListConverter(
          fieldDelimiter: ',',
          textDelimiter: '"',
          eol: '\n',
        ).convert(csvData);

        log("Parsed rows count: ${rows.length}");
        if (rows.isNotEmpty) {
          log("First row length: ${rows[0].length}");
          log("First row: ${rows[0]}");
        }
        if (rows.length > 1) {
          log("Second row: ${rows[1]}");
        }

        if (rows.isEmpty) {
          CustomWidgets.errorSnackBar(content: "No payroll data available");
          return;
        }

        // Create Excel file
        var excel = Excel.createExcel();
        Sheet sheetObject = excel['Payroll Data'];

        // Remove default sheet if it exists
        if (excel.sheets.containsKey('Sheet1')) {
          excel.delete('Sheet1');
        }

        // Add rows to Excel
        for (var row in rows) {
          sheetObject
              .appendRow(row.map((e) => TextCellValue(e.toString())).toList());
        }

        // Auto-fit column widths
        if (sheetObject.rows.isNotEmpty) {
          Map<int, int> columnWidths = {};

          for (var row in sheetObject.rows) {
            for (int colIndex = 0; colIndex < row.length; colIndex++) {
              var cell = row[colIndex];
              if (cell != null && cell.value != null) {
                String cellText = cell.value.toString();
                int contentLength = cellText.length;

                if (!columnWidths.containsKey(colIndex) ||
                    columnWidths[colIndex]! < contentLength) {
                  columnWidths[colIndex] = contentLength;
                }
              }
            }
          }

          // Set column widths with padding
          columnWidths.forEach((colIndex, maxLength) {
            int width = (maxLength + 2).clamp(10, 35);
            sheetObject.setColumnWidth(colIndex, width.toDouble());
          });

          // Style header row
          if (sheetObject.rows.isNotEmpty) {
            var headerRow = sheetObject.rows[0];
            for (int colIndex = 0; colIndex < headerRow.length; colIndex++) {
              var cell = headerRow[colIndex];
              if (cell != null) {
                cell.cellStyle = CellStyle(
                  bold: true,
                  horizontalAlign: HorizontalAlign.Center,
                );
              }
            }
          }
        }

        // Save file
        Directory? dir;
        if (Platform.isAndroid) {
          dir = Directory('/storage/emulated/0/Download');
        } else if (Platform.isIOS) {
          dir = await getApplicationDocumentsDirectory();
        }

        if (dir != null) {
          String newPath = "${dir.path}/ShowPhaze";
          final myDir = Directory(newPath);
          if (!await myDir.exists()) {
            await myDir.create(recursive: true);
          }

          String fileName = "payroll_data.xlsx";
          String filePath = '${myDir.path}/$fileName';

          // Check for duplicate filenames
          int fileIndex = 1;
          String baseName = fileName.split('.').first;
          String extension = fileName.split('.').last;

          while (File(filePath).existsSync()) {
            filePath = '${myDir.path}/$baseName($fileIndex).$extension';
            fileIndex++;
          }

          final file = File(filePath);
          await file.writeAsBytes(excel.encode()!);

          CustomWidgets.successSnackBar(
              content: "Payroll data downloaded successfully");
          _shareFile(filePath);
        } else {
          CustomWidgets.errorSnackBar(content: "Error downloading file");
        }
      } else {
        CustomWidgets.errorSnackBar(content: "Error downloading payroll data");
      }
    } catch (e) {
      // Get.back();
      CustomWidgets.errorSnackBar(content: "An error occurred: $e");
    } finally {
      CustomWidgets.hideLoader();
    }
  }

  // Calculate totals in background
  // In AdminApprovedEventAndPositionsController
  void calculateTotals() {
    try {
      // Ensure JS is initialized
      if (!JsCalculatorService.instance.isJsLoaded) {
        JsCalculatorService.instance.initializeJavaScript();
        // Retry after a short delay
        Future.delayed(Duration(milliseconds: 100), () => calculateTotals());
        return;
      }

      final eventData = newRequestDetailModel.value.eventData ?? EventData();

      double contractorTotal = 0.0;
      double overallRegularEstimate = 0.0;
      double overallFullEstimateExcludOTDT = 0.0;
      double overallOvertimeEstimate = 0.0;
      double overallDoubleTimeEstimate = 0.0;

      Map<String, Map<String, double>> sessionTotals = {};
      Map<String, Map<String, dynamic>> positionWiseTotals = {};

      // Process each session
      for (var session in sessionsList) {
        final sessionId = session.sId;
        final positionsForSession = sessionPositions[sessionId] ?? [];

        double sessionContractorTotal = 0.0;
        double sessionRegularTotal = 0.0;
        double sessionOvertimeTotal = 0.0;
        double sessionDoubleTimeTotal = 0.0;

        for (var position in positionsForSession) {
          // Prepare time values
          String timeIn = "";
          String timeOut = "";
          if (position.timeIn != null && position.timeOut != null) {
            // timeIn = CustomWidgets.utcToTimezoneDateAndTime(
            //     position.timeIn!, eventData.eventTimeZone!);
            timeIn = position.timeIn!;
            // timeOut = CustomWidgets.utcToTimezoneDateAndTime(
            //     position.timeOut!, eventData.eventTimeZone!);
            timeOut = position.timeOut!;
          }

          // Get rates
          num? contractorRate = (position.updatedContractorRate != null &&
                  position.updatedContractorRate != 0)
              ? position.updatedContractorRate
              : position.contractorRate;

          num? clientRate = (position.estimateAppliedRate != null &&
                  position.estimateAppliedRate != 0)
              ? position.estimateAppliedRate
              : position.defaultRate;

          // Calculate contractor estimate using JS
          // Map<String, double> contractorEstimates =
          //     JsCalculatorService.instance.calculateEstimateWithJS(
          //   halfDayHours: eventData.terms?.halfDayHours?.toInt(),
          //   fullDayHours: eventData.terms?.fullDayHours?.toInt(),
          //   overTimeHours: eventData.terms?.overTimeHours?.toInt(),
          //   appliedRate: contractorRate?.toDouble() ?? 0.0,
          //   timeIn: timeIn,
          //   timeOut: timeOut,
          //   eventTimezone: eventData.eventTimeZone,
          //   numberOfHours: position.numberOfHours?.toDouble(),
          //   isHalfDay: position.isHalfdayHours?.value ?? false,
          //   isHourlyRate: false,
          // );

          double hoursDifferenceBreak1 = 0.0;
          DateTime? break1 = DateTime.tryParse(position.firstBreak ?? "");

          DateTime? break1In =
              DateTime.tryParse(position.afterFirstBreakIn ?? "");
          if (break1 != null && break1In != null) {
            int differencebreak1 = break1In.difference(break1).inMilliseconds;
            int absoluteDifference1 = differencebreak1.abs();
            // Convert milliseconds to hours
            if (position.selectOption != "meal provided" &&
                position.selectOption != "NA") {
              hoursDifferenceBreak1 = absoluteDifference1 / (1000 * 60 * 60);
            }
          }
          if (position.timeIn == "TBD" || position.timeOut == "TBD") {
            if (position.numberOfHours! > 5) {
              if (position.selectOption != "meal provided" &&
                  position.selectOption != "NA") {
                hoursDifferenceBreak1 = 1;
              }
            }
          }
          bool isFullDay = position.isFullDay ?? false;
          bool isHalfDay = (position.isHalfdayHours?.value ?? false)
              ? (position.positionTerms?.clientHalfDayInc ??
                  eventData.terms?.clientHalfDayInc ??
                  false)
              : false;
          bool isHourlyRate = position.positionTerms?.clientHourlyRate ??
              eventData.terms?.clientHourlyRate ??
              false;

          Map<String, double> contractorEstimates = JsCalculatorService.instance
              .calcFullAndOtEstimateJs(
                  halfDayHours: (isFullDay && !isHalfDay && !isHourlyRate)
                      ? 0
                      : (position.positionTerms?.termsForClient ?? false)
                          ? position.positionTerms?.halfDayHours
                          : eventData.terms?.halfDayHours,
                  halfDayHoursData:
                      (position.positionTerms?.termsForClient ?? false)
                          ? position.positionTerms?.halfDayHours
                          : eventData.terms?.halfDayHours,
                  fullDayHours:
                      (position.positionTerms?.termsForClient ?? false)
                          ? position.positionTerms?.fullDayHours
                          : eventData.terms?.fullDayHours,
                  overTimeHours:
                      (position.positionTerms?.termsForClient ?? false)
                          ? position.positionTerms?.overTimeHours
                          : eventData.terms?.overTimeHours,
                  travelDays: position.traveldayDetails,
                  isClient: true,
                  appliedRate: clientRate?.toDouble() ?? 0.0,
                  timeIn: timeIn,
                  timeOut: timeOut,
                  eventTimezone: eventData.eventTimeZone,
                  numberOfHours: position.numberOfHours?.toDouble(),
                  isHalfDay: isHalfDay,
                  isHourlyRate: isHourlyRate,
                  firstBreak: hoursDifferenceBreak1.toInt());

          sessionContractorTotal += contractorEstimates["totalEstimate"] ?? 0;

          // Calculate client estimate using JS
          // Map<String, double> clientEstimates =
          //     JsCalculatorService.instance.calculateEstimateWithJS(
          //   halfDayHours: eventData.terms?.halfDayHours?.toInt(),
          //   fullDayHours: eventData.terms?.fullDayHours?.toInt(),
          //   overTimeHours: eventData.terms?.overTimeHours?.toInt(),
          //   appliedRate: clientRate?.toDouble() ?? 0.0,
          //   timeIn: timeIn,
          //   timeOut: timeOut,
          //   eventTimezone: eventData.eventTimeZone,
          //   numberOfHours: position.numberOfHours?.toDouble(),
          //   isHalfDay: position.isHalfdayHours?.value ?? false,
          //   isHourlyRate: false,
          // );

          double hoursDifferenceBreakClient1 = 0.0;
          DateTime? breakClient1 = DateTime.tryParse(position.firstBreak ?? "");

          DateTime? breakClient1In =
              DateTime.tryParse(position.afterFirstBreakIn ?? "");
          if (breakClient1 != null && breakClient1In != null) {
            int differencebreakClient1 =
                breakClient1In.difference(breakClient1).inMilliseconds;
            int absoluteDifferenceClient1 = differencebreakClient1.abs();
            // Convert milliseconds to hours
            if (position.selectOption != "meal provided" &&
                position.selectOption != "NA") {
              hoursDifferenceBreakClient1 =
                  absoluteDifferenceClient1 / (1000 * 60 * 60);
            }
          }
          if (position.timeIn == "TBD" || position.timeOut == "TBD") {
            if (position.numberOfHours! > 5) {
              if (position.selectOption != "meal provided" &&
                  position.selectOption != "NA") {
                hoursDifferenceBreakClient1 = 1;
              }
            }
          }

          bool isFullDayClient = position.isFullDay ?? false;
          bool isHalfDayClient = (position.isHalfdayHours?.value ?? false)
              ? (position.positionTerms?.clientHalfDayInc ??
                  eventData.terms?.clientHalfDayInc ??
                  false)
              : false;
          bool isHourlyRateClient = position.positionTerms?.clientHourlyRate ??
              eventData.terms?.clientHourlyRate ??
              false;

          Map<String, double> clientEstimates = JsCalculatorService.instance
              .calcFullAndOtEstimateJs(
                  halfDayHours: (isFullDayClient &&
                          !isHalfDayClient &&
                          !isHourlyRateClient)
                      ? 0
                      : (position.positionTerms?.termsForClient ?? false)
                          ? position.positionTerms?.halfDayHours
                          : eventData.terms?.halfDayHours,
                  halfDayHoursData:
                      (position.positionTerms?.termsForClient ?? false)
                          ? position.positionTerms?.halfDayHours
                          : eventData.terms?.halfDayHours,
                  fullDayHours:
                      (position.positionTerms?.termsForClient ?? false)
                          ? position.positionTerms?.fullDayHours
                          : eventData.terms?.fullDayHours,
                  overTimeHours:
                      (position.positionTerms?.termsForClient ?? false)
                          ? position.positionTerms?.overTimeHours
                          : eventData.terms?.overTimeHours,
                  travelDays: position.traveldayDetails,
                  isClient: true,
                  appliedRate: clientRate?.toDouble() ?? 0.0,
                  timeIn: timeIn,
                  timeOut: timeOut,
                  eventTimezone: eventData.eventTimeZone,
                  numberOfHours: position.numberOfHours?.toDouble(),
                  isHalfDay: isHalfDayClient,
                  isHourlyRate: isHourlyRateClient,
                  firstBreak: hoursDifferenceBreakClient1.toInt());

          // Store position-wise totals
          String positionKey = "${sessionId}_${position.sId}";
          positionWiseTotals[positionKey] = {
            "overTime": clientEstimates["otHours"] ?? 0,
            "doubleTime": clientEstimates["dtHours"] ?? 0,
            "midNightHours": clientEstimates["midnightHours"] ?? 0,
            "fullTime": clientEstimates["fullTimeHours"] ?? 0,
            "estimateExcOT_DT": clientEstimates["fullTimeEstimate"] ?? 0,
            "OT_DT": clientEstimates["overTimeEstimate"] ?? 0,
            "estimateIncOT_DT": clientEstimates["totalEstimate"] ?? 0,
          };

          // Accumulate totals
          overallRegularEstimate += clientEstimates["totalEstimate"] ?? 0;
          overallFullEstimateExcludOTDT +=
              clientEstimates["fullTimeEstimate"] ?? 0;
          overallOvertimeEstimate += clientEstimates["overTimeEstimate"] ?? 0;
          overallDoubleTimeEstimate +=
              clientEstimates["doubleTimeEstimate"] ?? 0;

          sessionRegularTotal += clientEstimates["totalEstimate"] ?? 0;
          sessionOvertimeTotal += clientEstimates["overTimeEstimate"] ?? 0;
          sessionDoubleTimeTotal += clientEstimates["doubleTimeEstimate"] ?? 0;
        }

        contractorTotal += sessionContractorTotal;

        // Calculate session totals
        double sessionOTDT = sessionOvertimeTotal + sessionDoubleTimeTotal;
        double sessionExcOTDT = sessionRegularTotal - sessionOTDT;
        double sessionIncOTDT = sessionRegularTotal;

        sessionTotals[sessionId!] = {
          "regular": sessionRegularTotal,
          "totalOTDT": sessionOTDT,
          "totalExcOTDT": sessionExcOTDT,
          "totalIncOTDT": sessionIncOTDT,
        };
      }

      // Calculate final totals
      double totalOTDT = overallOvertimeEstimate + overallDoubleTimeEstimate;
      double totalExcOTDT = overallFullEstimateExcludOTDT;
      double totalIncOTDT = overallRegularEstimate;

      double totalEstimate = totalIncOTDT;
      double estimatedProfit = totalEstimate - contractorTotal;

      double vatPercentage = eventData.tax?.taxValue?.toDouble() ?? 0.0;
      double vatAmount = (totalEstimate * vatPercentage) / 100.0;
      double grandTotal = totalEstimate + vatAmount;

      // Update the result
      result.value = CalculationResult(
        totalOTDT: totalOTDT,
        totalIncOTDT: totalIncOTDT,
        totalExcOTDT: totalExcOTDT,
        vatAmount: vatAmount,
        contractorTotal: contractorTotal,
        totalEstimate: totalEstimate,
        estimatedProfit: estimatedProfit,
        grandTotal: grandTotal,
        positionEachSessionTotals: sessionTotals,
        positionWiseOTDTData: positionWiseTotals,
      );

      // Force UI update
      result.refresh();
    } catch (e) {
      log('Error in calculateTotals: $e');
      // Set default values on error
      result.value = CalculationResult(
        totalOTDT: 0,
        totalIncOTDT: 0,
        totalExcOTDT: 0,
        vatAmount: 0,
        contractorTotal: 0,
        totalEstimate: 0,
        estimatedProfit: 0,
        grandTotal: 0,
        positionEachSessionTotals: {},
        positionWiseOTDTData: {},
      );
    }
  }

  // Recalculate totals
  Future<void> recalculate() async {
    result.value = null;
    calculateTotals(); // No await needed since it's synchronous
    update();
  }

  // Pretty log JSON for debugging
  void prettylog(Object data) {
    try {
      var prettyJson = const JsonEncoder.withIndent('  ').convert(data);
      log(prettyJson);
    } catch (e) {
      log("Error while pretty loging data: $e");
    }
  }

  @override
  void onClose() {
    expandedList.clear();
    expandedList.clear();
    sessionPositions.clear();
    filteredSessionPositions.clear();
    sessionsList.clear();
    newRequestPositionDetailsList.clear();
    Get.delete<BuildYourEventController>();
    super.onClose();
  }

  // Additional list for position details
  var newRequestPositionDetailsList = <PositionsDetails>[].obs;

  // Add method to refresh positions for a specific session
  Future<void> refreshSessionPositions(String sessionId) async {
    try {
      // Get the latest positions for this session
      await hitGetSessionPositions(sessionId);

      // Update filtered positions for this session
      updateFilteredPositions(sessionId);

      // Re-initialize controllers if needed
      if (filteredSessionPositions.containsKey(sessionId)) {
        // Local controllers are managed by the UI widgets themselves
      }
    } catch (e) {
      log("Error refreshing session positions: $e");
    }
  }
}

// Helper class to pass multiple arguments to isolate
class _IsolateMessage {
  final SendPort sendPort;
  final Map<String, dynamic> jsonParams;

  _IsolateMessage(this.sendPort, this.jsonParams);
}
