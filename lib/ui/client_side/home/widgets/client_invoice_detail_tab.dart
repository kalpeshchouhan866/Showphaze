import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/services/api_service.dart';
import 'package:showphaze/utils/calculator.dart';
import 'package:showphaze/ui/admin/home/estimate/widgets/dialouge.dart';
import 'package:showphaze/ui/client_side/home/controller/client_config_controller.dart';
import 'package:showphaze/ui/client_side/home/controller/client_estimate_controller.dart';
import 'package:showphaze/ui/client_side/home/controller/submitted_event_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

import 'package:sizer/sizer.dart';

import 'client_generate_invoice_pdf.dart';

class ClientInvoiceScreen extends StatefulWidget {
  final ScrollController scrollController;
  final String sId;
  final double Function(PositionsDetails, EventData) calculatePositionTotal;

  const ClientInvoiceScreen({
    super.key,
    required this.scrollController,
    required this.sId,
    required this.calculatePositionTotal,
  });

  @override
  State<ClientInvoiceScreen> createState() => _ClientInvoiceScreenState();
}

class _ClientInvoiceScreenState extends State<ClientInvoiceScreen> {
  bool _isLoadingInvoice = false;
  @override
  Widget build(BuildContext context) {
    final clientConfigController = Get.find<ClientConfigController>();
    final clientEstimateController = Get.find<ClientEstimateController>();
    final submittedEventsController = Get.find<SubmittedEventsController>();
    final model = submittedEventsController.newRequestDetailModel.value;

    // Calculate invoice totals
// Get the latest invoice and selected configuration
    final latestConfigInvoice =
        clientConfigController.getSubmittedLatestConfigInvoice;
    final invoice = (latestConfigInvoice.isNotEmpty &&
            clientEstimateController.selectedConfigInvoiceIndex.value <
                latestConfigInvoice.length)
        ? latestConfigInvoice[
                clientEstimateController.selectedConfigInvoiceIndex.value]
            .invoice
        : null;
    clientEstimateController.updateInvoiceData(
        model, widget.calculatePositionTotal);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // SizedBox(height: 1.5.h),
          // Row(
          //   mainAxisAlignment: MainAxisAlignment.end,
          //   children: [
          //     Column(
          //       crossAxisAlignment: CrossAxisAlignment.end,
          //       children: [
          //         InkWell(
          //           onTap: () async {
          //             await clientConfigController
          //                 .hitGetAllSubmittedInvoiceApi(widget.sId, true, true)
          //                 .then((value) => {
          //                       if (value == true)
          //                         {
          //                           EstimateBoxes.showHistoryInvoiceDialog(
          //                               Get.context!,
          //                               clientConfigController
          //                                   .getAllGeneratedInvoices,
          //                               submittedEventsController,
          //                               true,
          //                               true)
          //                         }
          //                     });
          //           },
          //           child: Container(
          //             alignment: Alignment.center,
          //             padding: const EdgeInsets.all(8),
          //             decoration: const BoxDecoration(
          //               shape: BoxShape.circle,
          //               color: pinkColor,
          //             ),
          //             child: Icon(
          //               Icons.history,
          //               color: whiteColor,
          //               size: 3.5.h,
          //             ),
          //           ),
          //         ),
          //         const CustomText(
          //           text: "log to view Invoice No.",
          //           textColor: nameColor,
          //           fontWeight: FontWeight.bold,
          //         )
          //       ],
          //     ),
          //   ],
          // ),
          SizedBox(height: 1.5.h),
          SizedBox(
            width: double.infinity,
            child: Obx(() {
              // final configs = clientConfigController
              //         .invoiceGeneratedConfigureModel.value.configurations
              //         ?.where((configId) => configId.id == invoice?.id) ??
              //     [];
              final selectedConfig = clientConfigController
                  .getSubmittedLatestConfigInvoice[
                      clientEstimateController.selectedConfigInvoiceIndex.value]
                  .invoice
                  ?.configurations;
              clientConfigController.selectedInvoiceType.value =
                  invoice?.invoiceType ?? "perPosition";

              // final reorderedConfigs = [
              //   ...configs.where((c) => c.estimateName == "Event Estimate"),
              //   ...configs.where((c) => c.estimateName != "Event Estimate"),
              // ];

              // clientConfigController.invoiceGeneratedConfigureModel.value
              //     .configurations = reorderedConfigs;

              return Container(
                padding: const EdgeInsets.all(0),
                decoration: BoxDecoration(
                  border: Border.all(color: pinkColor, width: 2),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: TabBar(
                  isScrollable: isTab() ? false : true,
                  tabAlignment:
                      isTab() ? TabAlignment.fill : TabAlignment.start,
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelStyle: TextStyle(
                    fontSize: isTab() ? 8.sp : 12.sp,
                    fontWeight: FontWeight.w500,
                    fontFamily: "Kanit",
                  ),
                  dividerColor: Colors.transparent,
                  onTap: (configIndex) {
                    clientEstimateController.selectedConfigInvoiceIndex.value =
                        configIndex;

                    // Update current config
                    // clientEstimateController.currentInvoiceConfig =
                    //     clientConfigController
                    //         .getSubmittedLatestConfigInvoice[configIndex]
                    //         .invoice?.configurations;

                    // Trigger data update
                    clientEstimateController.updateInvoiceData(
                        submittedEventsController.newRequestDetailModel.value,
                        widget.calculatePositionTotal);

                    clientConfigController.selectedInvoiceType.value =
                        clientEstimateController.currentInvoiceType.value;
                  },
                  indicator: BoxDecoration(
                    color: pinkColor,
                    shape: BoxShape.rectangle,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  labelColor: whiteColor,
                  indicatorPadding: const EdgeInsets.all(0),
                  padding: const EdgeInsets.all(0),
                  unselectedLabelColor: whiteColor,
                  controller:
                      clientEstimateController.configuredInvoiceTabController,
                  tabs: clientConfigController.getSubmittedLatestConfigInvoice
                      .asMap()
                      .entries
                      .map((entry) {
                    final index = entry.key;
                    final config = entry.value.invoice?.configurations;
                    final name = config?.estimateName ?? '';
                    final isSelected = clientEstimateController
                            .selectedConfigInvoiceIndex.value ==
                        index;
                    return Tab(
                        child: Container(
                      decoration: const BoxDecoration(),
                      padding: const EdgeInsets.all(0),
                      child: CustomText(
                        text: name == "Event Estimate"?"Event Invoice":name,
                        textColor: whiteColor,

                        // isSelected
                        //     ? whiteColor
                        //     : clientConfigController.getTabColor(
                        //         clientConfigController
                        //             .invoiceGeneratedConfigureModel
                        //             .value
                        //             .configurations!
                        //             .firstWhere(
                        //           (c) =>
                        //               c.estimateName ==
                        //               config
                        //                   ?.estimateName, // use a unique key here if available like `id`
                        //           orElse: () => Configuration(),
                        //         ),
                        // ),
                        textSize: 12,
                      ),
                    ));
                  }).toList(),
                ),
              );
            }),
          ),
          SizedBox(height: 1.5.h),
          // Row(
          //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //   crossAxisAlignment: CrossAxisAlignment.center,
          //   children: [
          //     Expanded(
          //       child: Obx(
          //         () => Column(
          //           crossAxisAlignment: CrossAxisAlignment.start,
          //           children: [
          //             _infoTitleValue('Date: ', "Feb 5, 2025"),
          //             _infoTitleValue(
          //               'Recipient: ',
          //               "${clientEstimateController.currentInvoice.value?.contactInformation?.company?.isNotEmpty == true ? clientEstimateController.currentInvoice.value?.contactInformation?.company : '${clientEstimateController.currentInvoice.value?.contactInformation?.firstName} ${clientEstimateController.currentInvoice.value?.contactInformation?.lastName}'}",
          //             ),
          //             _infoTitleValue(
          //               'Event: ',
          //               "${model.eventData?.eventName} - ${model.eventData?.eventVenue}",
          //             ),
          //             if (clientEstimateController
          //                     .currentInvoice.value?.poNumber?.isNotEmpty ??
          //                 false)
          //               _infoTitleValue(
          //                 'Po Number: ',
          //                 clientEstimateController
          //                         .currentInvoice.value?.poNumber ??
          //                     "",
          //               ),
          //             _infoTitleValue(
          //               'Email: ',
          //               model?.contactInformationData?.email ?? "N/A",
          //             ),
          //             _infoTitleValue(
          //               'Phone: ',
          //               CustomWidgets.formatMobileNumber(
          //                   clientEstimateController.currentInvoice.value
          //                       ?.contactInformation?.mobile),
          //             ),
          //           ],
          //         ),
          //       ),
          //     ),
          //     Expanded(
          //       child: Column(
          //         crossAxisAlignment: CrossAxisAlignment.start,
          //         children: [
          //           Image.asset(
          //             'assets/images/ic_splash_logo.png',
          //             height: 5.h,
          //             fit: BoxFit.contain,
          //           ),
          //           const CustomText(
          //             text:
          //                 '1801 E 51st Street STE 365-266\nAustin, TX 78723\n(512) 365-0440\ninvoices@showphaze.com',
          //             textAlign: TextAlign.end,
          //             textColor: whiteColor,
          //             textSize: 10,
          //           ),
          //         ],
          //       ),
          //     ),
          //   ],
          // ),
          // SizedBox(height: 1.h),
          // const Center(
          //   child: CustomText(
          //     text: "Invoice",
          //     textSize: 14,
          //     textColor: Colors.lightBlueAccent,
          //     fontWeight: FontWeight.bold,
          //   ),
          // ),
          // const Divider(),
          Obx(() {
            final controller = Get.find<ClientEstimateController>();

            final model = submittedEventsController.newRequestDetailModel.value;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // const CustomText(
                //   text: "Scroll right to see more",
                //   textColor: whiteColor,
                //   textSize: 10,
                //   textAlign: TextAlign.center,
                // ),
                // SizedBox(height: 0.5.h),
//                 Stack(
//                   children: [
//                     ScrollbarTheme(
//                       data: ScrollbarThemeData(
//                         interactive: true, // Allow dragging the scrollbar thumb
//                         thumbVisibility:
//                             WidgetStateProperty.all(true), // Always show thumb
//                         trackVisibility: WidgetStateProperty.all(
//                             true), // Show track for border
//                         radius: const Radius.circular(
//                             4.0), // Rounded thumb for compact look
//                         thumbColor: WidgetStateProperty.all(
//                             const Color(0xFFD175B6)), // Pink thumb
//                         thickness: WidgetStateProperty.all(
//                             6.0), // 1.5x default (~6.0 * 1.5)
//                         minThumbLength: 24.0, // Half of default (~48.0)
//                         trackBorderColor: WidgetStateProperty.all(
//                           Colors.white.withOpacity(
//                               0.3), // Thin, transparent white border
//                         ),
//                         trackColor: WidgetStateProperty.all(
//                           Colors.black
//                               .withOpacity(0.1), // Subtle track background
//                         ),
//                       ),
//                       child: Scrollbar(
//                         controller: widget.scrollController,
//                         child: SingleChildScrollView(
//                           scrollDirection: Axis.horizontal,
//                           controller: widget.scrollController,
//                           child: Container(
//                             decoration: BoxDecoration(
//                                 borderRadius: BorderRadius.circular(10),
//                                 border: Border.all(color: pinkColor)),
//                             padding: const EdgeInsets.symmetric(vertical: 5),
//                             child: DataTable(
//                               headingRowColor:
//                                   const WidgetStatePropertyAll(pinkColor),
//                               columns: [
//                                 tableColum('Date'),
//                                 tableColum('time'),
//                                 tableColum('Activity'),
//                                 tableColum('Quantity'),
//                                 tableColum('Rate'),
//                                 tableColum('Amount'),
//                               ],
//                               rows: [
//                                 // Filter sessions based on sessionIds in the selected configuration
//                                 if (clientConfigController
//                                         .selectedInvoiceType.value ==
//                                     "perDay")
//                                   ...controller.filteredSessions
//                                       .asMap()
//                                       .entries
//                                       .expand(
//                                     (entry) {
//                                       final session = entry.value;

//                                       // Group positions by start date for perDay
//                                       final dayGroups =
//                                           <String, Map<String, dynamic>>{};

//                                       session?.positions?.forEach((position) {
//                                         final rate = (position
//                                                         .estimateAppliedRate
//                                                         ?.toDouble() ??
//                                                     0) >
//                                                 0
//                                             ? position.estimateAppliedRate
//                                                     ?.toDouble() ??
//                                                 0.0
//                                             : position?.defaultRate
//                                                     ?.toDouble() ??
//                                                 0.0;
//                                         final quantity = position.quantity ?? 1;

//                                         // Calculate break durations
//                                         DateTime? break1 = DateTime.tryParse(
//                                             position.firstBreak ?? "");
//                                         DateTime? break1In = DateTime.tryParse(
//                                             position.afterFirstBreakIn ?? "");
//                                         DateTime? break2 = DateTime.tryParse(
//                                             position.secondBreak ?? "");
//                                         DateTime? break2In = DateTime.tryParse(
//                                             position.afterSecondBreakIn ?? "");

//                                         double? hoursDifferenceBreak1;
//                                         double? hoursDifferenceBreak2;
//                                         if (break1 != null &&
//                                             break1In != null) {
//                                           int differencebreak1 = break1In
//                                               .difference(break1)
//                                               .inMilliseconds;
//                                           int absoluteDifference1 =
//                                               differencebreak1.abs();
//                                           hoursDifferenceBreak1 =
//                                               absoluteDifference1 /
//                                                   (1000 * 60 * 60);
//                                         }

//                                         if (break2 != null &&
//                                             break2In != null) {
//                                           int differencebreak2 = break2In
//                                               .difference(break2)
//                                               .inMilliseconds;
//                                           int absoluteDifference2 =
//                                               differencebreak2.abs();
//                                           hoursDifferenceBreak2 =
//                                               absoluteDifference2 /
//                                                   (1000 * 60 * 60);
//                                         }

//                                         double firstBreak = 0;
//                                         double secondBreak = 0;
//                                         if ((position.selectOption ?? "")
//                                             .contains("1 hour walk away")) {
//                                           firstBreak =
//                                               hoursDifferenceBreak1 ?? 0;
//                                           secondBreak =
//                                               hoursDifferenceBreak2 ?? 0;
//                                         }

//                                         final timeIn = position.actualStart ??
//                                             position.timeIn;
//                                         final timeOut = position.actualEnd ??
//                                             position.timeOut;
//                                         final timeInFormatted =
//                                             CustomWidgets.utcToTimezone(
//                                                 timeIn ?? '',
//                                                 submittedEventsController
//                                                         .newRequestDetailModel
//                                                         .value
//                                                         .eventData
//                                                         ?.eventTimeZone ??
//                                                     "");
//                                         final timeOutFormatted =
//                                             CustomWidgets.utcToTimezone(
//                                                 timeOut ?? '',
//                                                 submittedEventsController
//                                                         .newRequestDetailModel
//                                                         .value
//                                                         .eventData
//                                                         ?.eventTimeZone ??
//                                                     "");
//                                         final timeDiffData =
//                                             Calculator.calculateTimeDiffNew(
//                                           CustomWidgets
//                                               .utcToTimezoneDateAndTime(
//                                                   timeIn!,
//                                                   submittedEventsController
//                                                           .newRequestDetailModel
//                                                           .value
//                                                           .eventData
//                                                           ?.eventTimeZone ??
//                                                       ""),
//                                           CustomWidgets
//                                               .utcToTimezoneDateAndTime(
//                                                   timeOut!,
//                                                   submittedEventsController
//                                                           .newRequestDetailModel
//                                                           .value
//                                                           .eventData
//                                                           ?.eventTimeZone ??
//                                                       ""),
//                                           position.selectOption ?? "",
//                                           terms: submittedEventsController
//                                               .newRequestDetailModel
//                                               .value
//                                               .eventData
//                                               ?.terms,
//                                         );

//                                         final breaks = {
//                                           "firstBreak": firstBreak,
//                                           "secondBreak": secondBreak,
//                                         };

//                                         final data =
//                                             Calculator.calcEstimateForInvoice(
//                                           terms: submittedEventsController
//                                               .newRequestDetailModel
//                                               .value
//                                               .eventData
//                                               ?.terms,
//                                           appliedRate: rate.toDouble(),
//                                           isHalfDay:
//                                               (position.isHalfdayHours?.value ??
//                                                   false),
//                                           isHDOverride: (position
//                                                   .isHalfDayManualOverride
//                                                   ?.value ??
//                                               false),
//                                           timeDiffData: timeDiffData,
//                                           breaks: breaks,
//                                           numberOfHours: position.numberOfHours
//                                                   ?.toDouble() ??
//                                               0,
//                                           givenOtAndDt: {
//                                             "givenOt": position.oT,
//                                             "givenDt": position.dT,
//                                           },
//                                         );

//                                         final ftHours =
//                                             (data["ftHours"] ?? 0.0) * quantity;
//                                         final otHours =
//                                             (data["otHours"] ?? 0.0) * quantity;
//                                         final dtHours =
//                                             (data["dtHours"] ?? 0.0) * quantity;
//                                         final mealHours = (double.tryParse(
//                                                     position.mealPenaltyHours ??
//                                                         "0") ??
//                                                 0) *
//                                             quantity;
//                                         final total =
//                                             ((data["estimate"] ?? 0.0) +
//                                                     (mealHours * rate * 1.5)) *
//                                                 quantity;

//                                         final key = position.startDate ?? "N/A";

//                                         if (dayGroups.containsKey(key)) {
//                                           dayGroups[key] = {
//                                             'positions': [
//                                               ...dayGroups[key]!['positions'],
//                                               {
//                                                 'name': position.positionName,
//                                                 'ftHours': ftHours,
//                                                 'otHours': otHours,
//                                                 'dtHours': dtHours,
//                                                 'mealHours': mealHours,
//                                                 'total': total,
//                                                 'rate': rate,
//                                                 'quantity': quantity,
//                                                 'timeIn': timeInFormatted,
//                                                 'timeOut': timeOutFormatted,
//                                               },
//                                             ],
//                                             'total': dayGroups[key]!['total'] +
//                                                 total,
//                                           };
//                                         } else {
//                                           dayGroups[key] = {
//                                             'positions': [
//                                               {
//                                                 'name': position.positionName,
//                                                 'ftHours': ftHours,
//                                                 'otHours': otHours,
//                                                 'dtHours': dtHours,
//                                                 'mealHours': mealHours,
//                                                 'total': total,
//                                                 'rate': rate,
//                                                 'quantity': quantity,
//                                                 'timeIn': timeInFormatted,
//                                                 'timeOut': timeOutFormatted,
//                                               },
//                                             ],
//                                             'total': total,
//                                           };
//                                         }
//                                       });

//                                       return [
//                                         sessionNameRow(
//                                             session.sessionName ?? "N/A"),
//                                         ...dayGroups.entries.expand((entry) {
//                                           final date = entry.key;
//                                           final group = entry.value;
//                                           final positions =
//                                               group['positions'] as List;
//                                           final groupTotal =
//                                               group['total'] as double;
//                                           final formattedDate = CustomWidgets
//                                               .formattedStringDateTimeWithFormatIOS(
//                                                   date, "E MM/dd/yyyy");

//                                           List<DataRow> rows = [];

//                                           for (var position in positions) {
//                                             double baseRate =
//                                                 position['rate'] as double;

//                                             // Format timeIn and timeOut
//                                             final timeInFormatted =
//                                                 group['timeIn'];

//                                             final timeOutFormatted =
//                                                 group['timeOut'];

//                                             final timeDisplay =
//                                                 "${(timeInFormatted)} - ${(timeOutFormatted)}";

//                                             // FT Row
//                                             double ftHours =
//                                                 position['ftHours'] as double;
//                                             if (ftHours > 0) {
//                                               double amount =
//                                                   ftHours * baseRate;
//                                               rows.add(DataRow(
//                                                 cells: [
//                                                   DataCell(CustomText(
//                                                     text: formattedDate,
//                                                     textColor: whiteColor,
//                                                     textSize: 9,
//                                                   )),
//                                                   DataCell(CustomText(
//                                                       text: timeDisplay,
//                                                       textColor: whiteColor,
//                                                       textSize: 9)), // New
//                                                   DataCell(CustomText(
//                                                     text: position['name'] ??
//                                                         "N/A",
//                                                     textColor: whiteColor,
//                                                     textSize: 9,
//                                                   )),
//                                                   DataCell(CustomText(
//                                                     text: ftHours
//                                                         .toStringAsFixed(2),
//                                                     textColor: whiteColor,
//                                                     textSize: 9,
//                                                   )),
//                                                   DataCell(CustomText(
//                                                     text: baseRate
//                                                         .toStringAsFixed(2),
//                                                     textColor: whiteColor,
//                                                     textSize: 9,
//                                                   )),
//                                                   DataCell(CustomText(
//                                                     text: amount
//                                                         .toStringAsFixed(2),
//                                                     textColor: whiteColor,
//                                                     textSize: 9,
//                                                   )),
//                                                 ],
//                                               ));
//                                             }

//                                             // OT Row
//                                             double otHours =
//                                                 position['otHours'] as double;
//                                             if (otHours > 0) {
//                                               double otRate = baseRate * 1.5;
//                                               double amount = otHours * otRate;
//                                               rows.add(DataRow(
//                                                 cells: [
//                                                   DataCell(CustomText(
//                                                     text: formattedDate,
//                                                     textColor: whiteColor,
//                                                     textSize: 9,
//                                                   )),
//                                                   DataCell(
//                                                       Container()), // Empty Time column
//                                                   const DataCell(CustomText(
//                                                     text: 'OT',
//                                                     textColor: whiteColor,
//                                                     textSize: 9,
//                                                   )),
//                                                   DataCell(CustomText(
//                                                     text: otHours
//                                                         .toStringAsFixed(2),
//                                                     textColor: whiteColor,
//                                                     textSize: 9,
//                                                   )),
//                                                   DataCell(CustomText(
//                                                     text:
//                                                         '\$${otRate.toStringAsFixed(2)}',
//                                                     textColor: whiteColor,
//                                                     textSize: 9,
//                                                   )),
//                                                   DataCell(CustomText(
//                                                     text:
//                                                         '\$${amount.toStringAsFixed(2)}',
//                                                     textColor: whiteColor,
//                                                     textSize: 9,
//                                                   )),
//                                                 ],
//                                               ));
//                                             }

//                                             // DT Row
//                                             double dtHours =
//                                                 position['dtHours'] as double;
//                                             if (dtHours > 0) {
//                                               double dtRate = baseRate * 2.0;
//                                               double amount = dtHours * dtRate;
//                                               rows.add(DataRow(
//                                                 cells: [
//                                                   DataCell(CustomText(
//                                                     text: formattedDate,
//                                                     textColor: whiteColor,
//                                                     textSize: 9,
//                                                   )),
//                                                   DataCell(
//                                                       Container()), // Empty Time column
//                                                   const DataCell(CustomText(
//                                                     text: 'DT',
//                                                     textColor: whiteColor,
//                                                     textSize: 9,
//                                                   )),
//                                                   DataCell(CustomText(
//                                                     text: dtHours
//                                                         .toStringAsFixed(2),
//                                                     textColor: whiteColor,
//                                                     textSize: 9,
//                                                   )),
//                                                   DataCell(CustomText(
//                                                     text:
//                                                         '\$${dtRate.toStringAsFixed(2)}',
//                                                     textColor: whiteColor,
//                                                     textSize: 9,
//                                                   )),
//                                                   DataCell(CustomText(
//                                                     text:
//                                                         '\$${amount.toStringAsFixed(2)}',
//                                                     textColor: whiteColor,
//                                                     textSize: 9,
//                                                   )),
//                                                 ],
//                                               ));
//                                             }

//                                             // MP Row
//                                             double mealHours =
//                                                 position['mealHours'] as double;
//                                             if (mealHours > 0) {
//                                               double mpRate = baseRate * 1.5;
//                                               double amount =
//                                                   mealHours * mpRate;
//                                               rows.add(DataRow(
//                                                 cells: [
//                                                   DataCell(CustomText(
//                                                     text: formattedDate,
//                                                     textColor: whiteColor,
//                                                     textSize: 9,
//                                                   )),
//                                                   DataCell(
//                                                       Container()), // Empty Time column
//                                                   const DataCell(CustomText(
//                                                     text: 'MP',
//                                                     textColor: whiteColor,
//                                                     textSize: 9,
//                                                   )),
//                                                   DataCell(CustomText(
//                                                     text: mealHours
//                                                         .toStringAsFixed(2),
//                                                     textColor: whiteColor,
//                                                     textSize: 9,
//                                                   )),
//                                                   DataCell(CustomText(
//                                                     text:
//                                                         '\$${mpRate.toStringAsFixed(2)}',
//                                                     textColor: whiteColor,
//                                                     textSize: 9,
//                                                   )),
//                                                   DataCell(CustomText(
//                                                     text:
//                                                         '\$${amount.toStringAsFixed(2)}',
//                                                     textColor: whiteColor,
//                                                     textSize: 9,
//                                                   )),
//                                                 ],
//                                               ));
//                                             }
//                                           }

//                                           // Sub Total Row for the day
//                                           rows.add(DataRow(
//                                             cells: [
//                                               DataCell(Container()),
//                                               DataCell(Container()),
//                                               DataCell(Container()),
//                                               DataCell(
//                                                   Container()), // Empty Time column
//                                               const DataCell(CustomText(
//                                                 text: 'Sub Total',
//                                                 textColor: whiteColor,
//                                                 textSize: 9,
//                                               )),
//                                               DataCell(CustomText(
//                                                 text:
//                                                     '\$${groupTotal.toStringAsFixed(2)}',
//                                                 textColor: whiteColor,
//                                                 textSize: 9,
//                                               )),
//                                             ],
//                                           ));

//                                           return rows;
//                                         }),
//                                       ];
//                                     },
//                                   )
//                                 else if (clientConfigController
//                                         .selectedInvoiceType.value ==
//                                     "perPosition")
//                                   ...controller.filteredSessions
//                                       .asMap()
//                                       .entries
//                                       .expand((entry) {
//                                     final session = entry.value;
//                                     final positionGroups =
//                                         <String, Map<String, dynamic>>{};

//                                     session.positions?.forEach((position) {
//                                       // Calculate individual position metrics first
//                                       final rate = (position.estimateAppliedRate
//                                                       ?.toDouble() ??
//                                                   0) >
//                                               0
//                                           ? position.estimateAppliedRate
//                                                   ?.toDouble() ??
//                                               0.0
//                                           : position?.defaultRate?.toDouble() ??
//                                               0.0;
//                                       final quantity = position.quantity ?? 1;

//                                       // Calculate break durations
//                                       DateTime? break1 = DateTime.tryParse(
//                                           position.firstBreak ?? "");
//                                       DateTime? break1In = DateTime.tryParse(
//                                           position.afterFirstBreakIn ?? "");
//                                       DateTime? break2 = DateTime.tryParse(
//                                           position.secondBreak ?? "");
//                                       DateTime? break2In = DateTime.tryParse(
//                                           position.afterSecondBreakIn ?? "");

//                                       double? hoursDifferenceBreak2;
//                                       double? hoursDifferenceBreak1;
//                                       if (break1 != null && break1In != null) {
//                                         int differencebreak1 = break1In
//                                             .difference(break1)
//                                             .inMilliseconds;
//                                         int absoluteDifference1 =
//                                             differencebreak1.abs();
//                                         // Convert milliseconds to hours
//                                         hoursDifferenceBreak1 =
//                                             absoluteDifference1 /
//                                                 (1000 * 60 * 60);
//                                       }

//                                       if (break2 != null && break2In != null) {
//                                         int differencebreak2 = break2In
//                                             .difference(break2)
//                                             .inMilliseconds;
//                                         int absoluteDifference2 =
//                                             differencebreak2.abs();

//                                         // Convert milliseconds to hours
//                                         hoursDifferenceBreak2 =
//                                             absoluteDifference2 /
//                                                 (1000 * 60 * 60);
//                                       }

//                                       // Get the absolute value of the time difference
//                                       double firstBreak = 0;
//                                       double secondBreak = 0;
//                                       if ((position.selectOption ?? "")
//                                           .contains("1 hour walk away")) {
//                                         if (position.timeIn == "TBD" ||
//                                             position.timeOut == "TBD") {
//                                           firstBreak =
//                                               hoursDifferenceBreak1 ?? 0;
//                                           secondBreak =
//                                               hoursDifferenceBreak2 ?? 0;
//                                         } else {
//                                           firstBreak =
//                                               hoursDifferenceBreak1 ?? 0;
//                                           secondBreak =
//                                               hoursDifferenceBreak2 ?? 0;
//                                         }
//                                       }
//                                       // Calculate time differences
//                                       final timeIn = position.actualStart ??
//                                           position.timeIn;
//                                       final timeOut = position.actualEnd ??
//                                           position.timeOut;

//                                       final timeInFormatted =
//                                           CustomWidgets.utcToTimezone(
//                                               timeIn ?? '',
//                                               submittedEventsController
//                                                       .newRequestDetailModel
//                                                       .value
//                                                       .eventData
//                                                       ?.eventTimeZone ??
//                                                   "");
//                                       final timeOutFormatted =
//                                           CustomWidgets.utcToTimezone(
//                                               timeOut ?? '',
//                                               submittedEventsController
//                                                       .newRequestDetailModel
//                                                       .value
//                                                       .eventData
//                                                       ?.eventTimeZone ??
//                                                   "");
//                                       final timeDiffData =
//                                           Calculator.calculateTimeDiffNew(
//                                         CustomWidgets.utcToTimezoneDateAndTime(
//                                             timeIn!,
//                                             submittedEventsController
//                                                     .newRequestDetailModel
//                                                     .value
//                                                     .eventData
//                                                     ?.eventTimeZone ??
//                                                 ""),
//                                         CustomWidgets.utcToTimezoneDateAndTime(
//                                             timeOut!,
//                                             submittedEventsController
//                                                     .newRequestDetailModel
//                                                     .value
//                                                     .eventData
//                                                     ?.eventTimeZone ??
//                                                 ""),
//                                         position.selectOption ?? "",
//                                         terms: submittedEventsController
//                                             .newRequestDetailModel
//                                             .value
//                                             .eventData
//                                             ?.terms,
//                                       );

//                                       final breaks = {
//                                         "firstBreak": firstBreak,
//                                         "secondBreak": secondBreak,
//                                       };

//                                       // Get calculation data
//                                       final data =
//                                           Calculator.calcEstimateForInvoice(
//                                         terms: submittedEventsController
//                                             .newRequestDetailModel
//                                             .value
//                                             .eventData
//                                             ?.terms,
//                                         appliedRate: rate.toDouble(),
//                                         isHalfDay:
//                                             (position.isHalfdayHours?.value ??
//                                                 false),
//                                         isHDOverride: (position
//                                                 .isHalfDayManualOverride
//                                                 ?.value ??
//                                             false),
//                                         timeDiffData: timeDiffData,
//                                         breaks: breaks,
//                                         numberOfHours: position.numberOfHours
//                                                 ?.toDouble() ??
//                                             0,
//                                         givenOtAndDt: {
//                                           "givenOt": position.oT,
//                                           "givenDt": position.dT,
//                                         },
//                                       );

//                                       // Calculate metrics
//                                       final ftHours =
//                                           (data["ftHours"] ?? 0.0) * quantity;
//                                       final otHours =
//                                           (data["otHours"] ?? 0.0) * quantity;
//                                       final dtHours =
//                                           (data["dtHours"] ?? 0.0) * quantity;
//                                       final mealHours = (double.tryParse(
//                                                   position.mealPenaltyHours ??
//                                                       "0") ??
//                                               0) *
//                                           quantity;
//                                       final total = ((data["estimate"] ?? 0.0) +
//                                               (mealHours * rate * 1.5)) *
//                                           quantity;

//                                       // Group by position ID (or name if ID not available)
//                                       // final key = position.positionId ??
//                                       //     position.positionName ??
//                                       //     "N/A";
//                                       final key = [
//                                         position.positionId ?? "N/A",
//                                         position.startDate ?? "N/A",
//                                         position.oT?.toString() ?? "0",
//                                         ftHours.toString(),
//                                         otHours.toString(),
//                                         dtHours.toString(),
//                                         position.isHalfdayHours?.value
//                                                 .toString() ??
//                                             "false",
//                                         position.isHalfDayManualOverride?.value
//                                                 .toString() ??
//                                             "false",
//                                         position.assignedContractor ?? "N/A",
//                                         mealHours.toString(),
//                                         "${firstBreak}_$secondBreak",
//                                       ].join('_');

//                                       if (positionGroups.containsKey(key)) {
//                                         positionGroups[key] = {
//                                           'quantity':
//                                               positionGroups[key]!['quantity'] +
//                                                   quantity,
//                                           'ftHours':
//                                               positionGroups[key]!['ftHours'] +
//                                                   ftHours,
//                                           'otHours':
//                                               positionGroups[key]!['otHours'] +
//                                                   otHours,
//                                           'dtHours':
//                                               positionGroups[key]!['dtHours'] +
//                                                   dtHours,
//                                           'mealHours': positionGroups[key]![
//                                                   'mealHours'] +
//                                               mealHours,
//                                           'total':
//                                               positionGroups[key]!['total'] +
//                                                   total,
//                                           'rate': rate,
//                                           'name': position.positionName,
//                                           'date': position.startDate,
//                                           'isHalfdayHours':
//                                               position.isHalfdayHours?.value ??
//                                                   false,
//                                           'isHalfDayManualOverride': position
//                                                   .isHalfDayManualOverride
//                                                   ?.value ??
//                                               false,
//                                           'assignedContractor':
//                                               position.assignedContractor ??
//                                                   "N/A",
//                                           'breaks': breaks,
//                                           'timeIn': timeInFormatted,
//                                           'timeOut': timeOutFormatted,
//                                         };
//                                       } else {
//                                         positionGroups[key] = {
//                                           'quantity': quantity,
//                                           'ftHours': ftHours,
//                                           'otHours': otHours,
//                                           'dtHours': dtHours,
//                                           'mealHours': mealHours,
//                                           'total': total,
//                                           'rate': rate,
//                                           'name': position.positionName,
//                                           'date': position.startDate,
//                                           'isHalfdayHours':
//                                               position.isHalfdayHours?.value ??
//                                                   false,
//                                           'isHalfDayManualOverride': position
//                                                   .isHalfDayManualOverride
//                                                   ?.value ??
//                                               false,
//                                           'assignedContractor':
//                                               position.assignedContractor ??
//                                                   "N/A",
//                                           'breaks': breaks,
//                                           'timeIn': timeInFormatted,
//                                           'timeOut': timeOutFormatted,
//                                         };
//                                       }

//                                       // sessionTotal += total;
//                                     });

//                                     // Build rows for this session
//                                     int count = 1;
//                                     return [
//                                       sessionNameRow(
//                                           session.sessionName ?? "N/A"),
//                                       ...positionGroups.values.expand((group) {
//                                         List<DataRow> rows = [];
//                                         double baseRate =
//                                             group['rate'] as double;
//                                         String formattedDate = CustomWidgets
//                                             .formattedStringDateTimeWithFormatIOS(
//                                                 group['date'], "E MM/dd/yyyy");

//                                         double groupTotal = 0.0;
//                                         // Format timeIn and timeOut
//                                         final timeInFormatted = group['timeIn'];

//                                         final timeOutFormatted =
//                                             group['timeOut'];

//                                         final timeDisplay =
//                                             "${(timeInFormatted)} - ${(timeOutFormatted)}";

//                                         // FT Row
//                                         double ftHours =
//                                             group['ftHours'] as double;
//                                         if (ftHours > 0) {
//                                           double amount = ftHours * baseRate;
//                                           groupTotal += amount;
//                                           rows.add(DataRow(
//                                             cells: [
//                                               DataCell(CustomText(
//                                                 text: formattedDate,
//                                                 textColor: whiteColor,
//                                                 textSize: 9,
//                                               )),
//                                               DataCell(CustomText(
//                                                   text: timeDisplay,
//                                                   textColor: whiteColor,
//                                                   textSize: 9)), // New Time
//                                               DataCell(CustomText(
//                                                 text: group['name'] ?? "N/A",
//                                                 textColor: whiteColor,
//                                                 textSize: 9,
//                                               )),
//                                               DataCell(CustomText(
//                                                 text:
//                                                     ftHours.toStringAsFixed(2),
//                                                 textColor: whiteColor,
//                                                 textSize: 9,
//                                               )),
//                                               DataCell(CustomText(
//                                                 text:
//                                                     baseRate.toStringAsFixed(2),
//                                                 textColor: whiteColor,
//                                                 textSize: 9,
//                                               )),
//                                               DataCell(CustomText(
//                                                 text: amount.toStringAsFixed(2),
//                                                 textColor: whiteColor,
//                                                 textSize: 9,
//                                               )),
//                                             ],
//                                           ));
//                                         }

//                                         // OT Row
//                                         double otHours =
//                                             group['otHours'] as double;
//                                         if (otHours > 0) {
//                                           double otRate = baseRate * 1.5;
//                                           double amount = otHours * otRate;
//                                           groupTotal += amount;
//                                           rows.add(DataRow(
//                                             cells: [
//                                               DataCell(CustomText(
//                                                 text: formattedDate,
//                                                 textColor: whiteColor,
//                                                 textSize: 9,
//                                               )),
//                                               DataCell(
//                                                   Container()), // Empty Time column
//                                               const DataCell(CustomText(
//                                                 text: 'OT',
//                                                 textColor: whiteColor,
//                                                 textSize: 9,
//                                               )),
//                                               DataCell(CustomText(
//                                                 text:
//                                                     otHours.toStringAsFixed(2),
//                                                 textColor: whiteColor,
//                                                 textSize: 9,
//                                               )),
//                                               DataCell(CustomText(
//                                                 text:
//                                                     '\$${otRate.toStringAsFixed(2)}',
//                                                 textColor: whiteColor,
//                                                 textSize: 9,
//                                               )),
//                                               DataCell(CustomText(
//                                                 text:
//                                                     '\$${amount.toStringAsFixed(2)}',
//                                                 textColor: whiteColor,
//                                                 textSize: 9,
//                                               )),
//                                             ],
//                                           ));
//                                         }

//                                         // DT Row
//                                         double dtHours =
//                                             group['dtHours'] as double;
//                                         if (dtHours > 0) {
//                                           double dtRate = baseRate * 2.0;
//                                           double amount = dtHours * dtRate;
//                                           groupTotal += amount;
//                                           rows.add(DataRow(
//                                             cells: [
//                                               DataCell(CustomText(
//                                                 text: formattedDate,
//                                                 textColor: whiteColor,
//                                                 textSize: 9,
//                                               )),
//                                               const DataCell(CustomText(
//                                                 text: 'DT',
//                                                 textColor: whiteColor,
//                                                 textSize: 9,
//                                               )),
//                                               DataCell(
//                                                   Container()), // Empty Time column
//                                               DataCell(CustomText(
//                                                 text:
//                                                     dtHours.toStringAsFixed(2),
//                                                 textColor: whiteColor,
//                                                 textSize: 9,
//                                               )),
//                                               DataCell(CustomText(
//                                                 text:
//                                                     '\$${dtRate.toStringAsFixed(2)}',
//                                                 textColor: whiteColor,
//                                                 textSize: 9,
//                                               )),
//                                               DataCell(CustomText(
//                                                 text:
//                                                     '\$${amount.toStringAsFixed(2)}',
//                                                 textColor: whiteColor,
//                                                 textSize: 9,
//                                               )),
//                                             ],
//                                           ));
//                                         }

//                                         // MP Row
//                                         double mealHours =
//                                             group['mealHours'] as double;
//                                         if (mealHours > 0) {
//                                           double mpRate = baseRate * 1.5;
//                                           double amount = mealHours * mpRate;
//                                           groupTotal += amount;
//                                           rows.add(DataRow(
//                                             cells: [
//                                               DataCell(CustomText(
//                                                 text: formattedDate,
//                                                 textColor: whiteColor,
//                                                 textSize: 9,
//                                               )),
//                                               DataCell(
//                                                   Container()), // Empty Time column
//                                               const DataCell(CustomText(
//                                                 text: 'MP',
//                                                 textColor: whiteColor,
//                                                 textSize: 9,
//                                               )),
//                                               DataCell(CustomText(
//                                                 text: mealHours
//                                                     .toStringAsFixed(2),
//                                                 textColor: whiteColor,
//                                                 textSize: 9,
//                                               )),
//                                               DataCell(CustomText(
//                                                 text:
//                                                     '\$${mpRate.toStringAsFixed(2)}',
//                                                 textColor: whiteColor,
//                                                 textSize: 9,
//                                               )),
//                                               DataCell(CustomText(
//                                                 text:
//                                                     '\$${amount.toStringAsFixed(2)}',
//                                                 textColor: whiteColor,
//                                                 textSize: 9,
//                                               )),
//                                             ],
//                                           ));
//                                         }

//                                         // Sub Total Row
//                                         if (clientConfigController
//                                                 .selectedInvoiceType.value !=
//                                             "hideSubTotal") {
//                                           rows.add(DataRow(
//                                             cells: [
//                                               DataCell(Container()),
//                                               DataCell(Container()),
//                                               DataCell(Container()),
//                                               DataCell(
//                                                   Container()), // Empty Time column
//                                               const DataCell(CustomText(
//                                                 text: 'Sub Total',
//                                                 textColor: whiteColor,
//                                                 textSize: 9,
//                                               )),
//                                               DataCell(CustomText(
//                                                 text:
//                                                     '\$${groupTotal.toStringAsFixed(2)}',
//                                                 textColor: whiteColor,
//                                                 textSize: 9,
//                                               )),
//                                             ],
//                                           ));
//                                         }
//                                         return rows;
//                                       }),
//                                     ];
//                                   }),

// // Use reimbursementTotals directly
//                                 if (controller.reimbursementTotals.isNotEmpty)
//                                   ...controller.reimbursementTotals
//                                       .map((reimbursement) {
//                                     return positionTaxAndTotal(
//                                       "Reimbursement (${reimbursement['categoryType']})",
//                                       "\$${reimbursement['total'].toStringAsFixed(2)}",
//                                     );
//                                   }).toList(),

//                                 positionTaxAndTotal(
//                                   "Tax(${model.eventData?.tax?.taxValue}%)",
//                                   "\$${(controller.invoiceVatAmount.value ?? 0.0).toStringAsFixed(2)}",
//                                 ),
//                                 positionTaxAndTotal(
//                                   "Grand Total",
//                                   "\$${controller.invoiceGrandTotal.value}",
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                     Positioned(
//                       left: 0,
//                       top: 0,
//                       bottom: 0,
//                       width: 15,
//                       child: Container(
//                         decoration: BoxDecoration(
//                           gradient: LinearGradient(
//                             colors: [
//                               Colors.black.withOpacity(0.5),
//                               Colors.transparent
//                             ],
//                             begin: Alignment.centerLeft,
//                             end: Alignment.centerRight,
//                           ),
//                         ),
//                       ),
//                     ),
//                     Positioned(
//                       right: 0,
//                       top: 0,
//                       bottom: 0,
//                       width: 15,
//                       child: Container(
//                         decoration: BoxDecoration(
//                           gradient: LinearGradient(
//                             colors: [
//                               Colors.transparent,
//                               Colors.black.withOpacity(0.5)
//                             ],
//                             begin: Alignment.centerLeft,
//                             end: Alignment.centerRight,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
              ],
            );
          }),
          SizedBox(height: 2.h),
          Row(
            children: [
              Expanded(
                child: _isLoadingInvoice
                    ? const Center(
                        child: CupertinoActivityIndicator(
                            color: whiteColor, radius: 12))
                    : CustomButton(
                        onTap: () async {
                          setState(() => _isLoadingInvoice = true);

                          final eventId = submittedEventsController
                              .newRequestDetailModel.value.eventData?.sId;
                          final inVoiceId = invoice?.id;
                          try {
                            await ApiService.downloadInvoicePDF(
                              inVoiceId: inVoiceId,
                              eventId: eventId!,
                              fileName: 'Invoice_$eventId',
                            );
                            setState(() => _isLoadingInvoice = false);
                          } catch (e) {
                            setState(() => _isLoadingInvoice = false);
                            // Handle error
                          }
                          // _generatePdfPO();
                        },
                        color: nameColor,
                        title: 'Download PDF',
                      ),
              ),
              SizedBox(width: 2.w),
            ],
          ),
          SizedBox(height: 2.h),
        ],
      ),
    );
  }

  Widget _infoTitleValue(String title, String value) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomText(
              text: title,
              textColor: Colors.lightBlueAccent,
              textSize: 9,
            ),
            Expanded(
              child: CustomText(
                text: value,
                textColor: whiteColor,
                textSize: 9,
              ),
            ),
          ],
        ),
        SizedBox(height: 0.5.h),
      ],
    );
  }

  DataRow sessionNameRow(String sessionName) {
    return DataRow(color: const WidgetStatePropertyAll(blackColor), cells: [
      DataCell(CustomText(
        text: sessionName,
        textColor: whiteColor,
        textSize: 9,
      )),
      const DataCell(SizedBox.shrink()),
      const DataCell(SizedBox.shrink()),
      const DataCell(SizedBox.shrink()),
      const DataCell(SizedBox.shrink()),
      const DataCell(SizedBox.shrink()),
    ]);
  }

  DataColumn tableColum(String value) {
    return DataColumn(
        label: CustomText(
      text: value,
      textColor: whiteColor,
      textSize: 9,
    ));
  }

  DataRow positionTaxAndTotal(String field, String value) {
    return DataRow(color: const WidgetStatePropertyAll(blackColor), cells: [
      const DataCell(SizedBox.shrink()),
      const DataCell(SizedBox.shrink()),
      const DataCell(SizedBox.shrink()),
      const DataCell(SizedBox.shrink()),
      DataCell(CustomText(
        text: field,
        textColor: whiteColor,
        textSize: 9,
      )),
      DataCell(CustomText(
        text: value,
        textColor: whiteColor,
        textSize: 9,
      )),
    ]);
  }

  void _generatePdfPO() {
    final controller = Get.find<ClientEstimateController>();
    final model =
        Get.find<SubmittedEventsController>().newRequestDetailModel.value;

    GenerateInvoicePDF.generate(
        eventData: model.eventData!,
        sessionData: controller.filteredSessions,
        contactInformationData: model.contactInformationData!,
        invoiceType: controller.currentInvoiceType.value,
        subtotalAmount: controller.invoiceSubtotal.value,
        vatAmount: controller.invoiceVatAmount.value,
        grandTotal: controller.invoiceGrandTotal.value,
        invoiceNumber: controller.currentInvoice.value?.inVoiceNumber,
        PONumber: controller.currentInvoice.value?.poNumber,
        reimbursementTotals: controller.reimbursementTotals);
  }
}
