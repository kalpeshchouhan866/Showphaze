import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/approved_positions_details_model.dart';
import 'package:showphaze/utils/calculationInbackgroundTask.dart';
import 'package:showphaze/network/model/configured_estimate_model.dart';
import 'package:showphaze/network/model/event_logs_model.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/session_info_model.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:flutter/foundation.dart';

class NewRequestController extends GetxController {
  // State variables
  var newRequestDetailModel = NewRequestDetailModel().obs;
  var sessionPositions = <String, List<PositionsDetails>>{}.obs;
  var filteredSessionPositions = <String, List<PositionsDetails>>{}.obs;
  var appliedRateControllers = <String, List<TextEditingController>>{}.obs;
  var expandedList = <String, List<bool>>{}.obs;
  var requestLogsList = <EventLogsModel>[].obs;
  var submittedConfiguredEstimateModel = ConfiguredEstimate().obs;

  var isLoading = false.obs;
  var isSameAddressAsEvent = true.obs;
  var lat = "0.0".obs;
  var long = "0.0".obs;
  var place = const Placemark().obs;

  var result = Rx<CalculationResult?>(null);
  var eventTimezone = "America/Denver".obs;
  var eventId = "".obs;
  var sessionId = "".obs;

  var isTBDEnable = false.obs;
  var isPickTimeEnable = true.obs;

  // Loader counter to manage multiple API calls
  int _loaderCount = 0;

  // Helper to manage loader visibility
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

  // Increment loader counter
  void _startLoading() {
    _loaderCount++;
    _updateLoader();
  }

  // Decrement loader counter
  void _stopLoading() {
    _loaderCount--;
    if (_loaderCount < 0) _loaderCount = 0; // Prevent negative count
    _updateLoader();
  }

  // Fetch configured estimate
  Future<void> hitGetSubmittedConfiguredEstimateApi(String eventId,
      {bool initialState = false}) async {
    if (initialState) _startLoading();

    try {
      final response = await DioClient()
          .get(
            "${ApiUrls.getSubmittedConfiguredEstimate}?eventId=$eventId",
          )
          .timeout(const Duration(seconds: 30));

      if (initialState) _stopLoading();

      if (response != null && response.statusCode == 200) {
        var singleResponse = SingleResponse<ConfiguredEstimate>.fromJson(
          response.data,
          (json) => ConfiguredEstimate.fromJson(json),
        );
        if (singleResponse.success ?? false) {
          // Update only necessary data to minimize memory usage
          submittedConfiguredEstimateModel.value =
              singleResponse.data ?? ConfiguredEstimate();
        } else {
          CustomWidgets.errorSnackBar(
              content: singleResponse.message.toString());
        }
      }
    } catch (e) {
      log('hitGetSubmittedConfiguredEstimateApi: Error: $e');
      if (initialState) _stopLoading();
      CustomWidgets.errorSnackBar(content: "Failed to fetch estimate");
    }
  }

  // Fetch event details
  Future<void> hitGetActionRequiredDetailApi(String eventId,
      {bool hideLoader = false, bool isEventsTab = false}) async {
    if (!hideLoader) _startLoading();

    try {
      sessionPositions.clear(); // Clear to prevent memory buildup
      final response = await DioClient()
          .get("${ApiUrls.getEventInformation}/$eventId")
          .timeout(const Duration(seconds: 30));

      if (!hideLoader) _stopLoading();

      if (response != null && response.statusCode == 200) {
        var singleResponse = SingleResponse<NewRequestDetailModel>.fromJson(
          response.data,
          (json) => NewRequestDetailModel.fromJson(json),
        );
        if (singleResponse.success ?? false) {
          newRequestDetailModel.value =
              singleResponse.data ?? NewRequestDetailModel();
          if (isEventsTab) {
            result.value = null; // Reset result to prevent stale data
            final sessionData = newRequestDetailModel.value.sessionData;
            if (sessionData != null) {
              // Convert session data to SessionInfoModel for calculations
              final sessionsList = sessionData
                  .map((data) => SessionInfoModel.fromJson(data.toJson()))
                  .toList();
              // Fetch positions for each session
              await fetchSessionPositions(eventId, hideLoader: hideLoader);
            }
          }
        } else {
          CustomWidgets.errorSnackBar(
              content: singleResponse.message.toString());
        }
      }
    } catch (e) {
      log('hitGetActionRequiredDetailApi: Error: $e');
      if (!hideLoader) _stopLoading();
      CustomWidgets.errorSnackBar(content: "Failed to fetch event details");
    }
  }

