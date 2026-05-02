import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart' hide Terms;
import 'package:intl/intl.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/common_models/base_response.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/configured_estimate_model.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/network/model/session_info_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_and_positions_controller.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_controller.dart';
import 'package:showphaze/ui/admin/home/estimate/widgets/send_client_estimate_with_email_dialog.dart';
import 'package:showphaze/ui/admin/widget/admin_rate_limit_dialog.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/admin/widget/estimate_configuration_dialog.dart';
import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
import 'package:showphaze/utils/get_state_short_name.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_switch.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/phone_formatter.dart';
import 'package:sizer/sizer.dart';

import '../../../network/model/submitted_estimate_model.dart';
import '../../../services/js_calculator_service.dart';
import '../home/controller/non_taxable_charge_controller.dart';
import '../home/helper/get_terms_short_string.dart';
import '../home/widgets/non_taxable_charges_widget.dart';

class SessionInformationWidget extends StatefulWidget {
  final String? title;
  final List<SessionData>? sessionData;
  final String? eventId;
  final String routes;
  final EventData eventData;
  final int? tabIndex;
  final ContactInformationData? contactInformationData;
  final Client? client;

  final bool isLoading;
  final TermsSubmitted? terms;

  const SessionInformationWidget({
    super.key,
    this.title,
    this.sessionData,
    this.eventId,
    this.contactInformationData,
    required this.routes,
    this.tabIndex,
    required this.eventData,
    this.isLoading = false,
    this.terms,
    this.client,
  });

  @override
  State<SessionInformationWidget> createState() =>
      _SessionInformationWidgetState();
}

class _SessionInformationWidgetState extends State<SessionInformationWidget> {
  final FocusNode sessionNameFocusNode = FocusNode();
  final buildYourEventController = Get.put(BuildYourEventController());
  AdminApprovedEventAndPositionsController approvedEventAndPositionsController =
      Get.put(AdminApprovedEventAndPositionsController());

  UserModel? userModel;
  final halfDayIncrementController = TextEditingController(text: "3");
  // var showHalfDayForClient = true.obs;
  // var showHourlyRateForClient = true.obs; // Default selected for client
  // var showSOWPOForClient = true.obs;
  // var isHourlyRateLoading = false.obs;
  // var isHalfDayLoading = false.obs;
  // var isSOWPOLoading = false.obs;
  // var showHourlyRateForClient = false.obs;
  // var showHourlyRateForContractor = false.obs; // NEW
  // var showHalfDayForClient = false.obs;
  // var showHalfDayForContractor = false.obs; // NEW
  AdminApprovedEventController adminApprovedEventController =
      Get.put(AdminApprovedEventController());
  final NonTaxableChargeController nonTaxableChargeController =
      Get.put(NonTaxableChargeController());
  var showSOWPOForClient = true.obs;
  var isHourlyRateLoading = false.obs;
  var isHalfDayLoading = false.obs;
  var isSOWPOLoading = false.obs;
  var showHourlyRateForClient = false.obs;
  var showHourlyRateForContractor =
      false.obs; // This will be auto-ON for hourly rate
  var showHalfDayForClient = false.obs; // This will be auto-ON for half day
  var showHalfDayForContractor = false.obs;

  @override
  void initState() {
    super.initState();

    if (!JsCalculatorService.instance.isJsLoaded) {
      JsCalculatorService.instance.initializeJavaScript();
    }

    if (widget.tabIndex == 1) {
      _initializeHalfDayCheck();
      _initializeTermsToggles();

      // Fetch non-taxable charges
      nonTaxableChargeController.fetchNonTaxableCharges(
        eventId: widget.eventData.sId ?? "",
      );
    }

    userModel = Get.find<Storage>().restoreUserData();
  }

  void _initializeTermsToggles() {
    final terms = widget.eventData.terms;

    if (terms != null) {
      // Set main toggle based on if either client or contractor is true
      adminApprovedEventController.isHourlyRate.value =
          terms.contractorHourlyRate == true || terms.clientHourlyRate == true;

      // Set individual toggles
      showHourlyRateForClient.value = terms.clientHourlyRate == true;
      showHourlyRateForContractor.value = terms.contractorHourlyRate == true;

      adminApprovedEventController.isHalfDayPriceIncrement.value =
          terms.clientHalfDayInc == true || terms.contractorHalfDayInc == true;

      showHalfDayForClient.value = terms.clientHalfDayInc == true;
      showHalfDayForContractor.value = terms.contractorHalfDayInc == true;

      adminApprovedEventController.isSOWPOPerCAState.value =
          terms.californiaContractorPO_SOW == true;
    } else if (widget.eventData.terms != null) {
      // Default all toggles to false if no submitted estimate exists
      adminApprovedEventController.isHourlyRate.value = false;
      showHourlyRateForClient.value = false;
      showHourlyRateForContractor.value = false;

      adminApprovedEventController.isHalfDayPriceIncrement.value = false;
      showHalfDayForClient.value = false;
      showHalfDayForContractor.value = false;

      adminApprovedEventController.isSOWPOPerCAState.value = false;
    }

    // Initialize half day increment amount
    if (adminApprovedEventController.isHalfDayPriceIncrement.value == true) {
      halfDayIncrementController.text = adminApprovedEventController
              .halfDayPriceIncrementAmount.value
              .toString() ??
          "3";
    }
  }

  @override
  void didUpdateWidget(SessionInformationWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Re-initialize toggles if terms have changed
    if (widget.tabIndex == 1 && widget.terms != oldWidget.terms) {
      _initializeTermsToggles();
    }
  }

