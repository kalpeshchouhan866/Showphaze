import 'dart:developer' as developer;
import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/configured_estimate_model.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/services/api_service.dart';
import 'package:showphaze/ui/admin/controllers/admin_events_controller.dart';
import 'package:showphaze/ui/admin/home/estimate/controller/estimateController.dart';
import 'package:showphaze/ui/admin/home/estimate/widgets/dialouge.dart';
import 'package:showphaze/ui/admin/home/estimate/widgets/dropdownEstimateCoordinator.dart';
import 'package:showphaze/ui/admin/home/estimate/widgets/estimate_event_information_widget.dart';
import 'package:showphaze/ui/admin/home/estimate/widgets/send_client_estimate_with_email_dialog.dart';
import 'package:showphaze/ui/admin/widget/admin_estimate_print.dart';
import 'package:showphaze/ui/admin/widget/admin_rate_limit_dialog.dart';

import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/admin/widget/estimate_configuration_dialog.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_switch.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import 'package:flutter/services.dart';
// import 'package:flutter/cupertino.dart';
import 'package:showphaze/services/js_calculator_service.dart';
import 'package:showphaze/ui/admin/home/helper/get_terms_short_string.dart';

import '../../../../../network/model/admin_model/admin_user.dart';
import '../../../../../widgets/custom_search_dropdown.dart';
import '../../controller/non_taxable_charge_controller.dart';
import '../../helper/freelance_badge.dart';
import '../../widgets/non_taxable_charges_widget.dart';

// import '../../../../../services/js_calculator_service.dart';

class EstimateDetailPage extends StatefulWidget {
  final dynamic eventData;

  final bool isFromGenEvent;
  final dynamic showEstimateConfigDialog;

  const EstimateDetailPage({
    Key? key,
    required this.eventData,
    required this.showEstimateConfigDialog,
    this.isFromGenEvent = false,
  }) : super(key: key);

  @override
  _EstimateDetailPageState createState() => _EstimateDetailPageState();
}

class _EstimateDetailPageState extends State<EstimateDetailPage> {
  final NonTaxableChargeController nonTaxableChargeController =
      Get.put(NonTaxableChargeController());
  final estimateController = Get.put(Estimatecontroller());
  bool _isLoading = false;
  final ScrollController _scrollController = ScrollController();
  final FocusNode _buttonFocusNode = FocusNode();
  final GlobalKey _submitButtonKey = GlobalKey();
  final halfDayIncrementController = TextEditingController(text: "3");
  var showSOWPOForClient = true.obs;
  var isHourlyRateLoading = false.obs;
  var isHalfDayLoading = false.obs;
  var isSOWPOLoading = false.obs;
  // var showHourlyRateForClient = false.obs;
  // var showHourlyRateForContractor = false.obs;
  // var showHalfDayForClient = false.obs;
  // var showHalfDayForContractor = false.obs;

  @override
  void initState() {
    super.initState();
    _initializeControllers();

    // ADD THIS LINE - Call to load coordinators
    estimateController.hitGetActiveCoordinatorsApi();

    // Add this new initialization
    if (!JsCalculatorService.instance.isJsLoaded) {
      JsCalculatorService.instance.initializeJavaScript();
    }
    nonTaxableChargeController.fetchNonTaxableCharges(
      eventId: widget.eventData.sId ?? "",
    );

    _initializeTermsToggles();
  }

  void _initializeTermsToggles() {
    final terms = estimateController.estimate.value.terms;

    if (terms != null) {
      // Initialize toggles based on terms
      estimateController.isHourlyRate.value =
          terms.contractorHourlyRate == true || terms.clientHourlyRate == true;

      estimateController.showHourlyRateForClient.value =
          terms.clientHourlyRate == true;
      estimateController.showHourlyRateForContractor.value =
          terms.contractorHourlyRate == true;

      estimateController.isHalfDayPriceIncrement.value =
          terms.clientHalfDayInc == true || terms.contractorHalfDayInc == true;

      estimateController.showHalfDayForClient.value =
          terms.clientHalfDayInc == true;
      estimateController.showHalfDayForContractor.value =
          terms.contractorHalfDayInc == true;

      estimateController.isSOWPOPerCAState.value =
          terms.californiaContractorPO_SOW == true;
    }

    // Initialize half day increment amount
    if (estimateController.isHalfDayPriceIncrement.value == true) {
      halfDayIncrementController.text =
          estimateController.halfDayPriceIncrementAmount.value.toString() ??
              "3";
    }
  }

  void _initializeControllers() {
    estimateController.fulldayHoursController.value.text =
        estimateController.estimate.value.terms?.fullDayHours.toString() ?? "";
    estimateController.halfdayHoursController.value.text =
        estimateController.estimate.value.terms?.halfDayHours.toString() ?? "";
    estimateController.overTimeHoursController.value.text =
        estimateController.estimate.value.terms?.overTimeHours.toString() ?? "";
    estimateController.taxController.value
        .text = (estimateController.estimate.value.tax?.taxValue != null &&
            estimateController.estimate.value.tax!.taxValue.toString() != "null"
        ? "% ${estimateController.estimate.value.tax?.taxValue.toString()}"
        : "");
    estimateController.taxNameController.value.text =
        (estimateController.estimate.value.tax?.taxName ?? "");
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _buttonFocusNode.dispose();
    super.dispose();
  }

  // Helper method to calculate configuration-specific totals
  Map<String, double> _calculateConfigTotals() {
    double configRegularTotal = 0;
    double configExcOTDT = 0;
    double configOTDT = 0;

    estimateController.currentConfig?.sessionId?.forEach((sessionId) {
      final totals = estimateController
          .result.value?.positionEachSessionTotals?[sessionId];

      configRegularTotal += (totals?['regular'] ?? 0).toDouble();
      configExcOTDT += (totals?['totalExcOTDT'] ?? 0).toDouble();
      configOTDT += (totals?['totalOTDT'] ?? 0).toDouble();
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

      // if (!estimateController.showOTDTSeparately.value) {
      //   return Row(
      //     children: [
      //       const Expanded(
      //         flex: 2,
      //         child: CustomText(
      //           text: "Total:",
      //           textColor: pinkColor,
      //           textAlign: TextAlign.end,
      //           textSize: 10,
      //         ),
      //       ),
      //       SizedBox(width: 1.w),
      //       Expanded(
      //         child: CustomText(
      //           text: "\$ ${configRegularTotal.toStringAsFixed(2)}",
      //           textColor: whiteColor,
      //           textAlign: TextAlign.end,
      //           textSize: 10,
      //         ),
      //       ),
      //     ],
      //   );
      // } else {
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
      // }
    });
  }

