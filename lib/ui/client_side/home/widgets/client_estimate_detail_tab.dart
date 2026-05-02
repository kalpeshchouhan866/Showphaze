import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/ui/admin/widget/contractor_list.dart';
import 'package:showphaze/utils/calculationInbackgroundTask.dart';
import 'package:showphaze/network/model/configured_estimate_model.dart';
import 'package:showphaze/network/model/estimate_response_model.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart'
    as NewRequestDetailModel;
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/utils/calculator.dart';
import 'package:showphaze/ui/admin/widget/client_estimate_print.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/client_side/home/controller/client_config_controller.dart';
import 'package:showphaze/ui/client_side/home/controller/client_estimate_controller.dart';
import 'package:showphaze/ui/client_side/home/controller/submitted_event_controller.dart';
import 'package:showphaze/ui/home/notesOneToOne/controller/notes_controller.dart';
import 'package:showphaze/ui/home/notesOneToOne/controller/notes_message_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_event_name_venue_widget.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_switch.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../../../services/api_service.dart';
import '../../../../services/js_calculator_service.dart';
import '../../../admin/home/controller/non_taxable_charge_controller.dart';
import '../../../admin/home/widgets/non_taxable_charges_widget.dart';
import '../../genearte_po/po_generate_screen.dart';

class ClientEstimateDetailTab extends StatefulWidget {
  final String sId;
  final bool isFromApprovedEvent;
  const ClientEstimateDetailTab(
      {super.key, required this.sId, this.isFromApprovedEvent = false});

  @override
  State<ClientEstimateDetailTab> createState() =>
      _ClientEstimateDetailTabState();
}

class _ClientEstimateDetailTabState extends State<ClientEstimateDetailTab> {
  // final NonTaxableChargeController nonTaxableChargeController =
  //     Get.put(NonTaxableChargeController());
  bool _isLoading = false;
  bool _isLoadingDepositInvoice = false;
  final submittedEventsController = Get.put(SubmittedEventsController());
  final clientConfigController = Get.put(ClientConfigController());
  final clientEstimateController = Get.put(ClientEstimateController());
  final notesController = Get.find<NotesController>();
  final notesMessageController = Get.put(NotesMessageController());
  final halfDayIncrementController = TextEditingController(text: "3");
  var showHourlyRateForClient = false.obs;
  var showHalfDayForClient = false.obs;

  @override
  void initState() {
    super.initState();
    initializeData();
    // Initialize toggles based on terms
    // nonTaxableChargeController.fetchNonTaxableCharges(
    //   eventId: widget.sId,
    // );
    _initializeTermsToggles();
  }

  void initializeData() async {
    await clientConfigController.hitGetAllDepositInvoiceApi(widget.sId);
  }

  void _initializeTermsToggles() {
    final estimate =
        clientConfigController.getSubmittedLatestConfigEstimate.isNotEmpty
            ? clientConfigController
                .getSubmittedLatestConfigEstimate[
                    clientEstimateController.selectedConfigIndex.value]
                .estimate
            : null;

    if (estimate?.terms != null) {
      showHourlyRateForClient.value =
          estimate?.terms?.clientHourlyRate ?? false;

      showHalfDayForClient.value = estimate?.terms?.clientHalfDayInc ?? false;

      // Set half day increment amount
      if (showHalfDayForClient.value) {
        // You may need to get this from the position data or estimate
        halfDayIncrementController.text = "3"; // Default or from estimate
      }
    }
  }

  @override
  void didUpdateWidget(ClientEstimateDetailTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    _initializeTermsToggles();
  }