  // Fetch request logs
  Future<void> hitGetRequestLogsApi(String eventId) async {
    _startLoading();
    try {
      final response = await DioClient()
          .get("${ApiUrls.getLogsOfSpecificEvent}/$eventId")
          .timeout(const Duration(seconds: 30));

      _stopLoading();

      if (response != null && response.statusCode == 200) {
        var singleResponse = SingleResponse<EventLogsData>.fromJson(
          response.data,
          (json) => EventLogsData.fromJson(json),
        );
        if (singleResponse.success ?? false) {
          requestLogsList.value = singleResponse.data?.logsData ?? [];
        } else {
          CustomWidgets.errorSnackBar(
              content: singleResponse.message.toString());
        }
      }
    } catch (e) {
      log('hitGetRequestLogsApi: Error: $e');
      _stopLoading();
      CustomWidgets.errorSnackBar(content: "Failed to fetch logs");
    }
  }

  // Fetch schedule files

  // Fetch session positions
  Future<void> fetchSessionPositions(String eventId,
      {bool hideLoader = false}) async {
    if (!hideLoader) _startLoading();
    try {
      final response = await DioClient()
          .get("${ApiUrls.getSessionsOfSpecificEventV4}/$eventId")
          .timeout(const Duration(seconds: 30));

      if (!hideLoader) _stopLoading();

      if (response != null && response.statusCode == 200) {
        var singleResponse = ListResponse<RequestApprovedPositionData>.fromJson(
          response.data,
          (json) => RequestApprovedPositionData.fromJson(json),
        );
        if (singleResponse.success ?? false) {
          sessionPositions.clear(); // Clear to prevent memory buildup
          for (var session in singleResponse.data ?? []) {
            addPositionsToSession(
              sessionId: session.sId!,
              positions: session.positions ?? [],
            );
          }
          eventTimezone.value =
              singleResponse.data?.first.eventTimezone ?? "UTC";
          // Update filtered positions and controllers for each session
          sessionPositions.forEach((sessionId, positions) {
            updateFilteredPositions(sessionId);
            initializeControllers(
                sessionId, filteredSessionPositions[sessionId]!);
          });
          await recalculate();
        } else {
          CustomWidgets.errorSnackBar(
              content: singleResponse.message.toString());
        }
      }
    } catch (e) {
      log('fetchSessionPositions: Error: $e');
      if (!hideLoader) _stopLoading();
      CustomWidgets.errorSnackBar(content: "Failed to fetch session positions");
    }
  }

  // Add positions to session
  void addPositionsToSession(
      {required String sessionId, List<PositionsDetails>? positions}) {
    if (positions != null && positions.isNotEmpty) {
      if (!sessionPositions.containsKey(sessionId)) {
        sessionPositions[sessionId] = [];
      }
      List<PositionsDetails> existingPositions = sessionPositions[sessionId]!;
      for (var position in positions) {
        if (!existingPositions
            .any((existingPosition) => existingPosition.sId == position.sId)) {
          existingPositions.add(position);
        }
      }
    }
  }

  // Update applied rate
  void updateAppliedRate(
      int positionIndex, double effectiveAppliedRate, String sessionId) {
    var sessionData = sessionPositions[sessionId];
    if (sessionData != null && positionIndex < sessionData.length) {
      var position = sessionData[positionIndex];
      position.estimateAppliedRate = effectiveAppliedRate; // Remove .toInt()

      if (filteredSessionPositions.containsKey(sessionId)) {
        var filteredList = filteredSessionPositions[sessionId];
        var filteredPosition = filteredList?.firstWhere(
            (p) => p.positionId == position.positionId,
            orElse: () => position);
        if (filteredPosition != null) {
          filteredPosition.estimateAppliedRate =
              effectiveAppliedRate; // Remove .toInt()
        }
      }

      updateFilteredPositions(sessionId);
      initializeControllers(sessionId, filteredSessionPositions[sessionId]!);
      recalculate();
      update();
    }
  }

  // Initialize controllers
  void initializeControllers(
      String sessionId, List<PositionsDetails> positions) {
    appliedRateControllers[sessionId] = positions.map((position) {
      return TextEditingController(
        text: position.estimateAppliedRate != 0 &&
                position.estimateAppliedRate != null
            ? position.estimateAppliedRate?.toString()
            : position.defaultRate?.toString(),
      );
    }).toList();
    expandedList[sessionId] = List.filled(positions.length, false);
  }