  Widget _buildConfigSpecificGrandTotal() {
    return Obx(() {
      final totals = _calculateConfigTotals();
      final configRegularTotal = totals['regular']!;

      // Calculate non-taxable charges separately
      double nonTaxableTotal = nonTaxableChargeController
          .nonTaxableCharges.value
          .fold(0, (sum, charge) => sum + charge.nonTaxableAmount);

      final taxRate =
          estimateController.estimate.value.tax?.taxValue?.toDouble() ?? 0;

      // CRITICAL: Tax is calculated ONLY on configRegularTotal (estimate amount)
      // NOT on (configRegularTotal + nonTaxableTotal)
      final vatAmount = configRegularTotal * (taxRate / 100);

      // Grand total = estimate + tax (on estimate only) + non-taxable charges
      final grandTotal = configRegularTotal + vatAmount + nonTaxableTotal;

      return Row(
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
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      estimateController.isEventEditedAfterEstimate.value;
      return RefreshIndicator(
        backgroundColor: pinkColor,
        color: whiteColor,
        onRefresh: () async {
          await estimateController
              .hitGetActionRequiredDetailApi(widget.eventData.sId ?? 0);
          estimateController.sessionsList.clear();
          if (estimateController.sessionsList.isEmpty) {
            estimateController.hitGetSessionsApi(
                eventIds: widget.eventData.sId, hideLoader: false);
          }
        },
        child: SingleChildScrollView(
          controller: _scrollController,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildEstimateRevisedBanner(context),
              _buildCoordinatorDropdown(),
              SizedBox(height: 1.h),
              _buildEventInformationWidget(),
              SizedBox(height: 1.5.h),
              Row(
                // mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _buildPositionListButton(),
                  _buildViewDepositeButton()
                ],
              ),
              SizedBox(height: 1.5.h),
              _buildConfigTabsAndStatus(),
              SizedBox(height: 1.h),
              _buildSessionsSection(),
              SizedBox(height: 1.h),
              NonTaxableChargesWidget(
                eventId: widget.eventData.sId ?? "",
              ),
              _buildTotalSection(),
              SizedBox(height: 1.h),
              _buildTermsSection(),
              SizedBox(height: 1.h),
              _buildSubmitButton(),
              SizedBox(height: 1.h),
              if (!widget.isFromGenEvent) _buildViewCommentsButton(),
              SizedBox(height: 1.h),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildEstimateRevisedBanner(BuildContext context) {
    return Obx(() {
      return (estimateController.isEventEditedAfterEstimate.value == true)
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
                          'The estimate for this event has been revised. Send the revised estimate to the client for approval.  ',
                      style: TextStyle(
                        color: whiteColor,
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    WidgetSpan(
                      alignment: PlaceholderAlignment.baseline,
                      baseline: TextBaseline.alphabetic,
                      child: InkWell(
                        onTap: () {
                          CustomAlertDialog.showAlertDialog(
                              onTap: () {
                                Get.back();
                              },
                              title: "Alert",
                              subTitle:
                                  "This feature is currently available on the web app and will be coming to the mobile app soon.",
                              btnText: "Ok");
                          // FocusScope.of(context).requestFocus(_buttonFocusNode);
                          // _scrollController.animateTo(
                          //   _scrollController.position.maxScrollExtent,
                          //   duration: const Duration(milliseconds: 300),
                          //   curve: Curves.easeInOut,
                          // );
                        },
                        child: const CustomText(
                          text: "Send",
                          textColor: darkBlueColor,
                          textSize: 12,
                          fontWeight: FontWeight.w700,
                          underline: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : const SizedBox.shrink();
    });
  }

  // Replace the _buildCoordinatorDropdown() method (around line 360-450)

  Widget _buildCoordinatorDropdown() {
    return Column(
      children: [
        // Action buttons row (Print and History)
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            InkWell(
              onTap: () async {
                setState(() => _isLoading = true);
                final eventId = widget.eventData.sId;
                final configurationId =
                    estimateController.currentConfig?.id ?? "";
                try {
                  await ApiService.downloadEstimatePDF(
                    configurationId: configurationId,
                    eventId: eventId,
                    fileName:
                        "Estimate_${estimateController.currentConfig?.estimateNumber ?? "NA"}",
                  );
                } finally {
                  setState(() => _isLoading = false);
                }
                // generatePdfEstimate(
                //   estimateController.newRequestDetailModel.value
                //       .eventData!,
                //   estimateController.newRequestDetailModel.value
                //       .sessionData!,
                //   estimateController.newRequestDetailModel.value
                //       .contactInformationData!,
                //   estimateController.sessionPositions,
                //   estimateController.result.value!,
                //   estimateController.currentConfig,
                //   estimateController.currentConfig?.estimateNumber,
                //   estimateController.currentConfig?.PONumber,
                // );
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
            SizedBox(width: 2.w),
            InkWell(
              onTap: () async {
                await estimateController
                    .hitGetAllSubmittedEstimateApi(
                        widget.eventData.sId, true, true)
                    .then((value) {
                  if (value == true) {
                    if (mounted) {
                      EstimateBoxes.showHistoryDialog(
                        context,
                        estimateController.getAllSubmittedEstimate,
                        estimateController,
                      );
                    }
                  }
                });
              },
              child: Icon(
                Icons.history,
                color: pinkColor,
                size: 3.5.h,
              ),
            ),
            SizedBox(width: 2.w),
          ],
        ),
        SizedBox(height: 1.h),

        // Coordinator dropdown
        Obx(
          () => CustomSearchDropdown(
            heading: "Assign Coordinator",
            items: estimateController.getAllAdminCoordinatorsList,
            displayText: (e) => e.fullName ?? "",
            badgeBuilder: (e) => e.userRole == "FreelanceEC"
                ? FreelanceBadge().freelanceBadge(e)
                : const SizedBox(),
            selectedText: (e) => e.fullName ?? "",
            selectedValue: "",
            selectedItems: estimateController
                    .newRequestDetailModel.value.coordinatorData ??
                [],
            onDeleted: (value) {
              setState(() {});
              WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
                CustomWidgets.showLoader();
              });
              DioClient().patch(
                  "${ApiUrls.removeCoordinator}/${estimateController.newRequestDetailModel.value.eventData!.sId}",
                  {
                    "coordinatorId": value.sId,
                  }).then((value) {
                Get.back();
                if (value != null) {
                  var response = SingleResponse<NewRequestDetailModel>.fromJson(
                    value.data,
                    (json) => NewRequestDetailModel.fromJson(json),
                  );
                  if (response.success ?? false) {
                    estimateController.hitGetActionRequiredDetailApi(
                        estimateController.estimate.value.sId ?? 0);
                  } else {
                    CustomWidgets.errorSnackBar(
                        content: response.message.toString());
                  }
                }
              });
            },
            onChanged: (value) {
              try {
                estimateController.selectedCoordinator.value =
                    estimateController.getAllAdminCoordinatorsList.value
                        .firstWhere(
                  (element) => element.sId == value,
                  orElse: () => UserData(),
                );

                if (estimateController.selectedCoordinator.value.sId == null ||
                    estimateController.selectedCoordinator.value.sId!.isEmpty) {
                  CustomWidgets.errorSnackBar(content: "Coordinator not found");
                  return;
                }

                developer.log(
                    "Selected Coordinator: ${estimateController.selectedCoordinator.value.firstName}");
                setState(() {});
                WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
                  CustomWidgets.showLoader();
                });
                DioClient().patch(
                    "${ApiUrls.assignCoordinator}/${estimateController.newRequestDetailModel.value.eventData?.sId ?? ""}",
                    {
                      "assignCoordinatorId":
                          estimateController.selectedCoordinator.value.sId,
                    }).then((value) {
                  CustomWidgets.hideLoader();

                  if (value != null) {
                    var response =
                        SingleResponse<NewRequestDetailModel>.fromJson(
                      value.data,
                      (json) => NewRequestDetailModel.fromJson(json),
                    );
                    if (response.success ?? false) {
                      estimateController.hitGetActionRequiredDetailApi(
                          estimateController.estimate.value.sId ?? 0);
                    } else {
                      CustomWidgets.errorSnackBar(
                          content: response.message.toString());
                    }
                  }
                });
              } catch (e) {
                developer.log("Error selecting coordinator: $e");
                CustomWidgets.errorSnackBar(
                    content: "Failed to select coordinator");
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEventInformationWidget() {
    return EstimateEventInformationWidget(
      eventData: estimateController.estimate.value,
      contactInfo: estimateController.contactInfo,
      clients: [
        ...?estimateController.newRequestDetailModel.value.secClientData,
        if (estimateController.newRequestDetailModel.value.client != null)
          estimateController.newRequestDetailModel.value.client!
      ],
      clientDetails: estimateController
          .newRequestDetailModel.value.client?.businessProfileId?.clientDetails,
      extraContactEmails:
          estimateController.estimate.value.extraContactEmails ?? [],
      onDeleteSuccess: (responseData) {
        if (responseData != null &&
            responseData['data'] != null &&
            responseData['data']['extraContactEmails'] != null) {
          var extraEmails = responseData['data']['extraContactEmails'];
          estimateController.newRequestDetailModel.update((val) {
            if (val?.eventData != null) {
              val!.eventData!.extraContactEmails =
                  extraEmails.map<ExtraContactEmail>((email) {
                return ExtraContactEmail(
                  name: email['name'],
                  email: email['email'],
                  id: email['_id'],
                );
              }).toList();
            }
          });
        }
      },
      onSuccess: (responseData) {
        if (responseData != null &&
            responseData['data'] != null &&
            responseData['data']['extraContactEmails'] != null) {
          var extraEmails = responseData['data']['extraContactEmails'];
          estimateController.newRequestDetailModel.update((val) {
            if (val?.eventData != null) {
              val!.eventData!.extraContactEmails =
                  extraEmails.map<ExtraContactEmail>((email) {
                return ExtraContactEmail(
                  name: email['name'],
                  email: email['email'],
                  id: email['_id'],
                );
              }).toList();
            }
          });
        }
      },
    );
  }

  Widget _buildViewDepositeButton() {
    return Expanded(
      child: CustomButton(
          // width: 40.w,
          // onTap: () => Get.toNamed(Routes.depositeScreen),
          onTap: () => CustomAlertDialog.showAlertDialog(
              onTap: () {
                Get.back();
              },
              title: "Alert",
              subTitle:
                  "This feature is currently available on the web app and will be coming to the mobile app soon.",
              btnText: "Ok"),
          color: pinkColor,
          title: "Create Deposit Invoice"),
    );
  }

  Widget _buildConfigTabsAndStatus() {
    return SizedBox(
      width: 100.w,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildTabBar(),
          const SizedBox(width: 8),
          IconButton(
            padding: const EdgeInsets.all(0),
            alignment: Alignment.center,
            icon: const Icon(Icons.settings, color: pinkColor, size: 20),
            onPressed: () {
              showEstimateConfigurationDialog(
                eventData: widget.eventData,
                sessionData: estimateController.sessionsList,
              );
            },
          ),
          if (CustomWidgets.getCurrentStatusOfEstimate(
                  estimateController.currentConfig ?? Configuration(),
                  isClient: false)
              .isNotEmpty)
            Flexible(
              child: Obx(
                () => RichText(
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
                        text: CustomWidgets.getCurrentStatusOfEstimate(
                            estimateController.currentConfig ?? Configuration(),
                            isClient: false),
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
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Flexible(
      flex: 2,
      child: Obx(() {
        final configs = estimateController
                .submittedConfiguredEstimateModel.value.configurations ??
            [];
        final reorderedConfigs = [
          ...configs.where((c) => c.estimateName == "Event Estimate"),
          ...configs.where((c) => c.estimateName != "Event Estimate"),
        ];
        estimateController.submittedConfiguredEstimateModel.value
            .configurations = reorderedConfigs;
        return IntrinsicWidth(
          child: Container(
            padding: const EdgeInsets.all(0),
            decoration: BoxDecoration(
              border: Border.all(color: pinkColor, width: 2),
              borderRadius: BorderRadius.circular(5),
            ),
            child: TabBar(
              isScrollable: isTab() ? false : true,
              tabAlignment: isTab() ? TabAlignment.fill : TabAlignment.start,
              indicatorSize: TabBarIndicatorSize.tab,
              labelStyle: TextStyle(
                fontSize: isTab() ? 8.sp : 12.sp,
                fontWeight: FontWeight.w500,
                fontFamily: "Kanit",
              ),
              dividerColor: Colors.transparent,
              onTap: estimateController.updateTabIndex,
              indicator: BoxDecoration(
                color: estimateController.getTabColor(
                    estimateController.currentConfig ?? Configuration()),
                shape: BoxShape.rectangle,
                borderRadius: BorderRadius.circular(5),
              ),
              labelColor: whiteColor,
              indicatorPadding: const EdgeInsets.all(0),
              padding: const EdgeInsets.all(0),
              unselectedLabelColor: whiteColor,
              controller: estimateController.configuredEstimateTabController,
              tabs: reorderedConfigs.map((config) {
                return Tab(
                  child: CustomText(
                    text: config.estimateName ?? "",
                    textColor: estimateController.selectedConfigIndex.value ==
                            reorderedConfigs.indexOf(config)
                        ? whiteColor
                        : estimateController.getTabColor(config),
                    textSize: 12,
                  ),
                );
              }).toList(),
            ),
          ),
        );
      }),
    );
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
                  isActive: estimateController.showOTDTSeparately.value,
                  onChanged: (value) {
                    estimateController.showOTDTSeparately.value = value;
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
            itemCount: estimateController.currentConfig?.sessionId?.length ?? 0,
            itemBuilder: (context, index) {
              final sessionId =
                  estimateController.currentConfig?.sessionId?[index];
              final sessionInfo = sessionId != null
                  ? estimateController.sessionsList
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

  Widget _buildSessionItem(dynamic sessionInfo) {
    return InkWell(
      onTap: () async {
        await Get.toNamed(
          Routes.estimatePositionsAdminScreen,
          arguments: {
            'startDate': sessionInfo.sessionStart,
            'endDate': sessionInfo.sessionEnd,
            "id": sessionInfo.sId,
            "isFromEventTab": false,
            "isFromEstimateTab": true,
            "isHalfdayIncrement":
                estimateController.isHalfDayPriceIncrement.value,
            "eventId": estimateController.estimate.value.sId,
          },
        );
        await estimateController.hitGetActionRequiredDetailApi(
            estimateController.estimate.value.sId ?? 0);

        // Recalculate totals after returning from position screen
        if (mounted) {
          setState(() {
            // Re-initialize toggles from fresh data
            _initializeTermsToggles();

            // Recalculate totals
            estimateController.calculateTotals();
          });
        }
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
                Expanded(
                  child: CustomText(
                    text: sessionInfo.sessionName ?? "",
                    textColor: whiteColor,
                    textSize: 13,
                  ),
                ),
                SizedBox(width: 2.w),
                Image(
                  image: const AssetImage("assets/images/ic_star.png"),
                  height: 2.h,
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: CustomText(
                    text:
                        "${sessionInfo.positionsCount} Positions - ${sessionInfo.shiftCount} Shifts",
                    textColor: pinkColor,
                    fontWeight: FontWeight.w300,
                    textSize: 12,
                  ),
                ),
              ],
            ),
            SizedBox(height: 1.h),
            CustomText(
              text:
                  "Start from ${CustomWidgets.formattedStringDateYy(estimateController.estimate.value.eventStart ?? "")} - Ends at ${CustomWidgets.formattedStringDateYy(estimateController.estimate.value.eventEnd ?? "")}",
              textColor: whiteColor,
              fontWeight: FontWeight.w300,
              textSize: 10,
            ),
            SizedBox(height: 1.0.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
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
          ],
        ),
      ),
    );
  }

  Widget _buildSessionTotal(dynamic sessionInfo) {
    return !estimateController.showOTDTSeparately.value
        ? Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomText(
                text:
                    "Total: \$ ${estimateController.result.value?.positionEachSessionTotals![sessionInfo.sId]?['regular'] ?? "0"}",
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
                        "Total (exc. OT/DT): \$ ${estimateController.result.value?.positionEachSessionTotals![sessionInfo.sId]?['totalExcOTDT']?.toStringAsFixed(2) ?? "0"}",
                    textColor: whiteColor,
                    fontWeight: FontWeight.w300,
                    textSize: 10,
                  ),
                  CustomText(
                    text:
                        "OT/DT: \$ ${estimateController.result.value?.positionEachSessionTotals![sessionInfo.sId]?['totalOTDT']?.toStringAsFixed(2) ?? "0"}",
                    textColor: whiteColor,
                    fontWeight: FontWeight.w300,
                    textSize: 10,
                  ),
                  CustomText(
                    text:
                        "Total (inc. OT/DT): \$ ${estimateController.result.value?.positionEachSessionTotals![sessionInfo.sId]?['regular'] ?? "0"}",
                    textColor: whiteColor,
                    fontWeight: FontWeight.w300,
                    textSize: 10,
                  ),
                ],
              ),
            ],
          );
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
                    estimateController.currentConfig?.sessionId?.length ?? 0,
                itemBuilder: (context, index) {
                  final sessionId =
                      estimateController.currentConfig?.sessionId?[index];
                  final sessionEstimate = sessionId != null
                      ? estimateController.sessionsList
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
              _buildNonTaxableChargesTotals(), // Add this line
              SizedBox(height: 1.h),
              _buildConfigSpecificGrandTotal(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSessionTotalRow(dynamic sessionEstimate, String? sessionId) {
    return !estimateController.showOTDTSeparately.value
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
                      "\$ ${estimateController.result.value?.positionEachSessionTotals![sessionId]?['regular'] ?? "0"}",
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
                      "\$ ${estimateController.result.value?.positionEachSessionTotals![sessionId]?['totalExcOTDT']?.toStringAsFixed(2) ?? "0"}",
                  textColor: whiteColor,
                  textAlign: TextAlign.end,
                  textSize: 10,
                ),
              ),
            ],
          );
  }

  Widget _buildTaxSection() {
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
                  controller: estimateController.taxNameController.value,
                  maxLines: 1,
                  height: 4.h,
                  hintText: "Tax",
                  borderColor: pinkColor,
                  borderRadius: 5,
                  onSumbit: (p0) {
                    estimateController.estimate.value.tax?.taxName = p0!;
                    estimateController.calculateTotals();
                    DioClient().put(
                        "${ApiUrls.updateEventTermsTax}?eventId=${estimateController.estimate.value.sId}",
                        {
                          "tax": estimateController.estimate.value.tax,
                          "terms": estimateController.estimate.value.terms,
                        });
                    return p0;
                  },
                ),
              ),
              SizedBox(width: 1.w),
              SizedBox(
                width: 10.h,
                child: CustomTextField(
                  controller: estimateController.taxController.value,
                  maxLines: 1,
                  height: 4.h,
                  textInputType: const TextInputType.numberWithOptions(
                      decimal: true, signed: true),
                  hintText: "% 0.00",
                  borderColor: pinkColor,
                  borderRadius: 5,
                  onSumbit: (value) {
                    estimateController.estimate.value.tax?.taxValue =
                        int.tryParse(value!.replaceAll('%', '').trim()) ?? 0;
                    estimateController.taxController.value.text =
                        value!.replaceAll("%", '').trim();
                    estimateController.calculateTotals();
                    DioClient().put(
                        "${ApiUrls.updateEventTermsTax}?eventId=${estimateController.estimate.value.sId}",
                        {
                          "tax": estimateController.estimate.value.tax,
                          "terms": estimateController.estimate.value.terms,
                        });
                    return value?.replaceAll("%", '').trim();
                  },
                ),
              ),
            ],
          ),
        ),
        Obx(() {
          final totals = _calculateConfigTotals();
          final configRegularTotal = totals['regular']!;

          final taxRate =
              estimateController.estimate.value.tax?.taxValue?.toDouble() ?? 0;

          // CRITICAL: Tax is calculated ONLY on configRegularTotal
          // NOT including non-taxable charges
          final vatAmount = configRegularTotal * (taxRate / 100);

          estimateController.vatAmount.value = vatAmount;
          return Center(
            child: CustomText(
              text: "\$ ${vatAmount.toStringAsFixed(2)}",
              textColor: whiteColor,
              textAlign: TextAlign.center,
              textSize: 10,
            ),
          );
        }),
      ],
    );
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
              // InkWell(
              //   onTap: () {
              //     showAdminRateLimitDialog(eventId: widget
              //         .estimateController.estimate.value.sId ?? "");
              //   },
              //   child: const CustomText(
              //     text: "Rate List",
              //     textColor: whiteColor,
              //     fontWeight: FontWeight.w300,
              //     textSize: 11,
              //     underline: true,
              //   ),
              // ),
              adminRateLimitRow(
                  estimateController.estimate.value.sId ?? "",
                  estimateController
                      .newRequestDetailModel.value.eventData?.eventRateList,
                  isFromEstimate: true),

              SizedBox(height: 1.h),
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
                                estimateController.halfdayHoursController.value,
                            maxLines: 1,
                            height: 4.h,
                            textInputType:
                                const TextInputType.numberWithOptions(
                                    decimal: true, signed: true),
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly
                            ],
                            hintText: "hours",
                            borderColor: pinkColor,
                            borderRadius: 5,
                            onSumbit: (value) {
                              estimateController.estimate.value.terms
                                  ?.halfDayHours = int.tryParse(value!) ?? 0;
                              DioClient().put(
                                  "${ApiUrls.updateEventTermsTax}?eventId=${estimateController.estimate.value.sId}",
                                  {
                                    "tax":
                                        estimateController.estimate.value.tax,
                                    "terms":
                                        estimateController.estimate.value.terms,
                                  });
                              estimateController.calculateTotals();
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
                                estimateController.fulldayHoursController.value,
                            maxLines: 1,
                            height: 4.h,
                            textInputType:
                                const TextInputType.numberWithOptions(
                                    decimal: true, signed: true),
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly
                            ],
                            hintText: "hours",
                            borderColor: pinkColor,
                            borderRadius: 5,
                            onSumbit: (value) {
                              estimateController.estimate.value.terms
                                  ?.fullDayHours = int.tryParse(value!) ?? 0;
                              estimateController.calculateTotals();
                              DioClient().put(
                                  "${ApiUrls.updateEventTermsTax}?eventId=${estimateController.estimate.value.sId}",
                                  {
                                    "tax":
                                        estimateController.estimate.value.tax,
                                    "terms":
                                        estimateController.estimate.value.terms,
                                  });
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
                            controller: estimateController
                                .overTimeHoursController.value,
                            maxLines: 1,
                            height: 4.h,
                            textInputType:
                                const TextInputType.numberWithOptions(
                                    decimal: true, signed: true),
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly
                            ],
                            hintText: "hours",
                            borderColor: pinkColor,
                            borderRadius: 5,
                            onSumbit: (value) {
                              estimateController.estimate.value.terms
                                  ?.overTimeHours = int.tryParse(value!) ?? 0;
                              estimateController.calculateTotals();
                              DioClient().put(
                                  "${ApiUrls.updateEventTermsTax}?eventId=${estimateController.estimate.value.sId}",
                                  {
                                    "tax":
                                        estimateController.estimate.value.tax,
                                    "terms":
                                        estimateController.estimate.value.terms,
                                  });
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

              // Hourly Rate Row
              Row(
                children: [
                  Obx(
                    () => isHourlyRateLoading.value
                        ? const SizedBox(
                            width: 40,
                            height: 20,
                            child: CupertinoActivityIndicator(
                              color: whiteColor,
                              radius: 10,
                            ),
                          )
                        : CustomSwitch(
                            isActive: (estimateController?.isHourlyRate.value ??
                                    false) &&
                                (estimateController
                                        .showHourlyRateForContractor.value ||
                                    estimateController
                                        .showHourlyRateForClient.value),
                            onChanged: (value) async {
                              if (_hasNonGlobalTerms()) {
                                _showNonGlobalAlert(
                                  onUpdate: () async {
                                    isHourlyRateLoading.value = true;
                                    setState(() {
                                      estimateController.isHourlyRate.value =
                                          value;
                                      if (value) {
                                        estimateController
                                            .showHourlyRateForContractor
                                            .value = true;
                                      } else {
                                        estimateController
                                            .showHourlyRateForClient
                                            .value = false;
                                        estimateController
                                            .showHourlyRateForContractor
                                            .value = false;
                                      }
                                    });
                                    await _updateEventTerms();
                                    estimateController.calculateTotals();
                                    isHourlyRateLoading.value = false;
                                  },
                                  onClose: () {
                                    setState(() {});
                                  },
                                );
                              } else {
                                isHourlyRateLoading.value = true;
                                setState(() {
                                  estimateController.isHourlyRate.value = value;
                                  if (value) {
                                    estimateController
                                        .showHourlyRateForContractor
                                        .value = true;
                                  } else {
                                    estimateController
                                        .showHourlyRateForClient.value = false;
                                    estimateController
                                        .showHourlyRateForContractor
                                        .value = false;
                                  }
                                });
                                await _updateEventTerms();
                                estimateController.calculateTotals();
                                isHourlyRateLoading.value = false;
                              }
                            },
                          ),
                  ),
                  SizedBox(width: 1.w),
                  Expanded(
                    child: Row(
                      children: [
                        const CustomText(
                          text: "Hourly Rate:",
                          textColor: whiteColor,
                          textSize: 10,
                        ),
                        SizedBox(width: 0.5.w),
                        Obx(() => estimateController.isHourlyRate.value
                            ? InkWell(
                                onTapDown: (TapDownDetails details) {
                                  final RenderBox overlay = Overlay.of(context)
                                      .context
                                      .findRenderObject() as RenderBox;
                                  showMenu(
                                    color: blackColor,
                                    position: RelativeRect.fromRect(
                                      details.globalPosition &
                                          const Size(40, 40),
                                      Offset.zero & overlay.size,
                                    ),
                                    context: context,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      side: const BorderSide(color: pinkColor),
                                    ),
                                    items: [
                                      PopupMenuItem(
                                        enabled: false,
                                        child: Container(
                                          padding: const EdgeInsets.all(8),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const CustomText(
                                                text: "Hourly Rate For:",
                                                textColor: whiteColor,
                                                textSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                              SizedBox(height: 1.h),
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  const CustomText(
                                                    text: "Client:",
                                                    textColor: whiteColor,
                                                    textSize: 11,
                                                  ),
                                                  SizedBox(width: 2.w),
                                                  Obx(() => CustomSwitch(
                                                        isActive: estimateController
                                                            .showHourlyRateForClient
                                                            .value,
                                                        onChanged:
                                                            (value) async {
                                                          isHourlyRateLoading
                                                              .value = true;
                                                          estimateController
                                                              .showHourlyRateForClient
                                                              .value = value;
                                                          await _updateEventTerms();
                                                          estimateController
                                                              .calculateTotals();
                                                          isHourlyRateLoading
                                                              .value = false;
                                                        },
                                                      )),
                                                ],
                                              ),
                                              SizedBox(height: 0.5.h),
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  const CustomText(
                                                    text: "Contractor:",
                                                    textColor: whiteColor,
                                                    textSize: 11,
                                                  ),
                                                  SizedBox(width: 2.w),
                                                  Obx(() => CustomSwitch(
                                                        isActive: estimateController
                                                            .showHourlyRateForContractor
                                                            .value,
                                                        onChanged:
                                                            (value) async {
                                                          isHourlyRateLoading
                                                              .value = true;
                                                          estimateController
                                                              .showHourlyRateForContractor
                                                              .value = value;
                                                          await _updateEventTerms();
                                                          estimateController
                                                              .calculateTotals();
                                                          isHourlyRateLoading
                                                              .value = false;
                                                        },
                                                      )),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                                child: const Icon(
                                  Icons.info_outline,
                                  color: whiteColor,
                                  size: 24,
                                ),
                              )
                            : const SizedBox.shrink()),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 1.h),

              // Half Day Price Increment Row
              Row(
                children: [
                  Obx(
                    () => isHalfDayLoading.value
                        ? const SizedBox(
                            width: 40,
                            height: 20,
                            child: CupertinoActivityIndicator(
                              color: whiteColor,
                              radius: 10,
                            ),
                          )
                        : CustomSwitch(
                            isActive: estimateController
                                .isHalfDayPriceIncrement.value,
                            onChanged: (value) async {
                              if (_hasNonGlobalTerms()) {
                                _showNonGlobalAlert(
                                  onUpdate: () async {
                                    isHalfDayLoading.value = true;
                                    setState(() {
                                      estimateController.isHalfDayPriceIncrement
                                          .value = value;
                                      if (value) {
                                        estimateController
                                            .showHalfDayForClient.value = true;
                                      } else {
                                        estimateController
                                            .showHalfDayForClient.value = false;
                                        estimateController
                                            .showHalfDayForContractor
                                            .value = false;
                                      }
                                    });

                                    await _updateEventTerms();

                                    await estimateController
                                        .handleHalfDayPriceIncrementUpdate(
                                            value,
                                            sessionData:
                                                estimateController.sessionsList,
                                            eventTimeZone: estimateController
                                                .estimate.value.eventTimeZone,
                                            eventId: widget.eventData.sId);
                                    estimateController.calculateTotals();

                                    isHalfDayLoading.value = false;
                                  },
                                  onClose: () {
                                    setState(() {});
                                  },
                                );
                              } else {
                                isHalfDayLoading.value = true;
                                setState(() {
                                  estimateController
                                      .isHalfDayPriceIncrement.value = value;
                                  if (value) {
                                    estimateController
                                        .showHalfDayForClient.value = true;
                                  } else {
                                    estimateController
                                        .showHalfDayForClient.value = false;
                                    estimateController
                                        .showHalfDayForContractor.value = false;
                                  }
                                });

                                await _updateEventTerms();

                                await estimateController
                                    .handleHalfDayPriceIncrementUpdate(value,
                                        sessionData:
                                            estimateController.sessionsList,
                                        eventTimeZone: estimateController
                                            .estimate.value.eventTimeZone,
                                        eventId: widget.eventData.sId);

                                estimateController.calculateTotals();

                                isHalfDayLoading.value = false;
                              }
                            },
                          ),
                  ),
                  SizedBox(width: 1.w),
                  Expanded(
                    child: Row(
                      children: [
                        const CustomText(
                          text: "Half Day Price Increment:",
                          textColor: whiteColor,
                          textSize: 10,
                        ),
                        SizedBox(width: 0.5.w),
                        Obx(() => estimateController
                                .isHalfDayPriceIncrement.value
                            ? InkWell(
                                onTapDown: (TapDownDetails details) {
                                  final RenderBox overlay = Overlay.of(context)
                                      .context
                                      .findRenderObject() as RenderBox;
                                  showMenu(
                                    color: blackColor,
                                    position: RelativeRect.fromRect(
                                      details.globalPosition &
                                          const Size(40, 40),
                                      Offset.zero & overlay.size,
                                    ),
                                    context: context,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      side: const BorderSide(color: pinkColor),
                                    ),
                                    items: [
                                      PopupMenuItem(
                                        enabled: false,
                                        child: Container(
                                          padding: const EdgeInsets.all(8),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const CustomText(
                                                text: "Half Day For:",
                                                textColor: whiteColor,
                                                textSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                              SizedBox(height: 1.h),
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  const CustomText(
                                                    text: "Client:",
                                                    textColor: whiteColor,
                                                    textSize: 11,
                                                  ),
                                                  SizedBox(width: 2.w),
                                                  Obx(() => CustomSwitch(
                                                        isActive: estimateController
                                                            .showHalfDayForClient
                                                            .value,
                                                        onChanged:
                                                            (value) async {
                                                          isHalfDayLoading
                                                              .value = true;
                                                          estimateController
                                                              .showHalfDayForClient
                                                              .value = value;
                                                          await _updateEventTerms();
                                                          estimateController
                                                              .calculateTotals();
                                                          isHalfDayLoading
                                                              .value = false;
                                                        },
                                                      )),
                                                ],
                                              ),
                                              SizedBox(height: 0.5.h),
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  const CustomText(
                                                    text: "Contractor:",
                                                    textColor: whiteColor,
                                                    textSize: 11,
                                                  ),
                                                  SizedBox(width: 2.w),
                                                  Obx(() => CustomSwitch(
                                                        isActive: estimateController
                                                            .showHalfDayForContractor
                                                            .value,
                                                        onChanged:
                                                            (value) async {
                                                          isHalfDayLoading
                                                              .value = true;
                                                          estimateController
                                                              .showHalfDayForContractor
                                                              .value = value;
                                                          await _updateEventTerms();
                                                          estimateController
                                                              .calculateTotals();
                                                          isHalfDayLoading
                                                              .value = false;
                                                        },
                                                      )),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                                child: const Icon(
                                  Icons.info_outline,
                                  color: whiteColor,
                                  size: 24,
                                ),
                              )
                            : const SizedBox.shrink()),
                        SizedBox(width: 1.w),
                        SizedBox(
                          width: 15.w,
                          child: CustomTextField(
                            controller: halfDayIncrementController,
                            maxLines: 1,
                            height: 4.h,
                            textInputType:
                                const TextInputType.numberWithOptions(
                                    decimal: true, signed: true),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9.]')),
                            ],
                            hintText: "3",
                            prefixTextColor: whiteColor,
                            prefixText: "\$ ",
                            borderColor: pinkColor,
                            borderRadius: 5,
                            onSumbit: (value) {
                              final increment =
                                  double.tryParse(value ?? "3") ?? 3;
                              estimateController.halfDayPriceIncrementAmount
                                  .value = increment;
                              estimateController
                                  .handleHalfDayPriceIncrementUpdate(
                                estimateController
                                    .isHalfDayPriceIncrement.value,
                                sessionData: estimateController.sessionsList,
                                eventTimeZone: estimateController
                                    .estimate.value.eventTimeZone,
                                eventId: widget.eventData.sId,
                              );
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

              // SOW/PO as per CA state Row
              Row(
                children: [
                  Obx(
                    () => isSOWPOLoading.value
                        ? const SizedBox(
                            width: 40,
                            height: 20,
                            child: CupertinoActivityIndicator(
                              color: whiteColor,
                              radius: 10,
                            ),
                          )
                        : CustomSwitch(
                            isActive:
                                estimateController.isSOWPOPerCAState.value,
                            onChanged: (value) async {
                              isSOWPOLoading.value = true;
                              setState(() {
                                estimateController.isSOWPOPerCAState.value =
                                    value;
                              });

                              await _updateEventTerms();

                              await estimateController
                                  .updateCaliforniaContractorRates(
                                eventId:
                                    estimateController.estimate.value.sId ?? "",
                                sessionData: estimateController.sessionsList,
                                isSOWPOEnabled: value,
                              );

                              isSOWPOLoading.value = false;
                              setState(() {});
                            },
                          ),
                  ),
                  SizedBox(width: 1.w),
                  const Expanded(
                    child: CustomText(
                      text: "SOW/PO as per CA state:",
                      textColor: whiteColor,
                      textSize: 10,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 1.h),
            ],
          ),
        ),
      ],
    );
  }
//   Widget _buildTermsSection() {
//   return Column(
//     crossAxisAlignment: CrossAxisAlignment.start,
//     children: [
//       const CustomText(
//         text: "Terms",
//         textColor: whiteColor,
//         textSize: 15,
//       ),
//       SizedBox(height: 0.5.h),
//       Container(
//         width: double.infinity,
//         padding: const EdgeInsets.all(10),
//         margin: const EdgeInsets.only(bottom: 15),
//         decoration: BoxDecoration(
//           border: Border.all(color: pinkColor),
//           borderRadius: BorderRadius.circular(5),
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Existing Half day hours and Full day hours rows
//             Row(
//               children: [
//                 Expanded(
//                   child: Row(
//                     children: [
//                       const CustomText(
//                         text: "Half day hours: ",
//                         textColor: pinkColor,
//                         textSize: 10,
//                       ),
//                       Expanded(
//                         child: CustomTextField(
//                           controller: estimateController.halfdayHoursController.value,
//                           maxLines: 1,
//                           height: 4.h,
//                           textInputType: TextInputType.text,
//                           inputFormatters: [FilteringTextInputFormatter.digitsOnly],
//                           hintText: "hours",
//                           borderColor: pinkColor,
//                           borderRadius: 5,
//                           onSumbit: (value) {
//                             estimateController.estimate.value.terms?.halfDayHours = int.tryParse(value!) ?? 0;
//                             DioClient().put(
//                                 "${ApiUrls.updateEventTermsTax}?eventId=${estimateController.estimate.value.sId}",
//                                 {
//                                   "tax": estimateController.estimate.value.tax,
//                                   "terms": estimateController.estimate.value.terms,
//                                 });
//                             estimateController.calculateInBackground();
//                             return value;
//                           },
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 SizedBox(width: 1.w),
//                 Expanded(
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.end,
//                     children: [
//                       const CustomText(
//                         text: "Full day hours: ",
//                         textColor: pinkColor,
//                         textSize: 10,
//                       ),
//                       Expanded(
//                         child: CustomTextField(
//                           controller: estimateController.fulldayHoursController.value,
//                           maxLines: 1,
//                           height: 4.h,
//                           textInputType: TextInputType.text,
//                           inputFormatters: [FilteringTextInputFormatter.digitsOnly],
//                           hintText: "hours",
//                           borderColor: pinkColor,
//                           borderRadius: 5,
//                           onSumbit: (value) {
//                             estimateController.estimate.value.terms?.fullDayHours = int.tryParse(value!) ?? 0;
//                             estimateController.calculateInBackground();
//                             DioClient().put(
//                                 "${ApiUrls.updateEventTermsTax}?eventId=${estimateController.estimate.value.sId}",
//                                 {
//                                   "tax": estimateController.estimate.value.tax,
//                                   "terms": estimateController.estimate.value.terms,
//                                 });
//                             return value;
//                           },
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//             SizedBox(height: 1.h),

//             // Overtime hours row
//             Row(
//               children: [
//                 Expanded(
//                   child: Row(
//                     children: [
//                       const CustomText(
//                         text: "Overtime hours\n(after full day):",
//                         textColor: pinkColor,
//                         textSize: 10,
//                       ),
//                       SizedBox(width: 1.w),
//                       Expanded(
//                         child: CustomTextField(
//                           controller: estimateController.overTimeHoursController.value,
//                           maxLines: 1,
//                           height: 4.h,
//                           textInputType: TextInputType.text,
//                           inputFormatters: [FilteringTextInputFormatter.digitsOnly],
//                           hintText: "hours",
//                           borderColor: pinkColor,
//                           borderRadius: 5,
//                           onSumbit: (value) {
//                             estimateController.estimate.value.terms?.overTimeHours = int.tryParse(value!) ?? 0;
//                             estimateController.calculateInBackground();
//                             DioClient().put(
//                                 "${ApiUrls.updateEventTermsTax}?eventId=${estimateController.estimate.value.sId}",
//                                 {
//                                   "tax": estimateController.estimate.value.tax,
//                                   "terms": estimateController.estimate.value.terms,
//                                 });
//                             return value;
//                           },
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const Expanded(child: SizedBox()),
//               ],
//             ),
//             SizedBox(height: 2.h),

//             // NEW: Half Day Price Increment Section
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const CustomText(
//                   text: "Half Day Price Increment:",
//                   textColor: whiteColor,
//                   textSize: 12,
//                 ),
//                 Row(
//                   children: [
//                     Obx(() => CustomSwitch(
//                       isActive: estimateController.isHalfDayPriceIncrement.value,
//                       onChanged: (value) async {
//                         estimateController.isHalfDayPriceIncrement.value = value;
//                         await estimateController.handleHalfDayPriceIncrementUpdate(
//                           value,
//                           sessionData: estimateController.sessionsList,
//                           eventTimeZone: estimateController.estimate.value.eventTimeZone,
//                           eventId: widget.eventData.sId,
//                         );
//                       },
//                     )),
//                     SizedBox(width: 1.w),
//                     Icon(Icons.info_outline, color: whiteColor, size: 18),
//                     SizedBox(width: 1.w),
//                     Obx(() => CustomText(
//                       text: "\$ ${estimateController.halfDayIncrementAmount.value}",
//                       textColor: whiteColor,
//                       textSize: 12,
//                     )),
//                   ],
//                 ),
//               ],
//             ),

//             SizedBox(height: 2.h),

//             // NEW: SOW/PO as per CA state Section
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const CustomText(
//                   text: "SOW/PO as per CA state:",
//                   textColor: whiteColor,
//                   textSize: 12,
//                 ),
//                 Container(
//                   padding: const EdgeInsets.all(10),
//                   decoration: BoxDecoration(
//                     border: Border.all(color: pinkColor),
//                     borderRadius: BorderRadius.circular(5),
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const CustomText(
//                         text: "Half Day For:",
//                         textColor: whiteColor,
//                         textSize: 11,
//                         fontWeight: FontWeight.w600,
//                       ),
//                       SizedBox(height: 1.h),
//                       Row(
//                         children: [
//                           SizedBox(
//                             width: 70,
//                             child: const CustomText(
//                               text: "Client:",
//                               textColor: whiteColor,
//                               textSize: 10,
//                             ),
//                           ),
//                           Obx(() => CustomSwitch(
//                             isActive: estimateController.isHalfDayForClient.value,
//                             onChanged: (value) {
//                               estimateController.isHalfDayForClient.value = value;
//                               // TODO: Add API call if needed
//                             },
//                           )),
//                         ],
//                       ),
//                       SizedBox(height: 0.5.h),
//                       Row(
//                         children: [
//                           SizedBox(
//                             width: 70,
//                             child: const CustomText(
//                               text: "Contractor:",
//                               textColor: whiteColor,
//                               textSize: 10,
//                             ),
//                           ),
//                           Obx(() => CustomSwitch(
//                             isActive: estimateController.isHalfDayForContractor.value,
//                             onChanged: (value) {
//                               estimateController.isHalfDayForContractor.value = value;
//                               // TODO: Add API call if needed
//                             },
//                           )),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),

//             SizedBox(height: 2.h),

//             // Note at the bottom
//             const Center(
//               child: CustomText(
//                 text: "Note: Rest of the hours will be double time hours",
//                 textColor: whiteColor,
//                 textAlign: TextAlign.center,
//                 textSize: 10,
//               ),
//             ),
//           ],
//         ),
//       ),
//     ],
//   );
// }

  Widget _buildSubmitButton() {
    return Focus(
      focusNode: _buttonFocusNode,
      child: CustomButton(
        key: _submitButtonKey,
        onTap: () async {
          // Handle revision case
          if (estimateController.currentConfig?.isEstimateApproved == true &&
              estimateController.currentConfig?.isEstimateSubmitted == true) {
            SendClientEstimateWithEmailDialog.showClientEstimateWithEmailDialog(
              widget.eventData.sId,
              (Map<String, dynamic> result) async {
                // Update rates before revising estimate
                await estimateController.hitUpdateClientContractorRatesApi();

                await Get.find<AdminEventsController>().hitReviseEstimateApi(
                  estimateController.newRequestDetailModel.value.sessionData!,
                  estimateController.newRequestDetailModel.value.eventData!,
                  estimateController
                      .newRequestDetailModel.value.contactInformationData,
                  estimateController.currentConfig?.id ?? "",
                  estimateController.submittedConfiguredEstimateModel,
                );

                // Call hitGetSessionsApi AFTER all APIs complete
                await Get.put(Estimatecontroller())
                    .hitGetSessionsApi(eventIds: widget.eventData.sId ?? '');
              },
              [
                ...?estimateController
                    .newRequestDetailModel.value.secClientData,
                if (estimateController.newRequestDetailModel.value.client !=
                    null)
                  estimateController.newRequestDetailModel.value.client!
              ],
              estimateController.estimate.value.extraContactEmails ?? [],
              (responseData) {
                var extraEmails = responseData['data']['extraContactEmails'];
                estimateController.newRequestDetailModel.update((val) {
                  if (val?.eventData != null) {
                    val!.eventData!.extraContactEmails =
                        extraEmails.map<ExtraContactEmail>((email) {
                      return ExtraContactEmail(
                        name: email['name'],
                        email: email['email'],
                        id: email['_id'],
                      );
                    }).toList();
                  }
                });
              },
              estimateController
                      .newRequestDetailModel
                      .value
                      .client
                      ?.businessProfileId
                      ?.clientDetails
                      ?.emails
                      ?.estimateEmails ??
                  [],
            );
          } else {
            // Handle new estimate submission case
            SendClientEstimateWithEmailDialog.showClientEstimateWithEmailDialog(
              widget.eventData.sId,
              (Map<String, dynamic> result) async {
                // First, update client and contractor rates
                await estimateController.hitUpdateClientContractorRatesApi();

                // Then proceed with estimate submission
                await estimateController.hitAddEstimateApi(
                  isMasterConfig:
                      estimateController.currentConfig?.estimateName ==
                              "Event Estimate" ??
                          false,
                  PONumber: estimateController.estimatepoNumberController.text,
                );

                await estimateController.hitSubmittedEstimateApi(
                  isMasterConfig:
                      estimateController.currentConfig?.estimateName ==
                              "Event Estimate" ??
                          false,
                  PONumber: estimateController.estimatepoNumberController.text,
                  nonTaxableCharges:
                      nonTaxableChargeController.nonTaxableCharges.value,
                );

                await estimateController.updateConfiguredEstimateSubmission(
                  config: estimateController.currentConfig!,
                  eventId: widget.eventData.sId ?? "",
                  configurationId: estimateController.currentConfig?.id ?? "",
                  payload: result,
                );

                // Call hitGetSessionsApi AFTER all APIs complete
                await Get.put(Estimatecontroller())
                    .hitGetSessionsApi(eventIds: widget.eventData.sId ?? '');
              },
              [
                ...?estimateController
                    .newRequestDetailModel.value.secClientData,
                if (estimateController.newRequestDetailModel.value.client !=
                    null)
                  estimateController.newRequestDetailModel.value.client!
              ],
              estimateController.estimate.value.extraContactEmails ?? [],
              (responseData) {
                var extraEmails = responseData['data']['extraContactEmails'];
                estimateController.newRequestDetailModel.update((val) {
                  if (val?.eventData != null) {
                    val!.eventData!.extraContactEmails =
                        extraEmails.map<ExtraContactEmail>((email) {
                      return ExtraContactEmail(
                        name: email['name'],
                        email: email['email'],
                        id: email['_id'],
                      );
                    }).toList();
                  }
                });
              },
              estimateController
                      .newRequestDetailModel
                      .value
                      .client
                      ?.businessProfileId
                      ?.clientDetails
                      ?.emails
                      ?.estimateEmails ??
                  [],
            );
          }
        },
        color: nameColor,
        title: CustomWidgets.getEstimateButtonText(
                estimateController.currentConfig ?? Configuration(),
                isClient: false) ??
            "",
      ),
    );
  }

  Widget _buildViewCommentsButton() {
    return CustomStrokeBtn(
      onTap: () {
        Get.toNamed(
          Routes.viewCommentsScreen,
          arguments: {
            'eventName': estimateController.estimate.value.eventName,
            'startDate': estimateController.estimate.value.eventStart,
            'endDate': estimateController.estimate.value.eventEnd,
            'eventId': estimateController.estimate.value.sId,
            'isViewComments': (estimateController
                        .currentConfig?.isEstimateApproved ??
                    false) &&
                (estimateController.currentConfig?.isEstimateRejected ?? false),
          },
        );
      },
      title: (estimateController.currentConfig?.isEstimateApproved ?? false) &&
              (estimateController.currentConfig?.isEstimateRejected ?? false)
          ? "View Comments"
          : "Add Comment",
    );
  }

  Future<void> _updateEventTerms() async {
    if (estimateController.estimate.value.sId == null) return;

    // Prepare the terms object based on current toggle states
    var termsData = {
      "halfDayHours":
          int.tryParse(estimateController.halfdayHoursController.value.text) ??
              estimateController.estimate.value.terms?.halfDayHours ??
              5,
      "fullDayHours":
          int.tryParse(estimateController.fulldayHoursController.value.text) ??
              estimateController.estimate.value.terms?.fullDayHours ??
              10,
      "overTimeHours":
          int.tryParse(estimateController.overTimeHoursController.value.text) ??
              estimateController.estimate.value.terms?.overTimeHours ??
              4,
      "contractorHourlyRate": estimateController.isHourlyRate.value &&
          estimateController.showHourlyRateForContractor.value,
      "clientHourlyRate": estimateController.isHourlyRate.value &&
          estimateController.showHourlyRateForClient.value,
      "contractorHalfDayInc":
          estimateController.isHalfDayPriceIncrement.value &&
              estimateController.showHalfDayForContractor.value,
      "clientHalfDayInc": estimateController.isHalfDayPriceIncrement.value &&
          estimateController.showHalfDayForClient.value,
      "californiaContractorPO_SOW": estimateController.isSOWPOPerCAState.value,
    };

    var taxData = {
      "taxName": estimateController.taxNameController.value.text.isNotEmpty
          ? estimateController.taxNameController.value.text
          : estimateController.estimate.value.tax?.taxName ?? "Tax",
      "taxValue": int.tryParse(estimateController.taxController.value.text) ??
          estimateController.estimate.value.tax?.taxValue ??
          0,
    };

    // Update event terms and tax
    await DioClient().put(
        "${ApiUrls.updateEventTermsTax}?eventId=${estimateController.estimate.value.sId}",
        {
          "terms": termsData,
          "tax": taxData,
        });

    // Update position terms for all positions
    await estimateController.updatePositionTermsForHalfDay(
      eventId: estimateController.estimate.value.sId ?? "",
      sessionData: estimateController.sessionsList,
      termsData: termsData,
      eventTimeZone: estimateController.estimate.value.eventTimeZone ?? "UTC",
    );
  }

  bool _hasNonGlobalTerms() {
    // Check all sessions in current configuration
    final currentConfig = estimateController.currentConfig;
    if (currentConfig == null) return false;

    for (String? sessionId in currentConfig.sessionId ?? []) {
      if (sessionId == null) continue;

      final positions = estimateController.sessionPositions[sessionId] ?? [];
      for (var position in positions) {
        // Get terms string to check if it's global
        String termsString = GetTermsShortString().getShortTermsString(position,
            eventTerms: estimateController.estimate.value.terms ?? Terms(),
            eventTimeZone:
                estimateController.estimate.value.eventTimeZone ?? "UTC");

        if (termsString != "Global") {
          return true;
        }
      }
    }
    return false;
  }

  void _showNonGlobalAlert({
    required Function() onUpdate,
    required Function() onClose,
  }) {
    bool applyToNonGlobal = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            backgroundColor: blackColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: const BorderSide(color: pinkColor, width: 1),
            ),
            title: const CustomText(
              text: "Alert",
              textColor: pinkColor,
              textSize: 20,
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CustomText(
                  text: "There are some positions with non global status.",
                  textColor: whiteColor,
                  textSize: 14,
                ),
                SizedBox(height: 2.h),
                Row(
                  children: [
                    Transform.scale(
                      scale: 0.8,
                      child: Switch(
                        value: applyToNonGlobal,
                        onChanged: (value) {
                          setState(() {
                            applyToNonGlobal = value;
                          });
                        },
                        activeColor: pinkColor,
                        inactiveTrackColor: whiteColor.withOpacity(0.3),
                      ),
                    ),
                    const Expanded(
                      child: CustomText(
                        text: "Apply also on non global positions",
                        textColor: whiteColor,
                        textSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              Row(
                children: [
                  Expanded(
                    child: CustomStrokeBtn(
                      onTap: () {
                        Navigator.pop(context);
                        onClose();
                      },
                      title: "Close",
                    ),
                  ),
                  SizedBox(width: 2.w),
                  Expanded(
                    child: CustomButton(
                      onTap: () {
                        Navigator.pop(context);
                        if (applyToNonGlobal) {
                          _applyToAllPositions(onUpdate);
                        } else {
                          onUpdate();
                        }
                      },
                      color: pinkColor,
                      title: "Update",
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  void _applyToAllPositions(Function() updateFunction) {
    updateFunction();
  }

  Widget _buildNonTaxableChargesTotals() {
    return Obx(() {
      final charges = nonTaxableChargeController.nonTaxableCharges.value;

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
                  textColor: pinkColor,
                  textAlign: TextAlign.end,
                  textSize: 10,
                ),
              ),
              SizedBox(width: 1.w),
              Expanded(
                child: CustomText(
                  text: "\$ ${entry.value.toStringAsFixed(2)}",
                  textColor: whiteColor,
                  textAlign: TextAlign.end,
                  textSize: 10,
                ),
              ),
            ],
          );
        }).toList(),
      );
    });
  }

  Widget _buildPositionListButton() {
    return Expanded(
      child: InkWell(
        onTap: () async {
          CustomWidgets.showLoader();
          // setState(() => _isLoading = true);
          final eventId = widget.eventData.sId;
          final configurationId = estimateController.currentConfig?.id ?? "";
          try {
            await ApiService.downloadPositionListPDF(
              configurationId: configurationId,
              eventId: eventId,
              fileName:
                  "Position List_${estimateController.currentConfig?.estimateNumber ?? "NA"}",
            );
          } finally {
            CustomWidgets.hideLoader();
            // setState(() => _isLoading = false);
          }
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 10),
          height: 5.5.h,
          decoration: BoxDecoration(
            color: pinkColor,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.download, color: whiteColor, size: 18),
              SizedBox(width: 2.w),
              const CustomText(
                text: "Position List",
                textColor: whiteColor,
                fontWeight: FontWeight.w500,
                textSize: 12,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
