import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/event_logs_model.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/network/model/session_logs_model.dart';
import 'package:showphaze/network/model/sow_detail_model.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_and_positions_controller.dart';
import 'package:showphaze/utils/calculator.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class AdminSowAndPoController extends GetxController {
  var isLoading = false.obs;
  var positionDataList = <PositionDataModel>[].obs;
  var positionData = <PositionDataModel>[].obs;
  var sessionPositionLogs = <SessionLogsModel>[].obs;
  RxList<ReimbursementModel> preExistingRecordsSow = <ReimbursementModel>[].obs;
  RxList<ReimbursementModel> allRecords = <ReimbursementModel>[].obs;
  RxList<ReImbursement> allReimbursement = <ReImbursement>[].obs;

  var filterPositionName = "".obs;
  var filterContractorName = "".obs;
  get filterCount =>
      (filterPositionName.value.isNotEmpty ? 1 : 0) +
      (filterContractorName.value.isNotEmpty ? 1 : 0);

  var eventLogsList = <EventLogsModel>[].obs;

  var sessionId = "".obs;
  var eventId = "".obs;
  var positionId = "".obs;
  var sowDetailModel = SowDetailModel().obs;
  RxBool isCaliforniaEvent = false.obs;
  RxBool isPORegenerated = false.obs;
  RxBool isPORejected = false.obs;
  RxBool isPoDeducted = false.obs;
  RxBool isPOAccepted = false.obs;
  RxBool isPoAutoAccepted = false.obs;
  RxBool isPoLinkSend = false.obs;
  RxBool isDataLoading = true.obs;