  // Update filtered positions
  void updateFilteredPositions(String sessionId) {
    List<PositionsDetails> positions = sessionPositions[sessionId] ?? [];
    filteredSessionPositions[sessionId] = positions
      ..sort((a, b) {
        int dateComparison = (a.startDate ?? '').compareTo(b.startDate ?? '');
        if (dateComparison != 0) return dateComparison;

        int nameComp = (a.positionName ?? '').compareTo(b.positionName ?? '');
        if (nameComp != 0) return nameComp;

        return (a.positionOrder ?? 0).compareTo(b.positionOrder ?? 0);
      });
  }

  Future<void> createEstimate({
    required String eventId,
    required String estimateName,
    required List<String> sessionIds,
    required bool isMasterConfig,
    String? poNumber,
  }) async {
    CustomWidgets.showLoader();

    final response = await DioClient().put(
      "${ApiUrls.addConfiguredEstimate}?eventId=$eventId",
      {
        "estimateName": estimateName,
        "sessionIds": sessionIds,
        if (isMasterConfig) "isMasterConfig": isMasterConfig,
      },
    );

    CustomWidgets.hideLoader();

    if (!(response?.data['success'] ?? false)) {
      throw Exception(response?.data['message'] ?? "Failed to create estimate");
    }

    // Add PO numbers to corresponding estimate
    final configurations = response?.data['data']?['configurations'];
    if (configurations is List) {
      for (final config in configurations) {
        final name = config['estimateName']?.toString();
        final configId = config['_id']?.toString();

        if (name != null && configId != null) {
          // For master config, match with "Event Estimate"
          // For others, match with passed `estimateName`
          final shouldAssignPO =
              isMasterConfig ? name == "Event Estimate" : name == estimateName;

          if (shouldAssignPO && poNumber != null && poNumber.isNotEmpty) {
            await editEstimatePONumber(
              configurationId: configId,
              poNumber: poNumber,
              invoicePONumber: poNumber,
            );
          }
        }
      }
    }
  }

  Future<bool> editEstimatePONumber({
    required String configurationId,
    required String poNumber,
    required String invoicePONumber,
  }) async {
    // CustomWidgets.showLoader();
    try {
      final response = await DioClient().patch(
        "${ApiUrls.editEstimatePONumber}?configurationId=$configurationId",
        {
          "PONumber": poNumber,
          "invoicePONumber": invoicePONumber,
        },
      );
      // CustomWidgets.hideLoader();
      if (response != null && response.data['success'] == true) {
        // CustomWidgets.hideLoader();

        // CustomWidgets.successSnackBar(
        //     content:
        //         response.data['message'] ?? "PO Number updated successfully");
        return true;
      } else {
        CustomWidgets.errorSnackBar(
            content: response?.data['message'] ?? "Failed to update PO Number");
        return false;
      }
    } catch (e) {
      CustomWidgets.hideLoader();
      //CustomWidgets.errorSnackBar(content: "Something went wrong");
      return false;
    }
  }

  // Recalculate estimates
  Future<void> recalculate() async {
    result.value = null;
    await calculateInBackground();
  }

  // Background calculation
  bool _isCalculating = false;
  Future<void> calculateInBackground() async {
    if (_isCalculating) return;
    _isCalculating = true;

    try {
      _startLoading();
      final primitiveMap = sessionPositions
          .map((k, v) => MapEntry(k, v.map((p) => p.toJson()).toList()));
      final params = CalculationParams(
        sessionsList: newRequestDetailModel.value.sessionData
                ?.map((s) => SessionInfoModel.fromJson(s.toJson()))
                .toList() ??
            [],
        sessionPositions: primitiveMap,
        estimate: newRequestDetailModel.value.eventData?.toJson(),
        vatPercentage:
            newRequestDetailModel.value.eventData?.tax?.taxValue?.toDouble() ??
                0,
      );

      final jsonResult = await compute(performHeavyCalculation, params);
      result.value = CalculationResult.fromJson(jsonResult.toJson());
    } catch (e) {
      log('calculateInBackground: Error: $e');
      CustomWidgets.errorSnackBar(content: "Calculation failed");
    } finally {
      _isCalculating = false;
      _stopLoading();
    }
  }

  // Dispose controllers
  void disposeControllers(String sessionId) {
    appliedRateControllers[sessionId]
        ?.forEach((controller) => controller.dispose());
    appliedRateControllers.remove(sessionId);
    expandedList.remove(sessionId);
  }

  @override
  void onClose() {
    // Dispose all controllers to prevent memory leaks
    appliedRateControllers
        .forEach((_, controllers) => controllers.forEach((c) => c.dispose()));
    appliedRateControllers.clear();
    sessionPositions.clear();
    filteredSessionPositions.clear();
    requestLogsList.clear();

    super.onClose();
  }
}
