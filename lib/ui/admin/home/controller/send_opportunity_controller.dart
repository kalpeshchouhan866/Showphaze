import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/contractor.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/network/model/opportunity_conflict_model.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class SendOpportunityController extends GetxController {
  var contractorsSearchList = <Contractor>[].obs;
  var allcontractors = <Contractor>[].obs;
  var selectedContractorsList = <Contractor>[].obs;
  var holdDownBookingList = <HoldDownAndScheduleContractor>[].obs;
  var scheduledConflictList = <HoldDownAndScheduleContractor>[].obs;
  var warningContractor = <WarningContractor>[].obs;
  var positionIdList = <PositionsDetails>[].obs;
  var newRequestPositionDetailsList = <PositionsDetails>[].obs;

  var previousEventId = ''.obs;

  var adminMessageController = TextEditingController().obs;

  hitSendOpportunityToMulPosition({
    required String eventId,
    required String sessionId,
    required List<Map<String, dynamic>> opportunityData,
  }) async {
    holdDownBookingList.clear();
    scheduledConflictList.clear();
    warningContractor.clear();

    previousEventId.value = eventId;

    // Construct the payload
    Map<String, dynamic> payload = {
      "opportunityData": opportunityData,
    };

    String url = "${ApiUrls.sendOpportunityToMulSessions}?eventId=$eventId";

    // WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
    CustomWidgets.showLoader();
    // });
    try {
      await DioClient().put(url, payload).then((value) {
        CustomWidgets.hideLoader();
        if (value != null) {
          log("Response: ${value.data}");

          var responseData = value.data;
          var message = responseData['message'] ?? "";
          var isConflict = responseData['isConflict'] ?? [];
          if (isConflict == true ||
              responseData['warnings'] != null ||
              responseData['holdDownContractors'] != null ||
              responseData['scheduledConflict'] != null) {
            HoldDownAndScheduleBooking? holdDownBookingData;
            HoldDownAndScheduleBooking? scheduledConflictData;
            OpportunityWarning? warningData;

            if (responseData['holdDownContractors'] != null &&
                responseData['holdDownContractors'] is Map<String, dynamic>) {
              holdDownBookingData = HoldDownAndScheduleBooking.fromJson(
                  responseData['holdDownContractors']);
            }

            if (responseData['scheduledConflict'] != null &&
                responseData['scheduledConflict'] is Map<String, dynamic>) {
              scheduledConflictData = HoldDownAndScheduleBooking.fromJson(
                  responseData['scheduledConflict']);
            }
            if (responseData['warnings'] != null &&
                responseData['warnings'] is Map<String, dynamic>) {
              warningData =
                  OpportunityWarning.fromJson(responseData['warnings']);
            }

            if (holdDownBookingData?.contractors != null) {
              holdDownBookingList
                  .addAll(holdDownBookingData?.contractors ?? []);
            }

            if (warningData?.contractors != null) {
              warningContractor.addAll(warningData?.contractors ?? []);
            }

            if (scheduledConflictData?.contractors != null) {
              scheduledConflictList
                  .addAll(scheduledConflictData?.contractors ?? []);
            }

            final hasWarning = warningData?.contractors?.isNotEmpty ?? false;
            final hasHoldDown =
                holdDownBookingData?.contractors?.isNotEmpty ?? false;
            final hasScheduleConflict =
                scheduledConflictData?.contractors?.isNotEmpty ?? false;
            bool isBothConfilct = hasHoldDown && hasScheduleConflict;

            // *** HELPER FUNCTION TO FILTER PAYLOAD BY POSITION IDS ***
            Map<String, dynamic> filterPayloadByPositionIds(
                List<String?> positionIds) {
              final filteredOpportunityData = opportunityData.where((item) {
                final itemPositionId = item['positionId'];
                return positionIds.contains(itemPositionId);
              }).toList();

              return {"opportunityData": filteredOpportunityData};
            }

            // Callback functions for individual "Send Anyway" buttons
            onScheduledConflictSendCallback(
                List<HoldDownAndScheduleContractor> conflictList) {
              Get.back();

              // Extract position IDs from conflict list
              final positionIds =
                  conflictList.map((c) => c.positionId).toList();

              // Filter original payload
              List<Map<String, dynamic>> filteredPositions =
                  opportunityData.where((item) {
                return positionIds.contains(item['positionId']);
              }).toList();

              hitSendOpportunityAnywayMulPosition(
                eventId: eventId,
                sessionId: sessionId,
                opportunityData: filteredPositions,
              );
            }

            onWarningSendCallback(List<WarningContractor> warningList) {
              Get.back();

              // Extract position IDs from warning list
              final positionIds = warningList.map((w) => w.positionId).toList();

              // Filter original payload
              List<Map<String, dynamic>> filteredPositions =
                  opportunityData.where((item) {
                return positionIds.contains(item['positionId']);
              }).toList();

              hitSendOpportunityAnywayMulPosition(
                eventId: eventId,
                sessionId: sessionId,
                opportunityData: filteredPositions,
              );
            }

            onHoldDownSendCallback(
                List<HoldDownAndScheduleContractor> holdDownList) {
              Get.back();

              // Extract position IDs from hold down list
              final positionIds =
                  holdDownList.map((h) => h.positionId).toList();

              // Filter original payload
              List<Map<String, dynamic>> filteredPositions =
                  opportunityData.where((item) {
                return positionIds.contains(item['positionId']);
              }).toList();

              hitSendOpportunityAnywayMulPosition(
                eventId: eventId,
                sessionId: sessionId,
                opportunityData: filteredPositions,
              );
            }

            if (hasWarning && !hasHoldDown && !hasScheduleConflict) {
              // Only warning
              CustomAlertDialog.showOpportunitySendConflictAlert(
                eventId: eventId,
                sessionId: sessionId,
                warning: warningData,
                onTap: () {},
                onRefereshClick: () {
                  Get.back();
                  hitSendOpportunityToMulPosition(
                      eventId: eventId,
                      sessionId: sessionId,
                      opportunityData: opportunityData);
                },
                onScheduledConflictSend: onScheduledConflictSendCallback,
                onWarningSend: onWarningSendCallback,
                onHoldDownSend: onHoldDownSendCallback,
                holdDownContractors: holdDownBookingData,
                scheduledConflict: scheduledConflictData,
                isOnlyWarning: true,
                isBothConfilct: isBothConfilct,
              );
            } else if (hasHoldDown || hasScheduleConflict) {
              // Schedule conflict or hold down exists
              CustomAlertDialog.showOpportunitySendConflictAlert(
                eventId: eventId,
                sessionId: sessionId,
                warning: warningData,
                onRefereshClick: () {
                  Get.back();
                  hitSendOpportunityToMulPosition(
                      eventId: eventId,
                      sessionId: sessionId,
                      opportunityData: opportunityData);
                },
                isBothConfilct: isBothConfilct,
                onTap: () {
                  List<Map<String, dynamic>> opportunities =
                      selectedContractorsList.map((contractor) {
                    return {
                      "contractorId": contractor.id,
                      "response": {
                        "pending": true,
                        "applied": false,
                        "declined": false
                      }
                    };
                  }).toList();

                  final combineList = [
                    ...holdDownBookingList,
                    ...scheduledConflictList
                  ];

                  // Create the payload for multiple positions
                  List<Map<String, dynamic>> positions =
                      combineList.map((positionId) {
                    return {
                      "sessionId": sessionId,
                      "positionId": positionId.positionId,
                      "opportunities": opportunities,
                      if (adminMessageController.value.text.isNotEmpty)
                        "adminMessage": adminMessageController.value.text,
                    };
                  }).toList();

                  Get.back();
                  hitSendOpportunityAnywayMulPosition(
                    eventId: eventId,
                    sessionId: sessionId,
                    opportunityData: positions,
                  );
                },
                onScheduledConflictSend: onScheduledConflictSendCallback,
                onWarningSend: onWarningSendCallback,
                onHoldDownSend: onHoldDownSendCallback,
                holdDownContractors: holdDownBookingData,
                scheduledConflict: scheduledConflictData,
                isOnlyWarning: false,
              );
            } else {
              // No conflicts or warnings
              CustomWidgets.successSnackBar(content: message);
              contractorsSearchList.clear();
              selectedContractorsList.clear();
            }
          } else {
            // No conflicts or warnings
            CustomWidgets.successSnackBar(content: message);
            contractorsSearchList.clear();
            selectedContractorsList.clear();
          }
        }
      });
    } catch (error) {
      log("Error sending opportunity data: $error");
    }
  }

  void hitSendOpportunityAnywayMulPosition({
    required String eventId,
    required String sessionId,
    required List<Map<String, dynamic>> opportunityData,
  }) async {
    CustomWidgets.showLoader();

    Map<String, dynamic> payload = {
      "opportunityData": opportunityData,
    };

    String url = "${ApiUrls.sendOpportunityAnywayMulSessions}?eventId=$eventId";
    try {
      // Make the PUT request with the correctly formatted payload
      await DioClient().put(url, payload).then((value) {
        CustomWidgets.hideLoader();
        if (value != null && value.statusCode == 200) {
          var responseData = value.data;
          if (responseData['success'] == true) {
            var message = responseData['message'] ?? "";
            CustomWidgets.successSnackBar(content: message);
            contractorsSearchList.clear();
            selectedContractorsList.clear();
            holdDownBookingList.clear();
            scheduledConflictList.clear();
          } else {
            CustomWidgets.errorSnackBar(content: responseData['message']);
          }
        }
      });
    } catch (error) {
      log("Error sending opportunity data: $error");
    }
  }

  Future<bool> hitInviteContractorAPi(Map<String, dynamic> payload,
      {String? sessionId,
      String? eventId,
      String? positionId,
      bool? isMultipleOpportunity}) async {
    CustomWidgets.showLoader();

    bool result = false;
    await DioClient()
        .post(ApiUrls.addInviteContractor, payload)
        .then((value) async {
      // CustomWidgets.hideLoader();
      Get.back();
      if (value != null && value.statusCode == 201) {
        var responseData = value.data;

        if (responseData['success'] == true) {
          result = true;
          var message = responseData['message'] ?? "";
          CustomWidgets.successSnackBar(content: message);
          final id = responseData["contractor"]["_id"];
          Map<String, dynamic> opportunities = {
            "contractorId": id,
            "response": {"pending": true, "applied": false, "declined": false}
          };

          List<Map<String, dynamic>> positions =
              positionIdList.map((positionIds) {
            return {
              "positionId":
                  isMultipleOpportunity == true ? positionIds.sId : positionId,
              "sessionId": sessionId,
              "opportunities": [opportunities],
              if (adminMessageController.value.text.isNotEmpty)
                "adminMessage": adminMessageController.value.text,
            };
          }).toList();
          Map<String, dynamic> payload = {
            "sessionId": sessionId,
            "positionId": positionId,
            "opportunities": [opportunities],
            if (adminMessageController.value.text.isNotEmpty)
              "adminMessage": adminMessageController.value.text,
          };
          await hitSendOpportunityToMulPosition(
              eventId: eventId ?? "",
              sessionId: sessionId ?? "",
              opportunityData: positions.isNotEmpty
                  ? positions
                  : [payload]); // Send as a list
        } else {
          CustomWidgets.errorSnackBar(content: responseData['message']);
        }
      }
    });
    return result;
  }

  // Fetch positions for a specific session
  Future<void> hitGetSessionPositions(String sessionId) async {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      CustomWidgets.showLoader();
    });
    try {
      final response = await DioClient()
          .get("${ApiUrls.getSessionPositionsV3}/$sessionId")
          .timeout(const Duration(seconds: 30));

      if (response != null && response.statusCode == 200) {
        CustomWidgets.hideLoader();
        var responseData = SingleResponse<RequestPositionData>.fromJson(
          response.data,
          (json) => RequestPositionData.fromJson(json),
        );

        if (responseData.success ?? false) {
          newRequestPositionDetailsList.clear();
          newRequestPositionDetailsList.value =
              responseData.data?.positions ?? [];
          update();
          log('hitGetSessionPositions: Successfully fetched positions for session $sessionId');
        } else {
          CustomWidgets.errorSnackBar(content: responseData.message.toString());
        }
      } else {}
    } catch (e) {
      log('Error fetching positions for session $sessionId: $e');
    } finally {
      CustomWidgets.hideLoader();
    }
  }

  @override
  void onClose() {
    // Dispose of TextEditingController
    adminMessageController.value.dispose();

    // Clear all reactive lists
    contractorsSearchList.clear();
    allcontractors.clear();
    selectedContractorsList.clear();
    holdDownBookingList.clear();
    scheduledConflictList.clear();
    warningContractor.clear();
    positionIdList.clear();
    newRequestPositionDetailsList.clear();

    // Reset reactive string
    previousEventId.value = '';

    // Call parent onClose
    super.onClose();
  }
}