  String getSessionString({required List<PositionsDetails>? positions}) {
    if (positions == null || positions.isEmpty) return "0 Positions - 0 Shifts";

    int shift = positions.length;
    Set<String> uniquePositionNames = {};

    for (var pos in positions) {
      uniquePositionNames.add(pos.positionName ?? "");
    }

    int positionCount = uniquePositionNames.length;

    return "$positionCount ${positionCount > 1 ? "Positions" : "Position"} - "
        "$shift ${shift > 1 ? "Shifts" : "Shift"}";
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // final selectedIndex = clientEstimateController.selectedConfigIndex.value;
      final latestConfigEstimate =
          clientConfigController.getSubmittedLatestConfigEstimate;
      final estimate = (latestConfigEstimate.isNotEmpty &&
              clientEstimateController.selectedConfigIndex.value <=
                  latestConfigEstimate.length)
          ? latestConfigEstimate[
                  clientEstimateController.selectedConfigIndex.value]
              .estimate
          : null;
      NewRequestDetailModel.NewRequestDetailModel model =
          submittedEventsController.newRequestDetailModel.value;
      // Return early if estimate is null
      // if (estimate == null) {
      //   return Center(child: CircularProgressIndicator());
      // }

      // Get current configuration from the estimate
      final currentConfig = clientEstimateController.currentConfig;
      final configSessionIds = currentConfig?.sessionId ?? [];

      // Filter sessions based on current config's session IDs
      final filteredSessions = (estimate?.sessions ?? [])
          .where((session) => configSessionIds.contains(session.id))
          .toList();

      double overallRegularEstimate = 0.0;
      double overallOvertimeEstimate = 0.0;
      double overallDoubleTimeEstimate = 0.0;

      clientConfigController.sessionTotals =
          filteredSessions.fold<Map<String, Map<String, double>>>(
        {},
        (acc, session) {
          double sessionRegularTotal = 0.0;
          double sessionOvertimeTotal = 0.0;
          double sessionDoubleTimeTotal = 0.0;

          for (var position in (session.positions ?? [])) {
            final timeIn = position.timeIn!;
            final timeOut = position.timeOut!;

            // final timeDiffData =
            //     (position.timeIn != null && position.timeOut != null)
            //         ? Calculator.calculateTimeDiffNew(
            //             timeIn,
            //             timeOut,
            //             position.selectOption ?? "",
            //             terms: estimate?.terms,
            //             isHalfday: position.isHalfdayHours,
            //           )
            //         : {};

            // double timeDiff =
            //     (position.timeIn == "TBD" && position.timeOut == "TBD")
            //         ? position.numberOfHours?.toDouble() ?? 0
            //         : timeDiffData['timeDiff'] ?? 0.0;

            // final estimateMap = Calculator.calcEstimateFOROTDT(
            //   estimate?.terms ?? Terms(),
            //   (position.estimateAppliedRate != null &&
            //           position.estimateAppliedRate != 0)
            //       ? position.estimateAppliedRate
            //       : position.positionData?.defaultRate,
            //   timeDiff,
            //   afterFullTime: timeDiffData['afterFullTime'] ?? true,
            //   overT: (position.isHalfdayHours ?? false)
            //       ? timeDiffData['overtimeHalfDay'] ?? 0
            //       : timeDiffData['overtime'] ?? 0,
            //   isHalfDay: position.isHalfdayHours,
            //   // overtimeForHalfDay: timeDiffData['overtimeHalfDay'] ?? 0,
            //   position: position,
            // );

            double hoursDifferenceBreak = 0.0;
            DateTime? break1 = DateTime.tryParse(position.firstBreak ?? "");
            DateTime? break1In =
                DateTime.tryParse(position.afterFirstBreakIn ?? "");

            if (break1 != null && break1In != null) {
              int differencebreak = break1In.difference(break1).inMilliseconds;
              int absoluteDifference = differencebreak.abs();

              if (position.selectOption != "meal provided" &&
                  position.selectOption != "NA") {
                hoursDifferenceBreak = absoluteDifference / (1000 * 60 * 60);
              }
            }

            // Handle TBD cases
            if (position.timeIn == "TBD" || position.timeOut == "TBD") {
              if ((position.numberOfHours ?? 0) > 5) {
                if (position.selectOption != "meal provided" &&
                    position.selectOption != "NA") {
                  hoursDifferenceBreak = 1;
                }
              }
            }

            // Get client rate
            num? clientRate = (position.estimateAppliedRate != null &&
                    position.estimateAppliedRate != 0.0 &&
                    position.estimateAppliedRate != 0)
                ? position.estimateAppliedRate
                : position.positionData?.defaultRate ?? 0;

            // dynamic clientRate = position.estimateAppliedRate ?? 0;

            bool isFullDay = position.positionData.isFullDay ?? false;
            bool isHalfDay = (position.isHalfdayHours?.value ?? false)
                ? (position.positionTerms?.clientHalfDayInc ??
                    estimate?.terms?.clientHalfDayInc ??
                    false)
                : false;
            bool isHourlyRate = position.positionTerms?.clientHourlyRate ??
                estimate?.terms?.clientHourlyRate ??
                false;
            // Use JS calculation
            Map<String, double> estimateMap =
                JsCalculatorService.instance.calcFullAndOtEstimateJs(
              halfDayHours: (isFullDay && !isHourlyRate && !isHalfDay)
                  ? 0
                  : (position.positionTerms?.termsForClient ?? false)
                      ? position.positionTerms?.halfDayHours
                      : estimate?.terms?.halfDayHours,
              halfDayHoursData:
                  (position.positionTerms?.termsForClient ?? false)
                      ? position.positionTerms?.halfDayHours
                      : estimate?.terms?.halfDayHours,
              fullDayHours: (position.positionTerms?.termsForClient ?? false)
                  ? position.positionTerms?.fullDayHours
                  : estimate?.terms?.fullDayHours,
              overTimeHours: (position.positionTerms?.termsForClient ?? false)
                  ? position.positionTerms?.overTimeHours
                  : estimate?.terms?.overTimeHours,
              travelDays: position.traveldayDetails,
              isClient: true,
              appliedRate: clientRate?.toDouble() ?? 0.0,
              timeIn: timeIn,
              timeOut: timeOut,
              eventTimezone: model.eventData?.eventTimeZone,
              numberOfHours: position.numberOfHours?.toDouble(),
              isHalfDay: isHalfDay,
              isHourlyRate: isHourlyRate,
              firstBreak: hoursDifferenceBreak.toInt(),
            );

            // overallRegularEstimate += estimateMap["totalEstimate"] ?? 0;
            // overallOvertimeEstimate += estimateMap["overtimeEstimate"] ?? 0;
            // overallDoubleTimeEstimate += estimateMap["doubleTimeEstimate"] ?? 0;

            // sessionRegularTotal += estimateMap["totalEstimate"] ?? 0;
            // sessionOvertimeTotal += estimateMap["overtimeEstimate"] ?? 0;
            // sessionDoubleTimeTotal += estimateMap["doubleTimeEstimate"] ?? 0;
            //   String positionKey = "${sessionId}_${position.sId}";
            // positionWiseTotals[positionKey] = {
            //   "overTime": clientEstimates["otHours"] ?? 0,
            //   "doubleTime": clientEstimates["dtHours"] ?? 0,
            //   "midNightHours": clientEstimates["midnightHours"] ?? 0,
            //   "fullTime": clientEstimates["fullTimeHours"] ?? 0,
            //   "estimateExcOT_DT": clientEstimates["fullTimeEstimate"] ?? 0,
            //   "OT_DT": clientEstimates["overTimeEstimate"] ?? 0,
            //   "estimateIncOT_DT": clientEstimates["totalEstimate"] ?? 0,
            // };

            // Accumulate totals
            overallRegularEstimate += estimateMap["totalEstimate"] ?? 0;
            overallOvertimeEstimate += estimateMap["overTimeEstimate"] ?? 0;
            overallDoubleTimeEstimate += estimateMap["doubleTimeEstimate"] ?? 0;

            sessionRegularTotal += estimateMap["totalEstimate"] ?? 0;
            sessionOvertimeTotal += estimateMap["overTimeEstimate"] ?? 0;
            sessionDoubleTimeTotal += estimateMap["doubleTimeEstimate"] ?? 0;
          }

          final sessionOTDT = sessionOvertimeTotal + sessionDoubleTimeTotal;
          final sessionExcOTDT = sessionRegularTotal - sessionOTDT;
          final sessionIncOTDT = sessionRegularTotal;

          acc[session.id!] = {
            "regular": sessionRegularTotal,
            "totalOTDT": sessionOTDT,
            "totalExcOTDT": sessionExcOTDT,
            "totalIncOTDT": sessionIncOTDT,
          };

          return acc;
        },
      );

      double nonTaxableTotal = (estimate?.nonTaxableCharges ?? [])
          .fold(0, (sum, charge) => sum + charge.nonTaxableAmount);

      double totalEstimate = overallRegularEstimate;

      String taxName = estimate?.tax?.taxName ?? "";
      double vatPercentage = estimate?.tax?.taxValue?.toDouble() ?? 0;
      double vatAmount = (totalEstimate * vatPercentage) /
          100; // Calculate tax ONLY on estimate
      double grandTotal = totalEstimate + vatAmount + nonTaxableTotal;
      double totalOTDT = overallOvertimeEstimate + overallDoubleTimeEstimate;
      double totalExcOTDT = overallRegularEstimate - totalOTDT;
      double totalIncOTDT = overallRegularEstimate;

      clientConfigController.result.value = CalculationResult(
          totalOTDT: totalOTDT,
          totalIncOTDT: totalIncOTDT,
          totalExcOTDT: totalExcOTDT,
          vatAmount: vatAmount,
          contractorTotal: 0,
          totalEstimate: totalEstimate,
          estimatedProfit: 0,
          grandTotal: grandTotal,
          positionEachSessionTotals: clientConfigController.sessionTotals,
          positionWiseOTDTData: {});

      return RefreshIndicator(
        backgroundColor: pinkColor,
        color: whiteColor,
        onRefresh: () async {
          await submittedEventsController
              .hitGetActionRequiredDetailApi(widget.sId);
          // await submittedEventsController
          //     .hitGetSessionsApi();
          submittedEventsController.hitGetSubmittedEstimateApi(
              eventId: widget.sId);
          clientConfigController
              .hitGetSubmittedConfiguredEstimateApi(widget.sId);
          submittedEventsController.hitGetNewRequestEstimateCommentApi();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // if (!widget.isFromApprovedEvent)
              assignCoordinatorWidget(model, widget.isFromApprovedEvent),
              SizedBox(
                height: 1.h,
              ),
              eventInformationWidget(model),
              SizedBox(
                height: 1.h,
              ),
              contactInformationWidget(model),
              SizedBox(
                height: 1.h,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Obx(() {
                    // Build a reordered list: first non-Event Estimate, then Event Estimate, no duplicates
                    // final reorderedConfigs = [
                    //   ...latestConfigEstimate.where((c) =>
                    //       c.estimate?.configurations?.estimateName ==
                    //       "Event Estimate"),
                    //   ...latestConfigEstimate.where((c) =>
                    //       c.estimate?.configurations?.estimateName !=
                    //       "Event Estimate"),
                    // ];
                    // Remove duplicates if any (by configuration name)
                    // final seenNames = <String>{};
                    // final uniqueConfigs = reorderedConfigs.where((c) {
                    //   final name =
                    //       c.estimate?.configurations?.estimateName ?? '';
                    //   if (seenNames.contains(name)) return false;
                    //   seenNames.add(name);
                    //   return true;
                    // }).toList();

                    // final currentTabBarConfig = (uniqueConfigs.isNotEmpty &&
                    //         clientEstimateController.selectedConfigIndex.value <
                    //             uniqueConfigs.length)
                    //     ? uniqueConfigs[
                    //         clientEstimateController.selectedConfigIndex.value]
                    //     : null;
                    // final currentTabBarConfig =
                    //     clientConfigController.getSubmittedLatestConfigEstimate[
                    //         clientEstimateController.selectedConfigIndex.value];
                    // if (uniqueConfigs.isEmpty) {
                    //   return SizedBox.shrink(); // or show a message if you want
                    // }
                    // Build TabBar with unique configs
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IntrinsicWidth(
                          // child: Container(
                          //   padding: const EdgeInsets.all(0),
                          //   decoration: BoxDecoration(
                          //       border: Border.all(color: pinkColor, width: 2),
                          //       borderRadius: BorderRadius.circular(5)),
                          //   child: TabBar(
                          //     isScrollable: true,
                          //     controller: clientEstimateController.configuredEstimateTabController,
                          //     tabs: uniqueConfigs.map((c) {
                          //       final name = c.estimate?.configurations?.estimateName ?? '';
                          //       return Tab(text: name);
                          //     }).toList(),
                          //     indicatorSize: TabBarIndicatorSize.tab,
                          //     onTap: (index) {
                          //       clientEstimateController.updateTabIndex(index);
                          //     },
                          //   ),
                          // ),
                          child: Container(
                            // height: 5.4.h,

                            padding: const EdgeInsets.all(0),
                            decoration: BoxDecoration(
                                border: Border.all(color: pinkColor, width: 2),
                                borderRadius: BorderRadius.circular(5)),
                            child: Row(
                              children: clientConfigController
                                  .getSubmittedLatestConfigEstimate
                                  .asMap()
                                  .entries
                                  .map((entry) {
                                final index = entry.key;
                                final config =
                                    entry.value.estimate?.configurations;
                                final name = config?.estimateName ?? '';
                                final isSelected = clientEstimateController
                                        .selectedConfigIndex.value ==
                                    index;

                                return Expanded(
                                  child: InkWell(
                                    onTap: () {
                                      clientEstimateController
                                          .updateTabIndex(index);
                                      clientConfigController
                                          .updateTabIndex(index);
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                        horizontal: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? clientConfigController.getTabColor(
                                                clientConfigController
                                                    .submittedConfiguredEstimateModel
                                                    .value
                                                    .configurations!
                                                    .firstWhere(
                                                (c) =>
                                                    c.estimateName ==
                                                    config?.estimateName,
                                                orElse: () => Configuration(),
                                              ))
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: Center(
                                        child: CustomText(
                                          text: name,
                                          textColor: isSelected
                                              ? whiteColor
                                              : clientConfigController.getTabColor(
                                                  clientConfigController
                                                      .submittedConfiguredEstimateModel
                                                      .value
                                                      .configurations!
                                                      .firstWhere(
                                                  (c) =>
                                                      c.estimateName ==
                                                      config?.estimateName,
                                                  orElse: () => Configuration(),
                                                )),
                                          textSize: 12,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),

                            //  TabBar(
                            //   isScrollable: isTab() ? false : true,
                            //   tabAlignment: isTab()
                            //       ? TabAlignment.fill
                            //       : TabAlignment.start,
                            //   indicatorSize: TabBarIndicatorSize.tab,
                            //   labelStyle: TextStyle(
                            //       fontSize: isTab() ? 8.sp : 12.sp,
                            //       fontWeight: FontWeight.w500,
                            //       fontFamily: "Kanit"),
                            //   dividerColor: Colors.transparent,
                            //   onTap: (configIndex) {
                            //     clientEstimateController
                            //         .updateTabIndex(configIndex);
                            //     clientConfigController
                            //         .updateTabIndex(configIndex);
                            //   },
                            //   indicator: BoxDecoration(
                            //     color: clientConfigController.getTabColor(
                            //         clientConfigController.currentConfig ??
                            //             Configuration()),
                            //     shape: BoxShape.rectangle,
                            //     borderRadius: BorderRadius.circular(5),
                            //   ),
                            //   labelColor: whiteColor,
                            //   indicatorPadding: const EdgeInsets.all(0),
                            //   padding: const EdgeInsets.all(0),
                            //   unselectedLabelColor: null,
                            //   controller: clientEstimateController
                            //       .configuredEstimateTabController,
                            //   // tabs: uniqueConfigs?.map((config) {
                            //   //       return Tab(
                            //   //         child: Container(
                            //   //           // height: 5.5.h,

                            //   //           decoration: const BoxDecoration(
                            //   //               // color: clientConfigController.getTabColor(config),
                            //   //               ),
                            //   //           padding: const EdgeInsets.all(0),
                            //   //           child: CustomText(
                            //   //             text: estimate?.configurations
                            //   //                     ?.estimateName ??
                            //   //                 "",
                            //   //             // textColor: clientConfigController
                            //   //             //             .selectedConfigIndex
                            //   //             //             .value ==
                            //   //             //         clientConfigController
                            //   //             //             .submittedConfiguredEstimateModel
                            //   //             //             .value
                            //   //             //             .configurations
                            //   //             //             ?.indexOf(config.estimate.configurations)
                            //   //             //     ? whiteColor
                            //   //             //     : clientConfigController
                            //   //             //         .getTabColor(config),
                            //   //             textColor: clientEstimateController
                            //   //                         .selectedConfigIndex
                            //   //                         .value ==
                            //   //                     reorderedConfigs
                            //   //                         .indexOf(config)
                            //   //                 ? whiteColor
                            //   //                 : getTabColor(config.estimate
                            //   //                         ?.configurations ??
                            //   //                     Configurations()),
                            //   //             textSize: 12,
                            //   //           ),
                            //   //         ),
                            //   //       );
                            //   //     }).toList() ??

                            //   //     [],
                            //   tabs: clientConfigController
                            //       .getSubmittedLatestConfigEstimate
                            //       .asMap()
                            //       .entries
                            //       .map((entry) {
                            //     final index = entry.key;
                            //     final config =
                            //         entry.value.estimate?.configurations;
                            //     final name = config?.estimateName ?? '';
                            //     final isSelected = clientEstimateController
                            //             .selectedConfigIndex.value ==
                            //         index;
                            //     return Tab(
                            //         child: Container(
                            //       // height: 5.5.h,

                            //       decoration: const BoxDecoration(),
                            //       padding: const EdgeInsets.all(0),
                            //       child: CustomText(
                            //         text: name,
                            //         // textColor: clientConfigController
                            //         //             .selectedConfigIndex
                            //         //             .value ==
                            //         //         clientConfigController
                            //         //             .submittedConfiguredEstimateModel
                            //         //             .value
                            //         //             .configurations
                            //         //             ?.indexOf(config.estimate.configurations)
                            //         //     ? whiteColor
                            //         //     : clientConfigController
                            //         //         .getTabColor(config),
                            //         textColor: isSelected
                            //             ? whiteColor
                            //             : clientConfigController.getTabColor(
                            //                 clientConfigController
                            //                     .submittedConfiguredEstimateModel
                            //                     .value
                            //                     .configurations!
                            //                     .firstWhere(
                            //                 (c) =>
                            //                     c.estimateName ==
                            //                     config
                            //                         ?.estimateName, // use a unique key here if available like `id`
                            //                 orElse: () => Configuration(),
                            //               )),

                            //         textSize: 12,
                            //       ),
                            //     ));
                            //   }).toList(),
                            // ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: "Status: ",
                                style: TextStyle(
                                  color: whiteColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11.sp,
                                  fontFamily: "Kanit",
                                ),
                              ),
                              TextSpan(
                                text: getCurrentStatusOfEstimate(
                                    clientConfigController.currentConfig ??
                                        Configuration(),
                                    isClient: true),
                                style: TextStyle(
                                  color: greenColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11.sp,
                                  fontFamily: "Kanit",
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (estimate?.poNumber != null &&
                                estimate?.poNumber != "")
                              CustomText(
                                text: "PO Number: ${estimate?.poNumber ?? ""}",
                                textColor: whiteColor,
                                textSize: 10,
                              ),
                            SizedBox(
                              height: 1.w,
                            ),
                            if (estimate?.estimateNumber != null &&
                                estimate?.estimateNumber != "")
                              CustomText(
                                text:
                                    "Estimate Number: ${estimate?.estimateNumber ?? ""}",
                                textColor: whiteColor,
                                textSize: 10,
                              ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const CustomText(
                              text: "Sessions",
                              textColor: whiteColor,
                              textSize: 15,
                            ),
                            SizedBox(
                              height: 1.h,
                            ),
                            Row(
                              children: [
                                const CustomText(
                                  text: 'Show OT/DT Separately',
                                  textColor: whiteColor,
                                  textSize: 12,
                                  fontWeight: FontWeight.w400,
                                ),
                                SizedBox(width: 1.5.w),
                                CustomSwitch(
                                  isActive: clientEstimateController
                                      .showOTDTSeparately.value,
                                  onChanged: (value) {
                                    clientEstimateController
                                        .showOTDTSeparately.value = value;
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),

                        // Use filteredSessions instead of the full sessions list
                        if (filteredSessions.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(15),
                            margin: const EdgeInsets.only(bottom: 15),
                            decoration: BoxDecoration(
                              color: Colors.transparent,
                              border: Border.all(color: pinkColor),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Center(
                              child: Text(
                                "No Sessions Found",
                                style: TextStyle(
                                  color: whiteColor,
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                          ),
                        if (filteredSessions.isNotEmpty)
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: filteredSessions
                                .length, // Use filteredSessions length
                            itemBuilder: (context, index) {
                              final sessionModel = filteredSessions[
                                  index]; // Use filteredSessions

                              return InkWell(
                                onTap: () {
                                  submittedEventsController.sessionId.value =
                                      sessionModel.id ?? "";
                                  Get.toNamed(
                                    Routes.clientSessionInfoScreen,
                                    arguments: {
                                      'startDate': sessionModel.sessionStart,
                                      'endDate': sessionModel.sessionEnd,
                                      "sessionId": sessionModel.id,
                                      'number': 0,
                                      "position": sessionModel.positions,
                                      "eventId": widget.sId,
                                    },
                                  );
                                },
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(15),
                                  margin: const EdgeInsets.only(bottom: 15),
                                  decoration: BoxDecoration(
                                    color: Colors.transparent,
                                    border: Border.all(color: pinkColor),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: CustomText(
                                              text: sessionModel.sessionName ??
                                                  "",
                                              textColor: whiteColor,
                                              textSize: 13,
                                            ),
                                          ),
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Image(
                                                image: const AssetImage(
                                                    "assets/images/ic_star.png"),
                                                height: 2.h,
                                              ),
                                              SizedBox(
                                                width: 2.w,
                                              ),
                                              CustomText(
                                                text: getSessionString(
                                                    positions:
                                                        sessionModel.positions),
                                                textColor:
                                                    submittedEventsController
                                                            .isAllSessionEnable
                                                            .value
                                                        ? whiteColor
                                                        : pinkColor,
                                                fontWeight: FontWeight.w300,
                                                textSize: 12,
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 1.h),
                                      CustomText(
                                        text:
                                            "Start from ${CustomWidgets.formattedStringDateTimeWithFormatIOS(sessionModel.sessionStart ?? "", "E MM/dd/yyyy")} - Ends at ${CustomWidgets.formattedStringDateTimeWithFormatIOS(sessionModel.sessionEnd ?? "", "E MM/dd/yyyy")}",
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w300,
                                        textSize: 10,
                                      ),
                                      SizedBox(height: 1.5.h),
                                      if (!clientEstimateController
                                          .showOTDTSeparately.value)
                                        Obx(
                                          () => Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              CustomText(
                                                text:
                                                    "Total: \$ ${clientConfigController.result.value?.positionEachSessionTotals?[sessionModel.id]?['regular']?.toStringAsFixed(2) ?? "0"}", //widget.approvedEventAndPositionsController!.totalEstimate.toStringAsFixed(2) ?? ""
                                                textColor: whiteColor,
                                                fontWeight: FontWeight.w300,
                                                textSize: 10,
                                              ),
                                              const CustomText(
                                                text: "View Details",
                                                textColor: greenColor,
                                                fontWeight: FontWeight.w700,
                                                underline: true,
                                                textSize: 10,
                                              ),
                                            ],
                                          ),
                                        )
                                      else
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Obx(
                                                  () => CustomText(
                                                    text:
                                                        "Total (exc. OT/DT): \$ ${clientConfigController.result.value?.positionEachSessionTotals?[sessionModel.id]?['totalExcOTDT']?.toStringAsFixed(2) ?? "0"}", //totalExcOTDT.toStringAsFixed(2)
                                                    textColor: whiteColor,
                                                    fontWeight: FontWeight.w300,
                                                    textSize: 10,
                                                  ),
                                                ),
                                                Obx(
                                                  () => CustomText(
                                                    text:
                                                        "OT/DT: \$ ${clientConfigController.result.value?.positionEachSessionTotals?[sessionModel.id]?['totalOTDT']?.toStringAsFixed(2) ?? "0"}", // totalOTDT.toStringAsFixed(2)
                                                    textColor: whiteColor,
                                                    fontWeight: FontWeight.w300,
                                                    textSize: 10,
                                                  ),
                                                ),
                                                Obx(
                                                  () => CustomText(
                                                    text:
                                                        "Total (inc. OT/DT): \$ ${clientConfigController.result.value?.positionEachSessionTotals?[sessionModel.id]?['totalIncOTDT']?.toStringAsFixed(2)}", //widget.approvedEventAndPositionsController!.totalEstimate.toStringAsFixed(2) ?? ""
                                                    textColor: whiteColor,
                                                    fontWeight: FontWeight.w300,
                                                    textSize: 10,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const CustomText(
                                              text:
                                                  "View Details", //estimateController.totalEstimate.toStringAsFixed(2)
                                              textColor: greenColor,
                                              fontWeight: FontWeight.w700,
                                              underline: true,
                                              textSize: 10,
                                            ),
                                          ],
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),

                        NonTaxableChargesWidget(
                          eventId: widget.sId ?? "",
                          isClient: true,
                          charges: estimate
                              ?.nonTaxableCharges, // Pass the charges from estimate
                        ),

                        const CustomText(
                          text: "Total",
                          textColor: whiteColor,
                          textSize: 15,
                        ),

                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          margin: const EdgeInsets.only(bottom: 15),
                          decoration: BoxDecoration(
                            border: Border.all(color: pinkColor),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: filteredSessions.length,
                                  itemBuilder: (context, index) {
                                    final sessionModel =
                                        filteredSessions[index];

                                    return InkWell(
                                      onTap: () {
                                        submittedEventsController.sessionId
                                            .value = sessionModel.id ?? "";
                                        Get.toNamed(
                                          Routes.clientSessionInfoScreen,
                                          arguments: {
                                            'startDate':
                                                model.eventData?.eventStart,
                                            'endDate':
                                                model.eventData?.eventEnd,
                                            'number': 0,
                                            "sessionId": sessionModel.id,
                                            "eventId": widget.sId,
                                            "position": sessionModel.positions,
                                          },
                                        );
                                      },
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          !clientEstimateController
                                                  .showOTDTSeparately.value
                                              ? Expanded(
                                                  child: Row(
                                                    children: [
                                                      Expanded(
                                                        flex: 4,
                                                        child: CustomText(
                                                          text:
                                                              "Session - ${sessionModel.sessionName ?? "N/A"}",
                                                          textColor: whiteColor,
                                                          textAlign:
                                                              TextAlign.end,
                                                          textSize: 11,
                                                        ),
                                                      ),
                                                      SizedBox(
                                                        width: 5.w,
                                                      ),
                                                      CustomText(
                                                        text:
                                                            "\$ ${((clientConfigController.result.value?.positionEachSessionTotals?[sessionModel.id]?['regular']) ?? 0).toStringAsFixed(2)}",
                                                        textColor: whiteColor,
                                                        textAlign:
                                                            TextAlign.end,
                                                        textSize: 10,
                                                      ),
                                                    ],
                                                  ),
                                                )
                                              : Expanded(
                                                  child: Row(
                                                    children: [
                                                      Expanded(
                                                        flex: 4,
                                                        child: CustomText(
                                                          text:
                                                              "Session - ${sessionModel.sessionName}(exc. OT/DT):",
                                                          textColor: pinkColor,
                                                          textAlign:
                                                              TextAlign.end,
                                                          textSize: 10,
                                                        ),
                                                      ),
                                                      SizedBox(
                                                        width: 1.w,
                                                      ),
                                                      CustomText(
                                                        text:
                                                            "\$ ${clientConfigController.result.value?.positionEachSessionTotals?[sessionModel.id]?['totalExcOTDT']?.toStringAsFixed(2) ?? "0"}", //totalExcOTDT.toStringAsFixed(2)
                                                        textColor: whiteColor,
                                                        textAlign:
                                                            TextAlign.end,
                                                        textSize: 10,
                                                      ),
                                                    ],
                                                  ),
                                                )
                                        ],
                                      ),
                                    );
                                  },
                                ),
                                SizedBox(
                                  height: 1.h,
                                ),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: SizedBox(
                                      width: 30.w, child: const Divider()),
                                ),
                                SizedBox(
                                  height: 1.h,
                                ),
                                // _buildConfigSpecificTotal(),
                                Row(
                                  children: [
                                    const Expanded(
                                      flex: 2,
                                      child: CustomText(
                                        text: "Estimate (exc. OT/DT):",
                                        textColor: whiteColor,
                                        textAlign: TextAlign.end,
                                        textSize: 11,
                                      ),
                                    ),
                                    SizedBox(width: 1.w),
                                    Expanded(
                                      child: CustomText(
                                        text:
                                            "\$ ${totalExcOTDT.toStringAsFixed(2)}",
                                        textColor: whiteColor,
                                        textAlign: TextAlign.end,
                                        textSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    const Expanded(
                                      flex: 2,
                                      child: CustomText(
                                        text: "Estimate OT/DT :",
                                        textColor: whiteColor,
                                        textAlign: TextAlign.end,
                                        textSize: 11,
                                      ),
                                    ),
                                    SizedBox(width: 1.w),
                                    Expanded(
                                      child: CustomText(
                                        text:
                                            "\$ ${totalOTDT.toStringAsFixed(2)}",
                                        textColor: whiteColor,
                                        textAlign: TextAlign.end,
                                        textSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                                // Row(
                                //   children: [
                                //     Expanded(
                                //       flex: 2,
                                //       child: CustomText(
                                //         text: "Total  OT/DT:",
                                //         textColor: pinkColor,
                                //         textAlign: TextAlign.end,
                                //         textSize: 10,
                                //       ),
                                //     ),
                                //     SizedBox(width: 1.w),
                                //     Expanded(
                                //       child: CustomText(
                                //         text:
                                //             "\$ ${configOTDT.toStringAsFixed(2)}",
                                //         textColor: whiteColor,
                                //         textAlign: TextAlign.end,
                                //         textSize: 10,
                                //       ),
                                //     ),
                                //   ],
                                // ),
                                SizedBox(
                                  height: 1.h,
                                ),

                                // Row(
                                //   children: [
                                //     Expanded(
                                //       flex: 2,
                                //       child: CustomText(
                                //         text: "Total:",
                                //         textColor: whiteColor,
                                //         textAlign: TextAlign.end,
                                //         textSize: 11,
                                //       ),
                                //     ),
                                //     SizedBox(
                                //       width: 1.w,
                                //     ),
                                //     Expanded(
                                //       child: CustomText(
                                //         text:
                                //             "+ \$${totalEstimate.toStringAsFixed(2)}",
                                //         textColor: whiteColor,
                                //         textAlign: TextAlign.end,
                                //         textSize: 11,
                                //       ),
                                //     ),
                                //   ],
                                // ),
                                if (vatAmount > 0 && vatPercentage > 0)
                                Row(
                                  children: [
                                    Expanded(
                                      flex: 2,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 5),
                                            decoration: BoxDecoration(
                                              border: Border.all(
                                                  color: pinkColor, width: 2),
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                            ),
                                            child: CustomText(
                                              text: taxName,
                                              textColor: whiteColor,
                                              textSize: 11,
                                            ),
                                          ),
                                          SizedBox(width: 2.w),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 5),
                                            decoration: BoxDecoration(
                                              border: Border.all(
                                                  color: pinkColor, width: 2),
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                            ),
                                            child: CustomText(
                                              text:
                                                  "% ${vatPercentage.toStringAsFixed(0)}",
                                              textColor: whiteColor,
                                              textSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(width: 1.w),
                                    Expanded(
                                      child: CustomText(
                                        text:
                                            "+\$ ${vatAmount.toStringAsFixed(2)}",
                                        textColor: whiteColor,
                                        textAlign: TextAlign.end,
                                        textSize: 11,
                                      ),
                                    ),
                                  ],
                                ),

                                SizedBox(
                                  height: 1.h,
                                ),
                                _buildNonTaxableChargesTotals(),
                                SizedBox(height: 1.h),
                                Row(
                                  children: [
                                    const Expanded(
                                      flex: 2,
                                      child: CustomText(
                                        text: "Grand Total:",
                                        textColor: whiteColor,
                                        textAlign: TextAlign.end,
                                        textSize: 15,
                                      ),
                                    ),
                                    SizedBox(
                                      width: 1.w,
                                    ),
                                    Expanded(
                                      child: CustomText(
                                        text:
                                            "\$${grandTotal.toStringAsFixed(2)}",
                                        textColor: pinkColor,
                                        textAlign: TextAlign.end,
                                        textSize: 15,
                                      ),
                                    ),
                                  ],
                                ),
                              ]),
                        ),

                        _buildTermsSection(model),
                        SizedBox(
                          height: 1.5.h,
                        ),
                        (clientConfigController
                                    .currentConfig?.isEstimateApproved ==
                                true)
                            ? const Center(
                                child: CustomText(
                                  text: "The estimate has been approved.",
                                  textColor: greenColor,
                                  textSize: 14,
                                  fontWeight: FontWeight.bold,
                                  textAlign: TextAlign.center,
                                ),
                              )
                            : // ...existing code...
                            InkWell(
                                onTap: (clientConfigController.currentConfig
                                            ?.isEstimateApproved ==
                                        false)
                                    ? () async {
                                        CustomAlertDialog.showAlertDialog(
                                          title: "Alert",
                                          subTitle:
                                              "Are you sure, you wish to proceed with approval of this estimate?",
                                          btnText: "Approve Estimate",
                                          onTap: () async {
                                            Get.back(); // Close dialog
                                            var config = clientConfigController
                                                    .currentConfig ??
                                                Configuration();
                                            await submittedEventsController
                                                .hitApproveRevisedEstimateApi(
                                              id: submittedEventsController
                                                  .submittedEstimateData
                                                  .value
                                                  .id,
                                              config: config,
                                              configurationId: config.id ?? "",
                                              eventId: widget.sId,
                                              actionTab: true,
                                            )
                                                .then((_) {
                                              clientConfigController
                                                  .hitGetClientEstimateApi(
                                                widget.sId,
                                              );
                                            });
                                            clientConfigController
                                                .updateConfiguredEstimateSubmission(
                                              eventId: widget.sId,
                                              config: config,
                                              configurationId: config.id ?? "",
                                              isInvoiceGenerated: config.isInvoiceGenerated ?? false,
                                            );
                                          },
                                        );
                                      }
                                    : null,
                                child: SizedBox(
                                  height: 5.5.h,
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      image: DecorationImage(
                                        image: AssetImage(
                                            "assets/images/ic_gredient_btn.png"),
                                        fit: BoxFit.fill,
                                      ),
                                    ),
                                    child: Center(
                                      child: CustomText(
                                        text: getEstimateButtonText(
                                                clientConfigController
                                                        .currentConfig ??
                                                    Configuration(),
                                                isClient: true) ??
                                            "",
                                        textColor: whiteColor,
                                        textSize: 12,
                                        fontWeight: FontWeight.w400,
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                        // ...existing code...
                        SizedBox(
                          height: 2.h,
                        ),
                        if (!widget.isFromApprovedEvent)
                          InkWell(
                            onTap: () {
                              Get.toNamed(
                                Routes.viewCommentsScreen,
                                arguments: {
                                  'eventName': model.eventData?.eventName,
                                  'startDate': model.eventData?.eventStart,
                                  'endDate': model.eventData?.eventEnd,
                                  'isViewComments': false,
                                  'eventId': model.eventData?.sId,
                                },
                              );
                            },
                            child: SizedBox(
                              height: 5.5.h,
                              child: Container(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: whiteColor,
                                    width: 2.0, // Border width
                                  ),
                                ),
                                child: const Center(
                                  child: CustomText(
                                    text: "Add Comments",
                                    textColor: whiteColor,
                                    textSize: 12,
                                    fontWeight: FontWeight.w400,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        SizedBox(
                          height: 2.h,
                        ),
                        // if(clientConfigController.sessionsList.any((session) => session.positionDataUniqe. == true))
                        // if (clientConfigController.sessionsList.any((session) =>
                        //     (session.positions ?? []).any((position) =>
                        //         position.traveldayId != null &&
                        //         position.traveldayId!.isNotEmpty)))

                        // CustomText(
                        //   text: noteTextCondition(),
                        //   textColor: whiteColor,
                        //   fontWeight: FontWeight.w600,
                        //   textAlign: TextAlign.center,
                        //   textSize: 10,
                        // ),
                        // SizedBox(
                        //   height: 2.h,
                        // ),
                      ],
                    );
                  }),
                ],
              ),
            ],
          ),
        ),
      );
    });
  }

  String noteTextCondition() {
    final position = clientConfigController.clientSessionPositions.values;
    final event = submittedEventsController.newRequestDetailModel.value;
    final bool isTravelDayPresent = position.any((positions) => positions.any(
        (pos) =>
            pos.traveldayDetails != null &&
            pos.traveldayDetails!.id!.isNotEmpty));

    final bool isNonTaxable = event.reimbursementsDeductions?.any(
            (reimbursement) =>
                (reimbursement
                    .reimbursementsDeductions
                    ?.any((reimbursementItem) =>
                        reimbursementItem.nonTaxableCategoryType != null &&
                        reimbursementItem
                            .nonTaxableCategoryType!.isNotEmpty)) ??
                false) ??
        false;

    if (isTravelDayPresent && isNonTaxable) {
      return "Note:  We have observed Non Taxable charges and Travel Dates, to view those refer pdf.";
    } else if (isTravelDayPresent) {
      return "Note:  We have observed travel dates to view those refer pdf.";
    } else if (isNonTaxable) {
      return "Note: We have observed Non Taxable charges ,to view those refer pdf.";
    } else {
      return "";
    }
  }

  Widget _buildTermsSection(NewRequestDetailModel.NewRequestDetailModel model) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CustomText(
          text: "Terms",
          textColor: whiteColor,
          textSize: 15,
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          margin: const EdgeInsets.only(bottom: 15),
          decoration: BoxDecoration(
            border: Border.all(color: pinkColor),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Half day hours and Full day hours
              Row(
                children: [
                  const Expanded(
                    flex: 2,
                    child: CustomText(
                      text: "Half day hours:",
                      textColor: whiteColor,
                      textAlign: TextAlign.end,
                      textSize: 11,
                    ),
                  ),
                  SizedBox(width: 1.w),
                  Expanded(
                    child: CustomText(
                      text:
                          "${model.eventData?.terms?.halfDayHours ?? "N/A"} Hours",
                      textColor: whiteColor,
                      textAlign: TextAlign.end,
                      textSize: 11,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  const Expanded(
                    flex: 2,
                    child: CustomText(
                      text: "Full day hours:",
                      textColor: whiteColor,
                      textAlign: TextAlign.end,
                      textSize: 11,
                    ),
                  ),
                  SizedBox(width: 1.w),
                  Expanded(
                    child: CustomText(
                      text:
                          "${model.eventData?.terms?.fullDayHours ?? "N/A"} Hours",
                      textColor: whiteColor,
                      textAlign: TextAlign.end,
                      textSize: 11,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  const Expanded(
                    flex: 2,
                    child: CustomText(
                      text: "Overtime hours (after full day):",
                      textColor: whiteColor,
                      textAlign: TextAlign.end,
                      textSize: 11,
                    ),
                  ),
                  SizedBox(width: 1.w),
                  Expanded(
                    child: CustomText(
                      text:
                          "${model.eventData?.terms?.overTimeHours ?? "N/A"} Hours",
                      textColor: whiteColor,
                      textAlign: TextAlign.end,
                      textSize: 11,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  const Expanded(
                    flex: 2,
                    child: CustomText(
                      text:
                          "Note: Rest of the hours will be \ndouble time hours",
                      textColor: whiteColor,
                      textAlign: TextAlign.end,
                      fontWeight: FontWeight.w500,
                      textSize: 11,
                    ),
                  ),
                  SizedBox(width: 1.w),
                  const Expanded(
                    child: CustomText(
                      text: "",
                      textColor: whiteColor,
                      textAlign: TextAlign.end,
                      textSize: 11,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 1.h),

              // Hourly Rate Display (Read-only with toggle indicator)
              Row(
                children: [
                  const CustomText(
                    text: "Hourly Rate:",
                    textColor: whiteColor,
                    textSize: 11,
                  ),
                  SizedBox(width: 1.w),
                  Obx(() => Icon(
                        (showHourlyRateForClient.value)
                            ? Icons.toggle_on
                            : Icons.toggle_off,
                        color: (showHourlyRateForClient.value)
                            ? greenColor
                            : whiteColor.withOpacity(0.5),
                        size: 30,
                      )),
                ],
              ),
              SizedBox(height: 1.h),

              // Half Day Price Increment Display (Read-only with toggle and amount)
              Row(
                children: [
                  const CustomText(
                    text: "Half Day Price Increment:",
                    textColor: whiteColor,
                    textSize: 11,
                  ),
                  SizedBox(width: 0.5.w),
                  SizedBox(width: 1.w),
                  Obx(() => Icon(
                        (showHalfDayForClient.value)
                            ? Icons.toggle_on
                            : Icons.toggle_off,
                        color: (showHalfDayForClient.value)
                            ? greenColor
                            : whiteColor.withOpacity(0.5),
                        size: 30,
                      )),
                  SizedBox(width: 1.w),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: whiteColor, width: 2),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8.0, vertical: 2.0),
                      child: CustomText(
                        text: "\$${halfDayIncrementController.text}",
                        textColor: greenColor,
                        textSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildConfigSpecificTotal() {
    // Calculate totals based on current config sessions only
    double configRegularTotal = 0;
    double configExcOTDT = 0;
    double configOTDT = 0;

    clientConfigController.currentConfig?.sessionId?.forEach((sessionId) {
      final totals = submittedEventsController
          .result.value?.positionEachSessionTotals?[sessionId];

      configRegularTotal += totals?['regular'] ?? 0;
      configExcOTDT += totals?['totalExcOTDT'] ?? 0;
      configOTDT += totals?['totalOTDT'] ?? 0;
    });

    return Column(
      children: [
        Row(
          children: [
            const Expanded(
              flex: 2,
              child: CustomText(
                text: "Estimate (exc. OT/DT):",
                textColor: pinkColor,
                textAlign: TextAlign.end,
                textSize: 10,
              ),
            ),
            SizedBox(width: 1.w),
            Expanded(
              child: CustomText(
                text: "\$ ${configExcOTDT.toStringAsFixed(2)}",
                textColor: whiteColor,
                textAlign: TextAlign.end,
                textSize: 10,
              ),
            ),
          ],
        ),
        Row(
          children: [
            const Expanded(
              flex: 2,
              child: CustomText(
                text: "Total  OT/DT:",
                textColor: pinkColor,
                textAlign: TextAlign.end,
                textSize: 10,
              ),
            ),
            SizedBox(width: 1.w),
            Expanded(
              child: CustomText(
                text: "\$ ${configOTDT.toStringAsFixed(2)}",
                textColor: whiteColor,
                textAlign: TextAlign.end,
                textSize: 10,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Color getTabColor(Configurations config) {
    if ((config.isEstimateApproved ?? false) &&
        (config.isEstimateSubmitted ?? false)) {
      return darkGreen;
    }
    if (config.isEstimateSubmitted ?? false) return yelloShade.withOpacity(0.8);
    return pinkColor;
  }

  String getCurrentStatusOfEstimate(Configuration estimate,
      {required bool isClient}) {
    final isSubmit = estimate.isEstimateSubmitted == true;
    final isReject = estimate.isEstimateRejected == true;
    final isApprove = estimate.isEstimateApproved == true;
    final isRevised = estimate.isEstimateRevised == true;

    if (isSubmit && !isReject && !isApprove) {
      return isClient
          ? (isRevised
              ? "Revised Estimate Approval Pending"
              : "Estimate Approval Pending")
          : (isRevised
              ? "Revised Estimate Sent To Client"
              : "Estimate Sent To Client");
    }

    if (isSubmit && isReject && !isApprove) {
      return isRevised ? "Revised Estimate Rejected" : "Estimate Rejected";
    }

    if (isSubmit && !isReject && isApprove) {
      return isRevised ? "Revised Estimate Approved" : "Estimate Approved";
    }

    return "";
  }

  String? getEstimateButtonText(Configuration estimate,
      {required bool isClient}) {
    final isSubmit = estimate.isEstimateSubmitted == true;
    final isReject = estimate.isEstimateRejected == true;
    final isApprove = estimate.isEstimateApproved == true;
    final isRevised = estimate.isEstimateRevised == true;

    // Case 1: Submitted AND (Approved or Rejected) => Show "Revise Estimate" (non-client only)
    if (isSubmit && (isApprove || isReject)) {
      return isClient
          ? "The estimate has been approved"
          : "Shared revised Estimate";
    }

    // Case 2: Submitted but neither approved nor rejected =>
    if (isSubmit && !isReject && !isApprove) {
      return isClient ? "Click here to Approve" : "Share with client";
    }

    // Case 3: Nothing is submitted => show "Submit" only for non-client
    if (!isSubmit && !isApprove && !isReject && !isRevised) {
      return isClient ? "Click here to Approve" : "Share with client";
    }

    return null;
  }

  Widget assignCoordinatorWidget(model, bool isFromApprovedEvent) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!isFromApprovedEvent)
          (model.eventData?.isEventEditedAfterEstimate == true &&
                  model.eventData?.isNewEstimateRequest == false)
              ? Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(4),
                  margin: const EdgeInsets.only(bottom: 4),
                  decoration: BoxDecoration(
                    color: pinkColor,
                    border: Border.all(color: pinkColor),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text:
                              'This event has been edited after generation of this estimate. You can request a fresh estimate from  ',
                          style: TextStyle(
                            color: whiteColor,
                            fontSize: isTab() ? 5.sp : 11.sp,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        WidgetSpan(
                          alignment: PlaceholderAlignment.baseline,
                          baseline: TextBaseline.alphabetic,
                          child: InkWell(
                            onTap: () async {
                              var map = {
                                "isNewEstimateRequest": true,
                              };
                              await DioClient()
                                  .patch(
                                      "${ApiUrls.newEstimateRequest}/${submittedEventsController.eventId.value}",
                                      map)
                                  .then((value) {
                                clientConfigController.sessionsList.refresh();
                                submittedEventsController
                                    .hitGetActionRequiredDetailApi(widget.sId);
                              });
                            },
                            child: CustomText(
                              text: "here",
                              textColor: whiteColor,
                              textSize: isTab() ? 4.sp : 11.sp,
                              underline: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        model.eventData?.isNewEstimateRequest == true
            ? Container(
                width: double.infinity,
                padding: const EdgeInsets.all(4),
                margin: const EdgeInsets.only(bottom: 4),
                decoration: BoxDecoration(
                  color: pinkColor,
                  border: Border.all(color: pinkColor),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: CustomText(
                  text: "Request for new estimate has been sent.",
                  textColor: whiteColor,
                  textSize: 7.sp,
                ),
              )
            : const SizedBox.shrink(),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            InkWell(
              onTap: () async {
                setState(() => _isLoading = true);
                final latestConfigEstimate =
                    clientConfigController.getSubmittedLatestConfigEstimate;
                final estimate = (latestConfigEstimate.isNotEmpty &&
                        clientEstimateController.selectedConfigIndex.value <=
                            latestConfigEstimate.length)
                    ? latestConfigEstimate[
                            clientEstimateController.selectedConfigIndex.value]
                        .estimate
                    : null;
                final eventId = submittedEventsController.eventId.value;
                final estimateId = estimate?.id;
                final configurationId =
                    clientConfigController.currentConfig?.id;
                try {
                  if (estimateId != null &&
                      configurationId != null &&
                      eventId.isNotEmpty) {
                    await ApiService.downloadEstimatePDF(
                      estimateId: estimateId,
                      configurationId: configurationId,
                      eventId: eventId,
                      fileName: 'estimate_$estimateId',
                    );
                  } else {
                    log('⚠️ Missing one or more required fields');
                  }
                  setState(() => _isLoading = false);
                } catch (e) {
                  setState(() => _isLoading = false);
                }

                //  generatePdfEstimateClient(
                //     submittedEventsController
                //         .newRequestDetailModel.value.eventData!,
                //     submittedEventsController
                //         .newRequestDetailModel.value.sessionData!,
                //     submittedEventsController.newRequestDetailModel.value
                //         .contactInformationData!,
                //     submittedEventsController
                //         .getSessionListForSubmittedEstimate,
                //     clientConfigController.result.value!,
                //     clientEstimateController.currentConfig,
                //     estimate?.poNumber,
                //     estimate?.estimateNumber);
              },
              child: _isLoading
                  ? const CupertinoActivityIndicator(
                      color: whiteColor, radius: 12)
                  : Icon(
                      Icons.print,
                      color: pinkColor,
                      size: 3.5.h,
                    ),
            ),
            SizedBox(
              width: 2.w,
            ),
            Container(
              alignment: Alignment.topRight,
              padding: EdgeInsets.only(right: 2.w),
              child: InkWell(
                onTap: () {
                  String roomId = notesController.notesList
                          .where((note) =>
                              note.eventId ==
                              submittedEventsController.eventId.value)
                          .firstOrNull
                          ?.chatId ??
                      "";
                  Get.toNamed(Routes.notesOneToOneScreen, arguments: {
                    "eventId": submittedEventsController.eventId.value,
                    "roomId": roomId,
                    "timeZone": model.eventData?.eventTimeZone ?? "",
                    "controller": notesController,
                    "notesMessageController": notesMessageController,
                  });
                },
                child: Image(
                    image: const AssetImage("assets/images/ic_notes.png"),
                    height: isTab() ? 4.5.h : 3.5.h),
              ),
            ),
          ],
        ),
        SizedBox(
          height: 1.h,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CustomText(
                    text: "Assigned Coordinator(s):",
                    textColor: whiteColor,
                    textSize: 15,
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  submittedEventsController.clientCoordinatorList.isEmpty
                      ? const CustomText(
                          text: "No Coordinator Assigned",
                          textColor: whiteColor,
                          textSize: 9,
                        )
                      : SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: submittedEventsController
                                .clientCoordinatorList
                                .map((e) {
                              return Container(
                                margin: const EdgeInsets.only(right: 5),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: pinkColor,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CustomText(
                                      text: e.fullName ?? "",
                                      textColor: whiteColor,
                                      textSize: 12,
                                    ),
                                    SizedBox(
                                      width: 1.w,
                                    ),
                                    InkWell(
                                      onTap: () {
                                        showDialog(
                                            context: Get.context!,
                                            builder: (_) {
                                              return AlertDialog(
                                                backgroundColor: blackColor,
                                                content: Container(
                                                  padding:
                                                      const EdgeInsets.all(10),
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            5),
                                                    border: Border.all(
                                                        color: pinkColor),
                                                  ),
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      CustomText(
                                                        text:
                                                            "Name: ${e.fullName ?? ""}",
                                                        textColor: whiteColor,
                                                        textSize: 12,
                                                      ),
                                                      SizedBox(
                                                        height: 1.h,
                                                      ),
                                                      CustomText(
                                                        text:
                                                            "Email: ${e.email ?? ""}",
                                                        textColor: whiteColor,
                                                        textSize: 12,
                                                      ),
                                                      SizedBox(
                                                        height: 1.h,
                                                      ),
                                                      CustomText(
                                                        text:
                                                            "Phone: ${e.mobile ?? ""}",
                                                        textColor: whiteColor,
                                                        textSize: 12,
                                                      ),
                                                      SizedBox(
                                                        height: 2.h,
                                                      ),
                                                      CustomButton(
                                                          onTap: () {
                                                            Get.back();
                                                          },
                                                          color: pinkColor,
                                                          title: "Close")
                                                    ],
                                                  ),
                                                ),
                                              );
                                            });
                                      },
                                      child: Icon(
                                        Icons.info_rounded,
                                        color: whiteColor,
                                        size: 12.sp,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                ],
              ),
            ),
          ],
        ),
        // if (clientConfigController.depositInvoiceList.isNotEmpty)
        SizedBox(
          height: 1.h,
        ),
        if (clientConfigController.depositInvoiceList.isNotEmpty)
          _isLoadingDepositInvoice
              ? const Center(
                  child:
                      CupertinoActivityIndicator(color: whiteColor, radius: 12))
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomButton(
                        width: 40.w,
                        onTap: () async {
                          setState(() => _isLoadingDepositInvoice = true);
                          final depositInvoiceId = clientConfigController
                              .depositInvoiceList[0]['_id'];
                          final eventId = clientConfigController
                              .depositInvoiceList[0]['eventId'];

                          try {
                            await ApiService.downloadDepositPDF(
                              depositInvoiceId: depositInvoiceId,
                              eventId: eventId,
                              fileName: 'deposit_invoice_$depositInvoiceId',
                            );
                            setState(() => _isLoadingDepositInvoice = false);
                          } catch (e) {
                            setState(() => _isLoadingDepositInvoice = false);
                            // Handle error
                          }
                        },
                        color: pinkColor,
                        textSize: 9,
                        title: "View Deposit Invoice"),
                    CustomButton(
                        width: 28.w,
                        onTap: () async {
                          Get.to(() => const PoGenerationScreen());
                        },
                        color: pinkColor,
                        textSize: 9,
                        title: "Manage PO"),
                  ],
                ),
        if (clientConfigController.depositInvoiceList.isEmpty)
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CustomButton(
                  width: 28.w,
                  onTap: () async {
                    Get.to(() => const PoGenerationScreen());
                  },
                  color: pinkColor,
                  textSize: 9,
                  title: "Manage PO"),
            ],
          )
      ],
    );
  }

  Widget contactInformationWidget(model) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CustomText(
          text: "Contact Information",
          textColor: whiteColor,
          textSize: 15,
        ),
        SizedBox(
          height: 0.5.h,
        ),
        Container(
            width: double.infinity,
            decoration: BoxDecoration(
                border: Border.all(color: pinkColor),
                borderRadius: BorderRadius.circular(5)),
            padding: const EdgeInsets.all(15),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(
                children: [
                  Expanded(
                      // flex: 2,
                      child: Row(
                    children: [
                      const CustomText(
                        text: "First Name:",
                        textColor: pinkColor,
                        textSize: 11,
                      ),
                      Expanded(
                        child: CustomText(
                          text:
                              model.contactInformationData?.firstName ?? "N/A",
                          textColor: whiteColor,
                          textSize: 12,
                        ),
                      ),
                    ],
                  )),
                  Expanded(
                      child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      const CustomText(
                        text: "Last Name: ",
                        textColor: pinkColor,
                        textSize: 11,
                      ),
                      Expanded(
                        child: CustomText(
                          text: model.contactInformationData?.lastName ?? "N/A",
                          textColor: whiteColor,
                          textSize: 12,
                        ),
                      ),
                    ],
                  ))
                ],
              ),
              SizedBox(
                height: 1.h,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                      child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const CustomText(
                        text: "Phone: ",
                        textColor: pinkColor,
                        textSize: 11,
                      ),
                      CustomText(
                        text: CustomWidgets.formatMobileNumber(
                                model.contactInformationData?.mobile) ??
                            "N/A",
                        textColor: whiteColor,
                        textSize: 12,
                      ),
                    ],
                  )),
                  Expanded(
                      child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const CustomText(
                        text: "Emails: ",
                        textColor: pinkColor,
                        textSize: 11,
                      ),
                      CustomText(
                        text: model.contactInformationData?.email ?? "N/A",
                        textColor: whiteColor,
                        textSize: 12,
                      ),
                    ],
                  ))
                ],
              ),
              SizedBox(
                height: 1.h,
              ),
              if (model.contactInformationData?.company != null &&
                  model.contactInformationData!.company!.isNotEmpty)
                Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CustomText(
                      text: "Company Name: ",
                      textColor: pinkColor,
                      textSize: 11,
                    ),
                    CustomText(
                      text: model.contactInformationData?.company ?? "N/A",
                      textColor: whiteColor,
                      textSize: 12,
                    ),
                  ],
                )
            ])),
      ],
    );
  }

  Widget eventInformationWidget(model) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CustomText(
          text: "Event Information",
          textColor: whiteColor,
          textSize: 15,
        ),
        SizedBox(
          height: 0.5.h,
        ),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
              border: Border.all(color: pinkColor),
              borderRadius: BorderRadius.circular(5)),
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CommonEventNameVenueWidget(
                  eventName: model.eventData?.eventName ?? "",
                  eventVenue: model.eventData?.eventVenue ?? ""),
              SizedBox(
                height: 0.5.h,
              ),
              const CustomText(
                text: "Venue Address: ",
                textColor: pinkColor,
                textSize: 11,
              ),
              CustomText(
                text: [
                  model.eventData?.eventVenue,
                  model.eventData?.venueAddressLine1,
                  model.eventData?.venueAddressLine2,
                  model.eventData?.venueCity,
                  model.eventData?.venueState,
                  model.eventData?.venueZipCode
                ]
                    .where((part) => part != null && part.trim().isNotEmpty)
                    .join(', '),
                textColor: whiteColor,
                textSize: 12,
              ),
              SizedBox(
                height: 0.5.h,
              ),
              Divider(
                color: pinkColor,
                height: 2.h,
              ),
              Row(
                children: [
                  Expanded(
                      child: Row(
                    children: [
                      const CustomText(
                        text: "Start: ",
                        textColor: pinkColor,
                        textSize: 11,
                      ),
                      CustomText(
                        text:
                            CustomWidgets.formattedStringDateTimeWithFormatIOS(
                                model.eventData?.eventStart ?? "",
                                "E MM/dd/yyyy"),
                        textColor: whiteColor,
                        textSize: 12,
                      ),
                    ],
                  )),
                  Expanded(
                      child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      const CustomText(
                        text: "Ends: ",
                        textColor: pinkColor,
                        textSize: 11,
                      ),
                      CustomText(
                        text:
                            CustomWidgets.formattedStringDateTimeWithFormatIOS(
                                model.eventData?.eventEnd ?? "",
                                "E MM/dd/yyyy"),
                        textColor: whiteColor,
                        textSize: 12,
                      ),
                    ],
                  ))
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNonTaxableChargesTotals() {
    // Get non-taxable charges from the current estimate
    final latestConfigEstimate =
        clientConfigController.getSubmittedLatestConfigEstimate;
    final estimate = (latestConfigEstimate.isNotEmpty &&
            clientEstimateController
                    .selectedConfigIndex.value < // ADD THE < OPERATOR HERE
                latestConfigEstimate.length)
        ? latestConfigEstimate[
                clientEstimateController.selectedConfigIndex.value]
            .estimate
        : null;

    final charges = estimate?.nonTaxableCharges ?? [];

    if (charges.isEmpty) {
      return const SizedBox.shrink();
    }

    // Group charges by category
    Map<String, double> groupedTotals = {};
    for (var charge in charges) {
      if (!groupedTotals.containsKey(charge.nonTaxableCategoryType)) {
        groupedTotals[charge.nonTaxableCategoryType] = 0;
      }
      groupedTotals[charge.nonTaxableCategoryType] =
          groupedTotals[charge.nonTaxableCategoryType]! +
              charge.nonTaxableAmount;
    }

    return Column(
      children: groupedTotals.entries.map((entry) {
        return Row(
          children: [
            Expanded(
              flex: 2,
              child: CustomText(
                text: "Non Taxable Charges (${entry.key}):",
                textColor: whiteColor,
                textAlign: TextAlign.end,
                textSize: 11,
              ),
            ),
            SizedBox(width: 1.w),
            Expanded(
              child: CustomText(
                text: "+\$ ${entry.value.toStringAsFixed(2)}",
                textColor: whiteColor,
                textAlign: TextAlign.end,
                textSize: 11,
              ),
            ),
          ],
        );
      }).toList(),
    );
  }
}
