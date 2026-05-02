import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/session_positions_model.dart';
import 'package:showphaze/ui/client_side/home/controller/client_config_controller.dart';
import 'package:showphaze/ui/client_side/home/controller/submitted_event_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_event_name_venue_widget.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_switch.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../../services/js_calculator_service.dart';
import 'generate_po_session_position.dart';

class PoGenerationScreen extends StatefulWidget {
  const PoGenerationScreen({super.key});

  @override
  State<PoGenerationScreen> createState() => _PoGenerationScreenState();
}

class _PoGenerationScreenState extends State<PoGenerationScreen> {
  final RxBool isCalculatingTotals = false.obs;
  final submittedEventsController = Get.find<SubmittedEventsController>();
  final clientConfigController = Get.find<ClientConfigController>();
  final RxBool showOTDTSeparately = false.obs;
  Map<String, Map<String, double>> sessionTotalsMap = {};

  bool _isCalculating = false;

  @override
  void initState() {
    super.initState();
    // Calculate totals after screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _calculateSessionTotals();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomWidgets.noAppBar(),
      body: CustomBackgroundContainer(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Column(
            children: [
              CommonToolBar(),
              SizedBox(height: 2.h),
              const CustomText(
                text: "Purchase Order",
                textColor: whiteColor,
                fontWeight: FontWeight.w400,
              ),
              SizedBox(height: 2.h),
              Expanded(
                child: Obx(() {
                  NewRequestDetailModel model =
                      submittedEventsController.newRequestDetailModel.value;

                  return submittedEventsController.isLoading.value
                      ? CustomWidgets.showScreenLoader()
                      : SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Event Information Section
                              _buildSectionHeader("Event Information"),
                              SizedBox(height: 1.h),
                              _buildEventInformationCard(model),

                              SizedBox(height: 2.h),

                              // Contact Information Section
                              _buildSectionHeader("Contact Information"),
                              SizedBox(height: 1.h),
                              _buildContactInformationCard(model),

                              SizedBox(height: 2.h),

                              // Sessions Section with OT/DT Switch
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  _buildSectionHeader("Sessions"),
                                  Row(
                                    children: [
                                      const CustomText(
                                        text: 'Show OT/DT Separately',
                                        textColor: whiteColor,
                                        textSize: 12,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      SizedBox(width: 1.5.w),
                                      Obx(
                                        () => CustomSwitch(
                                          isActive: showOTDTSeparately.value,
                                          onChanged: (value) {
                                            showOTDTSeparately.value = value;
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              SizedBox(height: 1.h),
                              _buildSessionsList(),

                              SizedBox(height: 2.h),

                              // Add the totals section
                              _buildSectionHeader("Total"),
                              SizedBox(height: 1.h),

                              _buildTotalsSection(),

                              // SizedBox(height: 2.h),

                              // // Generate PO Button
                              // CustomButton(
                              //   onTap: () {
                              //     _generatePO();
                              //   },
                              //   color: greenColor,
                              //   title: 'Generate & Download PO',
                              // ),

                              SizedBox(height: 2.h),
                            ],
                          ),
                        );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _calculateSessionTotals() async {
    if (_isCalculating) return;
    _isCalculating = true;
    isCalculatingTotals.value = true;

    sessionTotalsMap.clear();

    // Show loader once for all calculations
    // CustomWidgets.showLoader();

    try {
      for (var session in clientConfigController.sessionsList) {
        double regularEstimate = 0; // fullTimeEstimate
        double overtimeEstimate = 0; // overTimeEstimate
        double totalEstimate =
            0; // totalEstimate (already includes 1.2 multiplier)

        // Fetch positions for this specific session
        await submittedEventsController.hitGetSessionPositions(
          session.sId ?? '',
          showLoader: false, // Don't show individual loaders
        );

        // Get positions from the fetched list
        var positions =
            submittedEventsController.newRequestPositionDetailsList.value;

        for (var positionsDetails in positions) {
          var eventData =
              submittedEventsController.newRequestDetailModel.value.eventData;

          // Get time values
          String? timeIn = positionsDetails.timeIn;
          String? timeOut = positionsDetails.timeOut;

          // Get client preferred rate
          double? clientPreferredRate =
              positionsDetails.clientPreferredRate?.toDouble() ?? 0;

          double hoursDifferenceBreak1 = 0.0;
          DateTime? break1 =
              DateTime.tryParse(positionsDetails.firstBreak ?? "");

          DateTime? break1In =
              DateTime.tryParse(positionsDetails.afterFirstBreakIn ?? "");
          if (break1 != null && break1In != null) {
            int differencebreak1 = break1In.difference(break1).inMilliseconds;
            int absoluteDifference1 = differencebreak1.abs();
            // Convert milliseconds to hours
            if (positionsDetails.selectOption != "meal provided" &&
                positionsDetails.selectOption != "NA") {
              hoursDifferenceBreak1 = absoluteDifference1 / (1000 * 60 * 60);
            }
          }

          if (positionsDetails.timeIn == "TBD" ||
              positionsDetails.timeOut == "TBD") {
            if (positionsDetails.numberOfHours! > 5) {
              if (positionsDetails.selectOption != "meal provided" &&
                  positionsDetails.selectOption != "NA") {
                hoursDifferenceBreak1 = 1;
              }
            }
          }

          bool isFullDay = positionsDetails.positionData!.isFullDay ??
              positionsDetails.isFullDay ??
              false;
          bool isHalfDay = (positionsDetails.isHalfdayHours?.value ?? false)
              ? (positionsDetails.positionTerms?.clientHalfDayInc ??
                  eventData?.terms?.clientHalfDayInc ??
                  false)
              : false;
          bool isHourlyRate =
              positionsDetails.positionTerms?.clientHourlyRate ??
                  eventData?.terms?.clientHourlyRate ??
                  false;

          // Calculate estimates using JS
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
            fullDayHours:
                (positionsDetails.positionTerms?.termsForClient ?? false)
                    ? positionsDetails.positionTerms?.fullDayHours
                    : eventData?.terms?.fullDayHours,
            overTimeHours:
                (positionsDetails.positionTerms?.termsForClient ?? false)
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

          double fullTimeEstimate =
              estimates["fullTimeEstimate"] ?? 0; // Excluding OT/DT
          double overTimeEstimate =
              estimates["overTimeEstimate"] ?? 0; // OT/DT only
          double total =
              estimates["totalEstimate"] ?? 0; // (fullTime + overTime) * 1.2

          regularEstimate += fullTimeEstimate;
          overtimeEstimate += overTimeEstimate;
          totalEstimate += total;
        }

        sessionTotalsMap[session.sId ?? ''] = {
          'fullTimeEstimate': regularEstimate, // exc OT/DT
          'overTimeEstimate': overtimeEstimate, // OT/DT only
          'totalEstimate': totalEstimate, // Total with 1.2 multiplier
        };
      }
    } catch (e) {
      print('Error calculating session totals: $e');
    } finally {
      // Hide loader after all calculations
      // CustomWidgets.hideLoader();
      isCalculatingTotals.value = false;
      _isCalculating = false;
      if (mounted) {
        setState(() {});
      }
    }
  }

  Widget _buildSectionHeader(String title) {
    return CustomText(
      text: title,
      textColor: whiteColor,
      textSize: 15,
      fontWeight: FontWeight.w500,
    );
  }

// Add this method after _buildSessionsList()
  // Update _buildTotalsSection method
  Widget _buildTotalsSection() {
    return Obx(() {
      if (isCalculatingTotals.value) {
        return CustomWidgets.cupertino();
      }
      if (sessionTotalsMap.isEmpty) {
        return const SizedBox.shrink();
      }

      // Calculate grand totals
      double grandTotalEstimate = 0;
      double grandFullTimeEstimate = 0;
      double grandOverTimeEstimate = 0;

      for (var totals in sessionTotalsMap.values) {
        grandTotalEstimate += totals['totalEstimate'] ?? 0;
        grandFullTimeEstimate += totals['fullTimeEstimate'] ?? 0;
        grandOverTimeEstimate += totals['overTimeEstimate'] ?? 0;
      }

      // Fixed 20% tax rate
      const taxRate = 20.0;
      final vatAmount = grandTotalEstimate * (taxRate / 100);
      final finalTotal = grandTotalEstimate + vatAmount;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          border: Border.all(color: pinkColor),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Session totals
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: clientConfigController.sessionsList.length,
              itemBuilder: (context, index) {
                final session = clientConfigController.sessionsList[index];
                final sessionTotal =
                    sessionTotalsMap[session.sId ?? '']?['totalEstimate'] ?? 0;
                final fullTimeEstimate = sessionTotalsMap[session.sId ?? '']
                        ?['fullTimeEstimate'] ??
                    0;

                return Padding(
                  padding: EdgeInsets.only(bottom: 0.5.h),
                  child: Obx(() => Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: CustomText(
                              text: showOTDTSeparately.value
                                  ? "${session.sessionName} (exc. OT/DT):"
                                  : "${session.sessionName} (sub total):",
                              textColor: whiteColor,
                              textSize: 11,
                            ),
                          ),
                          CustomText(
                            text: showOTDTSeparately.value
                                ? "+\$ ${fullTimeEstimate.toStringAsFixed(2)}"
                                : "+\$ ${sessionTotal.toStringAsFixed(2)}",
                            textColor: whiteColor,
                            textSize: 11,
                          ),
                        ],
                      )),
                );
              },
            ),

            Divider(color: pinkColor, height: 2.h),

            // Wrap only the part that uses observable in Obx
            // Obx(() {
            //   // Estimate total (with/without OT/DT)
            //   if (showOTDTSeparately.value) {
            //     return Column(
            //       children: [
            //         Row(
            //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //           children: [
            //             const CustomText(
            //               text: "Estimate (exc. OT/DT):",
            //               textColor: whiteColor,
            //               textSize: 11,
            //             ),
            //             CustomText(
            //               text: "\$ ${grandFullTimeEstimate.toStringAsFixed(2)}",
            //               textColor: whiteColor,
            //               textSize: 11,
            //             ),
            //           ],
            //         ),
            //         SizedBox(height: 0.5.h),
            //         Row(
            //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //           children: [
            //             const CustomText(
            //               text: "Total OT/DT:",
            //               textColor: whiteColor,
            //               textSize: 11,
            //             ),
            //             CustomText(
            //               text: "+\$ ${grandOverTimeEstimate.toStringAsFixed(2)}",
            //               textColor: whiteColor,
            //               textSize: 11,
            //             ),
            //           ],
            //         ),
            //         SizedBox(height: 0.5.h),
            //         Divider(color: pinkColor, height: 1.h),
            //         SizedBox(height: 0.5.h),
            //       ],
            //     );
            //   }
            //   return const SizedBox.shrink();
            // }),

            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const CustomText(
                      text: "Estimate (exc. OT/DT):",
                      textColor: whiteColor,
                      textSize: 11,
                    ),
                    CustomText(
                      text: "\$ ${grandFullTimeEstimate.toStringAsFixed(2)}",
                      textColor: whiteColor,
                      textSize: 11,
                    ),
                  ],
                ),
                SizedBox(height: 0.5.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const CustomText(
                      text: "Total OT/DT:",
                      textColor: whiteColor,
                      textSize: 11,
                    ),
                    CustomText(
                      text: "+\$ ${grandOverTimeEstimate.toStringAsFixed(2)}",
                      textColor: whiteColor,
                      textSize: 11,
                    ),
                  ],
                ),
                SizedBox(height: 0.5.h),
                Divider(color: pinkColor, height: 1.h),
                SizedBox(height: 0.5.h),
              ],
            ),

            // Grand Total - Changed to show grandTotalEstimate instead of grandTotalWithVat
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const CustomText(
                  text: "Grand Total:",
                  textColor: whiteColor,
                  textSize: 12,
                  fontWeight: FontWeight.w500,
                ),
                CustomText(
                  text:
                      "\$ ${grandTotalEstimate.toStringAsFixed(2)}", // Changed from grandTotalWithVat
                  textColor: pinkColor,
                  textSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ],
            ),

            SizedBox(height: 1.h),

            // Final Total with Service Charge (20%)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const CustomText(
                  text: "Final Total (inc. 20% S.C):",
                  textColor: whiteColor,
                  textSize: 12,
                  fontWeight: FontWeight.w500,
                ),
                CustomText(
                  text: "\$ ${finalTotal.toStringAsFixed(2)}",
                  textColor: pinkColor,
                  textSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _buildEventInformationCard(NewRequestDetailModel model) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border.all(color: pinkColor),
        borderRadius: BorderRadius.circular(5),
      ),
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CommonEventNameVenueWidget(
            eventName: model.eventData?.eventName ?? "",
            eventVenue: model.eventData?.eventVenue ?? "",
          ),
          SizedBox(height: 1.h),

          // Venue Address
          const CustomText(
            text: "Venue Address:",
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
              model.eventData?.venueZipCode,
            ]
                .where((part) => part != null && part.trim().isNotEmpty)
                .join(', '),
            textColor: whiteColor,
            textSize: 12,
          ),

          SizedBox(height: 1.h),
          Divider(color: pinkColor, height: 2.h),

          // Event Dates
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
                    Expanded(
                      child: CustomText(
                        text:
                            CustomWidgets.formattedStringDateTimeWithFormatIOS(
                          model.eventData?.eventStart ?? "",
                          "E MM/dd/yyyy",
                        ),
                        textColor: whiteColor,
                        textSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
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
                      text: CustomWidgets.formattedStringDateTimeWithFormatIOS(
                        model.eventData?.eventEnd ?? "",
                        "E MM/dd/yyyy",
                      ),
                      textColor: whiteColor,
                      textSize: 12,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContactInformationCard(NewRequestDetailModel model) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border.all(color: pinkColor),
        borderRadius: BorderRadius.circular(5),
      ),
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // First Name
          Row(
            children: [
              const CustomText(
                text: "First Name:",
                textColor: pinkColor,
                textSize: 11,
              ),
              SizedBox(width: 1.w),
              Expanded(
                child: CustomText(
                  text: model.contactInformationData?.firstName ?? "",
                  textColor: whiteColor,
                  textSize: 12,
                ),
              ),
            ],
          ),
          SizedBox(height: 0.5.h),

          // Last Name
          Row(
            children: [
              const CustomText(
                text: "Last Name:",
                textColor: pinkColor,
                textSize: 11,
              ),
              SizedBox(width: 1.w),
              Expanded(
                child: CustomText(
                  text: model.contactInformationData?.lastName ?? "",
                  textColor: whiteColor,
                  textSize: 12,
                ),
              ),
            ],
          ),
          SizedBox(height: 1.h),

          // Phone and Email
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CustomText(
                      text: "Phone: ",
                      textColor: pinkColor,
                      textSize: 11,
                    ),
                    Expanded(
                      child: CustomText(
                        text: model.contactInformationData?.mobile ?? "",
                        textColor: whiteColor,
                        textSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CustomText(
                      text: "Email: ",
                      textColor: pinkColor,
                      textSize: 11,
                    ),
                    Expanded(
                      child: CustomText(
                        text: model.contactInformationData?.email ?? "",
                        textColor: whiteColor,
                        textSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 1.h),

          // Company Name
          const CustomText(
            text: "Company Name:",
            textColor: pinkColor,
            textSize: 11,
          ),
          CustomText(
            text: model.contactInformationData?.company ?? "",
            textColor: whiteColor,
            textSize: 12,
          ),
        ],
      ),
    );
  }

  Widget _buildSessionsList() {
    return Obx(() {
      if (clientConfigController.sessionsList.isEmpty) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            border: Border.all(color: pinkColor),
            borderRadius: BorderRadius.circular(5),
          ),
          child: const Center(
            child: CustomText(
              text: "No Sessions Available",
              textColor: whiteColor,
              textSize: 12,
            ),
          ),
        );
      }

      return ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: clientConfigController.sessionsList.length,
        itemBuilder: (context, index) {
          SessionPositionsNewModel? sessionModel =
              clientConfigController.sessionsList[index];

          return InkWell(
            onTap: () {
              // submittedEventsController.sessionId.value =
              //     sessionModel.sId ?? "";
              // Get.toNamed(
              //   Routes.clientSessionInfoScreen,
              //   arguments: {
              //     'startDate': sessionModel.sessionStart,
              //     'endDate': sessionModel.sessionEnd,
              //     "number": 2,
              //     "sessionId": sessionModel.sId,
              //     "eventId": sessionModel.eventId
              //   },
              // );
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              margin: const EdgeInsets.only(bottom: 15),
              decoration: BoxDecoration(
                border: Border.all(color: pinkColor),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Session Name and Positions Count
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: CustomText(
                          text: sessionModel.sessionName ?? "",
                          textColor: whiteColor,
                          textSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Row(
                        children: [
                          Image(
                            image:
                                const AssetImage("assets/images/ic_star.png"),
                            height: 2.h,
                          ),
                          SizedBox(width: 2.w),
                          CustomText(
                            text:
                                "${sessionModel.positionsCount} Positions - ${sessionModel.shiftCount} Shifts",
                            textColor: pinkColor,
                            fontWeight: FontWeight.w300,
                            textSize: 12,
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 1.h),

                  // Session Dates
                  CustomText(
                    text:
                        "Start from ${CustomWidgets.formattedStringDateTimeWithFormatIOS(
                      sessionModel.sessionStart ?? "",
                      "E MM/dd/yyyy",
                    )} - Ends at ${CustomWidgets.formattedStringDateTimeWithFormatIOS(
                      sessionModel.sessionEnd ?? "",
                      "E MM/dd/yyyy",
                    )}",
                    textColor: whiteColor,
                    fontWeight: FontWeight.w300,
                    textSize: 10,
                  ),

                  // Session Total Pricing with OT/DT
                  SizedBox(height: 1.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildSessionPricing(sessionModel),
                      InkWell(
                        onTap: () async {
                          final result = await Get.to(
                              () =>
                                  const GeneratePOSessionPositionsDetailScreen(),
                              arguments: {
                                'sessionModel': sessionModel,
                                'showOTDTSeparately': showOTDTSeparately,
                              });

                          // Only recalculate if rates were updated
                          if (result == true) {
                            await _calculateSessionTotals();
                          }
                        },
                        child: const CustomText(
                          text: "View Details",
                          textColor: greenColor,
                          fontWeight: FontWeight.w700,
                          underline: true,
                          textSize: 10,
                        ),
                      ),
                    ],
                  ),

                  // // PO Number (if available)
                  // if (sessionModel.poNumber != null &&
                  //     sessionModel.poNumber!.isNotEmpty) ...[
                  //   SizedBox(height: 1.h),
                  //   Divider(color: pinkColor, height: 2.h),
                  //   Row(
                  //     children: [
                  //       const CustomText(
                  //         text: "PO Number: ",
                  //         textColor: pinkColor,
                  //         textSize: 11,
                  //       ),
                  //       CustomText(
                  //         text: sessionModel.poNumber ?? "",
                  //         textColor: whiteColor,
                  //         textSize: 11,
                  //       ),
                  //     ],
                  //   ),
                  // ],

                  // Session Contact Information
                  // SizedBox(height: 1.h),
                  // Divider(color: pinkColor, height: 2.h),
                  // Row(
                  //   children: [
                  //     const CustomText(
                  //       text: "Contact: ",
                  //       textColor: pinkColor,
                  //       textSize: 11,
                  //     ),
                  //     Expanded(
                  //       child: CustomText(
                  //         text: sessionModel.sessionContactPoint ?? "",
                  //         textColor: whiteColor,
                  //         textSize: 11,
                  //       ),
                  //     ),
                  //   ],
                  // ),

                  // if (sessionModel.mobile != null &&
                  //     sessionModel.mobile!.isNotEmpty) ...[
                  //   SizedBox(height: 0.5.h),
                  //   Row(
                  //     children: [
                  //       const CustomText(
                  //         text: "Phone: ",
                  //         textColor: pinkColor,
                  //         textSize: 11,
                  //       ),
                  //       CustomText(
                  //         text: sessionModel.mobile ?? "",
                  //         textColor: whiteColor,
                  //         textSize: 11,
                  //       ),
                  //     ],
                  //   ),
                  // ],

                  // // Session Location
                  // SizedBox(height: 0.5.h),
                  // Row(
                  //   crossAxisAlignment: CrossAxisAlignment.start,
                  //   children: [
                  //     const CustomText(
                  //       text: "Location: ",
                  //       textColor: pinkColor,
                  //       textSize: 11,
                  //     ),
                  //     Expanded(
                  //       child: CustomText(
                  //         text: [
                  //           sessionModel.venue ?? sessionModel.meetingLocation,
                  //           sessionModel.venueAddressLine1,
                  //           sessionModel.venueAddressLine2,
                  //           sessionModel.venueCity,
                  //           sessionModel.venueState,
                  //           sessionModel.venueZipCode,
                  //         ]
                  //             .where((part) =>
                  //                 part != null && part.trim().isNotEmpty)
                  //             .join(', '),
                  //         textColor: whiteColor,
                  //         textSize: 11,
                  //       ),
                  //     ),
                  //   ],
                  // ),

                  // View Details
                  SizedBox(height: 1.h),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildSessionPricing(SessionPositionsNewModel sessionModel) {
    // Remove the Obx wrapper here
    final sessionTotals = sessionTotalsMap[sessionModel.sId ?? ''];

    if (sessionTotals == null) {
      return const SizedBox.shrink();
    }

    double fullTimeEstimate = sessionTotals['fullTimeEstimate'] ?? 0;
    double overTimeEstimate = sessionTotals['overTimeEstimate'] ?? 0;
    double totalEstimate = sessionTotals['totalEstimate'] ?? 0;

    return Obx(() {
      // Add Obx only around the part that uses showOTDTSeparately
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!showOTDTSeparately.value) ...[
            // Simple Total Display
            Row(
              // mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const CustomText(
                  text: "Total:",
                  textColor: whiteColor,
                  textSize: 11,
                  fontWeight: FontWeight.w500,
                ),
                CustomText(
                  text: "\$ ${totalEstimate.toStringAsFixed(2)}",
                  textColor: whiteColor,
                  textSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ],
            ),
          ] else ...[
            // Detailed OT/DT Display
            Row(
              // mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const CustomText(
                  text: "Total (exc. OT/DT):",
                  textColor: whiteColor,
                  textSize: 10,
                ),
                CustomText(
                  text: "\$ ${fullTimeEstimate.toStringAsFixed(2)}",
                  textColor: whiteColor,
                  textSize: 10,
                ),
              ],
            ),
            SizedBox(height: 0.5.h),
            Row(
              // mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const CustomText(
                  text: "OT/DT:",
                  textColor: whiteColor,
                  textSize: 10,
                ),
                CustomText(
                  text: "\$ ${overTimeEstimate.toStringAsFixed(2)}",
                  textColor: whiteColor,
                  textSize: 10,
                ),
              ],
            ),
            SizedBox(height: 0.5.h),
            Row(
              // mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const CustomText(
                  text: "Total (inc. OT/DT):",
                  textColor: whiteColor,
                  textSize: 11,
                  fontWeight: FontWeight.w500,
                ),
                CustomText(
                  text: "\$ ${totalEstimate.toStringAsFixed(2)}",
                  textColor: whiteColor,
                  textSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ],
            ),
          ],
        ],
      );
    });
  }

  // void _generatePO() {
  //   // TODO: Implement PO generation logic
  //   // This could involve:
  //   // 1. Generating a PDF document with all the information
  //   // 2. Calling an API to create the PO
  //   // 3. Downloading the generated PO

  //   CustomWidgets.showLoader();

  //   // Simulate PO generation
  //   Future.delayed(const Duration(seconds: 2), () {
  //     Get.back(); // Close loader

  //     CustomWidgets.successSnackBar(
  //       content: "PO generated successfully!",
  //     );

  //     // You can add actual PO generation logic here
  //     // For example:
  //     // - Call API to generate PO
  //     // - Generate PDF locally
  //     // - Navigate to PO preview screen
  //   });
  // }
}