  void _initializeHalfDayCheck() {
    final adminController = adminApprovedEventController;
    bool hasHalfDay = false;

    // Check all positions across sessions
    widget.sessionData?.forEach((session) {
      final positions =
          approvedEventAndPositionsController.sessionPositions[session.sId] ??
              [];

      if (positions.any((pos) => pos.isHalfdayHours!.value)) {
        hasHalfDay = true;
      }
    });

    // Update checkbox state based on existing positions' status
    adminController.isHalfDayPriceIncrement.value = hasHalfDay;

    // Initialize the text field with current increment value
    halfDayIncrementController.text =
        adminController.halfDayPriceIncrementAmount.value.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top controls (always visible)
        if (widget.tabIndex == 1)
          if (userModel!.userRole != "coordinator")
            SizedBox(
              width: 100.w,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Tab bar content - only show if not loading
                  if (!widget.isLoading)
                    Obx(() {
                      final configs = adminApprovedEventController
                              .submittedConfiguredEstimateModel
                              .value
                              .configurations ??
                          [];

                      final reorderedConfigs = [
                        ...configs
                            .where((c) => c.estimateName == "Event Estimate"),
                        ...configs
                            .where((c) => c.estimateName != "Event Estimate"),
                      ];

                      adminApprovedEventController
                          .submittedConfiguredEstimateModel
                          .value
                          .configurations = reorderedConfigs;

                      return Flexible(
                        flex: 2,
                        child: IntrinsicWidth(
                          child: Container(
                            // height: 5.4.h,

                            padding: const EdgeInsets.all(0),
                            decoration: BoxDecoration(
                                border: Border.all(color: pinkColor, width: 2),
                                borderRadius: BorderRadius.circular(5)),
                            child: TabBar(
                              isScrollable: isTab() ? false : true,
                              tabAlignment: isTab()
                                  ? TabAlignment.fill
                                  : TabAlignment.start,
                              indicatorSize: TabBarIndicatorSize.tab,
                              labelStyle: TextStyle(
                                  fontSize: isTab() ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w500,
                                  fontFamily: "Kanit"),
                              dividerColor: Colors.transparent,
                              onTap:
                                  adminApprovedEventController.updateTabIndex,
                              indicator: BoxDecoration(
                                color: adminApprovedEventController.getTabColor(
                                    adminApprovedEventController
                                            .currentConfig ??
                                        Configuration()),
                                shape: BoxShape.rectangle,
                                borderRadius: BorderRadius.circular(5),
                              ),
                              labelColor: whiteColor,
                              indicatorPadding: const EdgeInsets.all(0),
                              padding: const EdgeInsets.all(0),
                              unselectedLabelColor: whiteColor,
                              controller: adminApprovedEventController
                                  .configuredEstimateTabController,
                              tabs: reorderedConfigs.map((config) {
                                    final index = configs.indexOf(config);
                                    final isSelected =
                                        adminApprovedEventController
                                                .selectedConfigIndex.value ==
                                            index;

                                    return Tab(
                                      child: Container(
                                        padding: const EdgeInsets.all(0),
                                        child: CustomText(
                                          text: config.estimateName ?? "",
                                          textColor: adminApprovedEventController
                                                      .selectedConfigIndex
                                                      .value ==
                                                  adminApprovedEventController
                                                      .submittedConfiguredEstimateModel
                                                      .value
                                                      .configurations
                                                      ?.indexOf(config)
                                              ? whiteColor
                                              : adminApprovedEventController
                                                  .getTabColor(config),
                                          textSize: 12,
                                        ),
                                      ),
                                    );
                                  }).toList() ??
                                  [], // if configurations is null, fallback to empty list
                            ),
                          ),
                        ),
                      );
                    }),
                  const SizedBox(
                      width: 8), // Add spacing between TabBar and gear icon
                  IconButton(
                    padding: const EdgeInsets.all(0),
                    alignment: Alignment.center,
                    icon:
                        const Icon(Icons.settings, color: pinkColor, size: 20),
                    onPressed: () {
                      // Add your gear icon click handler
                      showEstimateConfigurationDialog(
                          eventData: widget.eventData,
                          sessionData: widget.sessionData);
                      // _showEstimateConfigDialog();
                    },
                  ),
                  if (!widget.isLoading)
                    if (CustomWidgets.getCurrentStatusOfEstimate(
                            adminApprovedEventController.currentConfig ??
                                Configuration(),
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
                                  text:
                                      CustomWidgets.getCurrentStatusOfEstimate(
                                    adminApprovedEventController
                                            .currentConfig ??
                                        Configuration(),
                                    isClient: false,
                                  ),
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
            ),

        // PO Number field - only show if not loading
        if (widget.tabIndex == 1 && !widget.isLoading)
          SizedBox(
            width: 40.w,
            child: CustomTextField(
              controller:
                  adminApprovedEventController.estimatepoNumberController ??
                      TextEditingController(),
              heading: "PO Number:",
              hintText: "#00000",
              textInputType: TextInputType.number,
              textCapitalization: TextCapitalization.sentences,
              textColor: whiteColor,
              onSumbit: (value) {
                if (value != null && value.trim().isNotEmpty) {
                  adminApprovedEventController.editEstimatePONumber(
                      configurationId:
                          adminApprovedEventController.currentConfig?.id ?? "",
                      poNumber: value.trim(),
                      invoicePONumber: value.trim(),
                      eventId: widget.eventId);
                  // Optionally update local config value
                  adminApprovedEventController.currentConfig?.PONumber =
                      value.trim();
                }
                return value;
              },
            ),
          ),
        SizedBox(
          height: 1.h,
        ),

        // Sessions header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const CustomText(
              text: "Sessions",
              textColor: whiteColor,
              textSize: 15,
            ),
            // if (widget.tabIndex == 1 && !widget.isLoading) const Spacer(),
            if (widget.tabIndex == 1 && !widget.isLoading)
              Row(
                children: [
                  const CustomText(
                    text: 'Show OT/DT Separately',
                    textColor: whiteColor,
                    textSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                  SizedBox(
                    width: 0.5.w,
                  ),
                  CustomSwitch(
                      isActive: approvedEventAndPositionsController
                          .showOTDTSeparately.value,
                      onChanged: (value) {
                        setState(() {
                          approvedEventAndPositionsController
                              .showOTDTSeparately.value = value;
                        });
                      }),
                  // Switch(
                  //   value: approvedEventAndPositionsController!
                  //       .showOTDTSeparately.value,
                  //   onChanged: (value) {
                  //     setState(() {
                  //       approvedEventAndPositionsController!
                  //           .showOTDTSeparately.value = value;
                  //     });
                  //   },
                  //   activeColor: pinkColor,
                  //   inactiveThumbColor: pinkColor,
                  // ),
                ],
              ),
            // const Spacer(),
            if (widget.tabIndex == 3 && !widget.isLoading)
              InkWell(
                onTap: () {
                  setState(() {
                    approvedEventAndPositionsController
                            .isAllSessionEnable.value =
                        !approvedEventAndPositionsController
                            .isAllSessionEnable.value;
                  });
                },
                child: Center(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      (approvedEventAndPositionsController
                                  .isAllSessionEnable.value ==
                              true)
                          ? Image(
                              image: const AssetImage(
                                  "assets/images/ic_pink_check_box.png"),
                              height: 2.h,
                            )
                          : Container(
                              height: 2.h,
                              width: 2.h,
                              decoration: BoxDecoration(
                                  border: Border.all(color: pinkColor),
                                  borderRadius: BorderRadius.circular(4)),
                            ),
                      SizedBox(
                        width: 2.w,
                      ),
                      const CustomText(
                        text: "All session",
                        textColor: whiteColor,
                        textSize: 12,
                        fontWeight: FontWeight.w300,
                      ),
                    ],
                  ),
                ),
              ),
            if (widget.tabIndex == 0 && !widget.isLoading)
              InkWell(
                onTap: () {
                  NewRequestDetailModel model =
                      approvedEventAndPositionsController
                          .newRequestDetailModel.value;
                  if (approvedEventAndPositionsController
                      .isSameAddressAsEvent.value) {
                    sessionCheckInLocation.text =
                        model.eventData?.eventVenue ?? "";
                  }
                  _showAddSessionDialog(
                      widget.eventData.eventStart, widget.eventData.eventEnd);
                },
                child: Container(
                  height: 4.25.h,
                  width: 4.25.h,
                  margin: const EdgeInsets.only(bottom: 5),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [
                          Color(0xFFFF00FF),
                          Color(0xFF8F00FF),
                        ],
                        begin: FractionalOffset(0.0, 0.0),
                        end: FractionalOffset(1.0, 0.0),
                        stops: [0.0, 1.0],
                        tileMode: TileMode.clamp),
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: whiteColor),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.add,
                      color: whiteColor,
                      size: 25,
                    ),
                  ),
                ),
              )
          ],
        ),
        SizedBox(
          height: 0.5.h,
        ),

        // MAIN CONTENT AREA - Show loading or session content
        widget.isLoading
            ? Container(
                height: 200,
                decoration: BoxDecoration(
                  border:
                      Border.all(color: whiteColor.withAlpha(30), width: 1.5),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CupertinoActivityIndicator(
                        color: whiteColor,
                        radius: 15,
                      ),
                      SizedBox(height: 10),
                      CustomText(
                        text: "Loading session data...",
                        textColor: whiteColor,
                        textSize: 12,
                      ),
                    ],
                  ),
                ),
              )
            : _buildSessionContent(), // Extract all session content to separate method
      ],
    );
  }

  Future<void> _updateEventTerms() async {
    if (widget.eventData.sId == null) return;

    // Prepare the terms object based on current toggle states
    var termsData = {
      "halfDayHours": int.tryParse(approvedEventAndPositionsController
              .halfdayHoursController.value.text) ??
          widget.eventData.terms?.halfDayHours ??
          5,
      "fullDayHours": int.tryParse(approvedEventAndPositionsController
              .fulldayHoursController.value.text) ??
          widget.eventData.terms?.fullDayHours ??
          10,
      "overTimeHours": int.tryParse(approvedEventAndPositionsController
              .overTimeHoursController.value.text) ??
          widget.eventData.terms?.overTimeHours ??
          4,
      "contractorHourlyRate": adminApprovedEventController.isHourlyRate.value &&
          showHourlyRateForContractor.value,
      "clientHourlyRate": adminApprovedEventController.isHourlyRate.value &&
          showHourlyRateForClient.value,
      "contractorHalfDayInc":
          adminApprovedEventController.isHalfDayPriceIncrement.value &&
              showHalfDayForContractor.value,
      "clientHalfDayInc":
          adminApprovedEventController.isHalfDayPriceIncrement.value &&
              showHalfDayForClient.value,
      "californiaContractorPO_SOW":
          adminApprovedEventController.isSOWPOPerCAState.value,
    };

    var taxData = {
      "taxName": approvedEventAndPositionsController
              .taxNameController.value.text.isNotEmpty
          ? approvedEventAndPositionsController.taxNameController.value.text
          : widget.eventData.tax?.taxName ?? "Tax",
      "taxValue": int.tryParse(
              approvedEventAndPositionsController.taxController.value.text) ??
          widget.eventData.tax?.taxValue ??
          0,
    };

    // Update event terms and tax
    await DioClient()
        .put("${ApiUrls.updateEventTermsTax}?eventId=${widget.eventData.sId}", {
      "terms": termsData,
      "tax": taxData,
    });

    // **NEW: Call updatePositionTermsForHalfDay for all positions**
    // This will handle updates for:
    // - Half Day Price Increment (both client and contractor)
    // - Hourly Rate (both client and contractor)
    // - All other term changes
    await adminApprovedEventController.updatePositionTermsForHalfDay(
      eventId: widget.eventData.sId ?? "",
      sessionData: widget.sessionData ?? [],
      controller: approvedEventAndPositionsController,
      termsData: termsData,
      eventTimeZone: widget.eventData.eventTimeZone ?? "UTC",
    );
  }

  // Extract all session content to prevent API calls when loading
  Widget _buildSessionContent() {
    return Column(
      children: [
        // All your existing session ListView.builder and other session content
        if (widget.tabIndex == 1)
          Obx(
            () => ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: adminApprovedEventController
                        .currentConfig?.sessionId?.length ??
                    0,
                padding: EdgeInsets.zero,
                itemBuilder: (context, index) {
                  final sessionConfigId = adminApprovedEventController
                      .currentConfig?.sessionId?[index];

                  final session = sessionConfigId != null
                      ? widget.sessionData
                          ?.firstWhereOrNull((s) => s.sId == sessionConfigId)
                      : null;

                  if (session == null) {
                    return const SizedBox.shrink(); // Skip invalid sessions
                  }

                  // Fetch positions from sessionPositions using sessionId
                  final sessionId = session.sId;
                  var filteredPositions = <PositionsDetails>[].obs;
                  // Get positions for the current session
                  final sessionPositionData =
                      approvedEventAndPositionsController
                              .sessionPositions[sessionId] ??
                          [];

                  // Calculate total estimate
                  // double regularEstimate = 0;
                  // double overtimeEstimate = 0;
                  // double doubleTimeEstimate = 0;

                  // Determine if this is the first session for the given date
                  final isFirstSessionForDate = widget.sessionData
                          ?.where((s) => s.sessionStart == session.sessionStart)
                          .toList()
                          .indexOf(session) ==
                      0;

                  // Filter positions based on the session index
                  // Use a Set to track unique positions
                  Set<String> addedPositions = {};

                  // Filter positions based on session index
                  filteredPositions.value =
                      sessionPositionData.where((position) {
                    if (isFirstSessionForDate) {
                      // Include all positions for the first session
                      return true;
                    } else {
                      // Ensure only one "Crew Lead" and one "Crew Steward" appears
                      bool isCrewLeadOrSteward =
                          position.positionName == "Crew Lead" ||
                              position.positionName == "Crew Steward";

                      if (isCrewLeadOrSteward) {
                        if (addedPositions.contains(position.positionName)) {
                          return false; // Skip duplicate Crew Lead or Crew Steward
                        } else {
                          addedPositions.add(position.positionName ?? "");
                          return true; // Allow the first instance
                        }
                      }
                      return true; // Include other positions normally
                    }
                  }).toList();

                  return InkWell(
                    onTap: () async {
                      approvedEventAndPositionsController
                          .isDataModifiedInEstimateScreen.value = false;
                      await Get.toNamed(
                        widget.routes,
                        arguments: {
                          'startDate': session.sessionStart,
                          'endDate': session.sessionEnd,
                          "id": session.sId,
                          "isHalfdayIncrement": adminApprovedEventController
                              .isHalfDayPriceIncrement.value,
                          "eventId": widget.eventId,
                          "terms": widget.terms,
                          "isFromEventTab": true
                        },
                      );
                      if (approvedEventAndPositionsController
                          .isDataModifiedInEstimateScreen.value) {
                        await approvedEventAndPositionsController
                            .hitGetActionRequiredDetailApi(widget.eventId ?? "",
                                isEventsTab: true);
                        if (mounted) {
                          setState(() {
                            _initializeTermsToggles();
                            approvedEventAndPositionsController
                                .calculateTotals();
                          });
                        }
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(15),
                      margin: const EdgeInsets.only(bottom: 15),
                      decoration: BoxDecoration(
                          color: widget.tabIndex == 3
                              ? approvedEventAndPositionsController
                                          .isAllSessionEnable.value ==
                                      true
                                  ? pinkColor
                                  : null
                              : null,
                          border: Border.all(color: pinkColor),
                          borderRadius: BorderRadius.circular(5)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: CustomText(
                                  text: session.sessionName ?? "",
                                  textColor: whiteColor,
                                  textSize: 13,
                                ),
                              ),
                              SizedBox(
                                width: 2.w,
                              ),
                              Image(
                                image: const AssetImage(
                                    "assets/images/ic_star.png"),
                                height: 2.h,
                              ),
                              SizedBox(
                                width: 2.w,
                              ),
                              if (widget.tabIndex == 1)
                                CustomText(
                                  text:
                                      "${session.positionsCount ?? "0"} Positions - ${session.shiftCount ?? "0"} Shifts",
                                  textColor: pinkColor,
                                  fontWeight: FontWeight.w300,
                                  textSize: 12,
                                )
                              else
                                CustomText(
                                  text:
                                      "${session.positionsCount ?? "0"} Positions - ${session.shiftCount ?? "0"} Shifts",
                                  textColor: widget.tabIndex == 3
                                      ? approvedEventAndPositionsController
                                                  .isAllSessionEnable.value ==
                                              true
                                          ? whiteColor
                                          : pinkColor
                                      : pinkColor,
                                  fontWeight: FontWeight.w300,
                                  textSize: 12,
                                ),
                            ],
                          ),
                          SizedBox(
                            height: 1.h,
                          ),
                          CustomText(
                            text:
                                "Start from ${CustomWidgets.formattedStringDateYy(session.sessionStart ?? '')} - Ends at ${CustomWidgets.formattedStringDateYy(session.sessionEnd ?? '')}",
                            textColor: whiteColor,
                            fontWeight: FontWeight.w300,
                            textSize: 10,
                          ),
                          if (widget.tabIndex == 1)
                            if (!approvedEventAndPositionsController
                                .showOTDTSeparately.value)
                              Obx(
                                () => Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    CustomText(
                                      text:
                                          "Total: \$ ${approvedEventAndPositionsController.result.value?.positionEachSessionTotals?[session.sId]?['regular']?.toStringAsFixed(2) ?? "0"}", //approvedEventAndPositionsController!.totalEstimate.toStringAsFixed(2) ?? ""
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
                                              "Total (exc. OT/DT): \$ ${approvedEventAndPositionsController.result.value?.positionEachSessionTotals?[session.sId]?['totalExcOTDT']?.toStringAsFixed(2) ?? "0"}", //totalExcOTDT.toStringAsFixed(2)
                                          textColor: whiteColor,
                                          fontWeight: FontWeight.w300,
                                          textSize: 10,
                                        ),
                                      ),
                                      Obx(
                                        () => CustomText(
                                          text:
                                              "OT/DT: \$ ${approvedEventAndPositionsController.result.value?.positionEachSessionTotals?[session.sId]?['totalOTDT']?.toStringAsFixed(2) ?? "0"}", // totalOTDT.toStringAsFixed(2)
                                          textColor: whiteColor,
                                          fontWeight: FontWeight.w300,
                                          textSize: 10,
                                        ),
                                      ),
                                      Obx(
                                        () => CustomText(
                                          text:
                                              "Total (inc. OT/DT): \$ ${approvedEventAndPositionsController.result.value?.positionEachSessionTotals?[session.sId]?['totalIncOTDT']?.toStringAsFixed(2)}", //approvedEventAndPositionsController!.totalEstimate.toStringAsFixed(2) ?? ""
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
                          SizedBox(
                            height: 1.5.h,
                          ),
                          if (widget.tabIndex == 0)
                            if (userModel!.userRole != "coordinator")
                              Row(
                                children: [
                                  Row(
                                    children: [
                                      InkWell(
                                        onTap: () {
                                          _showEditDialog(
                                              session,
                                              session.sessionStart,
                                              session.sessionEnd);
                                        },
                                        child: Image(
                                          image: const AssetImage(
                                              "assets/images/ic_edit_admin.png"),
                                          height: 4.25.h,
                                        ),
                                      ),
                                      SizedBox(
                                        width: 4.w,
                                      ),
                                      InkWell(
                                        onTap: () {
                                          _showDialog(session, index);
                                        },
                                        child: Image(
                                          image: const AssetImage(
                                              "assets/images/ic_delete_admin.png"),
                                          height: 4.2.h,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                        ],
                      ),
                    ),
                  );
                }),
          ),

        // Non-estimate tab session list
        if (widget.tabIndex != 1)
          ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: widget.sessionData?.length ?? 0,
              padding: EdgeInsets.zero,
              itemBuilder: (context, index) {
                final session = widget.sessionData?[index];

                // final session = sessionConfigId != null
                //     ? widget.sessionData
                //         ?.firstWhereOrNull((s) => s.sId == sessionConfigId)
                //     : null;

                if (session == null) {
                  return const SizedBox.shrink(); // Skip invalid sessions
                }

                // Fetch positions from sessionPositions using sessionId
                final sessionId = session.sId;
                var filteredPositions = <PositionsDetails>[].obs;
                // Get positions for the current session
                final sessionPositionData = approvedEventAndPositionsController
                        .sessionPositions[sessionId] ??
                    [];

                // Calculate total estimate
                // double regularEstimate = 0;
                // double overtimeEstimate = 0;
                // double doubleTimeEstimate = 0;

                // Determine if this is the first session for the given date
                final isFirstSessionForDate = widget.sessionData
                        ?.where((s) => s.sessionStart == session.sessionStart)
                        .toList()
                        .indexOf(session) ==
                    0;

                // Filter positions based on the session index
                // Use a Set to track unique positions
                Set<String> addedPositions = {};

                // Filter positions based on session index
                filteredPositions.value = sessionPositionData.where((position) {
                  if (isFirstSessionForDate) {
                    // Include all positions for the first session
                    return true;
                  } else {
                    // Ensure only one "Crew Lead" and one "Crew Steward" appears
                    bool isCrewLeadOrSteward =
                        position.positionName == "Crew Lead" ||
                            position.positionName == "Crew Steward";

                    if (isCrewLeadOrSteward) {
                      if (addedPositions.contains(position.positionName)) {
                        return false; // Skip duplicate Crew Lead or Crew Steward
                      } else {
                        addedPositions.add(position.positionName ?? "");
                        return true; // Allow the first instance
                      }
                    }
                    return true; // Include other positions normally
                  }
                }).toList();

                return InkWell(
                  onTap: () {
                    Get.toNamed(
                      widget.routes,
                      arguments: {
                        'startDate': session.sessionStart,
                        'endDate': session.sessionEnd,
                        "id": session.sId,
                        "eventId": widget.eventId,
                        "isFromEventTab": true
                      },
                    );
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(15),
                    margin: const EdgeInsets.only(bottom: 15),
                    decoration: BoxDecoration(
                        color: widget.tabIndex == 3
                            ? approvedEventAndPositionsController
                                        .isAllSessionEnable.value ==
                                    true
                                ? pinkColor
                                : null
                            : null,
                        border: Border.all(color: pinkColor),
                        borderRadius: BorderRadius.circular(5)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: CustomText(
                                text: session.sessionName ?? "",
                                textColor: whiteColor,
                                textSize: 13,
                              ),
                            ),
                            SizedBox(
                              width: 2.w,
                            ),
                            Image(
                              image:
                                  const AssetImage("assets/images/ic_star.png"),
                              height: 2.h,
                            ),
                            SizedBox(
                              width: 2.w,
                            ),
                            if (widget.tabIndex == 1)
                              CustomText(
                                text:
                                    "${session.positionsCount ?? "0"} Positions - ${session.shiftCount ?? "0"} Shifts",
                                textColor: pinkColor,
                                fontWeight: FontWeight.w300,
                                textSize: 12,
                              )
                            else
                              CustomText(
                                text:
                                    "${session.positionsCount ?? "0"} Positions - ${session.shiftCount ?? "0"} Shifts",
                                textColor: widget.tabIndex == 3
                                    ? approvedEventAndPositionsController
                                                .isAllSessionEnable.value ==
                                            true
                                        ? whiteColor
                                        : pinkColor
                                    : pinkColor,
                                fontWeight: FontWeight.w300,
                                textSize: 12,
                              ),
                          ],
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              text:
                                  "Start from ${CustomWidgets.formattedStringDateYy(session.sessionStart ?? '')} - Ends at ${CustomWidgets.formattedStringDateYy(session.sessionEnd ?? '')}",
                              textColor: whiteColor,
                              fontWeight: FontWeight.w300,
                              textSize: 10,
                            ),
                            if (widget.tabIndex != 0)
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
                        if (widget.tabIndex == 1)
                          if (!approvedEventAndPositionsController
                              .showOTDTSeparately.value)
                            Obx(
                              () => Row(
                                children: [
                                  CustomText(
                                    text:
                                        "Total: \$ ${approvedEventAndPositionsController.result.value?.positionEachSessionTotals?[session.sId]?['regular']?.toStringAsFixed(2) ?? "0"}", //approvedEventAndPositionsController!.totalEstimate.toStringAsFixed(2) ?? ""
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w300,
                                    textSize: 10,
                                  ),
                                ],
                              ),
                            )
                          else
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Obx(
                                  () => CustomText(
                                    text:
                                        "Total (exc. OT/DT): \$ ${approvedEventAndPositionsController.result.value?.positionEachSessionTotals?[session.sId]?['totalExcOTDT']?.toStringAsFixed(2) ?? "0"}", //totalExcOTDT.toStringAsFixed(2)
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w300,
                                    textSize: 10,
                                  ),
                                ),
                                Obx(
                                  () => CustomText(
                                    text:
                                        "OT/DT: \$ ${approvedEventAndPositionsController.result.value?.positionEachSessionTotals?[session.sId]?['totalOTDT']?.toStringAsFixed(2) ?? "0"}", // totalOTDT.toStringAsFixed(2)
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w300,
                                    textSize: 10,
                                  ),
                                ),
                                Obx(
                                  () => CustomText(
                                    text:
                                        "Total (inc. OT/DT): \$ ${approvedEventAndPositionsController.result.value?.positionEachSessionTotals?[session.sId]?['totalOTDT']?.toStringAsFixed(2)}", //approvedEventAndPositionsController!.totalEstimate.toStringAsFixed(2) ?? ""
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w300,
                                    textSize: 10,
                                  ),
                                ),
                              ],
                            ),
                        SizedBox(
                          height: 1.5.h,
                        ),
                        if (widget.tabIndex == 0)
                          // if (userModel!.userRole != "coordinator")
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  InkWell(
                                    onTap: () {
                                      _showEditDialog(
                                          session,
                                          session.sessionStart,
                                          session.sessionEnd);
                                    },
                                    child: Image(
                                      image: const AssetImage(
                                          "assets/images/ic_edit_admin.png"),
                                      height: 4.25.h,
                                    ),
                                  ),
                                  SizedBox(
                                    width: 4.w,
                                  ),
                                  InkWell(
                                    onTap: () {
                                      _showDialog(session, index);
                                    },
                                    child: Image(
                                      image: const AssetImage(
                                          "assets/images/ic_delete_admin.png"),
                                      height: 4.2.h,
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
              }),

        if (widget.tabIndex == 1)
          NonTaxableChargesWidget(
            eventId: widget.eventData.sId ?? "",
          ),

        // Estimate totals and terms section - only show for tab 1 and when not loading
        if (widget.tabIndex == 1)
          Obx(() {
            approvedEventAndPositionsController.halfdayHoursController.value
                .text = widget.eventData.terms!.halfDayHours.toString();
            approvedEventAndPositionsController.fulldayHoursController.value
                .text = widget.eventData.terms!.fullDayHours.toString();
            approvedEventAndPositionsController.overTimeHoursController.value
                .text = widget.eventData.terms!.overTimeHours.toString();
            approvedEventAndPositionsController.taxNameController.value.text =
                widget.eventData.tax!.taxName.toString();
            //  approvedEventAndPositionsController?.taxController.value.text = widget.eventData.tax!.taxValue.toString();
            approvedEventAndPositionsController.taxController.value.text =
                (widget.eventData.tax!.taxValue != null &&
                        widget.eventData.tax!.taxValue.toString() != "null"
                    ? widget.eventData.tax!.taxValue.toString()
                    : "");
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CustomText(
                  text: "Total",
                  textColor: whiteColor,
                  textSize: 15,
                ),
                SizedBox(
                  height: 0.5.h,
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
                          itemCount: adminApprovedEventController
                                  .currentConfig?.sessionId?.length ??
                              0,
                          itemBuilder: (context, index) {
                            final sessionConfigId = adminApprovedEventController
                                .currentConfig?.sessionId?[index];

                            final sessionEstimate = sessionConfigId != null
                                ? widget.sessionData?.firstWhereOrNull(
                                    (s) => s.sId == sessionConfigId,
                                  )
                                : null;

                            // Handle missing sessions gracefully
                            if (sessionEstimate == null) {
                              return const SizedBox.shrink(); // or error widget
                            }

                            final sessionId = sessionEstimate.sId;

                            return !approvedEventAndPositionsController
                                    .showOTDTSeparately.value
                                ? Row(
                                    children: [
                                      Expanded(
                                        flex: 2,
                                        child: CustomText(
                                          text:
                                              "${sessionEstimate.sessionName}:",
                                          textColor: pinkColor,
                                          textAlign: TextAlign.end,
                                          textSize: 10,
                                        ),
                                      ),
                                      SizedBox(
                                        width: 1.w,
                                      ),
                                      Expanded(
                                        child: CustomText(
                                          text:
                                              "\$ ${approvedEventAndPositionsController.result.value?.positionEachSessionTotals?[sessionId]?['regular']?.toStringAsFixed(2) ?? 0}", //approvedEventAndPositionsController!.totalEstimate.toStringAsFixed(2) ?? ""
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
                                          text:
                                              "${sessionEstimate.sessionName}(exc. OT/DT):",
                                          textColor: pinkColor,
                                          textAlign: TextAlign.end,
                                          textSize: 10,
                                        ),
                                      ),
                                      SizedBox(
                                        width: 1.w,
                                      ),
                                      Expanded(
                                        child: CustomText(
                                          text:
                                              "\$ ${approvedEventAndPositionsController.result.value?.positionEachSessionTotals?[sessionId]?['totalExcOTDT']?.toStringAsFixed(2) ?? "0"}", //totalExcOTDT.toStringAsFixed(2)
                                          textColor: whiteColor,
                                          textAlign: TextAlign.end,
                                          textSize: 10,
                                        ),
                                      ),
                                    ],
                                  );
                          },
                        ),

                        Divider(
                          height: 1.h,
                          indent: 20.h,
                          color: pinkColor,
                        ),
                        _buildConfigSpecificTotal(),
                        // !approvedEventAndPositionsController!.showOTDTSeparately
                        //         .value
                        //     ? Row(
                        //         children: [
                        //           Expanded(
                        //             flex: 2,
                        //             child: CustomText(
                        //               text: "Total:",
                        //               textColor: pinkColor,
                        //               textAlign: TextAlign.end,
                        //               textSize: 10,
                        //             ),
                        //           ),
                        //           SizedBox(
                        //             width: 1.w,
                        //           ),
                        //           Expanded(
                        //             child: CustomText(
                        //               text: approvedEventAndPositionsController
                        //                       ?.result.value?.totalIncOTDT
                        //                       .toStringAsFixed(2) ??
                        //                   "0", //approvedEventAndPositionsController!.totalIncOTDT.toString()
                        //               // estimateController.grandTotal.toStringAsFixed(2),
                        //               textColor: whiteColor,
                        //               textAlign: TextAlign.end,
                        //               textSize: 10,
                        //             ),
                        //           )
                        //         ],
                        //       )
                        //     : Column(
                        //         children: [
                        //           Row(
                        //             children: [
                        //               Expanded(
                        //                 flex: 2,
                        //                 child: CustomText(
                        //                   text: "Estimate (exc. OT/DT):",
                        //                   textColor: pinkColor,
                        //                   textAlign: TextAlign.end,
                        //                   textSize: 10,
                        //                 ),
                        //               ),
                        //               SizedBox(
                        //                 width: 1.w,
                        //               ),
                        //               Expanded(
                        //                 child: CustomText(
                        //                   text: widget
                        //                           .approvedEventAndPositionsController
                        //                           ?.result
                        //                           .value
                        //                           ?.totalExcOTDT
                        //                           .toStringAsFixed(2) ??
                        //                       "0", //approvedEventAndPositionsController!.totalExcOTDT.toString(),
                        //                   // estimateController.grandTotal.toStringAsFixed(2),
                        //                   textColor: whiteColor,
                        //                   textAlign: TextAlign.end,
                        //                   textSize: 10,
                        //                 ),
                        //               )
                        //             ],
                        //           ),
                        //           Row(
                        //             children: [
                        //               Expanded(
                        //                 flex: 2,
                        //                 child: CustomText(
                        //                   text: "Estimate OT/DT :",
                        //                   textColor: pinkColor,
                        //                   textAlign: TextAlign.end,
                        //                   textSize: 10,
                        //                 ),
                        //               ),
                        //               SizedBox(
                        //                 width: 1.w,
                        //               ),
                        //               Expanded(
                        //                 child: CustomText(
                        //                   text: widget
                        //                           .approvedEventAndPositionsController
                        //                           ?.result
                        //                           .value
                        //                           ?.totalOTDT
                        //                           .toStringAsFixed(2) ??
                        //                       "0", //approvedEventAndPositionsController!.totalOTDT.toString(),
                        //                   // estimateController.grandTotal.toStringAsFixed(2),
                        //                   textColor: whiteColor,
                        //                   textAlign: TextAlign.end,
                        //                   textSize: 10,
                        //                 ),
                        //               )
                        //             ],
                        //           ),
                        //         ],
                        //       ),
                        SizedBox(
                          height: 1.h,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  const CustomText(
                                    text: "Tax Name: ",
                                    textColor: pinkColor,
                                    textSize: 10,
                                  ),
                                  SizedBox(
                                    width: 1.w,
                                  ),
                                  Expanded(
                                    child: SizedBox(
                                      width: 15.h,
                                      child: CustomTextField(
                                        enabled: true,
                                        controller:
                                            approvedEventAndPositionsController
                                                .taxNameController.value,
                                        maxLines: 1,
                                        height: 4.h,
                                        hintText: "Tax",
                                        borderColor: pinkColor,
                                        borderRadius: 5,
                                        onChanged: (p0) {
                                          widget.eventData.tax?.taxName = p0!;
                                          setState(() {});
                                          DioClient().put(
                                              "${ApiUrls.updateEventTermsTax}?eventId=${widget.eventData.sId}",
                                              {
                                                "tax": widget.eventData.tax,
                                                "terms": widget.eventData.terms,
                                              });
                                          return approvedEventAndPositionsController
                                              .taxNameController
                                              .value
                                              .text = p0!;
                                        },
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 1.w,
                                  ),
                                  Expanded(
                                    child: SizedBox(
                                      width: 10.h,
                                      child: CustomTextField(
                                        enabled: true,
                                        controller:
                                            approvedEventAndPositionsController
                                                .taxController.value,
                                        maxLines: 1,
                                        height: 4.h,
                                        textInputType: const TextInputType
                                            .numberWithOptions(
                                            decimal: true, signed: true),
                                        // inputFormatters: [
                                        //   FilteringTextInputFormatter.digitsOnly
                                        // ],
                                        hintText: "% 0.00",
                                        borderColor: pinkColor,
                                        borderRadius: 5,
                                        onSumbit: (value) {
                                          widget.eventData.tax?.taxValue =
                                              int.tryParse(value!) ?? 0;
                                          approvedEventAndPositionsController
                                              .calculateTotals();
                                          DioClient().put(
                                              "${ApiUrls.updateEventTermsTax}?eventId=${widget.eventData.sId}",
                                              {
                                                "tax": widget.eventData.tax,
                                                "terms": widget.eventData.terms,
                                              });
                                          // setState(() {});
                                          return approvedEventAndPositionsController
                                              .taxController
                                              .value
                                              .text = value!;
                                        },
                                      ),
                                    ),
                                  )
                                ],
                              ),
                            ),
                            _buildVatAmount()
                            //${vatAmount}
                            // Center(
                            //   child: Obx(
                            //     () => CustomText(
                            //       text:
                            //           "\$ ${approvedEventAndPositionsController?.result.value?.vatAmount.toStringAsFixed(2) ?? "0"}",
                            //       textColor: whiteColor,
                            //       textAlign: TextAlign.center,
                            //       textSize: 10,
                            //     ),
                            //   ),
                            // )
                          ],
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        _buildNonTaxableChargesTotals(),
                        SizedBox(
                          height: 1.h,
                        ),
                        _buildConfigSpecificGrandTotal(),
                        // Row(
                        //   children: [
                        //     Expanded(
                        //       flex: 2,
                        //       child: CustomText(
                        //         text: "Grand Total:",
                        //         textColor: pinkColor,
                        //         textAlign: TextAlign.end,
                        //         textSize: 15,
                        //       ),
                        //     ),
                        //     SizedBox(
                        //       width: 1.w,
                        //     ),
                        //     // estimateController.grandTotal .toStringAsFixed(2)
                        //     Expanded(
                        //         child: CustomText(
                        //       text:
                        //           "\$${approvedEventAndPositionsController?.result.value?.grandTotal.toStringAsFixed(2) ?? "0"}", //approvedEventAndPositionsController?.totalIncOTDT.toStringAsFixed(2)
                        //       textColor: whiteColor,
                        //       textAlign: TextAlign.end,
                        //       textSize: 10,
                        //     ))
                        //   ],
                        // ),
                      ]),
                ),
                SizedBox(
                  height: 1.h,
                ),
                const Row(
                  children: [
                    CustomText(
                      text: "Terms",
                      textColor: whiteColor,
                      textSize: 15,
                    ),
                    // SizedBox(
                    //   width: 1.w,
                    // ),
                    // IconButton(
                    //     onPressed: () {
                    //       showAdminRateLimitDialog();
                    //     },
                    //     icon: const Icon(
                    //       Icons.rate_review,
                    //       color: whiteColor,
                    //     ))
                    // rate list
                  ],
                ),
                SizedBox(
                  height: 0.5.h,
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  margin: const EdgeInsets.only(bottom: 15),
                  decoration: BoxDecoration(
                      border: Border.all(color: pinkColor),
                      borderRadius: BorderRadius.circular(5)),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Row(
                        //   children: [
                        //     const CustomText(
                        //       text: "Rate List:",
                        //       textColor: whiteColor,
                        //       fontWeight: FontWeight.w500,
                        //       textSize: 11,
                        //       // underline: true,
                        //     ),
                        //     SizedBox(
                        //       width: 2.w,
                        //     ),
                        //     InkWell(
                        //       onTap: () {
                        //         showAdminRateLimitDialog(
                        //             eventId: widget.eventData.sId ?? "");
                        //       },
                        //       child: const CustomText(
                        //         text: "Not Selected",
                        //         textColor: pinkColor,
                        //         // fontWeight: FontWeight.w300,
                        //         textSize: 11,
                        //         // underline: true,
                        //       ),
                        //     ),
                        //   ],
                        // ),
                        adminRateLimitRow(widget.eventData.sId ?? "",
                            widget.eventData.eventRateList),
                        SizedBox(
                          height: 1.h,
                        ),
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
                                  // Container(
                                  //   decoration: BoxDecoration(
                                  //     border: Border.all(color: pinkColor),
                                  //     borderRadius: BorderRadius.circular(5),
                                  //   ),
                                  //   padding: EdgeInsets.symmetric(horizontal: 5),
                                  //   height: 4.h,
                                  //   width: 18.w,
                                  //   child:
                                  //   Row(
                                  //     mainAxisAlignment:
                                  //         MainAxisAlignment.spaceBetween,
                                  //     children: [
                                  //       CustomText(
                                  //         text: "0",
                                  //         textColor: whiteColor,
                                  //         textSize: 12,
                                  //       ),
                                  //       CustomText(
                                  //         text: "hours",
                                  //         textColor: whiteColor.withAlpha(90),
                                  //         fontWeight: FontWeight.w300,
                                  //         textSize: 12,
                                  //       ),
                                  //     ],
                                  //   ),
                                  // )
                                  Expanded(
                                    child: CustomTextField(
                                      enabled: false,
                                      controller:
                                          approvedEventAndPositionsController
                                              .halfdayHoursController.value,
                                      maxLines: 1,
                                      height: 4.h,
                                      textInputType: TextInputType.text,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly
                                      ],
                                      hintText: "hours",
                                      borderColor: pinkColor,
                                      borderRadius: 5,
                                      onSumbit: (value) {
                                        widget.eventData.terms?.halfDayHours =
                                            int.tryParse(value!) ?? 0;
                                        approvedEventAndPositionsController
                                            .calculateTotals();
                                        DioClient().put(
                                            "${ApiUrls.updateEventTermsTax}?eventId=${widget.eventData.sId}",
                                            {
                                              "tax": widget.eventData.tax,
                                              "terms": widget.eventData.terms,
                                            });
                                        return null;
                                        // approvedEventAndPositionsController
                                        //     ?.recalculateTotals(
                                        //         sessionData:
                                        //             widget.sessionData,
                                        //         data: widget.eventData);
                                        // estimateController.contractRateCalculate();

                                        // estimateController.update();
                                        // setState(() {});
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 1.w,
                            ),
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
                                      enabled: false,
                                      controller:
                                          approvedEventAndPositionsController
                                              .fulldayHoursController.value,
                                      maxLines: 1,
                                      height: 4.h,
                                      textInputType: TextInputType.text,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly
                                      ],
                                      hintText: "hours",
                                      borderColor: pinkColor,
                                      borderRadius: 5,
                                      onSumbit: (value) {
                                        widget.eventData.terms?.fullDayHours =
                                            int.tryParse(value!) ?? 0;
                                        // approvedEventAndPositionsController
                                        //     ?.recalculateTotals(
                                        //         sessionData:
                                        //             widget.sessionData,
                                        //         data: widget.eventData);
                                        // estimateController.contractRateCalculate();
                                        // setState(() {});
                                        approvedEventAndPositionsController
                                            .calculateTotals();
                                        DioClient().put(
                                            "${ApiUrls.updateEventTermsTax}?eventId=${widget.eventData.sId}",
                                            {
                                              "tax": widget.eventData.tax,
                                              "terms": widget.eventData.terms,
                                            });
                                        return null;
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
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
                                  SizedBox(
                                    width: 1.w,
                                  ),
                                  // Container(
                                  //   decoration: BoxDecoration(
                                  //     border: Border.all(color: pinkColor),
                                  //     borderRadius: BorderRadius.circular(5),
                                  //   ),
                                  //   padding: EdgeInsets.symmetric(horizontal: 5),
                                  //   height: 4.h,
                                  //   width: 18.w,
                                  //   child: Row(
                                  //     mainAxisAlignment:
                                  //         MainAxisAlignment.spaceBetween,
                                  //     children: [
                                  //       CustomText(
                                  //         text: "0",
                                  //         textColor: whiteColor,
                                  //         textSize: 12,
                                  //       ),
                                  //       CustomText(
                                  //         text: "hours",
                                  //         textColor: whiteColor.withAlpha(90),
                                  //         fontWeight: FontWeight.w300,
                                  //         textSize: 12,
                                  //       ),
                                  //     ],
                                  //   ),
                                  // )
                                  Expanded(
                                    child: CustomTextField(
                                      enabled: false,
                                      controller:
                                          approvedEventAndPositionsController
                                              .overTimeHoursController.value,
                                      maxLines: 1,
                                      height: 4.h,
                                      textInputType: TextInputType.text,
                                      hintText: "hours",
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly
                                      ],
                                      borderColor: pinkColor,
                                      borderRadius: 5,
                                      onSumbit: (value) {
                                        widget.eventData.terms?.overTimeHours =
                                            int.tryParse(value!) ?? 0;
                                        // approvedEventAndPositionsController
                                        //     ?.recalculateTotals(
                                        //         sessionData:
                                        //             widget.sessionData,
                                        //         data: widget.eventData);
                                        // setState(() {});
                                        approvedEventAndPositionsController
                                            .calculateTotals();
                                        DioClient().put(
                                            "${ApiUrls.updateEventTermsTax}?eventId=${widget.eventData.sId}",
                                            {
                                              "tax": widget.eventData.tax,
                                              "terms": widget.eventData.terms,
                                            });
                                        return null;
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
                            )
                          ],
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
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
                                      isActive: (adminApprovedEventController
                                                  .isHourlyRate.value ??
                                              false) &&
                                          (showHourlyRateForContractor.value ||
                                              showHourlyRateForClient.value),
                                      onChanged: (value) async {
                                        // Check for non-global terms
                                        if (_hasNonGlobalTerms()) {
                                          _showNonGlobalAlert(
                                            onUpdate: () async {
                                              isHourlyRateLoading.value = true;
                                              setState(() {
                                                adminApprovedEventController
                                                    .isHourlyRate.value = value;
                                                if (value) {
                                                  showHourlyRateForContractor
                                                      .value = true;
                                                } else {
                                                  showHourlyRateForClient
                                                      .value = false;
                                                  showHourlyRateForContractor
                                                      .value = false;
                                                }
                                              });
                                              // This now updates both event terms AND position terms
                                              await _updateEventTerms();
                                              approvedEventAndPositionsController
                                                  .calculateTotals();
                                              isHourlyRateLoading.value = false;
                                            },
                                            onClose: () {
                                              // Reset toggle if user cancels
                                              setState(() {});
                                            },
                                          );
                                        } else {
                                          // No non-global terms, proceed normally
                                          isHourlyRateLoading.value = true;
                                          setState(() {
                                            adminApprovedEventController
                                                .isHourlyRate.value = value;
                                            if (value) {
                                              showHourlyRateForContractor
                                                  .value = true;
                                            } else {
                                              showHourlyRateForClient.value =
                                                  false;
                                              showHourlyRateForContractor
                                                  .value = false;
                                            }
                                          });
                                          // This now updates both event terms AND position terms
                                          await _updateEventTerms();
                                          approvedEventAndPositionsController
                                              .calculateTotals();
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
                                  Obx(() => adminApprovedEventController
                                          .isHourlyRate.value
                                      ? InkWell(
                                          onTapDown: (TapDownDetails details) {
                                            final RenderBox overlay =
                                                Overlay.of(context)
                                                        .context
                                                        .findRenderObject()
                                                    as RenderBox;
                                            showMenu(
                                              color: blackColor,
                                              position: RelativeRect.fromRect(
                                                details.globalPosition &
                                                    const Size(40, 40),
                                                Offset.zero & overlay.size,
                                              ),
                                              context: context,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                side: const BorderSide(
                                                    color: pinkColor),
                                              ),
                                              items: [
                                                PopupMenuItem(
                                                  enabled: false,
                                                  child: Container(
                                                    padding:
                                                        const EdgeInsets.all(8),
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        const CustomText(
                                                          text:
                                                              "Hourly Rate For:",
                                                          textColor: whiteColor,
                                                          textSize: 12,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                        SizedBox(height: 1.h),
                                                        Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceBetween,
                                                          children: [
                                                            const CustomText(
                                                              text: "Client:",
                                                              textColor:
                                                                  whiteColor,
                                                              textSize: 11,
                                                            ),
                                                            SizedBox(
                                                                width: 2.w),
                                                            Obx(() =>
                                                                CustomSwitch(
                                                                  isActive:
                                                                      showHourlyRateForClient
                                                                          .value,
                                                                  onChanged:
                                                                      (value) async {
                                                                    isHourlyRateLoading
                                                                            .value =
                                                                        true;
                                                                    showHourlyRateForClient
                                                                            .value =
                                                                        value;
                                                                    await _updateEventTerms();
                                                                    approvedEventAndPositionsController
                                                                        .calculateTotals();
                                                                    isHourlyRateLoading
                                                                            .value =
                                                                        false;
                                                                    // Don't close popup - allow multiple selections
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
                                                              text:
                                                                  "Contractor:",
                                                              textColor:
                                                                  whiteColor,
                                                              textSize: 11,
                                                            ),
                                                            SizedBox(
                                                                width: 2.w),
                                                            Obx(() =>
                                                                CustomSwitch(
                                                                  isActive:
                                                                      showHourlyRateForContractor
                                                                          .value,
                                                                  onChanged:
                                                                      (value) async {
                                                                    isHourlyRateLoading
                                                                            .value =
                                                                        true;
                                                                    showHourlyRateForContractor
                                                                            .value =
                                                                        value;
                                                                    await _updateEventTerms();

                                                                    approvedEventAndPositionsController
                                                                        .calculateTotals();
                                                                    isHourlyRateLoading
                                                                            .value =
                                                                        false;
                                                                    // Don't close popup - allow multiple selections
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
                                      isActive: adminApprovedEventController
                                          .isHalfDayPriceIncrement.value,
                                      onChanged: (value) async {
                                        // Check for non-global terms
                                        if (_hasNonGlobalTerms()) {
                                          _showNonGlobalAlert(
                                            onUpdate: () async {
                                              isHalfDayLoading.value = true;
                                              setState(() {
                                                adminApprovedEventController
                                                    .isHalfDayPriceIncrement
                                                    .value = value;
                                                if (value) {
                                                  showHalfDayForClient.value =
                                                      true;
                                                } else {
                                                  showHalfDayForClient.value =
                                                      false;
                                                  showHalfDayForContractor
                                                      .value = false;
                                                }
                                              });

                                              // This now handles everything: event terms + position terms
                                              await _updateEventTerms();

                                              // Still call this for the half-day hours logic (< 6 hours)
                                              await adminApprovedEventController
                                                  .handleHalfDayPriceIncrementUpdate(
                                                      value,
                                                      sessionData:
                                                          widget.sessionData,
                                                      controller:
                                                          approvedEventAndPositionsController,
                                                      eventTimeZone: widget
                                                          .eventData
                                                          .eventTimeZone,
                                                      eventId:
                                                          widget.eventData.sId);
                                              approvedEventAndPositionsController
                                                  .calculateTotals();

                                              isHalfDayLoading.value = false;
                                            },
                                            onClose: () {
                                              setState(() {});
                                            },
                                          );
                                        } else {
                                          // No non-global terms, proceed normally
                                          isHalfDayLoading.value = true;
                                          setState(() {
                                            adminApprovedEventController
                                                .isHalfDayPriceIncrement
                                                .value = value;
                                            if (value) {
                                              showHalfDayForClient.value = true;
                                            } else {
                                              showHalfDayForClient.value =
                                                  false;
                                              showHalfDayForContractor.value =
                                                  false;
                                            }
                                          });

                                          // This now handles everything: event terms + position terms
                                          await _updateEventTerms();

                                          // Still call this for the half-day hours logic (< 6 hours)
                                          await adminApprovedEventController
                                              .handleHalfDayPriceIncrementUpdate(
                                                  value,
                                                  sessionData:
                                                      widget.sessionData,
                                                  controller:
                                                      approvedEventAndPositionsController,
                                                  eventTimeZone: widget
                                                      .eventData.eventTimeZone,
                                                  eventId:
                                                      widget.eventData.sId);
                                          approvedEventAndPositionsController
                                              .calculateTotals();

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
                                  Obx(() => adminApprovedEventController
                                          .isHalfDayPriceIncrement.value
                                      ? InkWell(
                                          onTapDown: (TapDownDetails details) {
                                            final RenderBox overlay =
                                                Overlay.of(context)
                                                        .context
                                                        .findRenderObject()
                                                    as RenderBox;
                                            showMenu(
                                              color: blackColor,
                                              position: RelativeRect.fromRect(
                                                details.globalPosition &
                                                    const Size(40, 40),
                                                Offset.zero & overlay.size,
                                              ),
                                              context: context,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                side: const BorderSide(
                                                    color: pinkColor),
                                              ),
                                              items: [
                                                PopupMenuItem(
                                                  enabled: false,
                                                  child: Container(
                                                    padding:
                                                        const EdgeInsets.all(8),
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        const CustomText(
                                                          text: "Half Day For:",
                                                          textColor: whiteColor,
                                                          textSize: 12,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                        SizedBox(height: 1.h),
                                                        Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceBetween,
                                                          children: [
                                                            const CustomText(
                                                              text: "Client:",
                                                              textColor:
                                                                  whiteColor,
                                                              textSize: 11,
                                                            ),
                                                            SizedBox(
                                                                width: 2.w),
                                                            Obx(() =>
                                                                CustomSwitch(
                                                                  isActive:
                                                                      showHalfDayForClient
                                                                          .value,
                                                                  onChanged:
                                                                      (value) async {
                                                                    isHalfDayLoading
                                                                            .value =
                                                                        true;
                                                                    showHalfDayForClient
                                                                            .value =
                                                                        value;
                                                                    await _updateEventTerms();
                                                                    approvedEventAndPositionsController
                                                                        .calculateTotals();
                                                                    isHalfDayLoading
                                                                            .value =
                                                                        false;
                                                                    // Don't close popup - allow multiple selections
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
                                                              text:
                                                                  "Contractor:",
                                                              textColor:
                                                                  whiteColor,
                                                              textSize: 11,
                                                            ),
                                                            SizedBox(
                                                                width: 2.w),
                                                            Obx(() =>
                                                                CustomSwitch(
                                                                  isActive:
                                                                      showHalfDayForContractor
                                                                          .value,
                                                                  onChanged:
                                                                      (value) async {
                                                                    isHalfDayLoading
                                                                            .value =
                                                                        true;
                                                                    showHalfDayForContractor
                                                                            .value =
                                                                        value;
                                                                    await _updateEventTerms();
                                                                    approvedEventAndPositionsController
                                                                        .calculateTotals();
                                                                    isHalfDayLoading
                                                                            .value =
                                                                        false;
                                                                    // Don't close popup - allow multiple selections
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
                                      textInputType: TextInputType.number,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(
                                            RegExp(r'[0-9.]')),
                                      ],
                                      hintText: "3",
                                      prefixTextColor: whiteColor,
                                      prefixText:
                                          "\$ ", // Add this line to show $ inside the text field
                                      borderColor: pinkColor,
                                      borderRadius: 5,
                                      onSumbit: (value) {
                                        final increment =
                                            double.tryParse(value ?? "3") ?? 3;
                                        adminApprovedEventController
                                            .halfDayPriceIncrementAmount
                                            .value = increment;
                                        adminApprovedEventController
                                            .handleHalfDayPriceIncrementUpdate(
                                          adminApprovedEventController
                                              .isHalfDayPriceIncrement.value,
                                          sessionData: widget.sessionData,
                                          controller:
                                              approvedEventAndPositionsController,
                                          eventTimeZone:
                                              widget.eventData.eventTimeZone,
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

                        // SOW/PO as per CA state Row (without info icon)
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
                                      isActive: adminApprovedEventController
                                          .isSOWPOPerCAState.value,
                                      onChanged: (value) async {
                                        isSOWPOLoading.value = true;
                                        setState(() {
                                          adminApprovedEventController
                                              .isSOWPOPerCAState.value = value;
                                        });

                                        // Update event terms
                                        await _updateEventTerms();

                                        // Update CA rates for all positions
                                        await adminApprovedEventController
                                            .updateCaliforniaContractorRates(
                                          eventId: widget.eventData.sId ?? "",
                                          sessionData: widget.sessionData ?? [],
                                          controller:
                                              approvedEventAndPositionsController,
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
                      ]),
                ),

                SizedBox(
                  height: 1.h,
                ),
                // if (!approvedEventAndPositionsController!
                //     .isRevisedEstimateGenerated.value)
                CustomButton(
                    onTap: () {
                      // Check if this is a revision scenario
                      if (adminApprovedEventController
                                  .currentConfig?.isEstimateSubmitted ==
                              true &&
                          adminApprovedEventController
                                  .currentConfig?.isEstimateApproved ==
                              true) {
                        // Show dialog for revision
                        SendClientEstimateWithEmailDialog
                            .showClientEstimateWithEmailDialog(
                          widget.eventId ?? "",
                          (Map<String, dynamic> result) async {
                            // Update rates first
                            await approvedEventAndPositionsController
                                .hitUpdateClientContractorRatesApi(
                              configId: adminApprovedEventController
                                      .currentConfig?.id ??
                                  "",
                            );

                            // Then proceed with revision
                            await approvedEventAndPositionsController
                                .hitReviseEstimateApi(
                                    isMasterConfig: adminApprovedEventController
                                            .currentConfig?.estimateName ==
                                        "Event Estimate",
                                    PoNumber:
                                        adminApprovedEventController
                                            .estimatepoNumberController.text,
                                    widget.sessionData!,
                                    widget.eventData,
                                    widget.contactInformationData,
                                    adminApprovedEventController
                                        .currentConfig?.id,
                                    adminApprovedEventController
                                        .submittedConfiguredEstimateModel,
                                    additionalData: result,
                                    showHourlyRateForClient:
                                        showHourlyRateForClient.value,
                                    showHourlyRateForContractor:
                                        showHourlyRateForContractor.value,
                                    showHalfDayForClient:
                                        showHalfDayForClient.value,
                                    showHalfDayForContractor:
                                        showHalfDayForContractor.value);

                            // Call fetchSessionPositions AFTER all APIs complete
                            Get.find<AdminApprovedEventAndPositionsController>()
                                .fetchSessionPositions(
                              eventIds: widget.eventId ?? '',
                            );
                          },
                          [
                            ...?approvedEventAndPositionsController
                                .newRequestDetailModel.value.secClientData,
                            if (approvedEventAndPositionsController
                                    .newRequestDetailModel.value.client !=
                                null)
                              approvedEventAndPositionsController
                                  .newRequestDetailModel.value.client!
                          ],
                          widget.eventData.extraContactEmails ?? [],
                          (responseData) {
                            var extraEmails =
                                responseData['data']['extraContactEmails'];
                            approvedEventAndPositionsController
                                .newRequestDetailModel
                                .update((val) {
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
                          widget.client?.businessProfileId?.clientDetails
                                  ?.emails?.estimateEmails ??
                              [],
                        );
                      } else {
                        // Show dialog for new estimate submission
                        SendClientEstimateWithEmailDialog
                            .showClientEstimateWithEmailDialog(
                          widget.eventId ?? "",
                          (Map<String, dynamic> result) async {
                            // Update rates first
                            await approvedEventAndPositionsController
                                .hitUpdateClientContractorRatesApi(
                              configId: adminApprovedEventController
                                      .currentConfig?.id ??
                                  "",
                            );

                            // Then proceed with estimate submission
                            await approvedEventAndPositionsController
                                .submitEstimateAfterRevision(
                              data: widget.eventData,
                              contactInformation: widget.contactInformationData,
                              configuredEstimate: adminApprovedEventController
                                  .submittedConfiguredEstimateModel,
                              sessionData: widget.sessionData!,
                              isMasterConfig: adminApprovedEventController
                                      .currentConfig?.estimateName ==
                                  "Event Estimate",
                              PoNumber: adminApprovedEventController
                                  .estimatepoNumberController.text,
                              configId: adminApprovedEventController
                                  .currentConfig?.id,
                              showHourlyRateForClient:
                                  showHourlyRateForClient.value,
                              showHourlyRateForContractor:
                                  showHourlyRateForContractor.value,
                              showHalfDayForClient: showHalfDayForClient.value,
                              showHalfDayForContractor:
                                  showHalfDayForContractor.value,
                              nonTaxableCharges: nonTaxableChargeController
                                  .nonTaxableCharges.value,
                            );

                            // Update configuration submission status
                            await adminApprovedEventController
                                .updateConfiguredEstimateSubmission(
                                    config: adminApprovedEventController
                                        .currentConfig!,
                                    eventId: widget.eventData.sId ?? "",
                                    configurationId:
                                        adminApprovedEventController
                                                .currentConfig?.id ??
                                            "",
                                    payload: result);

                            // Call fetchSessionPositions AFTER all APIs complete
                            Get.find<AdminApprovedEventAndPositionsController>()
                                .fetchSessionPositions(
                              eventIds: widget.eventId ?? '',
                            );
                          },
                          [
                            ...?approvedEventAndPositionsController
                                .newRequestDetailModel.value.secClientData,
                            if (approvedEventAndPositionsController
                                    .newRequestDetailModel.value.client !=
                                null)
                              approvedEventAndPositionsController
                                  .newRequestDetailModel.value.client!
                          ],
                          widget.eventData.extraContactEmails ?? [],
                          (responseData) {
                            var extraEmails =
                                responseData['data']['extraContactEmails'];
                            approvedEventAndPositionsController
                                .newRequestDetailModel
                                .update((val) {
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
                          widget.client?.businessProfileId?.clientDetails
                                  ?.emails?.estimateEmails ??
                              [],
                        );
                      }
                    },
                    color: nameColor,
                    title: CustomWidgets.getEstimateButtonText(
                            adminApprovedEventController.currentConfig ??
                                Configuration(),
                            isClient: false) ??
                        ""),
                SizedBox(
                  height: 1.h,
                ),
                CustomStrokeBtn(
                  onTap: () {
                    Get.toNamed(
                      Routes.viewCommentsScreen,
                      arguments: {
                        'eventName': widget.eventData.eventName.toString(),
                        'startDate': widget.eventData.eventStart,
                        'endDate': widget.eventData.eventEnd,
                        'eventId': widget.eventData.sId,
                        'isViewComments': (adminApprovedEventController
                                    .currentConfig?.isEstimateApproved ??
                                false) ||
                            (adminApprovedEventController
                                    .currentConfig?.isEstimateRejected ??
                                false),
                      },
                    );
                  },
                  title: (adminApprovedEventController
                                  .currentConfig?.isEstimateApproved ??
                              false) ||
                          (adminApprovedEventController
                                  .currentConfig?.isEstimateRejected ??
                              false)
                      ? "View Comments"
                      : "Add Comment",
                ),
                SizedBox(
                  height: 1.h,
                ),
              ],
            );
          })
      ],
    );
  }

  void _showDialog(dynamic model, int index) {
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          height: 24.h,
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              const CustomText(
                text: "Delete",
                textColor: whiteColor,
              ),
              SizedBox(
                height: 2.h,
              ),
              const CustomText(
                text: "Are you sure you want to delete this session?",
                textColor: whiteColor,
                textAlign: TextAlign.center,
                textSize: 12,
              ),
              SizedBox(
                height: 2.5.h,
              ),
              Row(
                children: [
                  Expanded(
                      child: CustomButton(
                          onTap: () {
                            Get.back();
                            approvedEventAndPositionsController.eventId.value =
                                widget.eventId!;
                            showPasswordDialog(model, index);
                          },
                          color: redColor,
                          title: "Delete")),
                  SizedBox(
                    width: 4.w,
                  ),
                  Expanded(
                      child: CustomStrokeBtn(
                          onTap: () {
                            Get.back();
                          },
                          title: "Cancel"))
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVatAmount() {
    double configRegularTotal = 0;
    double configExcOTDT = 0;
    double configOTDT = 0;

    adminApprovedEventController.currentConfig?.sessionId?.forEach((sessionId) {
      final totals = approvedEventAndPositionsController
          .result.value?.positionEachSessionTotals?[sessionId];

      configRegularTotal += (totals?['regular'] ?? 0);
      configExcOTDT += totals?['totalExcOTDT'] ?? 0;
      configOTDT += totals?['totalOTDT'] ?? 0;
    });

    // Calculate VAT based on current configuration's total and tax rate
    final taxRate = widget.eventData.tax?.taxValue ?? 0;

    // CRITICAL: Tax is calculated ONLY on configRegularTotal (estimate amount)
    // NOT including non-taxable charges
    final vatAmount = configRegularTotal * (taxRate / 100);

    return Center(
      child: CustomText(
        text: " \$ ${vatAmount.toStringAsFixed(2)}",
        textColor: whiteColor,
        textAlign: TextAlign.center,
        textSize: 10,
      ),
    );
  }

  Widget _buildConfigSpecificTotal() {
    // Calculate totals based on current config sessions only
    double configRegularTotal = 0;
    double configExcOTDT = 0;
    double configOTDT = 0;

    adminApprovedEventController.currentConfig?.sessionId?.forEach((sessionId) {
      final totals = approvedEventAndPositionsController
          .result.value?.positionEachSessionTotals?[sessionId];

      configRegularTotal += totals?['regular'] ?? 0;
      configExcOTDT += totals?['totalExcOTDT'] ?? 0;
      configOTDT += totals?['totalOTDT'] ?? 0;
    });

    return
        // !approvedEventAndPositionsController!.showOTDTSeparately.value
        //     ? Row(
        //         children: [
        //           Expanded(
        //             flex: 2,
        //             child: CustomText(
        //               text: "Total:",
        //               textColor: pinkColor,
        //               textAlign: TextAlign.end,
        //               textSize: 10,
        //             ),
        //           ),
        //           SizedBox(width: 1.w),
        //           Expanded(
        //             child: CustomText(
        //               text: "\$ ${configRegularTotal.toStringAsFixed(2)}",
        //               textColor: whiteColor,
        //               textAlign: TextAlign.end,
        //               textSize: 10,
        //             ),
        //           ),
        //         ],
        //       )
        //     :
        Column(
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

  Widget _buildConfigSpecificGrandTotal() {
    // Calculate totals based on current config sessions only
    double configRegularTotal = 0;
    double configExcOTDT = 0;
    double configOTDT = 0;

    adminApprovedEventController.currentConfig?.sessionId?.forEach((sessionId) {
      final totals = approvedEventAndPositionsController
          .result.value?.positionEachSessionTotals?[sessionId];

      configRegularTotal += (totals?['regular'] ?? 0);
      configExcOTDT += totals?['totalExcOTDT'] ?? 0;
      configOTDT += totals?['totalOTDT'] ?? 0;
    });

    // Calculate non-taxable charges separately
    double nonTaxableTotal = nonTaxableChargeController.nonTaxableCharges.value
        .fold(0, (sum, charge) => sum + charge.nonTaxableAmount);

    // Calculate VAT based on current configuration's total and tax rate
    final taxRate = widget.eventData.tax?.taxValue ?? 0;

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
  }

  // void _showEstimateConfigDialog() {
  //   showDialog(
  //     context: context,
  //     builder: (context) => AlertDialog(
  //       backgroundColor: blackColor,
  //       shape: RoundedRectangleBorder(
  //         borderRadius: BorderRadius.circular(10),
  //         side: const BorderSide(color: pinkColor, width: 1),
  //       ),
  //       title: const CustomText(
  //           text: "Estimate Configurations", textColor: whiteColor),
  //       content: SizedBox(
  //         width: MediaQuery.of(context).size.width * 0.8,
  //         height: MediaQuery.of(context).size.height * 0.6,
  //         child: Obx(
  //           () => Column(
  //             mainAxisSize: MainAxisSize.min,
  //             children: [
  //               Flexible(
  //                 // Changed from Expanded to Flexible
  //                 child: (adminApprovedEventController
  //                             .submittedConfiguredEstimateModel
  //                             .value
  //                             .configurations
  //                             ?.isEmpty ??
  //                         true)
  //                     ? const Center(
  //                         child: CustomText(
  //                           text: "No estimates configured",
  //                           textColor: Colors.grey,
  //                         ),
  //                       )
  //                     : ListView.builder(
  //                         shrinkWrap: true,
  //                         itemCount: adminApprovedEventController
  //                             .submittedConfiguredEstimateModel
  //                             .value
  //                             .configurations
  //                             ?.length,
  //                         itemBuilder: (context, index) {
  //                           final config = adminApprovedEventController
  //                               .submittedConfiguredEstimateModel
  //                               .value
  //                               .configurations![index];
  //                           return Container(
  //                             margin: const EdgeInsets.only(bottom: 8),
  //                             decoration: BoxDecoration(
  //                               border: Border.all(color: pinkColor),
  //                               borderRadius: BorderRadius.circular(5),
  //                             ),
  //                             child: ListTile(
  //                               contentPadding: const EdgeInsets.symmetric(
  //                                   horizontal: 8), // Added padding
  //                               title: Column(
  //                                 crossAxisAlignment: CrossAxisAlignment.start,
  //                                 children: [
  //                                   _buildConfigRow("Estimate Name:",
  //                                       config.estimateName ?? ""),
  //                                   const SizedBox(height: 4),
  //                                   _buildConfigRow(
  //                                       "Included Sessions:",
  //                                       _getSessionNames(
  //                                           config.sessionId ?? [])),
  //                                 ],
  //                               ),
  //                               trailing: _shouldShowActions(config)
  //                                   ? ConstrainedBox(
  //                                       // Added constraints
  //                                       constraints:
  //                                           const BoxConstraints(maxWidth: 80),
  //                                       child: Row(
  //                                         children: [
  //                                           _buildIconButton(
  //                                             icon:
  //                                                 "assets/images/ic_edit_admin.png",
  //                                             onTap: () =>
  //                                                 _editConfiguration(config),
  //                                           ),
  //                                           const SizedBox(width: 8),
  //                                           _buildIconButton(
  //                                             icon:
  //                                                 "assets/images/ic_delete_admin.png",
  //                                             onTap: () => CustomAlertDialog
  //                                                 .showAlertDialog(
  //                                               onTap: () {
  //                                                 _deleteConfiguration(config);
  //                                                 Navigator.pop(context);
  //                                               },
  //                                               title: "Warning",
  //                                               subTitle:
  //                                                   "Are you sure, you want to delete this estimate.",
  //                                               btnText: "Delete",
  //                                             ),
  //                                           ),
  //                                         ],
  //                                       ),
  //                                     )
  //                                   : null,
  //                             ),
  //                           );
  //                         },
  //                       ),
  //               ),
  //               const SizedBox(height: 16),
  //               CustomButton(
  //                 onTap: () {
  //                   Navigator.pop(context);
  //                   _createNewEstimate();
  //                 },
  //                 title: "Create Estimate",
  //                 color: pinkColor,
  //               ),
  //             ],
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  // }

  // Widget _buildConfigRow(String label, String value) {
  //   return Row(
  //     children: [
  //       CustomText(
  //         text: label,
  //         textColor: greenColor,
  //         textSize: 12,
  //       ),
  //       const SizedBox(width: 4),
  //       Flexible(
  //         child: CustomText(
  //           text: value,
  //           textColor: whiteColor,
  //           textSize: 12,
  //           overflow: TextOverflow.ellipsis,
  //         ),
  //       ),
  //     ],
  //   );
  // }

  // Widget _buildIconButton({required String icon, required VoidCallback onTap}) {
  //   return InkWell(
  //     onTap: onTap,
  //     child: Image(
  //       image: AssetImage(icon),
  //       height: 2.8.h, // Fixed size
  //     ),
  //   );
  // }

  // void _deleteConfiguration(Configuration config) {
  //   adminApprovedEventController.deleteConfigEstimate(
  //     eventId: widget.eventData.sId ?? "",
  //     config: config,
  //     configurationId: config.id ?? "",
  //   );
  //   adminApprovedEventController
  //       .submittedConfiguredEstimateModel.value.configurations;
  // }

  // void _editConfiguration(Configuration config) {
  //   Navigator.pop(context); // Close config dialog
  //   _createNewEstimate(
  //       editConfig: config); // Assume _createNewEstimate handles editing
  // }

  // String _getSessionNames(List<String> sessionIds) {
  //   return sessionIds.map((id) {
  //     final session = widget.sessionData!.firstWhere(
  //       (s) => s.sId == id,
  //       orElse: () => SessionData(sessionName: 'Unknown'),
  //     );
  //     return session.sessionName;
  //   }).join(', ');
  // }

  // void _createNewEstimate({Configuration? editConfig}) {
  //   final TextEditingController nameController = TextEditingController(
  //     text: editConfig?.estimateName ?? "",
  //   );
  //   final List<String> selectedSessions = editConfig?.sessionId?.toList() ?? [];

  //   showDialog(
  //     context: context,
  //     builder: (context) => StatefulBuilder(
  //       builder: (context, setState) {
  //         return AlertDialog(
  //           scrollable: true,
  //           backgroundColor: blackColor,
  //           shape: RoundedRectangleBorder(
  //             borderRadius: BorderRadius.circular(10),
  //             side: const BorderSide(color: pinkColor, width: 1),
  //           ),
  //           title: CustomText(
  //             text: editConfig == null ? "Create Estimate" : "Edit Estimate",
  //             textColor: Colors.white,
  //             textSize: 20,
  //           ),
  //           content: SizedBox(
  //             width: MediaQuery.of(context).size.width * 0.8,
  //             child: Column(
  //               mainAxisSize: MainAxisSize.min,
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 const CustomText(
  //                   text: "Estimate Name",
  //                   textColor: Colors.white,
  //                   textSize: 16,
  //                 ),
  //                 const SizedBox(height: 8),
  //                 CustomTextField(
  //                   controller: nameController,
  //                   hintText: "Estimate name here",
  //                 ),
  //                 const SizedBox(height: 20),
  //                 const CustomText(
  //                   text: "Select Sessions",
  //                   textColor: Colors.white,
  //                   textSize: 16,
  //                 ),
  //                 const SizedBox(height: 12),
  //                 ...widget.sessionData!.map((session) {
  //                   final isSelected = selectedSessions.contains(session.sId);
  //                   return GestureDetector(
  //                     onTap: () {
  //                       setState(() {
  //                         if (isSelected) {
  //                           selectedSessions.remove(session.sId);
  //                         } else {
  //                           selectedSessions.add(session.sId!);
  //                         }
  //                       });
  //                     },
  //                     child: Container(
  //                       margin: const EdgeInsets.only(bottom: 8),
  //                       decoration: BoxDecoration(
  //                         color: isSelected ? pinkColor : Colors.transparent,
  //                         borderRadius: BorderRadius.circular(8),
  //                         border: Border.all(
  //                           color: pinkColor,
  //                           width: 2,
  //                         ),
  //                       ),
  //                       padding: const EdgeInsets.all(12),
  //                       child: Column(
  //                         crossAxisAlignment: CrossAxisAlignment.start,
  //                         children: [
  //                           Row(
  //                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                             children: [
  //                               Expanded(
  //                                 // Add this
  //                                 child: Row(
  //                                   children: [
  //                                     Flexible(
  //                                       // Add this around session name
  //                                       child: CustomText(
  //                                         text: session.sessionName ?? "",
  //                                         textColor: Colors.white,
  //                                         textSize: 14,
  //                                         overflow:
  //                                             TextOverflow.ellipsis, // Add this
  //                                       ),
  //                                     ),
  //                                     SizedBox(width: 2.w),
  //                                     Image(
  //                                       image: const AssetImage(
  //                                           "assets/images/ic_star.png"),
  //                                       height: 2.h,
  //                                     ),
  //                                     SizedBox(width: 2.w),
  //                                     Flexible(
  //                                       // Add this around positions text
  //                                       child: CustomText(
  //                                         text:
  //                                             "${session.positionsCount} Positions - ${session.shiftCount} Shifts",
  //                                         textColor: whiteColor,
  //                                         textSize: 12,
  //                                         overflow:
  //                                             TextOverflow.ellipsis, // Add this
  //                                       ),
  //                                     ),
  //                                   ],
  //                                 ),
  //                               ),
  //                             ],
  //                           ),
  //                           const SizedBox(height: 4),
  //                           CustomText(
  //                             text:
  //                                 "Start from ${CustomWidgets.formattedStringDateYy(session.sessionStart ?? '')} - Ends at ${CustomWidgets.formattedStringDateYy(session.sessionEnd ?? '')}",
  //                             textColor: whiteColor,
  //                             textSize: 10,
  //                             overflow: TextOverflow.ellipsis, // Add this
  //                             // maxLines: 2, // Add this
  //                           ),
  //                         ],
  //                       ),
  //                     ),
  //                   );
  //                 }),
  //               ],
  //             ),
  //           ),
  //           actions: [
  //             Row(
  //               children: [
  //                 Flexible(
  //                   child: CustomStrokeBtn(
  //                     title: "Cancel",
  //                     onTap: () {
  //                       Navigator.pop(context);
  //                     },
  //                     textColor: whiteColor,
  //                     borderColor: pinkColor,
  //                   ),
  //                 ),
  //                 SizedBox(
  //                   width: 4.w,
  //                 ),
  //                 Flexible(
  //                   child: CustomButton(
  //                       onTap: () {
  //                         if (nameController.text.isEmpty) {
  //                           // ScaffoldMessenger.of(context).showSnackBar(
  //                           //   const SnackBar(
  //                           //       content: Text("Please enter estimate name")),
  //                           // );
  //                           CustomWidgets.errorSnackBar(
  //                               content: "Please enter estimate name");
  //                           return;
  //                         }

  //                         if (selectedSessions.isEmpty) {
  //                           // ScaffoldMessenger.of(context).showSnackBar(
  //                           //   const SnackBar(
  //                           //       content: Text(
  //                           //           "Please select at least one session")),
  //                           // );
  //                           CustomWidgets.errorSnackBar(
  //                               content: "Please select at least one session");
  //                           return;
  //                         }
  //                         if (editConfig == null) {
  //                           // Normalize input
  //                           final inputName = nameController.text.trim();
  //                           final normalizedInput = inputName.toLowerCase();

  //                           // 1. Check reserved name
  //                           if (normalizedInput == "event estimate") {
  //                             CustomAlertDialog.showAlertDialog(
  //                               title: "Error",
  //                               subTitle:
  //                                   "The name 'Event Estimate' is reserved for estimates with all sessions.\n"
  //                                   "Please use a different name.",
  //                               onTap: () => Navigator.pop(context),
  //                               btnText: "OK",
  //                             );
  //                             return;
  //                           }

  //                           // 2. Check existing configurations
  //                           final existingNames = adminApprovedEventController
  //                                   .submittedConfiguredEstimateModel
  //                                   .value
  //                                   .configurations
  //                                   ?.map((c) =>
  //                                       c.estimateName?.trim().toLowerCase())
  //                                   .whereType<String>()
  //                                   .toList() ??
  //                               [];

  //                           if (existingNames.contains(normalizedInput)) {
  //                             CustomAlertDialog.showAlertDialog(
  //                               title: "Error",
  //                               subTitle:
  //                                   "The name 'Event Estimate' is reserved for estimates with all sessions.\n"
  //                                   "Please use a different name.",
  //                               onTap: () => Navigator.pop(context),
  //                               btnText: "OK",
  //                             );
  //                             return;
  //                           }
  //                         }

  //                         if (editConfig == null) {
  //                           adminApprovedEventController.createEstimate(
  //                             eventId: widget.eventData.sId ?? "",
  //                             estimateName: nameController.text,
  //                             sessionIds: selectedSessions,
  //                           );
  //                         } else {
  //                           adminApprovedEventController.updateConfiguration(
  //                             config: editConfig,
  //                             eventId: widget.eventData.sId ?? "",
  //                             newName: nameController.text,
  //                             newSessionIds: selectedSessions,
  //                             isFromEditConfig: true,
  //                           );
  //                         }
  //                         Navigator.pop(context);
  //                       },
  //                       color: pinkColor,
  //                       title: editConfig == null ? "Create" : "Save"),
  //                 ),
  //               ],
  //             )
  //           ],
  //         );
  //       },
  //     ),
  //   );
  // }

  // Add this helper method
  bool _shouldShowActions(Configuration config) {
    // final allSessionIds = estimateController.sessionsList
    //     .map((s) => s.sId)
    //     .whereType<String>()
    //     .toList();

    // final configSessionIds = config.sessionId ?? [];
    final configSessionMaster = config.estimateName ?? "";
    final containsSessionMaster =
        configSessionMaster.contains("Event Estimate");
    // Check if config contains all available sessions
    // final containsAllSessions =
    //     configSessionIds.length == allSessionIds.length &&
    //         configSessionIds.every((id) => allSessionIds.contains(id));

    return !containsSessionMaster;
  }

  // Add all the remaining methods (dialog methods, etc.)
  final sessionNameController = TextEditingController();
  final sessionStartDateController = TextEditingController();
  final sessionEndDateController = TextEditingController();
  final poNumberController = TextEditingController();
  final sessionPointOfContact = TextEditingController();
  final sessionContactPhoneController = TextEditingController();
  final sessionCheckInLocation = TextEditingController();
  final address1Controller = TextEditingController();
  final address2Controller = TextEditingController();
  final cityController = TextEditingController();
  final stateController = TextEditingController();
  final zipCodeController = TextEditingController();
  void _showAddSessionDialog(startDate, endDates) {
    sessionNameController.clear();
    sessionStartDateController.clear();
    sessionEndDateController.clear();
    poNumberController.clear();
    sessionPointOfContact.clear();
    sessionContactPhoneController.clear();
    sessionCheckInLocation.clear();
    address1Controller.clear();
    address2Controller.clear();
    cityController.clear();
    stateController.clear();
    zipCodeController.clear();
    approvedEventAndPositionsController.isSameAddressAsEvent.value = true;
    showDialog(
      context: Get.context!,
      builder: (_) => StatefulBuilder(builder: (context, setState) {
        void focusListener() {
          if (context.mounted) {
            setState(() {});
          }
        }

        sessionNameFocusNode.addListener(focusListener);

        return Dialog(
          // contentPadding: EdgeInsets.zero,
          insetPadding: EdgeInsets.zero,
          backgroundColor: Colors.black,
          child: Container(
            width: double.infinity,
            // height: 68.h,
            margin: const EdgeInsets.all(15),
            decoration: BoxDecoration(
                color: blackColor,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: pinkColor, width: 1)),
            padding: const EdgeInsets.all(15),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 0.5.h,
                  ),
                  const CustomText(
                    text: "Sessions",
                    fontWeight: FontWeight.w400,
                    textAlign: TextAlign.center,
                    textColor: whiteColor,
                    textSize: 14,
                  ),
                  SizedBox(
                    height: 1.5.h,
                  ),
                  CustomTextField(
                    controller: sessionNameController,
                    heading: "Session name",
                    hintText: "Type here...",
                    textInputType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            _selectDateSession(
                                context, true, startDate, endDates);
                          },
                          child: CustomTextField(
                            heading: "Session Start  ",
                            controller: sessionStartDateController,
                            hintText: "Type here...",
                            suffixIcon: 'assets/images/ic_calender.png',
                            textInputType: TextInputType.text,
                            textInputAction: TextInputAction.next,
                            enabled: false,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 1.5.h,
                      ),
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            _selectDateSession(
                                context, false, startDate, endDates);
                          },
                          child: CustomTextField(
                            heading: "Session End ",
                            controller: sessionEndDateController,
                            hintText: "Type here...",
                            suffixIcon: 'assets/images/ic_calender.png',
                            textInputType: TextInputType.text,
                            textInputAction: TextInputAction.next,
                            enabled: false,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  CustomTextField(
                    controller: poNumberController,
                    heading: "PO Number",
                    hintText: "Type here...",
                    textInputType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                    maxLength: 10,
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  CustomTextField(
                    focusNode: sessionNameFocusNode,
                    controller: sessionPointOfContact,
                    heading: "Session Point Of Contact",
                    hintText: "Type here...",
                    textInputType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                    maxLines: 1,
                  ),
                  if (sessionNameFocusNode.hasFocus)
                    Container(
                      // height: 20.h,
                      decoration: BoxDecoration(
                        color: blackColor,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: pinkColor),
                      ),
                      child: ListView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          itemCount: buildYourEventController
                              .sessionPointOfContactList.length,
                          itemBuilder: (context, index) {
                            final name = buildYourEventController
                                .sessionPointOfContactList[index]['name'];
                            return GestureDetector(
                              onTap: () {
                                sessionPointOfContact.text = name;
                                sessionContactPhoneController.text =
                                    buildYourEventController
                                            .sessionPointOfContactList[index]
                                        ['phone'];
                                sessionNameFocusNode.unfocus();
                              },
                              child: ListTile(
                                title: CustomText(
                                  text: name,
                                  textSize: 11,
                                  textColor: whiteColor,
                                ),
                              ),
                            );
                          }),
                    ),
                  SizedBox(
                    height: 1.h,
                  ),
                  CustomTextField(
                    controller: sessionContactPhoneController,
                    heading: "Contact Phone",
                    hintText: "Optional",
                    textInputType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    maxLength: 12,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      PhoneNumberFormatter(),
                    ],
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  CustomTextField(
                    controller: sessionCheckInLocation,
                    heading: "Meeting Location",
                    hintText: "Type here...",
                    textInputType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  Obx(
                    () => (!approvedEventAndPositionsController
                            .isSameAddressAsEvent.value)
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                height: 1.h,
                              ),
                              Text(
                                "Address Line 1",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w300,
                                  fontSize: 12.sp,
                                ),
                              ),
                              SizedBox(height: .5.h),
                              GooglePlaceAutoCompleteTextField(
                                boxDecoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(color: whiteColor),
                                ),
                                isCrossBtnShown: false,
                                textEditingController: address1Controller,
                                googleAPIKey: ApiUrls.googleBaseUrl,
                                inputDecoration: InputDecoration(
                                  border: InputBorder.none,
                                  hintText: "Type here...",
                                  hintStyle: TextStyle(
                                    color: Colors.grey,
                                    fontSize: isTab() ? 8.sp : 12.sp,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                containerHorizontalPadding: 15,
                                textStyle: TextStyle(
                                  color: Colors.white,
                                  fontSize: isTab() ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w400,
                                ),

                                debounceTime: 800,
                                // default 600 ms,
                                isLatLngRequired: true,
                                getPlaceDetailWithLatLng:
                                    (Prediction prediction) async {
                                  log("placeDetails$prediction");
                                  approvedEventAndPositionsController
                                      .lat.value = prediction.lat ?? "";
                                  approvedEventAndPositionsController
                                      .long.value = prediction.lng ?? "";
                                  List<Placemark> p =
                                      await placemarkFromCoordinates(
                                          double.parse(
                                              approvedEventAndPositionsController
                                                  .lat.value),
                                          double.parse(
                                              approvedEventAndPositionsController
                                                  .long.value));

                                  if (p.isNotEmpty) {
                                    Placemark place = p[0];
                                    approvedEventAndPositionsController
                                        .place.value = place;
                                    cityController.text = place.locality ??
                                        place.administrativeArea ??
                                        "";
                                    if (place.country == 'Saudi Arabia') {
                                      cityController.text = 'Riyadh';
                                    }
                                    // stateController.text =
                                    //     place.administrativeArea ?? "";
                                    String? shortState =
                                        await getStateShortName(
                                            prediction.placeId!);

                                    stateController.text = shortState ??
                                        place.administrativeArea ??
                                        "";
                                    zipCodeController.text =
                                        place.postalCode ?? "";
                                  }
                                },
                                // itemClick: (Prediction prediction) async {
                                //   address1Controller.text =
                                //       prediction.description ?? "";
                                //   address1Controller.selection =
                                //       TextSelection.fromPosition(TextPosition(
                                //           offset: (prediction.description ?? "")
                                //               .length));
                                // },
                                itemClick: (Prediction prediction) async {
                                  // List<Placemark> p =
                                  //     await placemarkFromCoordinates(
                                  //         double.parse(widget
                                  //             .approvedEventAndPositionsController!
                                  //             .lat
                                  //             .value),
                                  //         double.parse(widget
                                  //             .approvedEventAndPositionsController!
                                  //             .long
                                  //             .value));
                                  Placemark place =
                                      approvedEventAndPositionsController
                                          .place.value;
                                  final fullAddress =
                                      prediction.description ?? "";
                                  final parts = fullAddress.split(',');

                                  // Set Address Line 1 to the first part of the address.
                                  address1Controller.text =
                                      parts.isNotEmpty ? parts[0].trim() : "";

                                  // If there are additional parts, combine them for Address Line 2.
                                  if (parts.length > 1) {
                                    List<String> addressParts = parts
                                        .sublist(1)
                                        .map((p) => p.trim())
                                        .toList();

                                    // List of known state, county, and city names to exclude (You may need to expand this list)
                                    List<String> excludeKeywords = [
                                      "County",
                                      "City",
                                      "State",
                                      "Province",
                                      "${place.country}"
                                    ];

                                    // Filter out unwanted address components
                                    addressParts.removeWhere((part) =>
                                        excludeKeywords.any((keyword) =>
                                            part.contains(keyword)));

                                    address2Controller.text =
                                        addressParts.join(', ').trim();
                                  } else {
                                    address2Controller.text = "";
                                  }

                                  // Optionally, update the selection of the text in Address Line 1.
                                  address1Controller.selection =
                                      TextSelection.fromPosition(
                                    TextPosition(
                                        offset: address1Controller.text.length),
                                  );
                                },
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              CustomTextField(
                                controller: address2Controller,
                                heading: "Address Line 2",
                                hintText: "Type here...",
                                textInputType: TextInputType.text,
                                textInputAction: TextInputAction.next,
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              CustomTextField(
                                controller: cityController,
                                heading: "City",
                                hintText: "Type here...",
                                textInputType: TextInputType.text,
                                textInputAction: TextInputAction.next,
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              Row(
                                children: [
                                  Expanded(
                                    child: CustomTextField(
                                      heading: "State ",
                                      controller: stateController,
                                      hintText: "Type here...",
                                      textInputType: TextInputType.text,
                                      textInputAction: TextInputAction.next,
                                    ),
                                  ),
                                  SizedBox(
                                    width: 1.5.h,
                                  ),
                                  Expanded(
                                    child: CustomTextField(
                                      heading: "Zip Code",
                                      controller: zipCodeController,
                                      hintText: "Type here...",
                                      textInputType: TextInputType.text,
                                      textInputAction: TextInputAction.done,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          )
                        : const SizedBox.shrink(),
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  Row(
                    children: [
                      Obx(
                        () => Checkbox(
                          visualDensity: VisualDensity.compact,
                          semanticLabel: "Same as event address",
                          checkColor: blackColor,
                          side: const BorderSide(color: whiteColor),
                          value: approvedEventAndPositionsController
                              .isSameAddressAsEvent.value,
                          onChanged: (value) {
                            setState(() {
                              approvedEventAndPositionsController
                                  .isSameAddressAsEvent.value = value ?? true;
                              NewRequestDetailModel model =
                                  approvedEventAndPositionsController
                                      .newRequestDetailModel.value;
                              if (approvedEventAndPositionsController
                                  .isSameAddressAsEvent.value) {
                                sessionCheckInLocation.text =
                                    model.eventData?.eventVenue ?? "";
                              } else {
                                sessionCheckInLocation.text = "";
                              }
                            });
                          },
                          activeColor: whiteColor,
                        ),
                      ),
                      SizedBox(
                        width: 0.01.w,
                      ),
                      const Expanded(
                        child: CustomText(
                          text: "Use same address as added in event details",
                          textColor: whiteColor,
                          textSize: 11,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 2.h,
                  ),
                  Row(
                    children: [
                      Expanded(
                          child: CustomButton(
                              onTap: () {
                                hitCreateSessionApi();
                              },
                              color: pinkColor,
                              title: "Add Session")),
                      SizedBox(
                        width: 4.w,
                      ),
                      Expanded(
                          child: CustomStrokeBtn(
                              onTap: () {
                                Get.back();
                              },
                              title: "Cancel"))
                    ],
                  )
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  hitCreateSessionApi() async {
    if (sessionNameController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter session name");
      return;
    }
    if (sessionStartDateController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select start date");
      return;
    }
    if (sessionEndDateController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select end date");
      return;
    }
    if (sessionPointOfContact.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(
          content: "Please enter session point of contact");
      return;
    }
    if (sessionContactPhoneController.text.trim().isNotEmpty) {
      if (sessionContactPhoneController.text.replaceAll("-", "").trim().length <
          10) {
        CustomWidgets.errorSnackBar(
            content: "Please enter valid contact phone");
        return false;
      }
    }
    if (sessionCheckInLocation.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter meeting location");
      return;
    }
    if (approvedEventAndPositionsController.isSameAddressAsEvent.value ==
        false) {
      if (address1Controller.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter venue address 1");
        return;
      }
      if (cityController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter venue city");
        return;
      }
      if (stateController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter venue state");
        return;
      }
      if (zipCodeController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter venue zip code");
        return;
      }
    }

    String startDate = DateFormat('yyyy-MM-dd').format(
        DateFormat('E MM/dd/yyyy')
            .parse(sessionStartDateController.text.trim()));
    String endDate = DateFormat('yyyy-MM-dd').format(
        DateFormat('E MM/dd/yyyy').parse(sessionEndDateController.text.trim()));
    NewRequestDetailModel model =
        approvedEventAndPositionsController.newRequestDetailModel.value;
    if (approvedEventAndPositionsController.isSameAddressAsEvent.value) {
      sessionCheckInLocation.text = model.eventData?.eventVenue ?? "";
    }

    var map = {
      "sessionName": sessionNameController.text.trim(),
      "sessionStart": startDate,
      "sessionEnd": endDate,
      "sessionContactPoint": sessionPointOfContact.text.trim(),
      "mobile": sessionContactPhoneController.text.trim().replaceAll("-", ""),
      "meetingLocation": sessionCheckInLocation.text.trim(),
      "eventId": widget.eventId,
      "sameLocAsEvent":
          approvedEventAndPositionsController.isSameAddressAsEvent.value,
      "venue": approvedEventAndPositionsController.isSameAddressAsEvent.value
          ? model.eventData?.eventVenue ?? model.eventData?.venue ?? ""
          : sessionCheckInLocation.text,
      "venueAddressLine1":
          approvedEventAndPositionsController.isSameAddressAsEvent.value
              ? model.eventData?.venueAddressLine1
              : address1Controller.text ?? "",
      "venueAddressLine2":
          approvedEventAndPositionsController.isSameAddressAsEvent.value
              ? model.eventData?.venueAddressLine2
              : address2Controller.text ?? "",
      "venueCity":
          approvedEventAndPositionsController.isSameAddressAsEvent.value
              ? model.eventData?.venueCity
              : cityController.text ?? "",
      "venueState":
          approvedEventAndPositionsController.isSameAddressAsEvent.value
              ? model.eventData?.venueState
              : stateController.text ?? "",
      "venueZipCode":
          approvedEventAndPositionsController.isSameAddressAsEvent.value
              ? model.eventData?.venueZipCode
              : zipCodeController.text ?? ""
    };
    if (poNumberController.text.trim().isNotEmpty) {
      map["poNumber"] = poNumberController.text.trim();
    }

    CustomWidgets.showLoader();
    await DioClient().post(ApiUrls.addSession, map).then((value) async {
      Get.back();
      if (value != null) {
        var response = SingleResponse<SessionInfoModel>.fromJson(
          value.data,
          (json) => SessionInfoModel.fromJson(json),
        );
        if (response.success ?? false) {
          UserModel userModel = Get.find<Storage>().restoreUserData();
          await DioClient().put("${ApiUrls.addLog}/${widget.eventId}", {
            "actionById": userModel.id,
            "sessionId": response.data?.sId,
            "description": "${response.data?.sessionName} session is added",
          });
          sessionNameController.text = "";
          startDate = "";
          endDate = "";
          sessionPointOfContact.text = "";
          sessionContactPhoneController.text = "";
          sessionCheckInLocation.text = "";
          Get.back();
          approvedEventAndPositionsController.eventId.value = widget.eventId!;
          approvedEventAndPositionsController
              .hitGetActionRequiredDetailApi(widget.eventId ?? "",
                  isEventsTab: true)
              .then((value) async {
            await hitEditConfiguredEstimateApi(
                eventId: widget.eventData.sId ?? "",
                configId: adminApprovedEventController
                        .submittedConfiguredEstimateModel
                        .value
                        .configurations
                        ?.first
                        .id ??
                    "",
                estimateName: adminApprovedEventController
                        .submittedConfiguredEstimateModel
                        .value
                        .configurations
                        ?.first
                        .estimateName ??
                    "");
            await adminApprovedEventController
                .hitGetSubmittedConfiguredEstimateApi(widget.eventData.sId);
          });
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitEditConfiguredEstimateApi(
      {required String eventId,
      required String configId,
      required String estimateName}) async {
    List<String> sessionIds = [];
    widget.sessionData?.forEach((value) {
      sessionIds.add(value.sId ?? "");
    });
    var map = {
      "estimateName": estimateName,
      "sessionIds": sessionIds,
    };

    await DioClient()
        .put(
            "${ApiUrls.editConfiguredEstimate}?eventId=$eventId&configurationId=$configId",
            map)
        .then((value) async {
      if (value != null) {
        var response = SingleResponse<BaseResponse>.fromJson(
          value.data,
          (json) => BaseResponse.fromJson(json),
        );
        if (response.success ?? false) {
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  void showPasswordDialog(model, int index) {
    final passwordController = TextEditingController();
    var isPasswordOn = false.obs;
    var isLoading = false.obs;

    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: SingleChildScrollView(
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1),
            ),
            padding: const EdgeInsets.all(15),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CustomText(
                  text: "Please enter the password to confirm",
                  textColor: whiteColor,
                  textAlign: TextAlign.center,
                  textSize: 12,
                ),
                SizedBox(height: 2.5.h),
                Obx(() {
                  return CustomTextField(
                    controller: passwordController,
                    heading: "Password",
                    hintText: "Enter password here",
                    password: !isPasswordOn.value,
                    maxLines: 1,
                    textInputAction: TextInputAction.done,
                    surfixIconColor: whiteColor,
                    onTapSurfix: () {
                      isPasswordOn.value = !isPasswordOn.value;
                    },
                    suffixIcon: isPasswordOn.value
                        ? "assets/images/ic_password_off.png"
                        : "assets/images/ic_password_on.png",
                    prefixIcon: "assets/images/ic_password.png",
                  );
                }),
                SizedBox(height: 2.5.h),
                CustomButton(
                  onTap: () async {
                    Get.back();
                    isLoading.value = true;
                    if (isLoading.value) {
                      CustomWidgets.showLoader();
                    }
                    await DioClient().patch(
                      "${ApiUrls.deleteSession}/${model.sId ?? ""}",
                      {"confirmationPassword": passwordController.text},
                    ).then((value) async {
                      isLoading.value = false;
                      // Get.back();
                      CustomWidgets.hideLoader();

                      if (value != null && value.statusCode == 200) {
                        // Add Delete Log
                        UserModel userModel =
                            Get.find<Storage>().restoreUserData();
                        await DioClient().put(
                            "${ApiUrls.addLog}/${approvedEventAndPositionsController.eventId.value}",
                            {
                              "actionById": userModel.id,
                              "sessionId": model.sId,
                              "description":
                                  "${model.sessionName} session is deleted",
                            });

                        // Remove the session from the list and update the UI
                        setState(() {
                          widget.sessionData?.removeAt(index);
                        });

                        // Optionally, refetch session data if needed
                        approvedEventAndPositionsController
                            .hitGetActionRequiredDetailApi(widget.eventId ?? "",
                                isEventsTab: true);
                      }
                    });
                  },
                  color: pinkColor,
                  title: "Submit",
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  TextEditingController sessionNameEditController = TextEditingController();

  TextEditingController sessionStartDateEditController =
      TextEditingController();

  TextEditingController sessionEndDateEditController = TextEditingController();

  TextEditingController sessionPointOfContactEditController =
      TextEditingController();

  TextEditingController sessionContactPhoneEditController =
      TextEditingController();

  TextEditingController sessionCheckInLocationEditController =
      TextEditingController();
  final address1EditController = TextEditingController();
  final address2EditController = TextEditingController();
  final cityEditController = TextEditingController();
  final stateEditController = TextEditingController();
  final zipCodeEditController = TextEditingController();

  void _showEditDialog(dynamic model, startDate, endDates) {
    sessionNameEditController.text = model.sessionName ?? "";
    sessionStartDateEditController.text =
        CustomWidgets.formattedStringDateYy(model.sessionStart ?? "");
    sessionEndDateEditController.text =
        CustomWidgets.formattedStringDateYy(model.sessionEnd ?? "");
    sessionPointOfContactEditController.text = model.sessionContactPoint ?? "";

    sessionContactPhoneEditController.text = model.mobile ?? "";
    sessionCheckInLocationEditController.text = model.meetingLocation ?? "";
    address1EditController.text = model.venueAddressLine1 ?? "";
    address2EditController.text = model.venueAddressLine2 ?? "";
    cityEditController.text = model.venueCity ?? "";
    stateEditController.text = model.venueState ?? "";
    zipCodeEditController.text = model.venueZipCode ?? "";
    poNumberController.text = model.poNumber ?? "";
    approvedEventAndPositionsController.isSameAddressAsEvent.value =
        model.sameLocAsEvent ?? false;
    showDialog(
      context: Get.context!,
      builder: (_) => StatefulBuilder(builder: (context, setState) {
        void focusListener() {
          if (context.mounted) {
            setState(() {});
          }
        }

        sessionNameFocusNode.addListener(focusListener);

        return Dialog(
          // contentPadding: EdgeInsets.zero,
          insetPadding: EdgeInsets.zero,
          backgroundColor: Colors.black,
          child: Container(
            width: double.infinity,
            // height: 66.h,
            margin: const EdgeInsets.all(15),
            decoration: BoxDecoration(
                color: blackColor,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: pinkColor, width: 1)),
            padding: const EdgeInsets.all(15),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: CustomText(
                      text: "Edit Session",
                      textColor: whiteColor,
                      textSize: 15,
                    ),
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  CustomTextField(
                    controller: sessionNameEditController,
                    hintText: "Type here",
                    heading: "Session name",
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  Row(
                    children: [
                      Expanded(
                          child: InkWell(
                        onTap: () {
                          _selectDateEditSession(
                              context, true, startDate, endDates);
                        },
                        child: CustomTextField(
                            enabled: false,
                            controller: sessionStartDateEditController,
                            heading: "Session Start",
                            hintText: "Select Date",
                            suffixIcon: "assets/images/ic_calender.png"),
                      )),
                      SizedBox(
                        width: 3.w,
                      ),
                      Expanded(
                          child: InkWell(
                        onTap: () {
                          _selectDateEditSession(
                              context, false, startDate, endDates);
                        },
                        child: CustomTextField(
                            enabled: false,
                            controller: sessionEndDateEditController,
                            heading: "Session End",
                            hintText: "Select Date",
                            suffixIcon: "assets/images/ic_calender.png"),
                      )),
                    ],
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  CustomTextField(
                    controller: poNumberController,
                    heading: "PO Number",
                    hintText: "Type here...",
                    textInputType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                    maxLength: 10,
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  CustomTextField(
                    focusNode: sessionNameFocusNode,
                    controller: sessionPointOfContactEditController,
                    heading: "Session Point Of Contact",
                    hintText: "Type here",
                    textInputAction: TextInputAction.next,
                  ),
                  if (sessionNameFocusNode.hasFocus)
                    Container(
                      // height: 20.h,
                      decoration: BoxDecoration(
                        color: blackColor,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: pinkColor),
                      ),
                      child: ListView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          itemCount: buildYourEventController
                              .sessionPointOfContactList.length,
                          itemBuilder: (context, index) {
                            final name = buildYourEventController
                                .sessionPointOfContactList[index]['name'];
                            return GestureDetector(
                              onTap: () {
                                sessionPointOfContactEditController.text = name;
                                sessionContactPhoneEditController.text =
                                    buildYourEventController
                                            .sessionPointOfContactList[index]
                                        ['phone'];
                                sessionNameFocusNode.unfocus();
                              },
                              child: ListTile(
                                title: CustomText(
                                  text: name,
                                  textSize: 11,
                                  textColor: whiteColor,
                                ),
                              ),
                            );
                          }),
                    ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  CustomTextField(
                    controller: sessionContactPhoneEditController,
                    heading: "Contact Phone",
                    hintText: "Type here",
                    textInputAction: TextInputAction.next,
                    maxLength: 12,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      PhoneNumberFormatter(),
                    ],
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  CustomTextField(
                    controller: sessionCheckInLocationEditController,
                    heading: "Meeting Location",
                    hintText: "Type here",
                    textInputAction: TextInputAction.next,
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  Obx(
                    () => (!approvedEventAndPositionsController
                            .isSameAddressAsEvent.value)
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Address Line 1",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w300,
                                  fontSize: 12.sp,
                                ),
                              ),
                              SizedBox(height: .5.h),
                              GooglePlaceAutoCompleteTextField(
                                boxDecoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(color: whiteColor),
                                ),
                                isCrossBtnShown: false,
                                textEditingController: address1EditController,
                                googleAPIKey: ApiUrls.googleBaseUrl,
                                inputDecoration: InputDecoration(
                                  border: InputBorder.none,
                                  hintText: "Type here...",
                                  hintStyle: TextStyle(
                                    color: Colors.grey,
                                    fontSize: isTab() ? 8.sp : 12.sp,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                containerHorizontalPadding: 15,
                                textStyle: TextStyle(
                                  color: Colors.white,
                                  fontSize: isTab() ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w400,
                                ),

                                debounceTime: 800,
                                // default 600 ms,
                                isLatLngRequired: true,
                                getPlaceDetailWithLatLng:
                                    (Prediction prediction) async {
                                  log("placeDetails$prediction");
                                  approvedEventAndPositionsController
                                      .lat.value = prediction.lat ?? "";
                                  approvedEventAndPositionsController
                                      .long.value = prediction.lng ?? "";
                                  List<Placemark> p =
                                      await placemarkFromCoordinates(
                                          double.parse(
                                              approvedEventAndPositionsController
                                                  .lat.value),
                                          double.parse(
                                              approvedEventAndPositionsController
                                                  .long.value));

                                  if (p.isNotEmpty) {
                                    Placemark place = p[0];
                                    cityEditController.text = place.locality ??
                                        place.administrativeArea ??
                                        "";
                                    if (place.country == 'Saudi Arabia') {
                                      cityEditController.text = 'Riyadh';
                                    }
                                    // stateEditController.text =
                                    //     place.administrativeArea ?? "";
                                    String? shortState =
                                        await getStateShortName(
                                            prediction.placeId!);

                                    stateEditController.text = shortState ??
                                        place.administrativeArea ??
                                        "";
                                    zipCodeEditController.text =
                                        place.postalCode ?? "";
                                  }
                                },
                                // itemClick: (Prediction prediction) async {
                                //   address1EditController.text =
                                //       prediction.description ?? "";
                                //   address1EditController.selection =
                                //       TextSelection.fromPosition(TextPosition(
                                //           offset: (prediction.description ?? "")
                                //               .length));
                                // },
                                itemClick: (Prediction prediction) async {
                                  List<Placemark> p =
                                      await placemarkFromCoordinates(
                                          double.parse(
                                              approvedEventAndPositionsController
                                                  .lat.value),
                                          double.parse(
                                              approvedEventAndPositionsController
                                                  .long.value));
                                  Placemark place = p[0];
                                  final fullAddress =
                                      prediction.description ?? "";
                                  final parts = fullAddress.split(',');

                                  // Set Address Line 1 to the first part of the address.
                                  address1EditController.text =
                                      parts.isNotEmpty ? parts[0].trim() : "";

                                  // If there are additional parts, combine them for Address Line 2.
                                  if (parts.length > 1) {
                                    List<String> addressParts = parts
                                        .sublist(1)
                                        .map((p) => p.trim())
                                        .toList();

                                    // List of known state, county, and city names to exclude (You may need to expand this list)
                                    List<String> excludeKeywords = [
                                      "County",
                                      "City",
                                      "State",
                                      "Province",
                                      "${place.country}"
                                    ];

                                    // Filter out unwanted address components
                                    addressParts.removeWhere((part) =>
                                        excludeKeywords.any((keyword) =>
                                            part.contains(keyword)));

                                    address2EditController.text =
                                        addressParts.join(', ').trim();
                                  } else {
                                    address2EditController.text = "";
                                  }

                                  // Optionally, update the selection of the text in Address Line 1.
                                  address1EditController.selection =
                                      TextSelection.fromPosition(
                                    TextPosition(
                                        offset:
                                            address1EditController.text.length),
                                  );
                                },
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              CustomTextField(
                                controller: address2EditController,
                                heading: "Address Line 2",
                                hintText: "Type here...",
                                textInputType: TextInputType.text,
                                textInputAction: TextInputAction.next,
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              CustomTextField(
                                controller: cityEditController,
                                heading: "City",
                                hintText: "Type here...",
                                textInputType: TextInputType.text,
                                textInputAction: TextInputAction.next,
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              CustomTextField(
                                heading: "State ",
                                controller: stateEditController,
                                hintText: "Type here...",
                                textInputType: TextInputType.text,
                                textInputAction: TextInputAction.next,
                              ),
                              SizedBox(
                                width: 1.5.h,
                              ),
                              CustomTextField(
                                heading: "Zip Code",
                                controller: zipCodeEditController,
                                hintText: "Type here...",
                                textInputType: TextInputType.text,
                                textInputAction: TextInputAction.done,
                              ),
                            ],
                          )
                        : const SizedBox.shrink(),
                  ),
                  SizedBox(
                    width: 1.5.h,
                  ),
                  Row(
                    children: [
                      Obx(
                        () => Checkbox(
                          visualDensity: VisualDensity.compact,
                          semanticLabel: "Same as event address",
                          checkColor: blackColor,
                          side: const BorderSide(color: whiteColor),
                          value: approvedEventAndPositionsController
                              .isSameAddressAsEvent.value,
                          onChanged: (value) {
                            setState(() {
                              approvedEventAndPositionsController
                                  .isSameAddressAsEvent.value = value ?? true;
                            });
                          },
                          activeColor: whiteColor,
                        ),
                      ),
                      SizedBox(
                        width: 0.01.w,
                      ),
                      const Expanded(
                        child: CustomText(
                          text: "Use same address as added in event details",
                          textColor: whiteColor,
                          textSize: 11,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 2.h,
                  ),
                  SizedBox(
                    height: 5.h,
                    child: Row(
                      children: [
                        Expanded(
                          child: CustomButton(
                            onTap: () {
                              hitUpdateSessionApi(model);
                            },
                            color: pinkColor,
                            title: 'Edit',
                          ),
                        ),
                        SizedBox(
                          width: 2.w,
                        ),
                        Expanded(
                            child: CustomStrokeBtn(
                          onTap: () {
                            Get.back();
                          },
                          title: 'Cancel',
                        ))
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  hitUpdateSessionApi(dynamic model) async {
    if (sessionNameEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter session name");
      return;
    }
    if (sessionStartDateEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select start date");
      return;
    }
    if (sessionEndDateEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select end date");
      return;
    }
    if (sessionPointOfContactEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(
          content: "Please enter session point of contact");
      return;
    }
    if (sessionContactPhoneEditController.text.trim().isNotEmpty) {
      if (sessionContactPhoneEditController.text
              .replaceAll("-", "")
              .trim()
              .length <
          10) {
        CustomWidgets.errorSnackBar(
            content: "Please enter valid contact phone");
        return false;
      }
    }
    if (sessionCheckInLocationEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter meeting location");

      return;
    }
    if (approvedEventAndPositionsController.isSameAddressAsEvent.value ==
        false) {
      if (address1EditController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter venue address 1");
        return;
      }
      if (cityEditController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter venue city");
        return;
      }
      if (stateEditController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter venue state");
        return;
      }
      if (zipCodeEditController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter venue zip code");
        return;
      }
    }

    String startDate = DateFormat('yyyy-MM-dd').format(
        DateFormat('E MM/dd/yyyy')
            .parse(sessionStartDateEditController.text.trim()));
    String endDate = DateFormat('yyyy-MM-dd').format(DateFormat('E MM/dd/yyyy')
        .parse(sessionEndDateEditController.text.trim()));
    var modeldata = approvedEventAndPositionsController
        .newRequestDetailModel.value.eventData;
    var map = {
      "sessionName": sessionNameEditController.text.trim(),
      "sessionStart": startDate.replaceAll("/", "-"),
      "sessionEnd": endDate.replaceAll("/", "-"),
      "sessionContactPoint": sessionPointOfContactEditController.text.trim(),
      "mobile":
          sessionContactPhoneEditController.text.trim().replaceAll("-", ""),
      "meetingLocation": sessionCheckInLocationEditController.text.trim(),
      "venue": approvedEventAndPositionsController
              .newRequestDetailModel.value.eventData?.eventVenue ??
          "",
      "venueAddressLine1":
          approvedEventAndPositionsController.isSameAddressAsEvent.value
              ? modeldata?.venueAddressLine1
              : address1EditController.text.trim(),
      "venueAddressLine2":
          approvedEventAndPositionsController.isSameAddressAsEvent.value
              ? modeldata?.venueAddressLine2
              : address2EditController.text.trim(),
      "venueCity":
          approvedEventAndPositionsController.isSameAddressAsEvent.value
              ? modeldata?.venueCity
              : cityEditController.text.trim(),
      "venueState":
          approvedEventAndPositionsController.isSameAddressAsEvent.value
              ? modeldata?.venueState
              : stateEditController.text.trim(),
      "venueZipCode":
          approvedEventAndPositionsController.isSameAddressAsEvent.value
              ? modeldata?.venueZipCode
              : zipCodeEditController.text.trim(),
    };
    if (poNumberController.text.trim().isNotEmpty) {
      map["poNumber"] = poNumberController.text.trim();
    }

    CustomWidgets.showLoader();
    await DioClient()
        .put("${ApiUrls.updateSessionData}/${model.sId ?? ""}", map)
        .then((value) async {
      Get.back();
      if (value != null) {
        var response = SingleResponse<SessionInfoModel>.fromJson(
          value.data,
          (json) => SessionInfoModel.fromJson(json),
        );
        if (response.success ?? false) {
          UserModel userModel = Get.find<Storage>().restoreUserData();
          Map previousValues = {};
          Map updatedValues = {};
          if (model.sessionName != sessionNameEditController.text.trim()) {
            previousValues["sessionName"] = model.sessionName;
            updatedValues["sessionName"] =
                sessionNameEditController.text.trim();
          }
          if (model.sessionStart != startDate) {
            previousValues["sessionStart"] = model.sessionStart;
            updatedValues["sessionStart"] = startDate;
          }
          if (model.sessionEnd != endDate) {
            previousValues["sessionEnd"] = model.sessionEnd;
            updatedValues["sessionEnd"] = endDate;
          }
          if (model.sessionContactPoint !=
              sessionPointOfContactEditController.text.trim()) {
            previousValues["sessionContactPoint"] = model.sessionContactPoint;
            updatedValues["sessionContactPoint"] =
                sessionPointOfContactEditController.text.trim();
          }
          if (model.mobile != sessionContactPhoneEditController.text.trim()) {
            previousValues["mobile"] = model.mobile;
            updatedValues["mobile"] =
                sessionContactPhoneEditController.text.trim();
          }
          if (model.meetingLocation !=
              sessionCheckInLocationEditController.text.trim()) {
            previousValues["meetingLocation"] = model.meetingLocation;
            updatedValues["meetingLocation"] =
                sessionCheckInLocationEditController.text.trim();
          }
          log("previousValues: $previousValues");
          log("updatedValues: $updatedValues");
          if (previousValues.isNotEmpty && updatedValues.isNotEmpty) {
            await DioClient()
                .put("${ApiUrls.addLog}/${response.data?.eventId ?? ""}", {
              "actionById": userModel.id,
              "description": "${response.data?.sessionName} session is edited",
              "previousValues": previousValues,
              "updatedValues": updatedValues,
            });
          }
          Get.back();
          approvedEventAndPositionsController.hitGetActionRequiredDetailApi(
              widget.eventId ?? "",
              isEventsTab: true);
          // approvedEventAndPositionsController?.newRequestDetailModel.refresh();
          // approvedEventAndPositionsController?.hitGetAdminSessionsApi();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  DateTime selectedDateEditSession = DateTime.now();
  Future<void> _selectDateEditSession(
      BuildContext context, bool fromDate, startDate, endDates) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: parseDateTime(startDate.toString()),
        firstDate: parseDateTime(widget.eventData.eventStart.toString()),
        lastDate: parseDateTime(widget.eventData.eventEnd.toString()));
    if (picked != null && picked != selectedDateEditSession) {
      setState(() {
        selectedDateEditSession = picked;
        if (fromDate) {
          sessionStartDateEditController.text =
              CustomWidgets.formattedStringDateYy(
                  selectedDateEditSession.toIso8601String());
        } else {
          sessionEndDateEditController.text =
              CustomWidgets.formattedStringDateYy(
                  selectedDateEditSession.toIso8601String());
        }
      });
    }
  }

  DateTime selectedDateSession = DateTime.now();
  DateTime selectedDateSessionEnd = DateTime.now();
  Future<void> _selectDateSession(
      BuildContext context, bool fromDate, startDate, endDates) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: parseDateTime(startDate.toString()),
        firstDate: parseDateTime(startDate.toString()),
        lastDate: parseDateTime(endDates.toString()));
    if (picked != null) {
      setState(() {
        if (fromDate) {
          selectedDateSession = picked;
          sessionStartDateController.text = CustomWidgets.formattedStringDateYy(
              selectedDateSession.toIso8601String());
        } else {
          selectedDateSessionEnd = picked;
          sessionEndDateController.text = CustomWidgets.formattedStringDateYy(
              selectedDateSessionEnd.toIso8601String());
        }
      });
    }
  }

  bool _hasNonGlobalTerms() {
    final adminController = approvedEventAndPositionsController;
    if (adminController == null) return false;

    // Check all sessions in current configuration
    final currentConfig = adminApprovedEventController.currentConfig;
    if (currentConfig == null) return false;

    for (String? sessionId in currentConfig.sessionId ?? []) {
      if (sessionId == null) continue;

      final positions = adminController.sessionPositions[sessionId] ?? [];
      for (var position in positions) {
        // Get terms string to check if it's global

        String termsString = GetTermsShortString().getShortTermsString(position,
            eventTerms: widget.eventData.terms ?? Terms(),
            eventTimeZone: widget.eventData.eventTimeZone ?? "UTC");

        if (termsString != "Global") {
          return true;
        }
      }
    }
    return false;
  }

// Add this method to show the non-global alert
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
                          // Apply to all positions including non-global
                          _applyToAllPositions(onUpdate);
                        } else {
                          // Apply only to global positions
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

// Add helper method to apply changes to all positions
  void _applyToAllPositions(Function() updateFunction) {
    // This will apply the changes to all positions
    // The existing update functions will handle all positions
    updateFunction();
  }

  parseDateTime(String? dateTimeString) {
    if (dateTimeString == null || dateTimeString.isEmpty) {
      return null; // Return null if the input is null or empty
    }

    try {
      return DateTime.parse(dateTimeString);
    } catch (e) {
      // Handle parsing errors, e.g., log the error or return null
      log('Error parsing date: $e');
      return null;
    }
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
}
