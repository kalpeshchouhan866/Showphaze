import 'dart:async';
import 'dart:developer';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/admin_user.dart';
import 'package:showphaze/network/model/admin_model/non_taxable_charge_model.dart';
import 'package:showphaze/utils/calculationInbackgroundTask.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/configured_estimate_model.dart';
import 'package:showphaze/network/model/event_estimate_model.dart';
import 'package:showphaze/network/model/event_logs_model.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/network/model/session_info_model.dart';
import 'package:showphaze/network/model/session_positions_model.dart';
import 'package:showphaze/network/model/submitted_estimate_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

import '../../../../../services/js_calculator_service.dart';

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

class Estimatecontroller extends GetxController
    with GetTickerProviderStateMixin {
  var newRequestDetailModel = NewRequestDetailModel().obs;
  var submittedConfiguredEstimateModel = ConfiguredEstimate().obs;
  var sessionInfo = SessionInfoModel().obs;
  var isHourlyRate = false.obs;
  var isSOWPOPerCAState = false.obs;
  var showHourlyRateForClient = false.obs;
  var showHourlyRateForContractor = false.obs;
  var showHalfDayForClient = false.obs;
  var showHalfDayForContractor = false.obs;

// state variables and observables
  var isLoading = false.obs;
  var showOTDTSeparately = false.obs;
  var vatAmount = 0.0.obs;
  var isTBDEnable = false.obs;
  var isPickTimeEnable = true.obs;

  var halfDayPriceIncrementAmount = 3.0.obs;
  var isHalfDayForClient = false.obs;
  var isHalfDayForContractor = false.obs;

  RxInt page = 1.obs;
  RxInt limit = 10.obs;
  RxInt totalPages = 0.obs;
  var isHalfDayPriceIncrement = false.obs;

  var selectedConfigIndex = 0.obs;
  Configuration? get currentConfig {
    final configs = submittedConfiguredEstimateModel.value.configurations;
    final index = selectedConfigIndex.value;

    if (configs != null &&
        configs.isNotEmpty &&
        index >= 0 &&
        index < configs.length) {
      return configs[index];
    }
    return null;
  }

  late TabController configuredEstimateTabController;
  // var submittedConfiguredEstimateModel = ConfiguredEstimate().obs;

  void updateTabIndex(int index) {
    selectedConfigIndex.value = index;
    // Add any additional logic needed when changing tabs
  }

  void updateConfiguration({
    required String eventId,
    required Configuration config,
    required String newName,
    required List<String> newSessionIds,
    required bool isFromEditConfig,
  }) {
    config.estimateName = newName;
    config.sessionId = newSessionIds;
    if (isFromEditConfig) {
      editConfigEstimate(
          estimateName: newName,
          sessionIds: newSessionIds,
          eventId: eventId,
          configurationId: config.id ?? "");
    }
    update();
  }

  void deleteConfiguration(
      {required Configuration config, required String eventId}) {
    deleteConfigEstimate(
        eventId: eventId, configurationId: config.id ?? "", config: config);
    update();
  }

  void initializeTabController() {
    configuredEstimateTabController = TabController(
      length:
          submittedConfiguredEstimateModel.value.configurations?.length ?? 0,
      vsync: this,
      initialIndex: selectedConfigIndex.value,
    );
  }

  void refreshTabController() {
    configuredEstimateTabController.dispose();
    configuredEstimateTabController = TabController(
      length:
          submittedConfiguredEstimateModel.value.configurations?.length ?? 0,
      vsync: this,
      initialIndex: selectedConfigIndex.value >
              (submittedConfiguredEstimateModel.value.configurations?.length ??
                      0) -
                  1
          ? 0
          : selectedConfigIndex.value,
    );
    update(); // Notify UI to rebuild
  }

  /// Coordinators
  var getAllAdminCoordinatorsList = <UserData>[].obs;
  var getAllAdminCoordinatorsSearchList = <UserData>[].obs;
  var getAllSubmittedEstimate = <EstimateData>[].obs;
  var getAllAdminCoordinatorsListSearchEnable = false.obs;
  var getAllCoordinatorsModel = UserData().obs;
  var selectedCoordinator = UserData().obs;
  var eventIds = "".obs;
  var sessionId = "".obs;
  var estimate = EventData().obs;
  RxBool isEventEditedAfterEstimate = false.obs;
  var eventTimeZone = "America/Denver".obs;

  var estimateValue = 0.0.obs;
  Map previousValues = {};
  Map updatedValues = {};
  var updatedPositionAppliedRates = <Map<String, dynamic>>[].obs;

  var contactInfo = ContactInformationData();
  // RxList<SessionData>? session = RxList<SessionData>([]);
  var sessionsList = <SessionPositionsNewModel>[].obs;
  // var specificPosition = <PositionData>[].obs;
  // var newRequestPositionDetailsList = <PositionsDetails>[].obs;
  var sessionPositions = <String, List<PositionsDetails>>{}.obs;

  var positionCountList = [].obs;
  var estimateSession = <SessionEstimate>[].obs;
  var actionRequiredEventLogsList = <EventLogsModel>[].obs;
  var isSameAddressAsEvent = true.obs;
  var lat = "0.0".obs;
  var long = "0.0".obs;

  // Session Text Controllers
  final sessionNameController = TextEditingController();
  final sessionStartDateController = TextEditingController();
  final sessionEndDateController = TextEditingController();
  final sessionPointOfContact = TextEditingController();
  final poNumberController = TextEditingController();
  final estimatepoNumberController = TextEditingController();
  final sessionContactPhoneController = TextEditingController();
  final sessionCheckInLocation = TextEditingController();

  final address1Controller = TextEditingController();
  final address2Controller = TextEditingController();
  final cityController = TextEditingController();
  final stateController = TextEditingController();
  final zipCodeController = TextEditingController();

  final address1EditController = TextEditingController();
  final address2EditController = TextEditingController();
  final cityEditController = TextEditingController();
  final stateEditController = TextEditingController();
  final zipCodeEditController = TextEditingController();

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

  //Terms Text Controllers
  final halfdayHoursController = TextEditingController().obs;
  final fulldayHoursController = TextEditingController().obs;
  final overTimeHoursController = TextEditingController().obs;
  final taxNameController = TextEditingController(text: "Tax").obs;
  final taxController = TextEditingController(text: "0").obs;
// List<TextEditingController> appliedRateControllers = [];

//Pagination for Positions

  final scrollController = ScrollController();
  RxInt pageSize = 10.obs; // Number of items to load per page
  RxInt currentPage = 1.obs; // Keep track of the current page

  double totalEstimate = 0.0;
  double totalExc = 0.0;

  // double grandTotal = 0.0;
  double tax = 0.0;
  double contratctorTotal = 0;
  // double estimatedProfit = 0;

  double totalWithoutTax = 0;

  hitGetActiveCoordinatorsApi({String? search}) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      // CustomWidgets.showLoader();
    });

    String url = ApiUrls.getActiveCoordinators;
    url = search != null && search.isNotEmpty ? "$url?search=$search" : url;

    await DioClient().get(url).then((value) {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = ListResponse<UserData>.fromJson(
          value.data,
          (json) => UserData.fromJson(json),
        );
        if (response.success ?? false) {
          getAllAdminCoordinatorsList.clear();
          getAllAdminCoordinatorsList.addAll(response.data ?? []);
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  Future<void> updatePositionTermsForHalfDay({
    required String eventId,
    required List<SessionPositionsNewModel> sessionData,
    required Map<String, dynamic> termsData,
    required String eventTimeZone,
  }) async {
    List<Map<String, dynamic>> positionTermsPayload = [];

    // Iterate through all sessions and positions
    sessionData.forEach((session) {
      final positions = sessionPositions[session.sId] ?? [];

      for (var position in positions) {
        // Calculate hours for this position
        double hours;
        if (position.timeIn == "TBD" || position.timeOut == "TBD") {
          hours = position.numberOfHours?.toDouble() ?? 0.0;
        } else {
          hours = _calculateWorkingHours(
              position.timeIn!, position.timeOut!, eventTimeZone);
        }

        // Build position terms payload
        positionTermsPayload.add({
          "id": position.sId,
          "timeIn": position.timeIn,
          "timeOut": position.timeOut,
          "numberOfHours": position.numberOfHours,
          "positionTerms": {
            if (position.positionTerms?.sId != null)
              "_id": position.positionTerms?.sId,
            "eventId": eventId,
            "positionId": position.sId,
            "contractorHourlyRate": termsData["contractorHourlyRate"] ?? false,
            "clientHourlyRate": termsData["clientHourlyRate"] ?? false,
            "clientHalfDayInc": termsData["clientHalfDayInc"] ?? false,
            "contractorHalfDayInc": termsData["contractorHalfDayInc"] ?? false,
            "termsForContractor":
                position.positionTerms?.termsForContractor ?? false,
            "termsForClient": position.positionTerms?.termsForClient ?? false,
            "positionTermsUpdatedBy": {
              "userId": position.positionTerms?.positionTermsUpdatedBy?.userId,
              "name": position.positionTerms?.positionTermsUpdatedBy?.name,
              "userRole":
                  position.positionTerms?.positionTermsUpdatedBy?.userRole
            },
            "positionTermsUpdatedOn":
                position.positionTerms?.positionTermsUpdatedOn,
            "__v": position.positionTerms?.iV,
            "halfDayHours": termsData["halfDayHours"] ?? 5,
            "fullDayHours": termsData["fullDayHours"] ?? 10,
            "overTimeHours": termsData["overTimeHours"] ?? 4,
          },
          "updatedContractorRate":
              position.updatedContractorRate ?? position.contractorRate,
          "positionData": {
            "contractorRate":
                position.positionData?.contractorRate ?? position.contractorRate
          },
          "session": {"_id": session.sId}
        });
      }
    });

    if (positionTermsPayload.isNotEmpty) {
      final payload = {"positionIds": positionTermsPayload};

      await updatePositionTerms(
        eventId: eventId,
        termsMap: payload,
        updateLocalDataOnly: false,
        isLoading: false,
      );
    }
  }

  Future<void> updatePositionTerms({
    required String eventId,
    required Map<String, dynamic> termsMap,
    bool updateLocalDataOnly = false,
    PositionsDetails? updatedPosition,
    bool isLoading = true,
  }) async {
    if (isLoading) {
      CustomWidgets.showLoader();
    }
    try {
      final response = await DioClient().put(
        "${ApiUrls.updatePositionTerms}?eventId=$eventId",
        termsMap,
      );
      if (isLoading) {
        CustomWidgets.hideLoader();
      }
      if (response != null && response.data['success'] == true) {
        if (isLoading) {
          CustomWidgets.successSnackBar(
              content:
                  response.data['message'] ?? "Terms updated successfully");
        }

        if (updateLocalDataOnly) {
          _updateLocalPositionTerms(response.data);
        } else {
          // Fetch fresh data from API
          await hitGetSessionsApi(eventIds: eventId, hideLoader: false);
          await hitGetActionRequiredDetailApi(eventId, hideLoader: true);
        }
      } else {
        CustomWidgets.errorSnackBar(
            content: response?.data['message'] ?? "Failed to update terms");
      }
    } catch (e) {
      if (isLoading) {
        CustomWidgets.hideLoader();
      }
      CustomWidgets.errorSnackBar(content: "Something went wrong: $e");
    }
  }

  void _updateLocalPositionTerms(Map<String, dynamic> response) {
    try {
      final updatedPositionData =
          response['updatedPositionData'] as List<dynamic>? ?? [];

      for (final positionData in updatedPositionData) {
        final positionMap = positionData as Map<String, dynamic>;
        final positionId = positionMap['_id'] as String?;
        final positionTermsId =
            positionMap['positionTermsId'] as Map<String, dynamic>?;

        if (positionId == null || positionTermsId == null) continue;

        // Find the session containing this position
        String? sessionId;
        for (final entry in sessionPositions.entries) {
          final positions = entry.value;
          final positionIndex =
              positions.indexWhere((p) => p.sId == positionId);

          if (positionIndex != -1) {
            sessionId = entry.key;

            // Update the position terms in the session
            final position = positions[positionIndex];
            position.positionTerms = PositionTerms.fromJson(positionTermsId);

            // Refresh data
            sessionPositions.refresh();
            break;
          }
        }

        log('Position terms updated locally for position ID: $positionId in session: $sessionId');
      }
    } catch (e) {
      log('Error updating position terms locally: $e');
    }
  }

  Future<void> updateCaliforniaContractorRates({
    required String eventId,
    required List<SessionPositionsNewModel> sessionData,
    required bool isSOWPOEnabled,
  }) async {
    try {
      List<Map<String, dynamic>> fieldsToUpdate = [];

      for (var session in sessionData) {
        final sessionId = session.sId;
        final positions = sessionPositions[sessionId] ?? [];

        for (var position in positions) {
          if (position.sId != null) {
            if (!isSOWPOEnabled) {
              // Toggle OFF: set CA rate to null
              fieldsToUpdate.add({
                "id": position.sId,
                "sessionId": sessionId,
                "californiaContractorRate": null
              });
            } else {
              // Toggle ON: calculate CA rate
              final effectiveAppliedContractorRate =
                  position.updatedContractorRate ?? position.contractorRate;

              if (effectiveAppliedContractorRate != null) {
                final terms = estimate.value.terms;
                final positionTerms = position.positionTerms;

                // Calculate time difference
                double timeDiff = 0;
                if (position.timeIn != null &&
                    position.timeOut != null &&
                    position.timeIn != "TBD" &&
                    position.timeOut != "TBD") {
                  timeDiff = _calculateWorkingHours(
                    position.timeIn!,
                    position.timeOut!,
                    estimate.value.eventTimeZone ?? "UTC",
                  );
                } else if (position.numberOfHours != null) {
                  timeDiff = position.numberOfHours!.toDouble();
                }

                // Check the three conditions (OR logic)
                bool condition1ContractorHourlyRate =
                    positionTerms?.contractorHourlyRate ?? false;
                bool condition2ContractorHalfDay =
                    positionTerms?.contractorHalfDayInc ?? false;
                bool condition3TimeDiffLessThanOrEqual5 = timeDiff <= 5;
                bool isFullDay = position.isFullDay ?? false;

                double? calculatedCARate;

                // If ANY condition is true, CA rate = applied contractor rate
                // if (contractorHourlyRateOn ||
                //     contractorHalfDayOn ||
                //     timeDiffLessThanOrEqual5) {
                //   calculatedCARate =
                //       (effectiveAppliedContractorRate as num?)?.toDouble();
                // } else {
                //   // Apply formula: (rate * 10) / 11
                //   calculatedCARate = (effectiveAppliedContractorRate * 10) / 11;
                // }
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
                    calculatedCARate =
                        (effectiveAppliedContractorRate as num?)?.toDouble();
                  }
                } else {
                  // For > 5 hours case
                  if (condition1ContractorHourlyRate ||
                      condition2ContractorHalfDay ||
                      condition3TimeDiffLessThanOrEqual5) {
                    calculatedCARate =
                        (effectiveAppliedContractorRate as num?)?.toDouble();
                  } else {
                    calculatedCARate =
                        (effectiveAppliedContractorRate * 10) / 11;
                  }
                }

                fieldsToUpdate.add({
                  "id": position.sId,
                  "sessionId": sessionId,
                  "californiaContractorRate":
                      double.parse(calculatedCARate!.toStringAsFixed(2))
                });
              }
            }
          }
        }
      }

      if (fieldsToUpdate.isNotEmpty) {
        CustomWidgets.showLoader();
        await DioClient().put(
          "${ApiUrls.updateRateForMulPositions}?eventId=$eventId",
          {"fieldsToUpdate": fieldsToUpdate},
        );
        // Get.back();
        CustomWidgets.hideLoader();

        await hitGetSessionsApi(eventIds: eventId, hideLoader: false);
        // await calculateInBackground();
      }
    } catch (e) {
      CustomWidgets.hideLoader();

      log('Error updating California contractor rates: $e');
      CustomWidgets.errorSnackBar(content: "Failed to update CA rates");
    }
  }

  hitGetActionRequiredDetailApi(eventIds, {hideLoader = false}) async {
    // Clear previous datax
    newRequestDetailModel.value = NewRequestDetailModel();
    estimate.value = EventData();
    contactInfo = ContactInformationData();
    // session?.clear();
    if (!hideLoader) {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        isLoading.value = true;
        CustomWidgets.showLoader();
      });
    }

    UserModel userModel = Get.find<Storage>().restoreUserData();

    await DioClient()
        .get("${ApiUrls.getEventInformation}/${eventIds.toString()}")
        .then((value) {
      if (!hideLoader) {
        WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
          isLoading.value = false;
          CustomWidgets.hideLoader();
        });
      }
      if (value != null) {
        var response = SingleResponse<NewRequestDetailModel>.fromJson(
          value.data,
          (json) => NewRequestDetailModel.fromJson(json),
        );
        if (response.success ?? false) {
          newRequestDetailModel.value =
              response.data ?? NewRequestDetailModel();
          estimate.value = response.data!.eventData!;
          isEventEditedAfterEstimate.value =
              response.data!.eventData!.isEventEditedAfterEstimate!;
          contactInfo = response.data!.contactInformationData!;
          estimateSession.value = response.data!.eventData!.sessionsEstimate!;
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
        // hitGetSessionsApi(eventIds: estimate.sId);
      }
    });
  }

  Future<bool> editEstimatePONumber({
    required String configurationId,
    String? eventId,
    required String poNumber,
    required String invoicePONumber,
  }) async {
    CustomWidgets.showLoader();
    try {
      final response = await DioClient().patch(
        "${ApiUrls.editEstimatePONumber}?configurationId=$configurationId",
        {
          "PONumber": poNumber,
          "invoicePONumber": invoicePONumber,
        },
      );
      CustomWidgets.hideLoader();
      if (response != null && response.data['success'] == true) {
        CustomWidgets.hideLoader();
        await Future.delayed(Durations.long2);
        CustomWidgets.successSnackBar(
            content:
                response.data['message'] ?? "PO Number updated successfully");
        await hitGetSubmittedConfiguredEstimateApi(eventId, false);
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

  hitGetSubmittedConfiguredEstimateApi(eventIds,
      [bool initialState = false]) async {
    if (initialState) {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        isLoading.value = true;
        // CustomWidgets.showLoader();
      });
    } else {
      //  WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      isLoading.value = true;
      CustomWidgets.showLoader();
      // });
    }

    // UserModel userModel = Get.find<Storage>().restoreUserData();

    await DioClient()
        .get(
            "${ApiUrls.getSubmittedConfiguredEstimate}?eventId=${eventIds.toString()}")
        .then((value) {
      isLoading.value = false;
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = SingleResponse<ConfiguredEstimate>.fromJson(
          value.data,
          (json) => ConfiguredEstimate.fromJson(json),
        );
        if (response.success ?? false) {
          submittedConfiguredEstimateModel.value =
              response.data ?? ConfiguredEstimate();
          // print(
          //     "Submitted Configured Estimate: ${submittedConfiguredEstimateModel.value.configurations}");
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  ScrollController allCoordinatorScroll = ScrollController();
  RxBool isLoadingMore = false.obs;

  List<UserData> get coordinatorDropdownList {
    if (getAllAdminCoordinatorsSearchList.isNotEmpty) {
      return getAllAdminCoordinatorsSearchList;
    }
    return getAllAdminCoordinatorsList;
  }

  void clearCoordinatorSearchList() {
    getAllAdminCoordinatorsSearchList.clear();
    // Optionally, call update() if using GetX for state management
  }

  hitGetAllCoordinatorsApi({String search = ''}) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      isLoading.value = true;

      // CustomWidgets.showLoader();
    });

    String url = "";

    if (search.isEmpty) {
      url =
          '${ApiUrls.getAllCoordinators}?page=${page.value}&limit=${limit.value}';
    } else {
      url = "${ApiUrls.getAllCoordinators}?search=$search";
    }
    getAllAdminCoordinatorsSearchList.clear();
    await DioClient().get(url).then((value) {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = ListResponse<UserData>.fromJson(
          value.data,
          (json) => UserData.fromJson(json),
        );
        if (response.success ?? false) {
          response.meta?.totalPages != null
              ? totalPages.value = response.meta!.totalPages!
              : totalPages.value = 0;
          if (search.isEmpty) {
            if (page.value == 1) {
              getAllAdminCoordinatorsList.clear();
            }
            getAllAdminCoordinatorsList.addAll(response.data ?? []);
            eventIds.value = response.data?.first.createdBy ?? "";
          } else {
            if (page.value == 1) {
              getAllAdminCoordinatorsSearchList.clear();
            }
            getAllAdminCoordinatorsSearchList.addAll(response.data ?? []);
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  // Fetch session positions for an event
  Future<void> hitGetSessionsApi({
    required String eventIds,
    bool hideLoader = false,
  }) async {
    if (!hideLoader) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomWidgets.showLoader();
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
        calculateTotals();
      } else {
        CustomWidgets.errorSnackBar(content: "Failed to load sessions.");
      }
    } catch (e) {
      log('Error fetching sessions for event $eventIds: $e');
      CustomWidgets.errorSnackBar(content: "Error fetching sessions: $e");
    } finally {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomWidgets.hideLoader();
      });
      // if (!hideLoader) CustomWidgets.hideLoader();
    }
  }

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
                  appliedRate: clientRate?.toDouble() ?? 0.0,
                  travelDays: position.traveldayDetails,
                  isClient: true,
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
          bool isHourlyRateClient = position.positionTerms?.clientHourlyRate ??
              eventData.terms?.clientHourlyRate ??
              false;
          bool isHalfDayClient = (position.isHalfdayHours?.value ?? false)
              ? (position.positionTerms?.clientHalfDayInc ??
                  eventData.terms?.clientHalfDayInc ??
                  false)
              : false;

          Map<String, double> clientEstimates = JsCalculatorService.instance
              .calcFullAndOtEstimateJs(
                  halfDayHours: (isFullDayClient &&
                          !isHourlyRateClient &&
                          !isHalfDayClient)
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
                  appliedRate: clientRate?.toDouble() ?? 0.0,
                  travelDays: position.traveldayDetails,
                  isClient: true,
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

  final Rx<CalculationResult?> result = Rx<CalculationResult?>(null);
  late Rx<CalculationResult?> pdfresult = Rx<CalculationResult?>(null);
  // Future<void> calculateInBackground() async {
  //   try {
  //     final primitiveMap = sessionPositions.map((k, v) =>
  //         MapEntry(k, v.map((p) => p.toJsonForCalculation()).toList()));

  //     final params = CalculationParams(
  //       sessionsList: sessionsList
  //           .map((s) => SessionInfoModel.fromJson(s.toJsonForCalculation()))
  //           .toList(),
  //       sessionPositions: primitiveMap,
  //       estimate: estimate.value?.toJson() ?? {},
  //       vatPercentage: estimate.value?.tax?.taxValue?.toDouble() ?? 0,
  //     );

  //     // Serialize to JSON
  //     final jsonParams = CalculationParamsExtension(params).toJson();

  //     // compute using wrapper
  //     final jsonResult =
  //         await compute(performHeavyCalculationWrapper, jsonParams);

  //     if (jsonResult != null) {
  //       result.value = CalculationResult.fromJson(jsonResult);
  //     } else {
  //       throw Exception('Calculation returned null');
  //     }
  //   } catch (e, stack) {
  //     log('Error in calculateInBackground: $e');
  //     log('Stacktrace: $stack');
  //     CustomWidgets.errorSnackBar(content: 'Calculation failed: $e');
  //   }
  // }

  Future<void> calculatePdfTotalInBackground() async {
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   CustomWidgets.showLoader();
    // });
    try {
      final primitiveMap = sessionPositions
          .map((k, v) => MapEntry(k, v.map((p) => p.toJson()).toList()));
      final params = CalculationParams(
        sessionsList: sessionsList
            .map((s) => SessionInfoModel.fromJson(s.toJson()))
            .toList(),
        sessionPositions: primitiveMap,
        estimate: estimate.toJson(),
        vatPercentage: estimate.value.tax?.taxValue?.toDouble() ?? 0,
      );
      final jsonResult = await compute(performHeavyCalculation, params);
      result.value = CalculationResult.fromJson(jsonResult.toJson());
      // if (result.value != null) {
      //   CustomWidgets.hideLoader();
      //   CustomWidgets.hideLoader();
      // } else {
      //   CustomWidgets.hideLoader();
      // }
    } catch (e) {
      log('Error in calculateInBackground: $e');
      // CustomWidgets.hideLoader();

      CustomWidgets.errorSnackBar(content: 'Calculation failed: $e');
    } finally {
      // CustomWidgets.hideLoader();
    }
  }

  Color getTabColor(Configuration config) {
    if ((config.isEstimateApproved ?? false) &&
        (config.isEstimateSubmitted ?? false)) {
      return darkGreen;
    }
    if (config.isEstimateSubmitted ?? false) return yelloShade.withOpacity(0.8);
    return pinkColor;
  }

  // void createNewConfiguration(
  //     {required String name, required List<String> sessionIds}) {
  //   final newConfig = Configuration(
  //     id: UniqueKey().toString(),
  //     estimateName: name,
  //     sessionId: sessionIds,
  //     isEstimateSubmitted: false,
  //     isEstimateApproved: false,
  //   );

  //   submittedConfiguredEstimateModel.value.configurations?.add(newConfig);
  //   refreshTabController();
  //   updateTabIndex(
  //       submittedConfiguredEstimateModel.value.configurations!.length -
  //           1); // Switch to the new tab
  //   update();
  // }

  Future<void> createEstimate({
    required String eventId,
    required String estimateName,
    required List<String> sessionIds,
  }) async {
    CustomWidgets.showLoader();
    await DioClient().put(
      "${ApiUrls.addConfiguredEstimate}?eventId=$eventId",
      {
        "estimateName": estimateName,
        "sessionIds": sessionIds,
      },
    ).then((value) async {
      CustomWidgets.hideLoader();
      if (!(value?.data['success'] ?? false)) {
        throw Exception(value?.data['message'] ?? "Failed to create estimate");
      } else {
        CustomWidgets.successSnackBar(content: value?.data['message']);
        Future.delayed(const Duration(milliseconds: 700), () {});

        // Refresh the configured estimates list after creating a new estimate

        Get.back();

        // WidgetsBinding.instance.addPostFrameCallback((_) async {
        await hitGetSubmittedConfiguredEstimateApi(eventId);
        refreshTabController();
        // });

        update();
      }
    });
  }

  Future<void> editConfigEstimate({
    required String eventId,
    required String configurationId,
    required String estimateName,
    required List<String> sessionIds,
  }) async {
    CustomWidgets.hideLoader();
    await DioClient().put(
      "${ApiUrls.editConfiguredEstimate}?eventId=$eventId&configurationId=$configurationId",
      {
        "estimateName": estimateName,
        "sessionIds": sessionIds,
      },
    ).then((value) async {
      // Get.back();
      CustomWidgets.hideLoader();
      if (!(value?.data['success'] ?? false)) {
        throw Exception(value?.data['message'] ?? "Failed to create estimate");
      } else {
        // Refresh the configured estimates list after creating a new estimate
        CustomWidgets.successSnackBar(content: value?.data['message']);
        Future.delayed(const Duration(milliseconds: 700), () {});

        // WidgetsBinding.instance.addPostFrameCallback((_) async {
        Get.back();
        await hitGetSubmittedConfiguredEstimateApi(eventId);
        refreshTabController();
        // });

        update();
      }
    });
  }

  Future<void> deleteConfigEstimate({
    required String eventId,
    required String configurationId,
    required Configuration config,
  }) async {
    CustomWidgets.showLoader();
    await DioClient().put(
      "${ApiUrls.deleteConfiguredEstimate}?eventId=$eventId&configurationId=$configurationId",
      {},
    ).then((value) async {
      CustomWidgets.hideLoader();
      // Get.back(); // close dialog
      if (!(value?.data['success'] ?? false)) {
        throw Exception(value?.data['message'] ?? "Failed to create estimate");
      } else {
        CustomWidgets.successSnackBar(content: value?.data['message']);

        Future.delayed(const Duration(milliseconds: 700), () {});

        // Refresh the configured estimates list after creating a new estimate
        submittedConfiguredEstimateModel.value.configurations?.remove(config);
        refreshTabController();
        updateConfiguration(
            eventId: estimate.value.sId ?? "",
            config: config,
            newName: config.estimateName ?? "",
            newSessionIds: config.sessionId ?? [],
            isFromEditConfig: false);
        submittedConfiguredEstimateModel.refresh();
        update();
        Get.back();

        // WidgetsBinding.instance.addPostFrameCallback((_) async {
        await hitGetSubmittedConfiguredEstimateApi(eventId);
        // });

        update();
      }
    });
  }

  Future<void> updateConfiguredEstimateSubmission(
      {required String eventId,
      required String configurationId,
      required Configuration config,
      Map<String, dynamic>? payload}) async {
    try {
      // CustomWidgets.showLoader();
      await DioClient()
          .put(
        "${ApiUrls.updateConfiguredEstimateSubmission}?eventId=$eventId&configurationId=$configurationId",
        payload,
      )
          .then((value) async {
        // Get.back();
        if (!(value?.data['success'] ?? false)) {
          throw Exception(
              value?.data['message'] ?? "Failed to create estimate");
        } else {
          UserModel userModel = Get.find<Storage>().restoreUserData();

          CustomWidgets.successSnackBar(content: value?.data['message']);

          Future.delayed(const Duration(milliseconds: 700), () {});

          // Extract updated data from the response
          final responseData = value?.data['data'];
          final configurationData = responseData['configuration'];
          final configNew = Configuration.fromJson(configurationData);
          final String newName = configurationData['estimateName'];
          final List<String> newSessionIds =
              List<String>.from(configurationData['sessionId']);
          final String eventIdFromResponse = responseData['eventId'];

          // Update configuration using response data
          updateConfiguration(
            eventId: eventIdFromResponse,
            config: configNew,
            newName: newName,
            newSessionIds: newSessionIds,
            isFromEditConfig: false,
          );

          // Refresh the UI and models
          await hitGetSubmittedConfiguredEstimateApi(estimate.value.sId);
          // refreshTabController();
          submittedConfiguredEstimateModel.refresh();

          await DioClient().put("${ApiUrls.addLog}/${estimate.value.sId}", {
            "actionById": userModel.id,
            "description": "Estimate generated for ${config.estimateName}",
          });
          update();
          // Get.back();
        }
      });
    } catch (e) {
      log('Error in updateConfiguredEstimateSubmission: $e');
      CustomWidgets.errorSnackBar(content: 'Update failed: $e');
    }
  }

  // void addPositionsToSession({
  //   required String sessionId,
  //   List<PositionsDetails>? positions,
  // }) {
  //   // print('Adding positions for session: $sessionId, Positions: $positions');

  //   if (positions != null && positions.isNotEmpty) {
  //     // If this sessionId does not exist in the map, initialize it
  //     if (!sessionPositions.containsKey(sessionId)) {
  //       sessionPositions[sessionId] = [];
  //     }

  //     // Get the existing positions for the session
  //     List<PositionsDetails> existingPositions = sessionPositions[sessionId]!;

  //     // Get all sessions for the same date
  //     String? sessionDate = sessionsList
  //         .firstWhere((session) => session.sId == sessionId)
  //         .sessionStart;
  //     List<String?> sameDateSessions = sessionsList
  //         .where((session) => session.sessionStart == sessionDate)
  //         .map((session) => session.sId)
  //         .toList();

  //     // Determine the first session ID for the given date
  //     String? firstSessionId =
  //         sameDateSessions.isNotEmpty ? sameDateSessions.first : null;

  //     // Add new positions to the existing list based on the session ID check
  //     for (var position in positions) {
  //       // if (position.isAutoAddedCrew ?? false) {
  //       //   // Only add Crew Lead to the first session
  //       //   if (firstSessionId == sessionId) {
  //       //     if (!existingPositions.any(
  //       //         (existingPosition) => existingPosition.sId == position.sId)) {
  //       //       existingPositions.add(position);
  //       //     }
  //       //   }
  //       // } else {
  //       // Add non-auto-added positions unconditionally
  //       if (!existingPositions
  //           .any((existingPosition) => existingPosition.sId == position.sId)) {
  //         existingPositions.add(position);
  //       }
  //       // }
  //     }

  //     // print(
  //     //     'Current positions for session $sessionId: ${sessionPositions[sessionId]}');
  //   }
  // }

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

  List<PositionsDetails> getPositionsForSession(
      String sessionId, int pageNumber, int pageSize) {
    if (!sessionPositions.containsKey(sessionId)) return [];

    List<PositionsDetails> positions = sessionPositions[sessionId] ?? [];

    int startIndex = (pageNumber - 1) * pageSize;
    int endIndex = startIndex + pageSize;

    // Ensure the indices are within the bounds of the list
    if (startIndex >= positions.length) return [];
    endIndex = endIndex > positions.length ? positions.length : endIndex;

    return positions.sublist(startIndex, endIndex);
  }

  // Global loader counter to track active API calls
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

  Future<void> hitGetSessionPositions(String sessionId,
      {hideLoader = false}) async {
    if (!hideLoader) _startLoading();
    await DioClient()
        .get(
      "${ApiUrls.getSessionPositionsV3}/$sessionId",
    )
        .then((value) async {
      if (!hideLoader) _stopLoading();
      // sessionPositions.clear();
      if (value != null && value.statusCode == 200) {
        var response = SingleResponse<RequestPositionData>.fromJson(
          value.data,
          (json) => RequestPositionData.fromJson(json),
        );
        if (response.success ?? false) {
          // print(
          //     "Positions received for session $sessionId: ${response.data?.positions}");
          addPositionsToSession(
              sessionId: sessionId, positions: response.data?.positions!);

          // Get.back();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      } else {
        //CustomWidgets.errorSnackBar(content: "Something went wrong");
      }
    }).catchError((e) {
      if (!hideLoader) _stopLoading();
    });
  }

  //specific session positions data gets
  //   hitGetSpecificEventApi2({hideLoader = false, sessionList}) async {
  //   if (!hideLoader) {
  //     CustomWidgets.showLoader();
  //   }
  //   UserModel userModel = Get.find<Storage>().restoreUserData();
  //   await DioClient()
  //       .get(
  //           "${ApiUrls.getSpecificSessionPositions}/${sessionList }")
  //       .then((value) {
  //     if (!hideLoader) {
  //       Get.back();
  //     }
  //     if (value != null) {
  //       var response = SingleResponse<SpecificPosition>.fromJson(
  //         value.data,
  //         (json) => SpecificPosition.fromJson(json),
  //       );
  //       if (response.success ?? false) {
  //         specificPosition.value = response.data?.positionData ?? [];
  //       } else {
  //         CustomWidgets.errorSnackBar(content: response.message.toString());
  //       }
  //     }
  //   });
  // }
  DateTime selectedDateEditSession = DateTime.now();
  // DateTime selectedDateEditSessionEnd = DateTime.now();
  Future<void> selectDateEditSession(
      BuildContext context, bool fromDate, startDate, endDates) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: parseDateTime(startDate.toString()),
        firstDate: parseDateTime(estimate.value.eventStart.toString()),
        lastDate: parseDateTime(estimate.value.eventEnd.toString()));
    if (picked != null && picked != selectedDateEditSession) {
      selectedDateEditSession = picked;
      if (fromDate) {
        sessionStartDateEditController.text =
            CustomWidgets.formattedStringDateYy(
                selectedDateEditSession.toIso8601String());
      } else {
        sessionEndDateEditController.text = CustomWidgets.formattedStringDateYy(
            selectedDateEditSession.toIso8601String());
      }
    }
  }

  DateTime selectedDateSession = DateTime.now();
  DateTime selectedDateSessionEnd = DateTime.now();
  Future<void> selectDateSession(
      BuildContext context, bool fromDate, startDate, endDates) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: parseDateTime(startDate.toString()),
        firstDate: parseDateTime(startDate.toString()),
        lastDate: parseDateTime(endDates.toString()));
    if (picked != null) {
      if (fromDate) {
        selectedDateSession = picked;
        sessionStartDateController.text = CustomWidgets.formattedStringDateYy(
            selectedDateSession.toIso8601String());
      } else {
        selectedDateSessionEnd = picked;
        sessionEndDateController.text = CustomWidgets.formattedStringDateYy(
            selectedDateSessionEnd.toIso8601String());
      }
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

  hitAddEstimateApi({required bool isMasterConfig, String? PONumber}) async {
    try {
      // CustomWidgets.showLoader();
      // Create the estimate array
      List<Map<String, dynamic>> estimateData = [];
      // Initialize sessionEstimate if it is null
      previousValues['sessionEstimate'] =
          previousValues['sessionEstimate'] ?? {};
      updatedValues['sessionEstimate'] = updatedValues['sessionEstimate'] ?? {};
      previousValues['tax'] = previousValues['tax'] ?? {};
      updatedValues['tax'] = updatedValues['tax'] ?? {};
      previousValues['terms'] = previousValues['terms'] ?? {};
      updatedValues['terms'] = updatedValues['terms'] ?? {};

      previousValues['session'] = previousValues['session'] ?? {};
      updatedValues['session'] = updatedValues['session'] ?? {};

      for (var session in sessionsList) {
        final sessionId = session.sId;

        String sessionKey = "${session.sessionName}($sessionId)";

        previousValues['sessionEstimate'][sessionKey] =
            result.value?.positionEachSessionTotals?[sessionId]?['regular'];
      }

      for (var session in sessionsList) {
        final sessionId = session.sId;

        String sessionKey = "${session.sessionName}($sessionId)";

        estimateData.add({
          "sessionId": session.sId,
          "estimateSession": result.value?.positionEachSessionTotals?[sessionId]
              ?['regular'] //sessionTotalEstimate.toDouble(),
        });

        if (previousValues['sessionEstimate'][sessionKey] !=
            result.value?.positionEachSessionTotals?[sessionId]?['regular']) {
          updatedValues['sessionEstimate'][sessionKey] =
              result.value?.positionEachSessionTotals?[sessionId]?['regular'];
        }
      }

      var map = {
        "terms": {
          "halfDayHours": halfdayHoursController.value.text,
          "fullDayHours": fulldayHoursController.value.text,
          "overTimeHours": overTimeHoursController.value.text,
          "contractorHourlyRate":
              isHourlyRate.value && showHourlyRateForContractor.value,
          "clientHourlyRate":
              isHourlyRate.value && showHourlyRateForClient.value,
          "contractorHalfDayInc":
              isHalfDayPriceIncrement.value && showHalfDayForContractor.value,
          "clientHalfDayInc":
              isHalfDayPriceIncrement.value && showHalfDayForClient.value,
          "californiaContractorPO_SOW": isSOWPOPerCAState.value,
        },
        "tax": {
          "taxName": taxNameController.value.text,
          "taxValue":
              int.tryParse(taxController.value.text.replaceAll("%", '').trim())
        },
        "estimate": estimateData,
        "eventTimeCalMetaData": {
          "event_OT_DT": result.value?.totalOTDT,
          "event_estimateIncOT_DT": result.value?.totalIncOTDT,
          "event_estimateExcOT_DT": "${result.value?.totalExcOTDT}"
        },
        "estimatedProfit": result.value?.estimatedProfit,
        "grandTotalEstimate": result.value?.grandTotal,
        "isEstimateGenerated": true,
        "isEventEditedAfterEstimate": false,
        "PONumber": "$PONumber",
        if (isMasterConfig) "isMasterConfig": isMasterConfig,
        "isNewEstimateRequest": false
      };
      // log("Sending Estimate Data: $map");

      await DioClient()
          .patch("${ApiUrls.addEventEstimate}/${estimate.value.sId}", map)
          .then((value) async {
        CustomWidgets.hideLoader();
        if (value != null) {
          var response = SingleResponse<EventEstimateModel>.fromJson(
            value.data,
            (json) => EventEstimateModel.fromJson(json),
          );
          if (response.success ?? false) {
            // Prepare previous and updated values
            if (estimate.value.estimatedProfit !=
                result.value?.estimatedProfit) {
              previousValues['profit'] = estimate.value.estimatedProfit;
              updatedValues['profit'] = result.value?.estimatedProfit;
            } else {
              previousValues['profit'] = estimate.value.estimatedProfit;
              updatedValues['profit'] = result.value?.estimatedProfit;
            }

            if (estimate.value.estimateGrandTotal != null) {
              if (estimate.value.estimateGrandTotal !=
                  result.value?.grandTotal) {
                previousValues['grandTotalEstimate'] =
                    estimate.value.estimateGrandTotal;
                updatedValues['grandTotalEstimate'] = result.value?.grandTotal;
              }
            }
            // Check and add only changed values for halfDayHours, fullDayHours, and overTimeHours
            if (estimate.value.terms?.halfDayHours !=
                int.tryParse(halfdayHoursController.value.text)) {
              previousValues['terms']!['halfDayHours'] =
                  estimate.value.terms?.halfDayHours.toString();
              updatedValues['terms']!['halfDayHours'] =
                  halfdayHoursController.value.text;
            }

            if (estimate.value.terms?.fullDayHours !=
                int.tryParse(fulldayHoursController.value.text)) {
              previousValues['terms']!['fullDayHours'] =
                  estimate.value.terms?.fullDayHours.toString();
              updatedValues['terms']!['fullDayHours'] =
                  fulldayHoursController.value.text;
            }

            if (estimate.value.terms?.overTimeHours !=
                int.tryParse(overTimeHoursController.value.text)) {
              previousValues['terms']!['overTimeHours'] =
                  estimate.value.terms?.overTimeHours.toString();
              updatedValues['terms']!['overTimeHours'] =
                  overTimeHoursController.value.text;
            }

            // Check and add only changed values for taxValue and taxName
            if (estimate.value.tax?.taxValue !=
                int.tryParse(taxController.value.text)) {
              previousValues['tax']['taxValue'] =
                  estimate.value.tax?.taxValue ?? "0";
              updatedValues['tax']['taxValue'] =
                  taxController.value.text.replaceAll("%", '').trim();
            }

            if (estimate.value.tax?.taxName != taxNameController.value.text) {
              previousValues['tax']['taxName'] =
                  estimate.value.tax?.taxName ?? "Tax";
              updatedValues['tax']['taxName'] = taxNameController.value.text;
            }

            UserModel userModel = Get.find<Storage>().restoreUserData();
            if (!estimate.value.isEstimateGenerated!) {
              await DioClient().put("${ApiUrls.addLog}/${estimate.value.sId}", {
                "actionById": userModel.id,
                "description":
                    "${estimate.value.eventName} event's Estimate Generated",
              });
            } else {
              await DioClient()
                  .put("${ApiUrls.addEditLog}/${estimate.value.sId}", {
                "actionById": userModel.id,
                "description":
                    "${estimate.value.eventName} event's Estimate Edited",
                "previousValues": previousValues,
                "updatedValues": updatedValues
              });
            }
            // Get.find<SubmittedEventsController>().page.value = 1;
            // Get.find<SubmittedEventsController>().hitGetActionRequiredApi();
            // await Get.find<SubmittedEventsController>()
            //     .hitNewRequestsSuperAdminApi();
            // Get.offAllNamed(Routes.adminHomeScreen,
            //     arguments: {"isFromGenEvent": true, "isCreatingEvent": true});
          } else {
            CustomWidgets.errorSnackBar(content: response.message.toString());
          }
        }
      });
    } catch (e) {
      CustomWidgets.hideLoader();
      log("Error in hitAddEstimateApi: $e");
      CustomWidgets.errorSnackBar(content: "Failed to submit estimate. $e");
    }
  }

  hitUpdateClientContractorRatesApi(
      {Map<String, dynamic>? data, bool? isAppliedRateUpdate}) async {
    try {
      // Build payload
      List<Map<String, dynamic>> ids = [];

      // Iterate through current config sessions
      currentConfig?.sessionId?.forEach((sessionId) {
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
              "isClientDefaultRate": position.isClientDefaultRate ?? false,
              "isContractorDefaultRate":
                  position.isContractorDefaultRate ?? false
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
        data ?? payload,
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

  hitSubmittedEstimateApi(
      {required bool isMasterConfig,
      String? PONumber,
      required List<NonTaxableChargeModel> nonTaxableCharges}) async {
    try {
      CustomWidgets.showLoader();
      // Create the estimate array
      List<Map<String, dynamic>> estimateData = [];

      for (var session in sessionsList) {
        final sessionId = session.sId;
        final sessionPositionData = sessionPositions[sessionId] ?? [];

        if (sessionPositionData.isEmpty) {
          log("No position data for session ID: $sessionId");
          continue; // Skip to the next session
        }

        // Add session data to the estimateData list
        estimateData.add({
          "sessionId": session.sId,
          "estimateSession": result.value?.positionEachSessionTotals?[sessionId]
              ?['regular'] //sessionTotalEstimate.toDouble(),
        });
      }
      var map = {
        "eventId": estimate.value.sId,
        "terms": {
          "halfDayHours": halfdayHoursController.value.text,
          "fullDayHours": fulldayHoursController.value.text,
          "overTimeHours": overTimeHoursController.value.text,
          "contractorHourlyRate":
              isHourlyRate.value && showHourlyRateForContractor.value,
          "clientHourlyRate":
              isHourlyRate.value && showHourlyRateForClient.value,
          "contractorHalfDayInc":
              isHalfDayPriceIncrement.value && showHalfDayForContractor.value,
          "clientHalfDayInc":
              isHalfDayPriceIncrement.value && showHalfDayForClient.value,
          "californiaContractorPO_SOW": isSOWPOPerCAState.value,
        },
        "contactInformation": contactInfo,
        "configurationIds": [
          {"id": currentConfig?.id}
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
        "PONumber": PONumber,
        "invoicePONumber": PONumber,
        "nonTaxableCharges": nonTaxableCharges,
        if (isMasterConfig) "isMasterConfig": isMasterConfig,
        "sessions": sessionsList.map((session) {
          final sessionId = session.sId;
          final positions = sessionPositions[sessionId] ?? [];

          return {
            "_id": session.sId,
            "eventId": session.eventId,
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
            "mobile": session.mobile?.replaceAll("-", "").trim(),
            "meetingLocation": session.meetingLocation,
            "isDeleted": session.isDeleted,
            "venue": session.venue ?? "",
            "venueAddressLine1": session.venueAddressLine1 ?? "",
            "venueAddressLine2": session.venueAddressLine2 ?? "",
            "venueCity": session.venueCity ?? "",
            "venueState": session.venueState ?? "",
            "venueZipCode": session.venueZipCode ?? "",
            "sameLocAsEvent": session.sameLocAsEvent ?? false,
            "createdAt": session.createdAt,
            "updatedAt": session.updatedAt,
            "__v": session.iV,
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
                "contractorAfterSecondBreakIn":
                    pos.contractorAfterSecondBreakIn,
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
                if (pos.positionTerms != null)
                  "positionTerms": pos.positionTerms,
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
          };
        }).toList(),
      };

      log("Sending Estimate Data: $map");
      log("Sending Session Data: ${map['sessions']}");

      await DioClient()
          .post(ApiUrls.submittedEstimate, map)
          .then((value) async {
        if (value != null) {
          var response = SingleResponse<EstimateData>.fromJson(
            value.data,
            (json) => EstimateData.fromJson(json),
          );
          if (value.data['message'] ==
              "Submitted Estimate created successfully") {
            // CustomWidgets.successSnackBar(content: value.data['message']);
            Future.delayed(const Duration(milliseconds: 600), () {});
          } else {
            CustomWidgets.errorSnackBar(content: response.message.toString());
          }
        }
        CustomWidgets.hideLoader();
      });
    } catch (e) {
      CustomWidgets.hideLoader();
      log("Error in hitAddEstimateApi: $e");
      CustomWidgets.errorSnackBar(content: "Failed to submit estimate. $e");
    }
  }

  hitGetActionRequiredEventLogsApi(String eventid) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      isLoading.value = true;
      CustomWidgets.showLoader();
    });
    await DioClient()
        .get("${ApiUrls.getLogsOfSpecificEvent}/$eventid")
        .then((value) {
      CustomWidgets.hideLoader();

      if (value != null) {
        var response = SingleResponse<EventLogsData>.fromJson(
            value.data, (json) => EventLogsData.fromJson(json));
        // Sorting the logs by activityTime in descending order (most recent first)
        actionRequiredEventLogsList.value = (response.data?.logsData ?? [])
          ..sort((a, b) {
            if (a.activityTime != null && b.activityTime != null) {
              // Parse the activityTime for both logs
              DateTime dateA = DateTime.parse(a.activityTime!);
              DateTime dateB = DateTime.parse(b.activityTime!);

              // Compare to sort in descending order (most recent date first)
              return dateB.compareTo(dateA);
            }
            return 0;
          });
      }
    });
  }

  var isAppliedRateLoading = false.obs;
  Future<bool?> hitEstimatedAppliedRateApi({
    required estimatedAppliedRate,
    required sessionId,
    required documentId,
    bool? isAppliedRateUpdate = false,
  }) async {
    if (isAppliedRateUpdate == true) {
      isAppliedRateLoading.value = true;
    } else {
      CustomWidgets.showLoader();
    }

    try {
      final value = await DioClient().put(
        "${ApiUrls.updatePositionForAppliedRate}?sessionId=$sessionId",
        {
          "id": documentId,
          "estimateAppliedRate": estimatedAppliedRate,
        },
      );

      if (isAppliedRateUpdate == true) {
        isAppliedRateLoading.value = false;
      } else {
        CustomWidgets.hideLoader();
      }

      if (value != null && value.statusCode == 200) {
        log('hitEstimatedAppliedRateApi: Successfully updated applied rate for document $documentId');
        return true; // <-- return correctly
      } else {
        CustomWidgets.errorSnackBar(
          content: value?.data['message'] ?? "Failed to update applied rate",
        );
        return false;
      }
    } catch (e) {
      if (isAppliedRateUpdate == true) {
        isAppliedRateLoading.value = false;
      } else {
        CustomWidgets.hideLoader();
      }
      // CustomWidgets.hideLoader();
      CustomWidgets.errorSnackBar(content: "Something went wrong");
      return false;
    }
  }

  void updateAppliedRate(
      int positionIndex, double effectiveAppliedRate, String sessionId) {
    // Get the session data (list of PositionData) for the given sessionId
    var sessionData = sessionPositions[sessionId];

    if (sessionData != null && sessionData.isNotEmpty) {
      // Ensure positionIndex is within bounds of sessionData
      if (positionIndex >= 0 && positionIndex < sessionData.length) {
        // Access the specific PositionData within the Position at positionIndex
        var position = sessionData[positionIndex];

        // Update the estimateAppliedRate for this PositionData
        position.estimateAppliedRate =
            effectiveAppliedRate; // Convert to int if necessary

        sessionPositions.refresh();
        // calculateInBackground();
        update();
      } else {
        print("Error: positionIndex out of bounds.");
      }
    } else {
      print("Error: sessionData not found for sessionId: $sessionId");
    }
  }

  void updateAppliedContractorRate(int positionIndex,
      double effectiveAppliedContractorRate, String sessionId) {
    var sessionData = sessionPositions[sessionId];

    if (sessionData != null && sessionData.isNotEmpty) {
      // Ensure positionIndex is within bounds of sessionData
      if (positionIndex >= 0 && positionIndex < sessionData.length) {
        // Access the specific PositionData within the Position at positionIndex
        var position = sessionData[positionIndex];

        // Update the estimateAppliedRate for this PositionData
        position.updatedContractorRate =
            effectiveAppliedContractorRate; // Convert to int if necessary

        sessionPositions.refresh();
        // calculateInBackground();
        update();
      } else {
        print("Error: positionIndex out of bounds.");
      }
    } else {
      print("Error: sessionData not found for sessionId: $sessionId");
    }
  }

  Future<void> hitEstimatedAppliedContractorRateApi({
    required num updatedContractorRate,
    required String sessionId,
    required String documentId,
    double? californiaContractorRate,
  }) async {
    _startLoading();
    try {
      // Prepare the request body - NO "id" field in body since it's in URL
      Map<String, dynamic> requestBody = {
        // "id": documentId,
        "updatedContractorRate": updatedContractorRate.toString(),
      };

      // Add californiaContractorRate if provided
      if (californiaContractorRate != null) {
        requestBody["californiaContractorRate"] =
            californiaContractorRate.toString();
      }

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

  // Future<void> hitEstimatedAppliedContractorRateApi({
  //   required int updatedContractorRate,
  //   required String sessionId,
  //   required String documentId,
  // }) async {
  //   _startLoading();
  //   try {
  //     final response = await DioClient().put(
  //       "${ApiUrls.updateContractorRateForSowV1}?sessionId=$sessionId&id=$documentId",
  //       {
  //         "updatedContractorRate": updatedContractorRate,
  //       },
  //     );
  //     if (response != null && response.data['success'] == true) {
  //       log('hitEstimatedAppliedContractorRateApi: Successfully updated contractor rate for document $documentId');
  //     } else {
  //       // CustomWidgets.errorSnackBar(
  //       //     content: response?.data['message'] ??
  //       //         "Failed to update contractor rate");
  //     }
  //   } catch (e) {
  //     log('hitEstimatedAppliedContractorRateApi: Error for document $documentId: $e');
  //     CustomWidgets.errorSnackBar(
  //         content: "Failed to update contractor rate: $e");
  //   } finally {
  //     _stopLoading();
  //   }
  // }

  final GlobalKey<FormFieldState> dropdownKey = GlobalKey<FormFieldState>();
  bool isDropdownOpened = false;

  void toggleDropdown() {
    if (isDropdownOpened) {
      dropdownKey.currentState?.didChange(null); // Manually close the dropdown
    } else {
      dropdownKey.currentState?.validate(); // Trigger dropdown open
    }
    isDropdownOpened = !isDropdownOpened;
  }

  Future<void> loadMoreTemplates() async {
    if (!isLoadingMore.value) {
      isLoadingMore.value = true;
      page.value += 1;
      hitGetAllCoordinatorsApi();
      isLoadingMore.value = false;
    }
  }

  @override
  void onInit() {
    super.onInit();
    // var eventData;
    // if (Get.arguments['isFromGenEvent'] == true) {
    //   eventData = Get.arguments['data'];
    // } else {
    //   eventData = Get.arguments['data'] as EventsEstimate;
    // }

    // sessionsList.clear();
    // // If no sessions are stored, fetch from API
    // if (sessionsList.isEmpty) {
    //   hitGetSessionsApi(eventIds: eventData.sId, hideLoader: false);
    // }

    // Listen to scroll events
    scrollController.addListener(() {
      if (scrollController.position.pixels >=
          scrollController.position.maxScrollExtent) {
        // Check the total number of available positions
        int totalAvailable = sessionPositions[sessionId.value]?.length ?? 0;

        // Increment page size only if it won't exceed the total available positions
        if (pageSize.value < totalAvailable) {
          int newPageSize = pageSize.value + 10;

          // Ensure pageSize does not exceed totalAvailable
          pageSize.value =
              newPageSize > totalAvailable ? totalAvailable : newPageSize;

          // Call the method to fetch more data
          // hitGetSessionsApi(
          //   eventIds: eventData.sId,
          //   hideLoader: true, // Consider hiding the loader for seamless scrolling
          //
          // );
        }
      }
    });
    allCoordinatorScroll.addListener(() {
      if (allCoordinatorScroll.position.pixels ==
          allCoordinatorScroll.position.maxScrollExtent) {
        loadMoreTemplates();
      }
    });
  }

  double _calculateWorkingHours(
      String? utcTimeIn, String? utcTimeOut, String timeZone) {
    if (utcTimeIn == null || utcTimeOut == null) return 0.0;

    try {
      final localTimeIn =
          CustomWidgets.utcToTimezoneDateAndTime(utcTimeIn, timeZone);
      final localTimeOut =
          CustomWidgets.utcToTimezoneDateAndTime(utcTimeOut, timeZone);

      final timeIn = DateTime.parse(localTimeIn);
      final timeOut = DateTime.parse(localTimeOut);

      return timeOut.difference(timeIn).inMinutes / 60.0;
    } catch (e) {
      print('Error calculating working hours: $e');
      return 0.0;
    }
  }

  Future<void> handleHalfDayPriceIncrementUpdate(bool newValue,
      {List<SessionPositionsNewModel>? sessionData,
      eventId,
      String? eventTimeZone}) async {
    List<Map<String, dynamic>> positionsToUpdate = [];
    final incrementAmount =
        halfDayPriceIncrementAmount.value; // Use dynamic value

    void processPosition(PositionsDetails position) {
      double hours;

      if (position.timeIn == "TBD" || position.timeOut == "TBD") {
        hours = position.numberOfHours?.toDouble() ?? 0.0;
      } else {
        hours = _calculateWorkingHours(
            position.timeIn!, position.timeOut!, eventTimeZone ?? "");
      }

      if (newValue) {
        if (hours < 6 && !position.isHalfdayHours!.value) {
          var currentRate = position.estimateAppliedRate != 0 &&
                  position.estimateAppliedRate != null
              ? position.estimateAppliedRate
              : position.defaultRate;
          positionsToUpdate.add({
            'id': position.sId,
            'isHalfdayHours': true,
            'estimateAppliedRate':
                (currentRate ?? 0) + incrementAmount, // Use dynamic value
          });
        }
      } else {
        if (position.isHalfdayHours!.value &&
            position.estimateAppliedRate ==
                (position.estimateAppliedRate ?? 0)) {
          positionsToUpdate.add({
            'id': position.sId,
            'isHalfdayHours': false,
            'estimateAppliedRate': position.defaultRate ?? 0,
          });
        }
      }
    }

    // Scan all sessions and positions
    sessionData?.forEach((session) {
      sessionPositions[session.sId]?.forEach(processPosition);
    });

    log("Positions to update: $positionsToUpdate");
    if (positionsToUpdate.isNotEmpty) {
      final success = await _callUpdateApi(
        positionsToUpdate,
        sessionData ?? [],
      );

      if (success) {
        isHalfDayPriceIncrement.value = newValue;
        // await calculateInBackground();
      }
    } else {
      isHalfDayPriceIncrement.value = newValue;
    }
  }

  Future<void> handleHalfDayPriceIncrementUpdateSinglePosition(bool value,
      {required SessionPositionsNewModel sessionData,
      required String? eventTimeZone,
      required String? eventId,
      required String positionId,
      required PositionsDetails positionData}) async {
    try {
      List<Map<String, dynamic>> positionsToUpdate = [];
      final incrementAmount =
          halfDayPriceIncrementAmount.value; // Use dynamic value
      double hours;

      if (positionData.timeIn == "TBD" || positionData.timeOut == "TBD") {
        hours = positionData.numberOfHours?.toDouble() ?? 0.0;
      } else {
        hours = _calculateWorkingHours(
            positionData.timeIn!, positionData.timeOut!, eventTimeZone ?? "");
      }

      if (value) {
        var currentRate = positionData.estimateAppliedRate != 0 &&
                positionData.estimateAppliedRate != null
            ? positionData.estimateAppliedRate
            : positionData.defaultRate;
        if (hours > 6 && !positionData.isHalfDayManualOverride!.value) {
          positionsToUpdate.add({
            'id': positionId,
            'isHalfdayHours': value,
            "isHalfDayManualOverride": value,
            'estimateAppliedRate':
                (currentRate ?? 0) + incrementAmount, // Use dynamic value
          });
        } else {
          positionsToUpdate.add({
            'id': positionId,
            'isHalfdayHours': value,
            'estimateAppliedRate':
                (currentRate ?? 0) + incrementAmount, // Use dynamic value
          });
        }
      } else {
        var currentRate = positionData.estimateAppliedRate != 0 &&
                positionData.estimateAppliedRate != null
            ? positionData.estimateAppliedRate
            : positionData.defaultRate;
        positionsToUpdate.add({
          'id': positionData.sId,
          'isHalfdayHours': false,
          "isHalfDayManualOverride": false,
          'estimateAppliedRate': (currentRate ?? 0) - incrementAmount,
        });
      }

      if (positionsToUpdate.isNotEmpty) {
        final success = await _callSingleUpdateApi(
            positionsToUpdate, positionData, sessionData);
        if (success) {
          // await calculateInBackground();
        }
      }

      update();
    } catch (e) {
      print("Error updating half-day status: $e");
    }
  }

  Future<bool> _callUpdateApi(List<Map<String, dynamic>> updates,
      List<SessionPositionsNewModel> sessionData) async {
    WidgetsBinding.instance.addPostFrameCallback((timestap) {
      CustomWidgets.showLoader();
    });
    try {
      // Replace with actual API call
      final response = await DioClient()
          .patch(ApiUrls.updateHalfDayHours, {'ids': updates}).then((value) {
        CustomWidgets.hideLoader();
        if (value != null) {
          var response = ListResponse<PositionsDetails>.fromJson(
            value.data,
            (json) => PositionsDetails.fromJson(json),
          );
          // Get.back();

          _updateLocalPositions(response.data ?? [], sessionsList);
          return true;
        } else {
          return false;
        }
      }).catchError((error) {
        print('Error: $error');
        return false;
      });
      return response;
    } catch (e) {
      print('API Error: $e');
      return false;
    }
  }

  Future<bool> _callSingleUpdateApi(
    List<Map<String, dynamic>> updates,
    PositionsDetails position,
    SessionPositionsNewModel sessionData,
  ) async {
    CustomWidgets.showLoader();
    try {
      final response = await DioClient().patch(
        ApiUrls.updateHalfDayHours,
        {"ids": updates},
      ).then((value) {
        CustomWidgets.hideLoader();
        if (value != null) {
          // Get.back();
          final updatedData = ListResponse<PositionsDetails>.fromJson(
            value.data,
            (json) => PositionsDetails.fromJson(json),
          );

          // _updateSingleLocalPosition(updatedData.data!.first, sessionData);
          _updateSingleLocalPosition(updatedData.data!.first, sessionData);
          return true;
        } else {
          return false;
        }
      }).catchError((error) {
        print('Error: $error');
        return false;
      });

      return response;
    } catch (e) {
      Get.back();
      log('API Error: $e');
      return false;
    }
  }

  void _updateLocalPositions(
    List<PositionsDetails> updates,
    List<SessionPositionsNewModel>? sessionData,
  ) {
    // Early exit for invalid inputs
    if (sessionData == null) return;

    for (final update in updates) {
      bool positionFound = false;
      final String posId = update.sId ?? "";

      for (final session in sessionsList) {
        final List<PositionsDetails>? positions = sessionPositions[session.sId];

        if (positions == null || positions.isEmpty) continue;

        final index = positions.indexWhere((p) => p.sId == posId);

        if (index != -1) {
          positions[index].isHalfdayHours?.value = update.isHalfdayHours!.value;
          positions[index].estimateAppliedRate = update.estimateAppliedRate;

          positionFound = true;
          sessionPositions.refresh();
          break;
        }
      }

      if (!positionFound) {
        debugPrint('Position $posId not found in any session positions');
      }
    }
  }

  void _updateSingleLocalPosition(
    PositionsDetails updatedPosition,
    SessionPositionsNewModel sessionData,
  ) {
    final sessionId = sessionData.sId;
    if (sessionId == null) return;

    final positions = sessionPositions[sessionId];
    if (positions == null) return;

    final index = positions.indexWhere((p) => p.sId == updatedPosition.sId);
    if (index != -1) {
      // Update specific fields
      positions[index].isHalfdayHours?.value =
          updatedPosition.isHalfdayHours!.value;
      positions[index].estimateAppliedRate =
          updatedPosition.estimateAppliedRate;

      // Refresh GetX observables
      sessionPositions.refresh();
    }
  }

  Future<bool> hitGetAllSubmittedEstimateApi(eventIds,
      [bool initialState = false, bool hideLoader = false]) async {
    if (hideLoader) {
      if (initialState) {
        WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
          isLoading.value = true;
          CustomWidgets.showLoader();
        });
      } else {
        isLoading.value = true;
        CustomWidgets.showLoader();
      }
    }

    try {
      getAllSubmittedEstimate.clear();
      final value = await DioClient().get(
        "${ApiUrls.getAllSubmittedEstimate}?eventId=${eventIds.toString()}",
      );

      isLoading.value = false;
      if (hideLoader) {
        CustomWidgets.hideLoader();
      }

      if (value != null) {
        var response = ListResponse<EstimateData>.fromJson(
          value.data,
          (json) => EstimateData.fromJson(json),
        );

        if (response.success ?? false) {
          if (response.data != null) {
            // Filter list items that contain the key "estimateGeneratedAt"
            var filteredList = response.data!
                .where((item) => item.estimateGeneratedAt != null)
                .toList();

            getAllSubmittedEstimate.value = filteredList;
            return true;
          } else {
            getAllSubmittedEstimate.value = [];
            return true;
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
          return false;
        }
      }
    } catch (e) {
      isLoading.value = false;
      if (hideLoader) Get.back();
      //CustomWidgets.errorSnackBar(content: "Something went wrong");
      return false;
    }

    return false;
  }
}