// TextEditingController
  List<TextEditingController> amountControllers = [];
  List<TextEditingController> approvedAmountConrollers = [];
  List<TextEditingController> reimbursementCategoryConrollers = [];
  List<bool> reImburseAddInClientInvoice = [];
  List<TextEditingController> notesControllers = [];
  List<TextEditingController> dropDownTextControllers = [];
  List<TextEditingController> selectDateControllers = [];
  List<String> selectedTypes = []; // List to store selected types for each form
  RxList<ReImbursement> preExistingRecords = <ReImbursement>[].obs;
  RxInt formCount = 0.obs;
  final TextEditingController reasonController = TextEditingController();

  // update the contractor rate for SOW
  void updateContractorRate(positionId, num rate) {
    if (sowDetailModel.value.positionData != null) {
      for (var position in sowDetailModel.value.positionData!) {
        if (position.sId == positionId) {
          if (position.updatedContractorRate != null) {
            position.updatedContractorRate = rate;
          } else {
            position.contractorRate = rate;
          }
          break;
        }
      }
      update();
    }
  }

  hitGetEventLogsApi() async {
    await DioClient()
        .get("${ApiUrls.getTenLatestLogsContractor}?eventId=${eventId.value}")
        .then((value) {
      isLoading.value = false;
      if (value != null) {
        var response = ListResponse<EventLogsModel>.fromJson(
            value.data, (json) => EventLogsModel.fromJson(json));
        eventLogsList.value = response.data ?? [];
      }
    });
  }

  // Future<void> hitSowSaveAndSendEmailApi(
  //     {required List<Map<String, dynamic>> fieldsToUpdate,
  //     required String assignedContractor}) async {
  //   try {
  //     CustomWidgets.showLoader();

  //     // Prepare the payload with the list of fields to update
  //     final payload = {
  //       "fieldsToUpdate": fieldsToUpdate,
  //     };
  //     // Send the API request
  //     final response = await DioClient().put(
  //       "${ApiUrls.updateContractorRateForSow}?eventId=${eventId.value}",
  //       payload,
  //     );

  //     if (response?.data != null) {
  //       hitSowDetailApi(assignedContractor);
  //       var contractorName =
  //           sowDetailModel.value.contractorDetails?.contractorName ?? "";
  //       // Get.back();
  //       WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
  //         CustomWidgets.successSnackBar(
  //           content:
  //               "The SOW saved successfully and The email sent successfully to $contractorName",
  //         );
  //       });
  //     }
  //   } catch (error) {
  //     CustomWidgets.errorSnackBar(
  //       content: "An error occurred: ${error.toString()}",
  //     );
  //   } finally {
  //     Get.back();
  //   }
  // }

  Future<void> hitUpdateAllSessionRatesApi({
    required List<Map<String, dynamic>> sessionUpdates,
    required String assignedContractor,
  }) async {
    try {
      CustomWidgets.showLoader();

      // Update all sessions
      for (var update in sessionUpdates) {
        // Send the data directly, NOT wrapped in fieldsToUpdate
        final Map<String, dynamic> payload = {
          "updatedContractorRate": update["updatedContractorRate"],
          "totalAmount": update["totalAmount"],
        };

        if (update["californiaContractorRate"] != null) {
          payload["californiaContractorRate"] =
              update["californiaContractorRate"];
        }

        // URL should include both sessionId and id parameters
        final String url =
            "${ApiUrls.updateContractorRateForSowV1}?sessionId=${update["sessionId"]}&id=${update["positionId"]}";

        print("API URL: $url");
        print("Payload: $payload");

        final response = await DioClient().put(
          url,
          payload,
        );

        if (response == null || response.statusCode != 200) {
          throw Exception("Failed to update position ${update["positionId"]}");
        }
      }

      // Rest of the method remains the same...
      await hitSowDetailApi(assignedContractor);
      Get.back();

      var contractorName =
          sowDetailModel.value.contractorDetails?.contractorName ?? "";

      CustomWidgets.successSnackBar(
        content: "The SOW saved successfully and email sent to $contractorName",
      );
    } catch (error) {
      Get.back();
      CustomWidgets.errorSnackBar(
        content: "An error occurred: ${error.toString()}",
      );
      throw error;
    }
  }

  hitSowDetailApi(contractorId) async {
    isDataLoading.value = true;
    try {
      // CustomWidgets.showLoader();
      await DioClient()
          .get(
              "${ApiUrls.getEventContractorDetailsForSowV6}?eventId=${eventId.value}&contractorId=$contractorId")
          .then((value) {
        // Get.back();
        if (value != null) {
          var response = SingleResponse<SowDetailModel>.fromJson(
              value.data, (json) => SowDetailModel.fromJson(json));
          sowDetailModel.value = response.data ?? SowDetailModel();

          // Set the California event flag based on the terms
          isCaliforniaEvent.value = sowDetailModel
                  .value.eventDetails?.terms?.californiaContractorPO_SOW ??
              false;

          positionDataList.clear();
          for (PositionDataModel positionData
              in (sowDetailModel.value.positionData ?? [])) {
            positionDataList.add(positionData);
          }
        }
      });
    } finally {
      isDataLoading.value = false;
    }
  }

  Future<void> hitReGeneratePOApi({
    required String eventID,
    required String contractorId,
  }) async {
    // CustomWidgets.showLoader();

    try {
      final response = await DioClient().patch(
        "${ApiUrls.poReGeneration}?eventId=$eventID&contractorId=$contractorId",
        {},
      );

      // Get.back();

      if (response != null && response.statusCode == 200) {
        final data = response.data;

        // Check if `isPoAccepted` is true for any position
        final updatedPositions = data['updatedPositions'] as List;
        if (updatedPositions.isNotEmpty) {
          bool poRegenerated = updatedPositions.first['isPORegenerated'];
          if (poRegenerated) {
            isPORegenerated.value = poRegenerated;
            // log('PO accepted for all positions.');
            update();
          }
        }
        await hitPoDetailApi(contractorId);
      }
    } catch (error) {
      log("Error $error");
    }
  }

  Future<void> hitUpateIsDeductPOApi({
    required String eventID,
    required String contractorId,
  }) async {
    CustomWidgets.showLoader();

    try {
      final response = await DioClient().put(
        "${ApiUrls.updateIsPoDeduct}?eventId=$eventID&contractorId=$contractorId",
        {},
      );

      Get.back();

      if (response != null && response.statusCode == 200) {
        final data = response.data;

        // Check if `isPoDeducted` is true for any position
        final updatedPositions = data['toggledPositions'] as List;
        if (updatedPositions.isNotEmpty) {
          bool poDedcuted = updatedPositions.first['newState'];
          if (poDedcuted) {
            isPoDeducted.value = poDedcuted;
            // log('PO accepted for all positions.');
            update();
          }
        }
        await hitPoDetailApi(contractorId);
      }
    } catch (error) {
      log("Error $error");
    }
  }

  Future<void> hitupdateCaliforniaPositionDailyRateApi({
    required Map<String, dynamic> payload,
  }) async {
    try {
      CustomWidgets.showLoader();

      final response = await DioClient().put(
        ApiUrls.updateCaliforniaPositionDailyRate,
        payload,
      );

      Get.back();

      if (response != null && response.statusCode == 200) {
        // final data = response.data;

        // // Check if `isPoDeducted` is true for any position
        // final updatedPositions = data['toggledPositions'] as List;
        // if (updatedPositions.isNotEmpty) {
        //   bool poDedcuted = updatedPositions.first['newState'];
        //   if (poDedcuted) {
        //     isPoDeducted.value = poDedcuted;
        //     // log('PO accepted for all positions.');
        //     update();
        //   }
        // }
      }
    } catch (error) {
      log("Error $error");
    }
  }

  Future<void> hitSendPOPageUrlApi({
    required String eventID,
    required String contractorId,
    required List<Map<String, dynamic>> positions,
  }) async {
    // CustomWidgets.showLoader();

    try {
      final response = await DioClient().post(
        ApiUrls.sendPoPageUrlV3,
        {
          "eventId": eventID,
          "contractorId": contractorId,
          "positions": positions
        },
      );

      // Get.back();

      if (response != null && response.statusCode == 200) {
        final data = response.data;

        CustomWidgets.successSnackBar(content: "${data['message']}");

        // Check if `isPoAccepted` is true for any position
        final updatedPositions = data['updatedPositions'] as List;
        if (updatedPositions.isNotEmpty) {
          bool poLinkSend = updatedPositions.first['isPoLinkSend'];

          if (poLinkSend) {
            isPoLinkSend.value = poLinkSend;
            // log('PO accepted for all positions.');
            update();
          }
        }
        update();
      }
    } catch (error) {
      Get.back();
      CustomWidgets.errorSnackBar(content: "Failed to update PO.");
    }
  }

  Future<void> hitAddPOData({
    required Map<String, dynamic> payload,
  }) async {
    CustomWidgets.showLoader();

    try {
      final response = await DioClient().post(
        ApiUrls.addPOData,
        payload,
      );

      // Get.back();

      if (response != null && response.statusCode == 200) {
        // final data = response.data;

        // CustomWidgets.successSnackBar(content: "${data['message']}");

        // // Check if `isPoAccepted` is true for any position
        // final updatedPositions = data['updatedPositions'] as List;
        // if (updatedPositions.isNotEmpty) {
        //   bool poLinkSend = updatedPositions.first['isPoLinkSend'];

        //   if (poLinkSend) {
        //     isPoLinkSend.value = poLinkSend;
        //     // log('PO accepted for all positions.');
        //     update();
        //   }
        // }
        // update();
      }
    } catch (error) {
      Get.back();
      CustomWidgets.errorSnackBar(content: "Failed to update PO.");
    } finally {
      CustomWidgets.hideLoader();
    }
  }

  Future<bool> updateSavedPOStatus(
      {required String eventID,
      required String contractorId,
      Map<String, dynamic>? payload,
      bool isLoading = true}) async {
    if (isLoading) {
      CustomWidgets.showLoader();
    }

    try {
      final response = await DioClient().patch(
        "${ApiUrls.updateSavedPOStatus}?eventId=$eventID&contractorId=$contractorId",
        payload ?? {"platform": "app", "status": "seen"},
      );

      if (response != null && response.statusCode == 200) {
        // Handle successful response
        return true;
      } else {
        CustomWidgets.errorSnackBar(
            content: response?.data['message'] ?? "Failed to update PO.");
      }
      return false;
    } catch (error) {
      log("Error $error");
      return false;
      // CustomWidgets.errorSnackBar(content: "Failed to update PO.");
    } finally {
      if (isLoading) {
        CustomWidgets.hideLoader();
      }
    }
  }

  Future<bool> updatePoPaymentScheduledStatus({
    required String poId,
    Map<String, dynamic>? payload,
  }) async {
    CustomWidgets.showLoader();

    try {
      final response = await DioClient().patch(
        "${ApiUrls.poPaymentScheduledStatus}?POId=$poId",
        payload,
      );

      if (response != null && response.statusCode == 200) {
        // Handle successful response
        return true;
      }
      return false;
    } catch (error) {
      log("Error $error");
      return false;
      // CustomWidgets.errorSnackBar(content: "Failed to update PO.");
    } finally {
      CustomWidgets.hideLoader();
    }
  }

  Future<void> hitSendSOWPageUrlApi({
    required String eventID,
    required String contractorId,
    required List<Map<String, dynamic>> positions,
  }) async {
    // CustomWidgets.showLoader();

    try {
      final response = await DioClient().post(
        ApiUrls.sendSowPageUrlV3,
        {
          "eventId": eventID,
          "contractorId": contractorId,
          "positions": positions
        },
      );

      // Get.back();

      if (response != null && response.statusCode == 200) {
        final data = response.data;

        // Check if `isPoAccepted` is true for any position
        final updatedPositions = data['updatedPositions'] as List;
        if (updatedPositions.isNotEmpty) {
          bool poLinkSend = updatedPositions.first['isPoLinkSend'] ?? false;

          if (poLinkSend) {
            isPoLinkSend.value = poLinkSend;
            // log('PO accepted for all positions.');
            update();
          }
        }
        update();

        await CustomWidgets.successSnackBar(content: "${data['message']}");
      }
    } catch (error) {
      Get.back();
      CustomWidgets.errorSnackBar(content: "Failed to update PO.");
    }
  }

  hitPoDetailApi(contractorId) async {
    isDataLoading.value = true;
    try {
      CustomWidgets.showLoader();
      await DioClient()
          .get(
              "${ApiUrls.getEventContractorDetailsForPoV6}?eventId=$eventId&contractorId=$contractorId")
          .then((value) {
        CustomWidgets.hideLoader();
        if (value != null) {
          var response = SingleResponse<SowDetailModel>.fromJson(
              value.data, (json) => SowDetailModel.fromJson(json));
          sowDetailModel.value = response.data ?? SowDetailModel();

          // // Check californiaContractorPO_SOW from terms
          // isCaliforniaEvent.value = sowDetailModel
          //         .value.eventDetails?.terms?.californiaContractorPO_SOW ??
          //     false;

          positionData.clear();
          for (PositionDataModel positionDatas
              in (sowDetailModel.value.positionData ?? [])) {
            isPOAccepted.value =
                sowDetailModel.value.positionData!.first.isPoAccepted!;

            isPoLinkSend.value = positionDatas.isPoLinkSend!;
            isCaliforniaEvent.value = sowDetailModel
                    .value.eventDetails?.terms?.californiaContractorPO_SOW ??
                false;
            isPoAutoAccepted.value =
                sowDetailModel.value.positionData!.first.isPoAutoAccepted!;
            isPORejected.value =
                sowDetailModel.value.positionData!.first.isPoRejected!;
            isPORegenerated.value =
                sowDetailModel.value.positionData!.first.isPORegenerated!;
            isPoDeducted.value =
                sowDetailModel.value.positionData!.first.isPoDeduct!;
            positionData.add(positionDatas);
          }
        }
        sowDetailModel.refresh();
      });
    } finally {
      isDataLoading.value = false;
    }
  }

  getRetrievePositionLogsApi(String positionId) async {
    CustomWidgets.showLoader();
    await DioClient()
        .get(
            "${ApiUrls.retrievePositionLogs}?positionId=$positionId&onlyTimeFields=true")
        .then((value) {
      // Get.back();
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = ListResponse<SessionLogsModel>.fromJson(
            value.data, (json) => SessionLogsModel.fromJson(json));
        if (response.data != null) {
          sessionPositionLogs.clear();
          sessionPositionLogs.value = response.data ?? [];
          showSessionLogsDialog();
        } else {
          CustomWidgets.errorSnackBar(
              content: response.message ?? "No logs found");
        }
      } else {
        CustomWidgets.errorSnackBar(content: "No logs found");
      }
    });
  }

  hitsendGenerateSowForEventApi(
      {eventId,
      required List<SessionData> sessionData,
      required EventData eventDetails,
      required Map<String, List<PositionsDetails>> sessionPositions}) async {
    CustomWidgets.showLoader();

    // final eventDetails = eventData!;
    final terms = eventDetails.terms!;
    final eventTimeZone = eventDetails.eventTimeZone!;
    // final SessionData sessionData = sessionData;

    List<Map<String, dynamic>> payloadPositions = [];
    payloadPositions.clear();
    for (var session in sessionData) {
      if (sessionPositions[session.sId!] != null) {
        final sessionId = session.sId!;
        final positions = sessionPositions[sessionId] ?? [];

        for (var model in positions) {
          // Check if the model has an assigned contractor
          var contractorId = model.assignedContractor?.id ?? "";
          if (contractorId.isNotEmpty) {
            // Calculate rate from model
            num rate =
                model.updatedContractorRate ?? model.contractorRate ?? 0.0;
            double hours = 0;
            double overT = 0;
            double overF = 0;
            bool afterFullTime = true;
            double totalBreakHours = 0;

            // Calculate Break 1 duration
            DateTime? break1 = DateTime.tryParse(model.firstBreak ?? "");
            DateTime? break1In =
                DateTime.tryParse(model.afterFirstBreakIn ?? "");
            if (break1 != null && break1In != null) {
              final difference =
                  break1In.difference(break1).inMilliseconds.abs();
              totalBreakHours += difference / (1000 * 60 * 60);
            }

            // Calculate Break 2 duration
            DateTime? break2 = DateTime.tryParse(model.secondBreak ?? "");
            DateTime? break2In =
                DateTime.tryParse(model.afterSecondBreakIn ?? "");
            if (break2 != null && break2In != null) {
              final difference =
                  break2In.difference(break2).inMilliseconds.abs();
              totalBreakHours += difference / (1000 * 60 * 60);
            }

            // Calculate hours from timeIn and timeOut
            if (model.timeIn == "TBD" && model.timeOut == "TBD") {
              hours = model.numberOfHours?.toDouble() ?? 0;
            } else {
              String localTimeIn = CustomWidgets.utcToTimezoneDateAndTime(
                  model.timeIn!, eventTimeZone);
              String localTimeOut = CustomWidgets.utcToTimezoneDateAndTime(
                  model.timeOut!, eventTimeZone);

              final timeDiffData = Calculator.calculateTimeDiffNew(
                localTimeIn,
                localTimeOut,
                model.selectOption ?? "",
                terms: terms,
                isHalfday: model.isHalfdayHours?.value ?? false,
              );

              hours = (timeDiffData['timeDiff'] ?? 0) - totalBreakHours;
              overT = timeDiffData['overtime'] ?? 0;
              overF = timeDiffData['overtimeHalfDay'] ?? 0;
              afterFullTime = timeDiffData['afterFullTime'] ?? true;
            }

            // Calculate totalSowAmount
            double estimate = Calculator.calcEstimate(
              terms,
              rate.toDouble(),
              hours,
              afterFullTime: afterFullTime,
              overT: overT,
              overtimeForHalfDay: overF,
              position: model,
            );

            var contractorId = model.assignedContractor?.id ?? "";
            if (contractorId.isNotEmpty) {
              payloadPositions.add({
                "contractorId": model.assignedContractor,
                "id": model.sId,
                "totalSowAmount": estimate.toStringAsFixed(2),
              });
            }
          }
        }
      }
    }
    // log("Payload Positions: $payloadPositions");

    await DioClient().put(
      "${ApiUrls.sendGenerateSowForEvent}?eventId=$eventId",
      {"positions": payloadPositions},
    ).then((value) async {
      Get.back();
      if (value != null) {
        if (value.data['success'] == true) {
          CustomWidgets.successSnackBar(content: "Sow Generated successfully.");
          // WidgetsBinding.instance.addPostFrameCallback((_) {
          // hitGetActionRequiredDetailApi(eventId, isEventsTab: true);
          // Get.back();
          // });
          // hitGetActionRequiredDetailApi(eventId).then((value) {
          //   Get.back();
          // });
        }
      }
    });
  }

  void showSessionLogsDialog() {
    // final submittedEventsController = Get.put(SubmittedEventsController());

    EventData eventData = Get.find<AdminApprovedEventAndPositionsController>()
            .newRequestDetailModel
            .value
            .eventData ??
        EventData();

    showDialog(
        context: Get.context!,
        builder: (context) {
          return Dialog(
            insetPadding: EdgeInsets.zero,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: blackColor,
                border: Border.all(color: pinkColor),
                borderRadius: BorderRadius.circular(5),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CustomText(
                        text: "Logs", textColor: whiteColor, textSize: 16),
                    SizedBox(
                      height: 2.h,
                    ),
                    for (var i = 0; i < sessionPositionLogs.length; i++)
                      if (sessionPositionLogs[i].logsData != null)
                        for (var j = 0;
                            j < sessionPositionLogs[i].logsData!.length;
                            j++)
                          if (sessionPositionLogs[i]
                                  .logsData![j]
                                  .actionByName
                                  .toString()
                                  .isNotEmpty ||
                              sessionPositionLogs[i]
                                      .logsData![j]
                                      .updatedValues !=
                                  null ||
                              sessionPositionLogs[i]
                                      .logsData![j]
                                      .previousValues !=
                                  null)
                            // if (sessionPositionLogs[i]
                            //             .logsData![j]
                            //             .updatedValues !=
                            //         null ||
                            //     sessionPositionLogs[i]
                            //             .logsData![j]
                            //             .previousValues !=
                            //         null)
                            Container(
                              margin: const EdgeInsets.only(
                                  bottom: 8, left: 10, right: 10),
                              padding: const EdgeInsets.all(10),
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: blackColor,
                                border: Border.all(color: pinkColor),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        CustomText(
                                          text:
                                              "Activity by ${sessionPositionLogs[i].logsData![j].actionByName ?? ""} on ${CustomWidgets.formattedStringDateAndTime(sessionPositionLogs[i].logsData![j].activityTime.toString(), false)}",
                                          textColor: whiteColor,
                                          textSize: 10,
                                        ),
                                        ...sessionPositionLogs[i]
                                                .logsData![j]
                                                .updatedValues
                                                ?.toJson()
                                                .entries
                                                .where((entry) {
                                              final key = entry.key;
                                              final updatedValue = entry.value;
                                              final previousValue =
                                                  sessionPositionLogs[i]
                                                      .logsData![j]
                                                      .previousValues
                                                      ?.toJson()[key];

                                              // Only allow Strings or values you know how to handle
                                              final isAllowedType =
                                                  updatedValue is String ||
                                                      updatedValue is num;
                                              return isAllowedType &&
                                                  (previousValue != null ||
                                                      updatedValue != null);
                                            }).map((entry) {
                                              final key = entry.key;
                                              final updatedValue = entry.value;
                                              final previousValue =
                                                  sessionPositionLogs[i]
                                                      .logsData![j]
                                                      .previousValues
                                                      ?.toJson()[key];

                                              String formattedPrevious;
                                              String formattedUpdated;
                                              if (key == 'mealPenalty') {
                                                formattedPrevious =
                                                    (previousValue != null &&
                                                            previousValue
                                                                .toString()
                                                                .trim()
                                                                .isNotEmpty)
                                                        ? '$previousValue'
                                                        : 'N/A';
                                                formattedUpdated =
                                                    (updatedValue != null &&
                                                            updatedValue
                                                                .toString()
                                                                .trim()
                                                                .isNotEmpty)
                                                        ? '$updatedValue'
                                                        : 'N/A';
                                              } else if (key == 'oT' ||
                                                  key == 'dT' ||
                                                  key == 'mealPenaltyHours' ||
                                                  key == 'TBD') {
                                                formattedPrevious =
                                                    (previousValue != null &&
                                                            previousValue
                                                                .toString()
                                                                .trim()
                                                                .isNotEmpty)
                                                        ? '$previousValue hours'
                                                        : 'N/A';
                                                formattedUpdated =
                                                    (updatedValue != null &&
                                                            updatedValue
                                                                .toString()
                                                                .trim()
                                                                .isNotEmpty)
                                                        ? '$updatedValue hours'
                                                        : 'N/A';
                                              } else {
                                                formattedPrevious =
                                                    (previousValue != null &&
                                                            previousValue
                                                                .toString()
                                                                .trim()
                                                                .isNotEmpty)
                                                        ? CustomWidgets
                                                            .utcToTimezone(
                                                            previousValue
                                                                .toString(),
                                                            eventData
                                                                    .eventTimeZone ??
                                                                "",
                                                          )
                                                        : 'N/A';
                                                formattedUpdated =
                                                    (updatedValue != null &&
                                                            updatedValue
                                                                .toString()
                                                                .trim()
                                                                .isNotEmpty)
                                                        ? CustomWidgets
                                                            .utcToTimezone(
                                                            updatedValue
                                                                .toString(),
                                                            eventData
                                                                    .eventTimeZone ??
                                                                "",
                                                          )
                                                        : 'N/A';
                                              }

                                              return CustomText(
                                                text:
                                                    "* $key - $formattedPrevious → $formattedUpdated",
                                                textColor: whiteColor,
                                                textSize: 10,
                                              );
                                            }).toList() ??
                                            [],
                                      ],
                                    ),
                                  ),
                                  if (sessionPositionLogs[i]
                                          .logsData?[j]
                                          .updatedValues
                                          ?.qrGeneratedTime ??
                                      false)
                                    Padding(
                                      padding: const EdgeInsets.only(left: 8.0),
                                      child: Image.asset(
                                        'assets/images/qr-code.png',
                                        height: 2.5.h,
                                        color: whiteColor,
                                      ),
                                    )
                                ],
                              ),
                            ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: CustomButton(
                        onTap: () {
                          Get.back();
                        },
                        color: pinkColor,
                        title: "Close",
                      ),
                    )
                  ],
                ),
              ),
            ),
          );
        });
  }

  @override
  void onClose() {
    // Clear data when controller is disposed
    positionDataList.clear();
    positionData.clear();
    super.onClose();
  }
}
