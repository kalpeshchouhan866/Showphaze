import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:showphaze/ui/admin/home/deposite_invoice/controller/deposite_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_switch.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class DepositPage extends StatefulWidget {
  const DepositPage({Key? key}) : super(key: key);

  @override
  _DepositPageState createState() => _DepositPageState();
}

class _DepositPageState extends State<DepositPage> {
  final ScrollController _scrollController = ScrollController();
  final FocusNode _buttonFocusNode = FocusNode();
  final GlobalKey _submitButtonKey = GlobalKey();
  late DepositController depositController;

  @override
  void initState() {
    super.initState();
    depositController = Get.put(DepositController());
    depositController.initializeDummyData();
    _initializeControllers();
  }

  void _initializeControllers() {
    depositController.fulldayHoursController.value.text =
        depositController.estimate.value.terms?.fullDayHours.toString() ?? "";
    depositController.halfdayHoursController.value.text =
        depositController.estimate.value.terms?.halfDayHours.toString() ?? "";
    depositController.overTimeHoursController.value.text =
        depositController.estimate.value.terms?.overTimeHours.toString() ?? "";
    depositController.taxController.value
        .text = (depositController.estimate.value.tax?.taxValue != null &&
            depositController.estimate.value.tax!.taxValue.toString() != "null"
        ? "% ${depositController.estimate.value.tax?.taxValue.toString()}"
        : "");
    depositController.taxNameController.value.text =
        (depositController.estimate.value.tax?.taxName ?? "");
    depositController.depositPercentageController.value.text =
        depositController.estimate.value.depositPercentage?.toString() ?? "";
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _buttonFocusNode.dispose();
    Get.delete<DepositController>();
    super.dispose();
  }

  Map<String, double> _calculateConfigTotals() {
    double configRegularTotal = 0;
    double configExcOTDT = 0;
    double configOTDT = 0;
    final depositPercentage =
        depositController.estimate.value.depositPercentage?.toDouble() ?? 100.0;
    final percentageFactor = depositPercentage / 100.0;

    depositController.currentConfig.value.sessionId?.forEach((sessionId) {
      final totals =
          depositController.result.value.positionEachSessionTotals?[sessionId];

      configRegularTotal +=
          ((totals?['regular'] ?? 0).toDouble() * percentageFactor);
      configExcOTDT +=
          ((totals?['totalExcOTDT'] ?? 0).toDouble() * percentageFactor);
      configOTDT += ((totals?['totalOTDT'] ?? 0).toDouble() * percentageFactor);
    });

    return {
      'regular': configRegularTotal,
      'excOTDT': configExcOTDT,
      'otdt': configOTDT,
    };
  }

