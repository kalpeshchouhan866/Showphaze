import 'dart:developer';
import 'dart:isolate';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/utils/calculationInbackgroundTask.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/configured_estimate_model.dart';
import 'package:showphaze/network/model/estimate_response_model.dart';
import 'package:showphaze/network/model/invoice_reponse_model.dart';
import 'package:showphaze/network/model/invoice_submitted_model.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/network/model/session_positions_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/client_side/home/controller/client_estimate_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

import '../../../../network/model/user_model.dart';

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
      if (data['data'] is List && (data['data'] as List).isNotEmpty) {
        var firstSession = (data['data'] as List)[0];

        if (firstSession['position'] != null &&
            (firstSession['position'] as List).isNotEmpty) {
          var firstPosition = (firstSession['position'] as List)[0];
        }
      }

      var singleResponse = ListResponse<SessionPositionsNewModel>.fromJson(
        data,
        (json) {
          return SessionPositionsNewModel.fromJson(json);
        },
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

class ClientConfigController extends GetxController
    with GetTickerProviderStateMixin {
  var isLoading = false.obs;
  var sessionsList = <SessionPositionsNewModel>[].obs;
  var depositInvoiceList = <dynamic>[].obs;

  final selectedInvoiceType = "perPosition".obs;

  Map<String, Map<String, double>> sessionTotals = {};
  Rx<CalculationResult?> result = Rx<CalculationResult?>(null);
  var getSubmittedLatestConfigEstimate = <EstimateResponse>[].obs;
  var getSubmittedLatestConfigInvoice = <InvoiceResponse>[].obs;

  var submittedConfiguredEstimateModel = ConfiguredEstimate().obs;
  // var invoiceGeneratedConfigureModel = ConfiguredEstimate().obs;
  var selectedConfigIndex = 0.obs;
  // var selectedInvoiceConfigIndex = 0.obs;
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

  // Configuration? get currentInvoiceConfig => invoiceGeneratedConfigureModel
  //     .value.configurations?[selectedInvoiceConfigIndex.value];
  TabController? configuredEstimateTabController;
  // late TabController configuredInvoiceTabController;

  void updateTabIndex(int index) {
    selectedConfigIndex.value = index;
    // Add any additional logic needed when changing tabs
  }

  // void updateInvoiceTabIndex(int index) {
  //   selectedInvoiceConfigIndex.value = index;
  //   // Add any additional logic needed when changing tabs
  // }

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
      // editConfigEstimate(
      //     estimateName: newName,
      //     sessionIds: newSessionIds,
      //     eventId: eventId,
      //     configurationId: config.id ?? "");
    }
    update();
  }

  // void deleteConfiguration(
  //     {required Configuration config, required String eventId}) {
  //   deleteConfigEstimate(
  //       eventId: eventId, configurationId: config.id ?? "", config: config);
  //   update();
  // }
  void initializeTabController() {
    final configs = submittedConfiguredEstimateModel.value.configurations;
    if (configs == null || configs.isEmpty) return;

    configuredEstimateTabController = TabController(
      length: configs.length,
      vsync: this,
      initialIndex: selectedConfigIndex.value,
    );

    configuredEstimateTabController?.addListener(() {
      if (configuredEstimateTabController!.indexIsChanging) {
        updateTabIndex(configuredEstimateTabController!.index);
      }
    });
  }

  // void initializeTabInvoiceController() {
  //   configuredInvoiceTabController = TabController(
  //     length: invoiceGeneratedConfigureModel.value.configurations?.length ?? 0,
  //     vsync: this,
  //     initialIndex: selectedInvoiceConfigIndex.value,
  //   );
  //   configuredInvoiceTabController.addListener(() {
  //     if (configuredInvoiceTabController.indexIsChanging) {
  //       updateInvoiceTabIndex(configuredInvoiceTabController.index);
  //     }
  //   });
  // }

  void refreshTabController() {
    configuredEstimateTabController?.dispose();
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
  }

  Color getTabColor(Configuration config) {
    if ((config.isEstimateApproved ?? false)) return darkGreen;
    if (config.isEstimateSubmitted ?? false) return yelloShade.withOpacity(0.8);
    return pinkColor;
  }

  Color getTabTextColor(Configurations config) {
    if ((config.isEstimateApproved ?? false)) return darkGreen;
    if (config.isEstimateSubmitted ?? false) return yelloShade.withOpacity(0.8);
    return pinkColor;
  }

  hitGetSubmittedConfiguredEstimateApi(eventIds,
      [bool initialState = false]) async {
    if (initialState) {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        if (WidgetsBinding.instance.framesEnabled) {
          CustomWidgets.showLoader();
        }
      });
    } else {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        if (WidgetsBinding.instance.framesEnabled) {
          CustomWidgets.showLoader();
        }
      });
    }

    // UserModel userModel = Get.find<Storage>().restoreUserData();

    await DioClient()
        .get(
            "${ApiUrls.getSubmittedConfiguredEstimateClient}?eventId=${eventIds.toString()}")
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

          final configs = submittedConfiguredEstimateModel.value.configurations;
          if (configs != null && configs.isNotEmpty) {
            selectedConfigIndex.value = 0; // reset index to 0
            initializeTabController(); // reinitialize tab controller
          } else {
            selectedConfigIndex.value = 0;
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  // hitGetInvoiceConfiguredEstimateApi(eventIds,
  //     [bool initialState = false]) async {
  //   if (initialState) {
  //     WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
  //       isLoading.value = true;
  //       CustomWidgets.showLoader();
  //     });
  //   } else {
  //     isLoading.value = true;
  //     CustomWidgets.showLoader();
  //   }

  //   await DioClient()
  //       .get(
  //           "${ApiUrls.getInvoiceGeneratedConfiguredEstimate}?eventId=${eventIds.toString()}")
  //       .then((value) {
  //     isLoading.value = false;
  //     CustomWidgets.hideLoader();
  //     if (value != null) {
  //       var response = SingleResponse<ConfiguredEstimate>.fromJson(
  //         value.data,
  //         (json) => ConfiguredEstimate.fromJson(json),
  //       );
  //       if (response.success ?? false) {
  //         invoiceGeneratedConfigureModel.value =
  //             response.data ?? ConfiguredEstimate();
  //         log(
  //             "Invoice Configured Estimate: ${submittedConfiguredEstimateModel.value.configurations?.toList()}");
  //       } else {
  //         CustomWidgets.errorSnackBar(content: response.message.toString());
  //       }
  //     }
  //   });
  // }

  hitGetClientEstimateApi(String eventId) async {
    try {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        CustomWidgets.showLoader();
      });
      // CustomWidgets.showLoader();

      await DioClient()
          .get("${ApiUrls.getSubmittedLatestConfigEstimate}?eventId=$eventId")
          .then((value) {
        CustomWidgets.hideLoader();

        // CustomWidgets.hideLoader();

        if (value != null) {
          var response = ListResponse<EstimateResponse>.fromJson(
            value.data,
            (json) => EstimateResponse.fromJson(json),
          );

          if (response.success ?? false) {
            final estimates = response.data ?? [];

            // Reorder so that "Event Estimate" comes first
            estimates.sort((a, b) {
              final aName = a.estimate?.configurations?.estimateName ?? '';
              final bName = b.estimate?.configurations?.estimateName ?? '';
              if (aName == 'Event Estimate') return -1;
              if (bName == 'Event Estimate') return 1;
              return 0;
            });

            getSubmittedLatestConfigEstimate.clear();
            getSubmittedLatestConfigEstimate.value = estimates;

            final clientEstimateController =
                Get.put(ClientEstimateController());
            clientEstimateController.initializeTabController();
          } else {
            CustomWidgets.errorSnackBar(content: response.message.toString());
          }
        } else {
          //CustomWidgets.errorSnackBar(content: "Something went wrong");
          // isSubmittedEstimateAvailable(false);
        }
      });
    } catch (e) {
      CustomWidgets.hideLoader();
      CustomWidgets.errorSnackBar(content: "Something went wrong: $e");
      debugPrint("Error in 1 $e");
    }
  }

  Future<bool> hitGetAllDepositInvoiceApi(String eventId,
      {bool hideLoader = false}) async {
    if (!hideLoader) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        isLoading.value = true;
        CustomWidgets.showLoader();
      });
    }

    try {
      String url = "${ApiUrls.getAllDepositInvoice}?eventId=$eventId";
      print(url);
      depositInvoiceList.clear();
      final value = await DioClient()
          .get("${ApiUrls.getAllDepositInvoice}?eventId=$eventId");

      if (!hideLoader) {
        isLoading.value = false;
        CustomWidgets.hideLoader();
      }

      if (value != null && value.statusCode == 200) {
        if (value.data['success'] ?? false) {
          if (value.data['data'] != null) {
            depositInvoiceList.value = value.data['data'];
            log("Deposit invoices loaded: ${depositInvoiceList.length}");
            return true;
          } else {
            depositInvoiceList.value = [];
            return true;
          }
        } else {
          CustomWidgets.errorSnackBar(
              content:
                  value.data['message'] ?? 'Failed to load deposit invoices');
          return false;
        }
      }
    } catch (e) {
      if (!hideLoader) {
        isLoading.value = false;
        CustomWidgets.hideLoader();
      }
      log("Error in hitGetAllDepositInvoiceApi: $e");
      CustomWidgets.errorSnackBar(content: "Error loading deposit invoices");
      return false;
    }

    return false;
  }

  hitGetClientInvoiceApi(String eventId) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    await DioClient()
        .get("${ApiUrls.getSubmittedLatestConfigInvoice}?eventId=$eventId")
        .then((value) {
      CustomWidgets.hideLoader();

      if (value != null) {
        var response = ListResponse<InvoiceResponse>.fromJson(
          value.data,
          (json) => InvoiceResponse.fromJson(json),
        );

        if (response.success ?? false) {
          final estimates = response.data ?? [];

          // Reorder so that "Event Estimate" comes first
          estimates.sort((a, b) {
            final aName = a.invoice?.configurations?.estimateName ?? '';
            final bName = b.invoice?.configurations?.estimateName ?? '';
            if (aName == 'Event Estimate') return -1;
            if (bName == 'Event Estimate') return 1;
            return 0;
          });

          getSubmittedLatestConfigInvoice.clear();
          getSubmittedLatestConfigInvoice.value = estimates;

          final clientEstimateController = Get.put(ClientEstimateController());
          clientEstimateController.initializeTabController();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      } else {}
    });
  }

  Future<void> updateConfiguredEstimateSubmission({
    required String eventId,
    required String configurationId,
    required Configuration config,
    required bool isInvoiceGenerated,
  }) async {
    try {
      CustomWidgets.showLoader();
      // print(
      //     "${ApiUrls.updateConfiguredEstimateApproval}?eventId=$eventId&configurationId=$configurationId&isInvoiceGenerated=$isInvoiceGenerated");
      await DioClient().put(
        "${ApiUrls.updateConfiguredEstimateApproval}?eventId=$eventId&configurationId=$configurationId&isInvoiceGenerated=$isInvoiceGenerated",
        {},
      ).then((value) async {
        CustomWidgets.hideLoader();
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
          // final String eventIdFromResponse = responseData['eventId'];

          config = configNew;

          // Update configuration using response data
          updateConfiguration(
            eventId: eventId,
            config: configNew,
            newName: newName,
            newSessionIds: newSessionIds,
            isFromEditConfig: false,
          );

          // Refresh the UI and models
          await hitGetSubmittedConfiguredEstimateApi(eventId);
          // refreshTabController();
          submittedConfiguredEstimateModel.refresh();

          await DioClient().put("${ApiUrls.addEditLog}/$eventId", {
            "actionById": userModel.id,
            "description": "Estimate generated for ${config.estimateName}",
          });
          update();
          // Get.back();
        }
      });
    } catch (e) {
      CustomWidgets.hideLoader();
      CustomWidgets.errorSnackBar(content: "Failed to submit estimate: $e");
    }
  }

