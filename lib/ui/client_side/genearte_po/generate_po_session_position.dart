import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/session_positions_model.dart';
import 'package:showphaze/ui/admin/widget/over_night_icon.dart';
import 'package:showphaze/ui/client_side/home/controller/submitted_event_controller.dart';
import 'package:showphaze/utils/keyboard_dismiss_on_tap.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import '../../../../network/model/new_request_details_position_list.dart';
import '../../admin/home/approved_events/helpers/position_header_helper.dart';

import '../../../services/js_calculator_service.dart';
import '../../admin/home/approved_events/helpers/session_info_widget_helper.dart';

class GeneratePOSessionPositionsDetailScreen extends StatefulWidget {
  const GeneratePOSessionPositionsDetailScreen({super.key});

  @override
  State<GeneratePOSessionPositionsDetailScreen> createState() =>
      _GeneratePOSessionPositionsDetailScreenState();
}

class _GeneratePOSessionPositionsDetailScreenState
    extends State<GeneratePOSessionPositionsDetailScreen> {
  final submittedEventsController = Get.find<SubmittedEventsController>();
  late RxBool showOTDTSeparately;
  Set<String> dismissedTooLowWarnings = {};
  bool _hasUpdatedRates = false;

  late SessionPositionsNewModel sessionModel;
  Map<String, Map<String, double>> positionCalculations = {};
  Map<String, TextEditingController> preferredRateControllers = {};
  Map<String, TextEditingController> notesControllers = {};
  Map<String, Timer?> debounceTimers = {};
  bool _isCalculating = false;
  Map<String, bool> expandedStates = {};
  Map<String, bool> dateExpansionStates = {};

  @override
  void initState() {
    super.initState();
    sessionModel = Get.arguments['sessionModel'] as SessionPositionsNewModel;
    showOTDTSeparately = Get.arguments['showOTDTSeparately'] as RxBool;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _calculatePositions();
    });
  }

  @override
  void dispose() {
    for (var controller in preferredRateControllers.values) {
      controller.dispose();
    }
    for (var controller in notesControllers.values) {
      controller.dispose();
    }
    for (var timer in debounceTimers.values) {
      timer?.cancel();
    }
    super.dispose();
  }

  Future<void> _calculatePositions() async {
    if (_isCalculating) return;
    _isCalculating = true;

    positionCalculations.clear();
    CustomWidgets.showLoader();

    try {
      await submittedEventsController.hitGetSessionPositions(
        sessionModel.sId ?? '',
        showLoader: false,
      );

      var positions = submittedEventsController
          .newRequestPositionDetailsList.value
          .where((position) => position.isBackupPosition != true)
          .toList();

      for (var positionsDetails in positions) {
        // Initialize controllers
        preferredRateControllers[positionsDetails.sId ?? ''] =
            TextEditingController(
                text: positionsDetails.clientPreferredRate?.toString() ?? '');
        notesControllers[positionsDetails.sId ?? ''] =
            TextEditingController(text: positionsDetails.clientNotes ?? '');

        expandedStates[positionsDetails.sId ?? ''] = false;

        _calculateSinglePosition(positionsDetails);
      }
    } catch (e) {
      print('Error calculating positions: $e');
    } finally {
      CustomWidgets.hideLoader();
      _isCalculating = false;
      if (mounted) {
        setState(() {});
      }
    }
  }

  void _calculateSinglePosition(var positionsDetails) {
    var eventData =
        submittedEventsController.newRequestDetailModel.value.eventData;

    String? timeIn = positionsDetails.timeIn;
    String? timeOut = positionsDetails.timeOut;

    double? clientPreferredRate =
        positionsDetails.clientPreferredRate?.toDouble() ?? 0;

    double hoursDifferenceBreak1 = 0.0;
    DateTime? break1 = DateTime.tryParse(positionsDetails.firstBreak ?? "");

    DateTime? break1In =
        DateTime.tryParse(positionsDetails.afterFirstBreakIn ?? "");
    if (break1 != null && break1In != null) {
      int differencebreak1 = break1In.difference(break1).inMilliseconds;
      int absoluteDifference1 = differencebreak1.abs();
      if (positionsDetails.selectOption != "meal provided" &&
          positionsDetails.selectOption != "NA") {
        hoursDifferenceBreak1 = absoluteDifference1 / (1000 * 60 * 60);
      }
    }

    if (positionsDetails.timeIn == "TBD" || positionsDetails.timeOut == "TBD") {
      if (positionsDetails.numberOfHours! > 5) {
        if (positionsDetails.selectOption != "meal provided" &&
            positionsDetails.selectOption != "NA") {
          hoursDifferenceBreak1 = 1;
        }
      }
    }

    bool isFullDay = positionsDetails.positionData.isFullDay ?? false;
    bool isHalfDay = (positionsDetails.isHalfdayHours?.value ?? false)
        ? (positionsDetails.positionTerms?.clientHalfDayInc ??
            eventData?.terms?.clientHalfDayInc ??
            false)
        : false;
    bool isHourlyRate = positionsDetails.positionTerms?.clientHourlyRate ??
        eventData?.terms?.clientHourlyRate ??
        false;

    Map<String, double> estimates =
        JsCalculatorService.instance.calcFullAndOtEstimateJs(
      halfDayHours: (isFullDay && !isHalfDay && !isHourlyRate)
          ? 0
          : (positionsDetails.positionTerms?.termsForClient ?? false)
              ? positionsDetails.positionTerms?.halfDayHours
              : eventData?.terms?.halfDayHours,
      halfDayHoursData:
          (positionsDetails.positionTerms?.termsForClient ?? false)
              ? positionsDetails.positionTerms?.halfDayHours
              : eventData?.terms?.halfDayHours,
      fullDayHours: (positionsDetails.positionTerms?.termsForClient ?? false)
          ? positionsDetails.positionTerms?.fullDayHours
          : eventData?.terms?.fullDayHours,
      overTimeHours: (positionsDetails.positionTerms?.termsForClient ?? false)
          ? positionsDetails.positionTerms?.overTimeHours
          : eventData?.terms?.overTimeHours,
      appliedRate: clientPreferredRate?.toDouble() ?? 0,
      timeIn: timeIn,
      timeOut: timeOut,
      eventTimezone: eventData?.eventTimeZone,
      numberOfHours: positionsDetails.numberOfHours?.toDouble(),
      isHalfDay: isHalfDay,
      isHourlyRate: isHourlyRate,
      firstBreak: hoursDifferenceBreak1.toInt(),
    );

    positionCalculations[positionsDetails.sId ?? ''] = {
      'fullTimeEstimate': estimates["fullTimeEstimate"] ?? 0,
      'overTimeEstimate': estimates["overTimeEstimate"] ?? 0,
      'totalEstimate': estimates["totalEstimate"] ?? 0,
    };
  }

  void _onPreferredRateChanged(String positionId, String value) {
    debounceTimers[positionId]?.cancel();
    debounceTimers[positionId] = Timer(const Duration(milliseconds: 800), () {
      _updatePreferredRate(positionId, value);
    });
  }

  void _onNotesChanged(String positionId, String value) {
    debounceTimers['notes_$positionId']?.cancel();
    debounceTimers['notes_$positionId'] =
        Timer(const Duration(milliseconds: 800), () {
      _updateNotes(positionId, value);
    });
  }

  // Future<void> _updatePreferredRate(String positionId, String value) async {
  //   if (value.isEmpty) return;
  //   CustomWidgets.showLoader();
  //   try {
  //     await DioClient().put(
  //       ApiUrls.addClientPreferredRate,
  //       {
  //         "Ids": [
  //           {"Id": positionId, "clientPreferredRate": value}
  //         ]
  //       },
  //     );
  //     CustomWidgets.hideLoader();
  //     // Update local position data and recalculate
  //     var positions =
  //         submittedEventsController.newRequestPositionDetailsList.value;
  //     var position = positions.firstWhere((p) => p.sId == positionId);
  //     position.clientPreferredRate = double.tryParse(value)?.toInt();

  //     if (mounted) {
  //       setState(() {
  //         _calculateSinglePosition(position);
  //       });
  //     }
  //   } catch (e) {
  //     CustomWidgets.hideLoader();
  //     CustomWidgets.errorSnackBar(content: 'Failed to update preferred rate');
  //   }
  // }

  // Future<void> _updateNotes(String positionId, String value) async {
  //   CustomWidgets.showLoader();
  //   try {
  //     await DioClient().put(
  //       ApiUrls.addClientPreferredRate,
  //       {
  //         "Ids": [
  //           {"Id": positionId, "clientNotes": value}
  //         ]
  //       },
  //     );
  //     CustomWidgets.hideLoader();
  //     // Update local position data
  //     var positions =
  //         submittedEventsController.newRequestPositionDetailsList.value;
  //     var position = positions.firstWhere((p) => p.sId == positionId);
  //     position.clientNotes = value;
  //   } catch (e) {
  //     CustomWidgets.hideLoader();
  //     CustomWidgets.errorSnackBar(content: 'Failed to update notes');
  //   }
  // }

  Map<String, List<PositionsDetails>> groupByDate(
      List<PositionsDetails> positionDataList) {
    final Map<String, List<PositionsDetails>> groupedMap = {};

    for (var model in positionDataList) {
      String startDate = model.startDate ?? "";

      if (!groupedMap.containsKey(startDate)) {
        groupedMap[startDate] = [];
      }

      groupedMap[startDate]?.add(model);
    }

    return groupedMap;
  }

  Future<void> _updatePreferredRate(String positionId, String value) async {
    if (value.isEmpty) return;

    CustomWidgets.showLoader();

    final success = await submittedEventsController.updateClientPreferredRate(
        positionId, value);

    CustomWidgets.hideLoader();

    if (success) {
      _hasUpdatedRates = true;
      var position = submittedEventsController
          .newRequestPositionDetailsList.value
          .firstWhere((p) => p.sId == positionId);

      if (mounted) {
        setState(() {
          dismissedTooLowWarnings.remove(positionId);
          _calculateSinglePosition(position);
        });
      }
    } else {
      CustomWidgets.errorSnackBar(content: 'Failed to update preferred rate');
    }
  }

  Future<void> _updateNotes(String positionId, String value) async {
    CustomWidgets.showLoader();

    final success = await submittedEventsController.updateClientNotes(
      positionId,
      value,
    );

    CustomWidgets.hideLoader();

    if (!success) {
      CustomWidgets.errorSnackBar(content: 'Failed to update notes');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomWidgets.noAppBar(),
      body: KeyboardDismissOnTap(
        child: CustomBackgroundContainer(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Column(
              children: [
                CommonToolBar(
                  onBackClick: () {
                    Get.back(result: _hasUpdatedRates); // Return the flag
                  },
                ),
                SizedBox(height: 2.h),
                // CustomText(
                //   text: sessionModel.sessionName ?? "Session Details",
                //   textColor: whiteColor,
                //   fontWeight: FontWeight.w500,
                //   textSize: 16,
                // ),
                // SizedBox(height: 1.h),
                // CustomText(
                //   text:
                //       "Start from ${CustomWidgets.formattedStringDateTimeWithFormatIOS(
                //     sessionModel.sessionStart ?? "",
                //     "E MM/dd/yyyy",
                //   )} - Ends at ${CustomWidgets.formattedStringDateTimeWithFormatIOS(
                //     sessionModel.sessionEnd ?? "",
                //     "E MM/dd/yyyy",
                //   )}",
                //   textColor: whiteColor.withAlpha(180),
                //   fontWeight: FontWeight.w300,
                //   textSize: 11,
                // ),
                SessionInfoWidgetHelper.buildCompleteSessionInfo(
                    eventName: submittedEventsController.eventName.value ?? "",
                    sessionName: sessionModel.sessionName ?? "",
                    positionsCount: sessionModel.positionsCount ?? 0,
                    shiftCount: sessionModel.shiftCount ?? 0,
                    startDate: sessionModel.sessionStart ?? "",
                    endDate: sessionModel.sessionEnd ?? "",
                    eventVenue:
                        submittedEventsController.eventVenue.value ?? "",
                    venueCity: submittedEventsController.venueCity.value ?? "",
                    venueState:
                        submittedEventsController.venueState.value ?? ""),
                // Column(
                //   mainAxisAlignment: MainAxisAlignment.center,
                //   crossAxisAlignment: CrossAxisAlignment.center,
                //   children: [
                //     CustomText(
                //       text: submittedEventsController.newRequestDetailModel
                //               .value.eventData!.eventName ??
                //           "",
                //       textColor: whiteColor,
                //     ),
                //     CustomText(
                //       text: "(${sessionModel.sessionName})",
                //       fontWeight: FontWeight.w300,
                //       textColor: greenColor,
                //     )
                //   ],
                // ),
                SizedBox(height: 2.h),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    CustomText(
                      text: "Positions",
                      textColor: whiteColor,
                      textSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ],
                ),
                SizedBox(height: 1.h),
                Expanded(
                  child: Obx(() {
                    var positions = submittedEventsController
                        .newRequestPositionDetailsList.value;

                    if (positions.isEmpty) {
                      return const Center(
                        child: CustomText(
                          text: "No Positions Available",
                          textColor: whiteColor,
                          textSize: 12,
                        ),
                      );
                    }

                    final groupedPositions = groupByDate(positions);
                    List<String> sortedDates = groupedPositions.keys.toList()
                      ..sort();

                    return ListView.builder(
                      shrinkWrap: true,
                      itemCount: sortedDates.length,
                      itemBuilder: (context, index) {
                        String currentDate = sortedDates[index];
                        List<PositionsDetails> datePositions =
                            groupedPositions[currentDate] ?? [];

                        datePositions.sort((a, b) {
                          int nameComp = (a.positionName ?? '')
                              .compareTo(b.positionName ?? '');
                          if (nameComp != 0) return nameComp;

                          return (a.positionOrder ?? 0)
                              .compareTo(b.positionOrder ?? 0);
                        });

                        bool isExpanded =
                            dateExpansionStates[currentDate] ?? true;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PositionHeaderHelper.buildDateExpansionHeader(
                              date: currentDate,
                              isExpanded: isExpanded,
                              onTap: () {
                                setState(() {
                                  dateExpansionStates[currentDate] =
                                      !isExpanded;
                                });
                              },
                            ),
                            SizedBox(height: 1.h),
                            if (isExpanded)
                              ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: datePositions.length,
                                itemBuilder: (context, posIndex) {
                                  return _buildPositionCard(
                                      datePositions[posIndex]);
                                },
                              ),
                            if (isExpanded) SizedBox(height: 1.h),
                          ],
                        );
                      },
                    );
                  }),
                ),
                // _buildTotalsSection(),
                // SizedBox(height: 2.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPositionCard(var position) {
    final calculations = positionCalculations[position.sId ?? ''];

    if (calculations == null) {
      return const SizedBox.shrink();
    }

    double fullTimeEstimate = calculations['fullTimeEstimate'] ?? 0;
    double overTimeEstimate = calculations['overTimeEstimate'] ?? 0;
    double totalEstimate = calculations['totalEstimate'] ?? 0;

    // Get expansion state, default to false if not found
    final isExpanded = expandedStates[position.sId ?? ''] ?? false;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        border: Border.all(color: whiteColor),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          text: "${position.positionName ?? ""}"
                              "${position.positionOrder != null && position.positionOrder != 0 ? " -${position.positionOrder}" : ""}",
                          // text: position.positionName ?? "",
                          textColor: whiteColor,
                          textSize: 10,
                        ),
                        CustomText(
                          text: CustomWidgets.formattedStringDates(
                              position.startDate ?? ""),
                          textColor: whiteColor,
                          textSize: isTab() ? 10 : 8,
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            if (position.timeIn == "TBD" ||
                                position.timeOut == "TBD")
                              CustomText(
                                text:
                                    " TBD (${position.numberOfHours ?? ""} Hours) ",
                                textColor: whiteColor,
                                textSize: isTab() ? 10 : 8,
                              )
                            else
                              CustomText(
                                text:
                                    "${CustomWidgets.utcToTimezone(position.timeIn ?? "", submittedEventsController.newRequestDetailModel.value.eventData?.eventTimeZone ?? "")} - ${CustomWidgets.utcToTimezone(position.timeOut ?? "", submittedEventsController.newRequestDetailModel.value.eventData?.eventTimeZone ?? "")}",
                                textColor: whiteColor,
                                textSize: isTab() ? 10 : 8,
                              ),
                            SizedBox(
                              width: 2.w,
                            ),
                            if (position.overNightShift == true)
                              const OverNightIcon()
                          ],
                        ),
                        SizedBox(height: 1.5.h),
                        Row(
                          children: [
                            const CustomText(
                              text: "Breaks: ",
                              textColor: whiteColor,
                              textSize: 10,
                            ),
                            Column(
                              children: [
                                if ((position.timeIn == "TBD" &&
                                        position.timeOut == "TBD") &&
                                    (position.numberOfHours?.toInt())! > 5 &&
                                    position.selectOption
                                        .toString()
                                        .toLowerCase()
                                        .contains("1 hour walk away"))
                                  CustomText(
                                    text: "1 Hour Break" ?? "",
                                    textColor: whiteColor,
                                    textSize: isTab() ? 10 : 9,
                                  )
                                else
                                  CustomText(
                                    text:
                                        "${CustomWidgets.utcToTimezone(position.firstBreak ?? "", submittedEventsController.eventTimeZone.value ?? "UTC")} - ${CustomWidgets.utcToTimezone(position.afterFirstBreakIn ?? "", submittedEventsController.eventTimeZone.value ?? "UTC")}" ??
                                            "",
                                    textColor: whiteColor,
                                    textSize: isTab() ? 10 : 8,
                                  ),
                                // if(model.secondBreak != null)
                                // CustomText(
                                //   text:
                                //       "${CustomWidgets.utcToTimezone(model.secondBreak ?? "", submittedEventsController.eventTimeZone.value ?? "UTC")} - ${CustomWidgets.utcToTimezone(model.afterSecondBreakIn ?? "", submittedEventsController.eventTimeZone.value ?? "UTC")}" ?? "",
                                //   textColor: whiteColor,
                                //   textSize: isTab() ? 10 : 8,
                                // ),
                              ],
                            )
                          ],
                        ),
                        Row(
                          children: [
                            const CustomText(
                              text: "MP/WA: ",
                              textColor: whiteColor,
                              textSize: 10,
                            ),
                            CustomText(
                              text: position.selectOption
                                      .toString()
                                      .toLowerCase()
                                      .contains("na")
                                  ? "NA"
                                  : position.selectOption
                                          .toString()
                                          .toLowerCase()
                                          .contains("1 hour walk away")
                                      ? "WA"
                                      : "MP",
                              textColor: whiteColor,
                              textSize: 10,
                            ),
                          ],
                        )
                      ],
                    ),
                  ],
                ),

                // Expandable content section
                Visibility(
                  visible: isExpanded,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Divider(
                        color: pinkColor,
                        height: 2.h,
                      ),

                      // Existing preferred rate and notes section - always visible
                      Row(
                        children: [
                          Expanded(
                            flex: 5,
                            child: Row(
                              children: [
                                const Flexible(
                                  flex: 2,
                                  child: CustomText(
                                    text: "Preferred Rate: ",
                                    textColor: pinkColor,
                                    textSize: 10,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                Flexible(
                                  flex: 1,
                                  child: CustomTextField(
                                    textColor: whiteColor,
                                    controller: preferredRateControllers[
                                        position.sId ?? '']!,
                                    // inputFormatters: [
                                    //   FilteringTextInputFormatter.digitsOnly,
                                    // ],
                                    textInputAction: TextInputAction.done,
                                    height: 4.h,
                                    hintText: "Rate ",
                                    borderColor: whiteColor,
                                    borderRadius: 5,
                                    textInputType:
                                        const TextInputType.numberWithOptions(
                                            decimal: true, signed: true),
                                    onChanged: (value) {
                                      _onPreferredRateChanged(
                                          position.sId ?? '', value!);
                                    },
                                  ),
                                ),
                                if (_isRateTooLow(
                                        position,
                                        preferredRateControllers[
                                                position.sId ?? '']!
                                            .text) &&
                                    !dismissedTooLowWarnings.contains(
                                        position.sId ??
                                            '')) // Add this condition
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.black,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: pinkColor),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const CustomText(
                                          text: "Too Low",
                                          textColor: whiteColor,
                                          textSize: 8,
                                          fontWeight: FontWeight.w500,
                                        ),
                                        const SizedBox(width: 4),
                                        GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              dismissedTooLowWarnings.add(
                                                  position.sId ??
                                                      ''); // Add this
                                            });
                                          },
                                          child: const Icon(
                                            Icons.close,
                                            color: whiteColor,
                                            size: 15,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 1.h),
                      Row(
                        children: [
                          Expanded(
                            flex: 5,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Flexible(
                                  flex: 2,
                                  child: CustomText(
                                    text: "Notes: ",
                                    textColor: pinkColor,
                                    textSize: 10,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                Flexible(
                                  flex: 3,
                                  child: CustomTextField(
                                    textColor: whiteColor,
                                    controller:
                                        notesControllers[position.sId ?? '']!,
                                    textInputType: TextInputType.text,
                                    textInputAction: TextInputAction.done,
                                    height: 4.h,
                                    hintText: "Enter notes",
                                    borderColor: whiteColor,
                                    borderRadius: 5,
                                    onChanged: (value) {
                                      _onNotesChanged(
                                          position.sId ?? '', value!);
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 1.h),
                      Divider(
                        color: pinkColor,
                        height: 2.h,
                      ),
                      // Estimate section - always visible
                      Obx(() {
                        return !showOTDTSeparately.value
                            ? Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const CustomText(
                                        text: "Estimate:  ",
                                        textColor: pinkColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      CustomText(
                                        text:
                                            "\$${totalEstimate.toStringAsFixed(2)}",
                                        textColor: greenColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const CustomText(
                                        text: "PR+20% S.C: ",
                                        textColor: pinkColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      CustomText(
                                        text:
                                            "\$${(totalEstimate * 1.2).toStringAsFixed(2)}",
                                        textColor: greenColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      )
                                    ],
                                  ),
                                ],
                              )
                            : Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const CustomText(
                                        text: "OT/DT : ",
                                        textColor: pinkColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      CustomText(
                                        text:
                                            "\$${overTimeEstimate.toStringAsFixed(2)}",
                                        textColor: greenColor,
                                        textSize: 9.5,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const CustomText(
                                        text: "PR+20% S.C: ",
                                        textColor: pinkColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      CustomText(
                                        text:
                                            "\$${(totalEstimate * 1.2).toStringAsFixed(2)}",
                                        textColor: greenColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      )
                                    ],
                                  ),
                                ],
                              );
                      }),
                      if (showOTDTSeparately.value)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const CustomText(
                                  text: "Estimate(exc. OT/DT): ",
                                  textColor: pinkColor,
                                  textSize: 9,
                                  fontWeight: FontWeight.w400,
                                ),
                                CustomText(
                                  text:
                                      "\$${fullTimeEstimate.toStringAsFixed(2)}",
                                  textColor: greenColor,
                                  textSize: 9.5,
                                  fontWeight: FontWeight.w400,
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const CustomText(
                                  text: "Estimate(inc. OT/DT): ",
                                  textColor: pinkColor,
                                  textSize: 9,
                                  fontWeight: FontWeight.w400,
                                ),
                                CustomText(
                                  text: "\$${totalEstimate.toStringAsFixed(2)}",
                                  textColor: greenColor,
                                  textSize: 9.5,
                                  fontWeight: FontWeight.w400,
                                ),
                              ],
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 1.h),
          // Add the expand/collapse button at the bottom
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: pinkColor,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(5),
                bottomRight: Radius.circular(5),
              ),
            ),
            child: InkWell(
              onTap: () {
                setState(() {
                  expandedStates[position.sId ?? ''] = !isExpanded;
                });
              },
              child: Center(
                child: Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: appColor,
                  size: 24,
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  bool _isRateTooLow(var position, String preferredRateText) {
    if (preferredRateText.isEmpty) return false;

    final preferredRate = double.tryParse(preferredRateText) ?? 0;
    final defaultRate = position.positionData.defaultRate?.toDouble() ??
        position.defaultRate?.toDouble() ??
        0;

    if (defaultRate == 0) return false;

    // Check if preferred rate is lower than 90% of default rate (10% lower)
    final threshold = defaultRate * 0.9;
    return preferredRate < threshold;
  }
}