  Widget _buildConfigSpecificTotal() {
    return Obx(() {
      final totals = _calculateConfigTotals();
      final configRegularTotal = totals['regular']!;
      final configExcOTDT = totals['excOTDT']!;
      final configOTDT = totals['otdt']!;

      if (!depositController.showOTDTSeparately.value) {
        return Row(
          children: [
            const Expanded(
              flex: 2,
              child: CustomText(
                text: "Total:",
                textColor: pinkColor,
                textAlign: TextAlign.end,
                textSize: 10,
              ),
            ),
            SizedBox(width: 1.w),
            Expanded(
              child: CustomText(
                text: "\$ ${configRegularTotal.toStringAsFixed(2)}",
                textColor: whiteColor,
                textAlign: TextAlign.end,
                textSize: 10,
              ),
            ),
          ],
        );
      } else {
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
                    text: "Total OT/DT:",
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
    });
  }

  Widget _buildConfigSpecificGrandTotal() {
    return Obx(() {
      final totals = _calculateConfigTotals();
      final fullTotal = depositController.result.value.totalEstimate ?? 0.0;
      final taxRate =
          depositController.estimate.value.tax?.taxValue?.toDouble() ?? 0;
      final vatAmount = fullTotal * (taxRate / 100);
      final grandTotal = fullTotal + vatAmount;
      final depositPercentage =
          depositController.estimate.value.depositPercentage?.toDouble() ??
              100.0;
      final depositInvoiceTotal = grandTotal * (depositPercentage / 100.0);

      return Column(
        children: [
          Row(
            children: [
              const Expanded(
                flex: 2,
                child: CustomText(
                  text: "Grand Total:",
                  textColor: pinkColor,
                  textAlign: TextAlign.end,
                  textSize: 10,
                ),
              ),
              SizedBox(width: 1.w),
              Expanded(
                child: CustomText(
                  text: "\$ ${grandTotal.toStringAsFixed(2)}",
                  textColor: whiteColor,
                  textAlign: TextAlign.end,
                  textSize: 10,
                ),
              ),
            ],
          ),
          SizedBox(height: 1.h),
          Row(
            children: [
              const Expanded(
                flex: 2,
                child: CustomText(
                  text: "Deposit Invoice Total:",
                  textColor: pinkColor,
                  textAlign: TextAlign.end,
                  textSize: 10,
                ),
              ),
              SizedBox(width: 1.w),
              Expanded(
                child: CustomText(
                  text: "\$ ${depositInvoiceTotal.toStringAsFixed(2)}",
                  textColor: whiteColor,
                  textAlign: TextAlign.end,
                  textSize: 10,
                ),
              ),
            ],
          ),
        ],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomWidgets.noAppBar(),
      body: CustomBackgroundContainer(
        child: SingleChildScrollView(
          child: Column(
            children: [
              CommonToolBar(),
              // SizedBox(
              //   height: 2.h,
              // ),
              Obx(() {
                return RefreshIndicator(
                  backgroundColor: pinkColor,
                  color: whiteColor,
                  onRefresh: () async {
                    depositController.initializeDummyData();
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 1.h),
                        _buildEstimateDropdown(),
                        SizedBox(height: 2.h),
                        _buildSessionsSection(),
                        _buildTotalSection(),
                        SizedBox(height: 1.h),
                        _buildTermsSection(),
                        SizedBox(height: 1.h),
                        _buildSubmitButton(),
                        SizedBox(height: 1.h),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEstimateDropdown() {
    return Obx(() {
      if (depositController.submittedEstimates.isEmpty) {
        return const SizedBox.shrink();
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CustomText(
            text: 'Estimate Number: ',
            textColor: whiteColor,
            textSize: 12,
          ),
          DropdownButtonFormField<int>(
            dropdownColor: blackColor,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5),
                borderSide: const BorderSide(color: pinkColor),
              ),
            ),
            value: depositController.selectedEstimateIndex.value,
            items: List.generate(
              depositController.submittedEstimates.length,
              (index) => DropdownMenuItem<int>(
                value: index,
                child: CustomText(
                  text: depositController
                      .submittedEstimates[index].estimateNumber,
                  textColor: whiteColor,
                  textSize: 10,
                ),
              ),
            ),
            onChanged: (value) {
              if (value != null) {
                depositController.updateSelectedEstimate(value);
              }
            },
          ),
        ],
      );
    });
  }

  Widget _buildSessionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const CustomText(
              text: "Sessions",
              textColor: whiteColor,
              textSize: 15,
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
                  isActive: depositController.showOTDTSeparately.value,
                  onChanged: (value) {
                    depositController.showOTDTSeparately.value = value;
                  },
                ),
              ],
            ),
          ],
        ),
        SizedBox(height: 0.5.h),
        Obx(
          () => ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount:
                depositController.currentConfig.value.sessionId?.length ?? 0,
            itemBuilder: (context, index) {
              final sessionId =
                  depositController.currentConfig.value.sessionId?[index];
              final sessionInfo = sessionId != null
                  ? depositController.sessionsList
                      .firstWhereOrNull((s) => s.sId == sessionId)
                  : null;
              if (sessionInfo == null) {
                return const SizedBox.shrink();
              }
              return _buildSessionItem(sessionInfo);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSessionItem(MockSession sessionInfo) {
    return InkWell(
      onTap: () {
        // Placeholder for navigation to session details
      },
      child: Container(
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
            Row(
              children: [
                CustomText(
                  text: sessionInfo.sessionName ?? "",
                  textColor: whiteColor,
                  textSize: 13,
                ),
                SizedBox(width: 2.w),
                Image(
                  image: const AssetImage("assets/images/ic_star.png"),
                  height: 2.h,
                ),
                SizedBox(width: 2.w),
                CustomText(
                  text:
                      "${sessionInfo.positionsCount} Positions - ${sessionInfo.shiftCount} Shifts",
                  textColor: pinkColor,
                  fontWeight: FontWeight.w300,
                  textSize: 12,
                ),
              ],
            ),
            SizedBox(height: 1.h),
            CustomText(
              text:
                  "Start from ${CustomWidgets.formattedStringDateYy(depositController.estimate.value.eventStart ?? "")} - Ends at ${CustomWidgets.formattedStringDateYy(depositController.estimate.value.eventEnd ?? "")}",
              textColor: whiteColor,
              fontWeight: FontWeight.w300,
              textSize: 10,
            ),
            SizedBox(height: 1.0.h),
            _buildSessionTotal(sessionInfo),
            const CustomText(
              text: "View Details",
              textColor: greenColor,
              fontWeight: FontWeight.w700,
              underline: true,
              textSize: 10,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionTotal(MockSession sessionInfo) {
    return Obx(() {
      final depositPercentage =
          depositController.estimate.value.depositPercentage?.toDouble() ??
              100.0;
      final percentageFactor = depositPercentage / 100.0;
      final regularTotal = (depositController.result.value
                  .positionEachSessionTotals![sessionInfo.sId]?['regular'] ??
              0.0)
          .toDouble();
      final excOTDT = (depositController
                      .result.value.positionEachSessionTotals![sessionInfo.sId]
                  ?['totalExcOTDT'] ??
              0.0)
          .toDouble();
      final otdt = (depositController.result.value
                  .positionEachSessionTotals![sessionInfo.sId]?['totalOTDT'] ??
              0.0)
          .toDouble();
      final depositAmount = regularTotal * percentageFactor;

      return Column(
        children: [
          !depositController.showOTDTSeparately.value
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomText(
                      text:
                          "Total: \$ ${(regularTotal * percentageFactor).toStringAsFixed(2)}",
                      textColor: whiteColor,
                      fontWeight: FontWeight.w300,
                      textSize: 10,
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          text:
                              "Total (exc. OT/DT): \$ ${(excOTDT * percentageFactor).toStringAsFixed(2)}",
                          textColor: whiteColor,
                          fontWeight: FontWeight.w300,
                          textSize: 10,
                        ),
                        CustomText(
                          text:
                              "OT/DT: \$ ${(otdt * percentageFactor).toStringAsFixed(2)}",
                          textColor: whiteColor,
                          fontWeight: FontWeight.w300,
                          textSize: 10,
                        ),
                        CustomText(
                          text:
                              "Total (inc. OT/DT): \$ ${(regularTotal * percentageFactor).toStringAsFixed(2)}",
                          textColor: whiteColor,
                          fontWeight: FontWeight.w300,
                          textSize: 10,
                        ),
                      ],
                    ),
                  ],
                ),
          SizedBox(height: 0.5.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomText(
                text: "Deposit Amount: \$ ${depositAmount.toStringAsFixed(2)}",
                textColor: pinkColor,
                fontWeight: FontWeight.w300,
                textSize: 10,
              ),
            ],
          ),
        ],
      );
    });
  }

  Widget _buildTotalSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CustomText(
          text: "Total",
          textColor: whiteColor,
          textSize: 15,
        ),
        SizedBox(height: 0.5.h),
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
                itemCount:
                    depositController.currentConfig.value.sessionId?.length ??
                        0,
                itemBuilder: (context, index) {
                  final sessionId =
                      depositController.currentConfig.value.sessionId?[index];
                  final sessionEstimate = sessionId != null
                      ? depositController.sessionsList
                          .firstWhereOrNull((s) => s.sId == sessionId)
                      : null;
                  if (sessionEstimate == null) {
                    return const SizedBox.shrink();
                  }
                  return _buildSessionTotalRow(sessionEstimate, sessionId);
                },
              ),
              Divider(
                height: 1.h,
                indent: 20.h,
                color: pinkColor,
              ),
              _buildConfigSpecificTotal(),
              SizedBox(height: 1.h),
              _buildTaxSection(),
              SizedBox(height: 1.h),
              _buildConfigSpecificGrandTotal(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSessionTotalRow(MockSession sessionEstimate, String? sessionId) {
    return Obx(() {
      final depositPercentage =
          depositController.estimate.value.depositPercentage?.toDouble() ??
              100.0;
      final percentageFactor = depositPercentage / 100.0;

      return !depositController.showOTDTSeparately.value
          ? Row(
              children: [
                Expanded(
                  flex: 2,
                  child: CustomText(
                    text: "${sessionEstimate.sessionName}:",
                    textColor: pinkColor,
                    textAlign: TextAlign.end,
                    textSize: 10,
                  ),
                ),
                SizedBox(width: 1.w),
                Expanded(
                  child: CustomText(
                    text:
                        "\$ ${((depositController.result.value.positionEachSessionTotals![sessionId]?['regular'] ?? 0.0) * percentageFactor).toStringAsFixed(2)}",
                    textColor: whiteColor,
                    textAlign: TextAlign.end,
                    textSize: 10,
                  ),
                ),
              ],
            )
          : Row(
              children: [
                Expanded(
                  flex: 2,
                  child: CustomText(
                    text: "${sessionEstimate.sessionName}(exc. OT/DT):",
                    textColor: pinkColor,
                    textAlign: TextAlign.end,
                    textSize: 10,
                  ),
                ),
                SizedBox(width: 1.w),
                Expanded(
                  child: CustomText(
                    text:
                        "\$ ${((depositController.result.value.positionEachSessionTotals![sessionId]?['totalExcOTDT'] ?? 0.0) * percentageFactor).toStringAsFixed(2)}",
                    textColor: whiteColor,
                    textAlign: TextAlign.end,
                    textSize: 10,
                  ),
                ),
              ],
            );
    });
  }

  Widget _buildTaxSection() {
    return Obx(() {
      final totals = _calculateConfigTotals();
      final configRegularTotal = totals['regular']!;
      final taxRate =
          depositController.estimate.value.tax?.taxValue?.toDouble() ?? 0;
      final vatAmount = configRegularTotal * (taxRate / 100);
      depositController.vatAmount.value = vatAmount;

      return Row(
        children: [
          Expanded(
            child: Row(
              children: [
                const CustomText(
                  text: "Tax Name: ",
                  textColor: pinkColor,
                  textSize: 10,
                ),
                SizedBox(width: 1.w),
                SizedBox(
                  width: 15.h,
                  child: CustomTextField(
                    controller: depositController.taxNameController.value,
                    maxLines: 1,
                    height: 4.h,
                    hintText: "Tax",
                    borderColor: pinkColor,
                    borderRadius: 5,
                    onSumbit: (p0) {
                      depositController.estimate.value.tax?.taxName = p0!;
                      depositController.calculateInBackground();
                      return p0;
                    },
                  ),
                ),
                SizedBox(width: 1.w),
                SizedBox(
                  width: 10.h,
                  child: CustomTextField(
                    controller: depositController.taxController.value,
                    maxLines: 1,
                    height: 4.h,
                    textInputType:
                        const TextInputType.numberWithOptions(decimal: true, signed: true),
                    // inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    hintText: "% 0.00",
                    borderColor: pinkColor,
                    borderRadius: 5,
                    onSumbit: (value) {
                      depositController.estimate.value.tax?.taxValue =
                          int.tryParse(value!.replaceAll('%', '').trim()) ?? 0;
                      depositController.taxController.value.text =
                          value!.replaceAll("%", '').trim();
                      depositController.calculateInBackground();
                      return value.replaceAll("%", '').trim();
                    },
                  ),
                ),
              ],
            ),
          ),
          Center(
            child: CustomText(
              text: "\$ ${vatAmount.toStringAsFixed(2)}",
              textColor: whiteColor,
              textAlign: TextAlign.center,
              textSize: 10,
            ),
          ),
        ],
      );
    });
  }

  Widget _buildTermsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CustomText(
          text: "Terms",
          textColor: whiteColor,
          textSize: 15,
        ),
        SizedBox(height: 0.5.h),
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
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const CustomText(
                          text: "Half day hours: ",
                          textColor: pinkColor,
                          textSize: 10,
                        ),
                        Expanded(
                          child: CustomTextField(
                            controller:
                                depositController.halfdayHoursController.value,
                            maxLines: 1,
                            height: 4.h,
                            textInputType:
                                const TextInputType.numberWithOptions(decimal: true, signed: true),
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly
                            ],
                            hintText: "hours",
                            borderColor: pinkColor,
                            borderRadius: 5,
                            onSumbit: (value) {
                              depositController.estimate.value.terms
                                  ?.halfDayHours = int.tryParse(value!) ?? 0;
                              depositController.calculateInBackground();
                              return value;
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 1.w),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        const CustomText(
                          text: "Full day hours: ",
                          textColor: pinkColor,
                          textSize: 10,
                        ),
                        Expanded(
                          child: CustomTextField(
                            controller:
                                depositController.fulldayHoursController.value,
                            maxLines: 1,
                            height: 4.h,
                              textInputType:
                                  const TextInputType.numberWithOptions(decimal: true, signed: true),
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly
                            ],
                            hintText: "hours",
                            borderColor: pinkColor,
                            borderRadius: 5,
                            onSumbit: (value) {
                              depositController.estimate.value.terms
                                  ?.fullDayHours = int.tryParse(value!) ?? 0;
                              depositController.calculateInBackground();
                              return value;
                            },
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
                    child: Row(
                      children: [
                        const CustomText(
                          text: "Overtime hours\n(after full day):",
                          textColor: pinkColor,
                          textSize: 10,
                        ),
                        SizedBox(width: 1.w),
                        Expanded(
                          child: CustomTextField(
                            controller:
                                depositController.overTimeHoursController.value,
                            maxLines: 1,
                            height: 4.h,
                            textInputType:
                                const TextInputType.numberWithOptions(decimal: true, signed: true),
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly
                            ],
                            hintText: "hours",
                            borderColor: pinkColor,
                            borderRadius: 5,
                            onSumbit: (value) {
                              depositController.estimate.value.terms
                                  ?.overTimeHours = int.tryParse(value!) ?? 0;
                              depositController.calculateInBackground();
                              return value;
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Expanded(
                    child: Center(
                      child: CustomText(
                        text:
                            "Note: Rest of the hours will be double time hours",
                        textColor: whiteColor,
                        textAlign: TextAlign.center,
                        textSize: 10,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 1.h),
              Row(
                children: [
                  const CustomText(
                    text: "Deposit Invoice Percentage: ",
                    textColor: pinkColor,
                    textSize: 10,
                  ),
                  SizedBox(width: 1.w),
                  SizedBox(
                    width: 10.h,
                    child: CustomTextField(
                      controller:
                          depositController.depositPercentageController.value,
                      maxLines: 1,
                      height: 4.h,
                      textInputType:
                          const TextInputType.numberWithOptions(decimal: true, signed: true),
                      // inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      hintText: "% 0",
                      borderColor: pinkColor,
                      borderRadius: 5,
                      onSumbit: (value) {
                        depositController.estimate.value.depositPercentage =
                            int.tryParse(value!) ?? 100;
                        depositController
                            .depositPercentageController.value.text = value;
                        depositController.calculateInBackground();
                        return value;
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: 1.h),
              // Row(
              //   children: [
              //     Transform.scale(
              //       scale: 0.3.w,
              //       child: Obx(
              //         () => Checkbox.adaptive(
              //           visualDensity: VisualDensity.comfortable,
              //           semanticLabel: "Half Day Price Increment",
              //           checkColor: blackColor,
              //           side: const BorderSide(color: whiteColor),
              //           value: depositController.isHalfDayPriceIncrement.value,
              //           onChanged: (value) {
              //             depositController.isHalfDayPriceIncrement.value =
              //                 value!;
              //           },
              //           activeColor: whiteColor,
              //         ),
              //       ),
              //     ),
              //     SizedBox(width: 1.w),
              //     const CustomText(
              //       text: "Half Day Price Increment",
              //       textColor: whiteColor,
              //       textSize: 10,
              //     ),
              //   ],
              // ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return Focus(
      focusNode: _buttonFocusNode,
      child: CustomButton(
        key: _submitButtonKey,
        onTap: () {
          log("Share Deposit Invoice tapped");
        },
        color: nameColor,
        title: "Share Deposit Invoice",
      ),
    );
  }
}
