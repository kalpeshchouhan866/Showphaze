import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/event_logs_model.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class AdminApprovedEventLogsController extends GetxController {
  // Add your properties and methods here
  var actionRequiredEventLogsList = <EventLogsModel>[].obs;

  hitGetActionRequiredEventLogsApi({required String eventId}) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      actionRequiredEventLogsList.clear();

      CustomWidgets.showLoader();
    });
    await DioClient()
        .get("${ApiUrls.getLogsOfSpecificEvent}/$eventId")
        .then((value) {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = SingleResponse<EventLogsData>.fromJson(
            value.data, (json) => EventLogsData.fromJson(json));
        actionRequiredEventLogsList.value = response.data?.logsData ?? [];
        actionRequiredEventLogsList.sort((a, b) {
          return b.activityTime?.compareTo(a.activityTime ?? '') ?? 0;
        });
        // requestLogsList.value = response.data?.logsData ?? [];
      }
    });
  }

  void initializeSessionControllerData(
      {required List<PositionsDetails> allPositions,
      required EventData eventData,
      required List<TextEditingController> contractorActualStartControllers,
      required List<TextEditingController> clientActualStartControllers,
      required List<TextEditingController> contractorActualEndControllers,
      required List<TextEditingController> clientActualEndControllers,
      required List<TextEditingController> contractorOtControllers,
      required List<TextEditingController> clientOtControllers,
      required List<TextEditingController> contractorDtControllers,
      required List<TextEditingController> clientDtControllers,
      required List<TextEditingController> contractorPenaltyHoursControllers,
      required List<TextEditingController> clientPenaltyHoursControllers,
      required List<TextEditingController> contractorInBreak1Controllers,
      required List<TextEditingController> clientInBreak1Controllers,
      required List<TextEditingController> contractorOutBreak1Controllers,
      required List<TextEditingController> clientOutBreak1Controllers,
      required List<TextEditingController> contractorInBreak2Controllers,
      required List<TextEditingController> clientInBreak2Controllers,
      required List<TextEditingController> contractorOutBreak2Controllers,
      required List<TextEditingController> clientOutBreak2Controllers,
      required List<TextEditingController> clientMidnightOtControllers,
      required List<TextEditingController> contractorMidnightOtControllers,
      required List<TextEditingController> noteControllers,
      required RxList<String> contractorMealPenalty,
      required RxList<String> clientMealPenalty,
      required Function calculatePositionTotal}) {
    try {
      debugPrint("initializeSessionControllerData");


        contractorActualStartControllers = List.generate(
            allPositions.length,
            (index) => TextEditingController(
                text: CustomWidgets.utcToTimezone(
                        allPositions[index].contractorActualStart != null
                            ? allPositions[index]
                                    .contractorActualStart
                                    ?.trim() ??
                                ""
                            : allPositions[index].assignedContractor != null
                                ? allPositions[index].timeIn?.trim() ?? ""
                                : "",
                        eventData.eventTimeZone!)
                    .trim()));
        clientActualStartControllers = List.generate(
            allPositions.length,
            (index) => TextEditingController(
                text: CustomWidgets.utcToTimezone(
                        allPositions[index].actualStart != null
                            ? allPositions[index].actualStart?.trim() ?? ""
                            : allPositions[index].assignedContractor != null
                                ? allPositions[index].timeIn?.trim() ?? ""
                                : "",
                        eventData.eventTimeZone!)
                    .trim()));
        contractorActualEndControllers = List.generate(
            allPositions.length,
            (index) => TextEditingController(
                text: CustomWidgets.utcToTimezone(
                    allPositions[index].contractorActualEnd != null
                        ? allPositions[index].contractorActualEnd?.trim() ?? ""
                        : allPositions[index].assignedContractor != null
                            ? allPositions[index].timeOut?.trim() ?? ""
                            : "",
                    eventData.eventTimeZone!)));
        clientActualEndControllers = List.generate(
            allPositions.length,
            (index) => TextEditingController(
                text: CustomWidgets.utcToTimezone(
                    allPositions[index].actualEnd != null
                        ? allPositions[index].actualEnd?.trim() ?? ""
                        : allPositions[index].assignedContractor != null
                            ? allPositions[index].timeOut?.trim() ?? ""
                            : "",
                    eventData.eventTimeZone!)));
        contractorOtControllers = List.generate(
          allPositions.length,
          (index) {
            if (allPositions[index].assignedContractor != null) {
              final positionTotal = calculatePositionTotal(allPositions[index],
                  eventData.eventTimeZone ?? "UTC", eventData.terms,
                  isContractor: true);
              return TextEditingController(
                text: allPositions[index].contractorOT?.trim() ??
                    positionTotal["otHour"]?.toString() ??
                    '',
              );
            } else {
              return TextEditingController(
                text: allPositions[index].contractorOT?.trim() ?? '',
              );
            }
          },
        );
        clientOtControllers = List.generate(
          allPositions.length,
          (index) {
            if (allPositions[index].assignedContractor != null) {
              final positionTotal = calculatePositionTotal(allPositions[index],
                  eventData.eventTimeZone ?? "UTC", eventData.terms);
              return TextEditingController(
                text: allPositions[index].oT?.trim() ??
                    positionTotal["otHour"]?.toString() ??
                    '',
              );
            } else {
              return TextEditingController(
                text: allPositions[index].oT?.trim() ?? '',
              );
            }
          },
        );

        contractorDtControllers = List.generate(
          allPositions.length,
          (index) {
            if (allPositions[index].assignedContractor != null) {
              final positionTotal = calculatePositionTotal(allPositions[index],
                  eventData.eventTimeZone ?? "UTC", eventData.terms,
                  isContractor: true);
              return TextEditingController(
                text: allPositions[index].contractorDT?.trim() ??
                    positionTotal["dtHours"]?.toString() ??
                    '',
              );
            } else {
              return TextEditingController(
                text: allPositions[index].contractorDT?.trim() ?? '',
              );
            }
          },
        );
        clientMidnightOtControllers = List.generate(
          allPositions.length,
          (index) {
            if (allPositions[index].assignedContractor != null) {
              final positionTotal = calculatePositionTotal(allPositions[index],
                  eventData.eventTimeZone ?? "UTC", eventData.terms,
                  isContractor: true);
              return TextEditingController(
                text: allPositions[index].actualMidnightOT?.trim() ??
                    positionTotal["actualMidnightOT"]?.toString() ??
                    '',
              );
            } else {
              return TextEditingController(
                text: allPositions[index].actualMidnightOT?.trim() ?? '',
              );
            }
          },
        );
        contractorMidnightOtControllers = List.generate(
          allPositions.length,
          (index) {
            if (allPositions[index].assignedContractor != null) {
              final positionTotal = calculatePositionTotal(allPositions[index],
                  eventData.eventTimeZone ?? "UTC", eventData.terms,
                  isContractor: true);
              return TextEditingController(
                text: allPositions[index].contractorActualMidnightOT?.trim() ??
                    positionTotal["actualMidnightOT"]?.toString() ??
                    '',
              );
            } else {
              return TextEditingController(
                text: allPositions[index].contractorActualMidnightOT?.trim() ??
                    '',
              );
            }
          },
        );
        clientDtControllers = List.generate(
          allPositions.length,
          (index) {
            if (allPositions[index].assignedContractor != null) {
              final positionTotal = calculatePositionTotal(allPositions[index],
                  eventData.eventTimeZone ?? "UTC", eventData.terms);
              return TextEditingController(
                text: allPositions[index].dT?.trim() ??
                    positionTotal["dtHours"]?.toString() ??
                    '',
              );
            } else {
              return TextEditingController(
                text: allPositions[index].dT?.trim() ?? '',
              );
            }
          },
        );
        contractorPenaltyHoursControllers = List.generate(
            allPositions.length,
            (index) => TextEditingController(
                text: allPositions[index].contractorMealPenalty == 'Yes'
                    ? allPositions[index].contractorMealPenaltyHours
                    : '1'));
        clientPenaltyHoursControllers = List.generate(
            allPositions.length,
            (index) => TextEditingController(
                text: allPositions[index].mealPenalty == 'Yes'
                    ? allPositions[index].mealPenaltyHours
                    : '1'));
        contractorInBreak1Controllers = List.generate(
            allPositions.length,
            (index) => TextEditingController(
                text: CustomWidgets.utcToTimezone(
                    allPositions[index].contractorFirstBreak?.trim() ?? '',
                    eventData.eventTimeZone!)));
        clientInBreak1Controllers = List.generate(
            allPositions.length,
            (index) => TextEditingController(
                text: CustomWidgets.utcToTimezone(
                    allPositions[index].firstBreak?.trim() ?? '',
                    eventData.eventTimeZone!)));
        contractorOutBreak1Controllers = List.generate(
            allPositions.length,
            (index) => TextEditingController(
                text: CustomWidgets.utcToTimezone(
                    allPositions[index].contractorAfterFirstBreakIn?.trim() ??
                        '',
                    eventData.eventTimeZone!)));
        clientOutBreak1Controllers = List.generate(
            allPositions.length,
            (index) => TextEditingController(
                text: CustomWidgets.utcToTimezone(
                    allPositions[index].afterFirstBreakIn?.trim() ?? '',
                    eventData.eventTimeZone!)));
        contractorInBreak2Controllers = List.generate(
            allPositions.length,
            (index) => TextEditingController(
                text: CustomWidgets.utcToTimezone(
                    allPositions[index].contractorSecondBreak?.trim() ?? '',
                    eventData.eventTimeZone!)));
        clientInBreak2Controllers = List.generate(
            allPositions.length,
            (index) => TextEditingController(
                text: CustomWidgets.utcToTimezone(
                    allPositions[index].secondBreak?.trim() ?? '',
                    eventData.eventTimeZone!)));
        contractorOutBreak2Controllers = List.generate(
            allPositions.length,
            (index) => TextEditingController(
                text: CustomWidgets.utcToTimezone(
                    allPositions[index].contractorAfterSecondBreakIn?.trim() ??
                        '',
                    eventData.eventTimeZone!)));
        clientOutBreak2Controllers = List.generate(
            allPositions.length,
            (index) => TextEditingController(
                text: CustomWidgets.utcToTimezone(
                    allPositions[index].afterSecondBreakIn?.trim() ?? '',
                    eventData.eventTimeZone!)));
        noteControllers = List.generate(
            allPositions.length,
            (index) =>
                TextEditingController(text: allPositions[index].notes ?? ''));
        contractorMealPenalty.value = List.generate(allPositions.length,
            (index) => allPositions[index].contractorMealPenalty ?? "No");
        clientMealPenalty.value = List.generate(allPositions.length,
            (index) => allPositions[index].mealPenalty ?? "No");

    } catch (e) {
      debugPrint("Error in initializeSessionControllerData: $e");
    }
  }
}