// Client Invoice to show positons  Fetch all
  RxInt totalPositions = 0.obs;
  var clientSessionPositions = <String, List<PositionsDetails>>{}.obs;

  // Future<void> hitGetSessionPositionsForInvoice(String sessionId,
  //     {hideLoader = false}) async {
  //   if (!hideLoader) {
  //     CustomWidgets.showLoader();
  //   }
  //   // CustomWidgets.showLoadingLoader();
  //   // sessionPositions.clear();
  //   await DioClient()
  //       .get("${ApiUrls.getSessionPositionsV3}/$sessionId")
  //       .then((value) async {
  //     // Get.back();
  //     if (!hideLoader) {
  //       CustomWidgets.hideLoader();
  //     }
  //     if (value != null && value.statusCode == 200) {
  //       var response = SingleResponse<RequestPositionData>.fromJson(
  //         value.data,
  //         (json) => RequestPositionData.fromJson(json),
  //       );

  //       if (response.success ?? false) {
  //         addPositionsToSession(
  //             sessionId: sessionId, positions: response.data?.positions!);
  //         // log(sessionPositions["681109996a2623731b731a27"]);
  //         // clientSessionPositions.refresh();
  //       } else {
  //         CustomWidgets.errorSnackBar(content: response.message.toString());
  //       }
  //     } else {
  //       //CustomWidgets.errorSnackBar(content: "Something went wrong");
  //     }
  //   });
  // }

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
      clientSessionPositions.clear();

      if (response != null && response.statusCode == 200) {
        // Run in custom isolate: parsing + stripping
        final parsedResult = await runSessionParsingInIsolate(response.data);

        sessionsList.value = parsedResult.sessionsWithoutPositions;

        parsedResult.sessionPositionsMap.forEach((sessionId, positions) {
          addPositionsToSession(sessionId: sessionId, positions: positions);
        });
      } else {
        CustomWidgets.errorSnackBar(content: "Failed to load sessions.");
      }
    } catch (e) {
      log('Error fetching sessions for event $eventIds: $e');
      CustomWidgets.errorSnackBar(content: "Error fetching sessions: $e");
    } finally {
      if (!hideLoader) CustomWidgets.hideLoader();
    }
  }

  void addPositionsToSession(
      {required String sessionId, List<PositionsDetails>? positions}) {
    // log('Adding positions for session: $sessionId, Positions: $positions');

    if (positions != null && positions.isNotEmpty) {
      // If this sessionId does not exist in the map, initialize it
      if (!clientSessionPositions.containsKey(sessionId)) {
        clientSessionPositions[sessionId] = [];
      }

      // Get the existing positions for the session
      List<PositionsDetails> existingPositions =
          clientSessionPositions[sessionId]!;

      // Add new positions to the existing list without duplicates
      for (var position in positions) {
        // Check if the position already exists based on a unique identifier
        if (!existingPositions
            .any((existingPosition) => existingPosition.sId == position.sId)) {
          existingPositions.add(position);
        }
      }

      // log(
      //     'Current positions for session $sessionId: ${sessionPositions[sessionId]}');
    }
  }

  var getAllGeneratedInvoices = <InvoiceSubmitted>[].obs;

  Future<bool> hitGetAllSubmittedInvoiceApi(eventIds,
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
      getAllGeneratedInvoices.clear();
      final value = await DioClient().get(
        "${ApiUrls.getAllSubmittedInvoice}?eventId=${eventIds.toString()}",
      );

      isLoading.value = false;
      if (hideLoader) {
        CustomWidgets.hideLoader();
      }

      if (value != null) {
        var response = ListResponse<InvoiceSubmitted>.fromJson(
          value.data,
          (json) => InvoiceSubmitted.fromJson(json),
        );

        if (response.success ?? false) {
          if (response.data != null) {
            // Filter list items that contain the key "estimateGeneratedAt"
            var filteredList = response.data!
                .where((item) => item.invoiceGeneratedAt != null)
                .toList();

            getAllGeneratedInvoices.value = filteredList;
            return true;
          } else {
            getAllGeneratedInvoices.value = [];
            return true;
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
          return false;
        }
      }
    } catch (e) {
      isLoading.value = false;
      if (hideLoader) CustomWidgets.hideLoader();

      //CustomWidgets.errorSnackBar(content: "Something went wrong");
      return false;
    }

    return false;
  }
}
