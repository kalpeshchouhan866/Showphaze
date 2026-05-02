import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/model/sow_detail_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/routes/constants_keys.dart';
import 'package:showphaze/services/api_service.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_sow_and_po_controller.dart';
import 'package:showphaze/ui/home/schedule/controller/schedule_controller.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:sizer/sizer.dart';
import '../../../network/model/admin_model/reimbursement_deduction_model.dart'
    hide ReimbursementModel, ContractorDetails;
import '../../../services/js_calculator_service.dart';
import '../../../widgets/colors.dart';
import '../../../widgets/common_toolbar.dart';
import '../../../widgets/custom_widgets.dart';

import '../../client_side/home/client_travel_day_screen.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_and_positions_controller.dart';
import 'package:showphaze/ui/admin/widget/po_history_dialog.dart';
// import 'package:share/share.dart';

class ScheduleSowScreen extends StatefulWidget {
  const ScheduleSowScreen({super.key});

  @override
  State<ScheduleSowScreen> createState() => _ScheduleSowScreenState();
}

class _ScheduleSowScreenState extends State<ScheduleSowScreen> {
  final ScrollController _sowScrollController = ScrollController();
  final ScrollController _poScrollController = ScrollController();
  final JsCalculatorService _jsService = JsCalculatorService.instance;
  bool _isLoading = false;
  ScheduleController scheduleController = Get.put(ScheduleController());
  AdminSowAndPoController adminSowAndPoController =
      Get.put(AdminSowAndPoController());
  final userModel = Get.find<Storage>().restoreUserData();
  String? eventTimeZone;
  @override
  void initState() {
    super.initState();
    if (scheduleController
            .sowDetailModel.value.positionData?.first.latestPODocId?.poStatus ==
        'sent') {
      Future.delayed(Duration(milliseconds: 4000), () {
        // if(scheduleController.sowDetailModel.value.positionData)
        adminSowAndPoController.updateSavedPOStatus(
            eventID: scheduleController.eventId.value,
            contractorId: userModel.id ?? "",
            isLoading: false);
      });
    }

    _initializeJs();
  }

  Future<void> _initializeJs() async {
    if (!_jsService.isJsLoaded) {
      await _jsService.initializeJavaScript();
    }
    setState(() {});
  }

  @override
  void dispose() {
    _sowScrollController.dispose();
    _poScrollController.dispose();
    super.dispose();
  }

  double getTravelDaysPay(dynamic model, num rate, double hours, double overT,
      double overF, double? breakHours) {
    final terms =
        adminSowAndPoController.sowDetailModel.value.eventDetails?.terms;
    final doubleRate = rate.toDouble();
    try {
      final travalAmountSow = _jsService.getTravelDaysPay(
        halfDayHours: (model.positionTerms?.termsForContractor ?? false)
            ? model.positionTerms?.halfDayHours
            : terms?.halfDayHours,
        fullDayHours: (model.positionTerms?.termsForContractor ?? false)
            ? model.positionTerms?.fullDayHours
            : terms?.fullDayHours,
        // overTimeHours: (model.positionTerms?.termsForContractor ?? false)
        //     ? model.positionTerms?.overTimeHours
        //     : terms?.overTimeHours,
        appliedRate: doubleRate,
        travelDays: model.traveldayDetails,
        isClient: false,
        timeIn: model.timeIn,
        timeOut: model.timeOut,
        eventTimezone: adminSowAndPoController
            .sowDetailModel.value.eventDetails?.eventTimeZone,
        numberOfHours: model.numberOfHours?.toDouble(),
        // isHalfDay: isHalfDay,
        // isHourlyRate: isHourlyRate,
        // firstBreak: breakHours?.toInt() ?? 0,
      );
      return travalAmountSow['totalTravelDay'] ?? 0;
    } catch (e) {
      print('JS calculation failed, falling back to Dart: $e');
      return 0;
    }
  }

  // Add these calculation methods
  double calculateEstimate(dynamic model, num rate, double hours, double overT,
      double overF, double? breakHours) {
    final terms = scheduleController.sowDetailModel.value.eventDetails?.terms;
    final doubleRate = rate.toDouble();
    try {
      bool isFullDay = model.isFullDay ?? false;
      bool isHalfDay = (model.isHalfdayHours?.value ?? false)
          ? (model.positionTerms?.contractorHalfDayInc ??
              terms?.contractorHalfDayInc ??
              false)
          : false;
      bool isHourlyRate = model.positionTerms?.contractorHourlyRate ??
          terms?.contractorHourlyRate ??
          false;
      final result = _jsService.calcEstimateSowJs(
        halfDayHours: (isFullDay && !isHalfDay && !isHourlyRate)
            ? 0
            : (model.positionTerms?.termsForContractor ?? false)
                ? model.positionTerms?.halfDayHours
                : terms?.halfDayHours,
        halfDayHoursData: (model.positionTerms?.termsForContractor ?? false)
            ? model.positionTerms?.halfDayHours
            : terms?.halfDayHours,
        fullDayHours: (model.positionTerms?.termsForContractor ?? false)
            ? model.positionTerms?.fullDayHours
            : terms?.fullDayHours,
        overTimeHours: (model.positionTerms?.termsForContractor ?? false)
            ? model.positionTerms?.overTimeHours
            : terms?.overTimeHours,
        appliedRate: doubleRate,
        travelDays: model.traveldayDetails,
        isClient: false,
        timeIn: model.timeIn,
        timeOut: model.timeOut,
        eventTimezone:
            scheduleController.sowDetailModel.value.eventDetails?.eventTimeZone,
        numberOfHours: model.numberOfHours?.toDouble() ?? 0.0,
        isHalfDay: isHalfDay,
        isHourlyRate: isHourlyRate,
        firstBreak: breakHours != null
            ? breakHours.round()
            : 0, // Use round() instead of toInt()
      );
      return result['totalEstimate']?.toDouble() ?? 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  double calculateCaliforniaEstimate(dynamic model, num rate, double hours,
      double overT, double overF, double? breakHours) {
    final terms = scheduleController.sowDetailModel.value.eventDetails?.terms;
    final californiaRate = rate.toDouble();

    bool isFullDay = model.isFullDay ?? false;
    bool isHalfDay = (model.isHalfdayHours?.value ?? false)
        ? (model.positionTerms?.contractorHalfDayInc ??
            terms?.contractorHalfDayInc ??
            false)
        : false;
    bool isHourlyRate = model.positionTerms?.contractorHourlyRate ??
        terms?.contractorHourlyRate ??
        false;

    final result = _jsService.calcEstimateCaliforniaSowJs(
      halfDayHours: (isFullDay && !isHalfDay && !isHourlyRate) ? 0 : 5,
      halfDayHoursData: 5,
      fullDayHours: 8,
      overTimeHours: 4,
      appliedRate: californiaRate,
      travelDays: model.traveldayDetails,
      isClient: false,
      timeIn: model.timeIn,
      timeOut: model.timeOut,
      eventTimezone:
          scheduleController.sowDetailModel.value.eventDetails?.eventTimeZone,
      numberOfHours: model.numberOfHours?.toDouble() ?? 0.0,
      isHalfDay: isHalfDay,
      isHourlyRate: isHourlyRate,
      firstBreak: breakHours != null
          ? breakHours.round()
          : 0, // Use round() instead of toInt()
    );
    return result['totalEstimate']?.toDouble() ?? 0.0;
  }

  void updateCaliforniaRateLocally(
      PositionDataModel model, double appliedContractorRate) {
    double newCARate;

    bool condition1ContractorHourlyRate =
        model.positionTerms?.contractorHourlyRate ?? false;
    bool condition2ContractorHalfDay =
        model.positionTerms?.contractorHalfDayInc ?? false;

    double timeDiff = 0;
    if (model.timeIn != null &&
        model.timeOut != null &&
        model.timeIn != "TBD" &&
        model.timeOut != "TBD") {
      String timeIn = model.timeIn!;
      String timeOut = model.timeOut!;

      final timeDiffData = getDifferenceInHours(
        timeIn,
        timeOut,
        model.selectOption ?? "",
        terms: scheduleController.sowDetailModel.value.eventDetails?.terms!,
      );
      timeDiff = timeDiffData['timeDiff'] ?? 0;
    } else if (model.numberOfHours != null) {
      timeDiff = model.numberOfHours!.toDouble();
    }

    bool condition3TimeDiffLessThanOrEqual5 = timeDiff <= 5;
    bool isFullDay = model.isFullDay ?? false;

    // if (contractorHourlyRateOn ||
    //     contractorHalfDayOn ||
    //     timeDiffLessThanOrEqual5) {
    //   newCARate = appliedContractorRate;
    // } else {
    //   newCARate = (appliedContractorRate * 10) / 11;
    // }
    if (condition3TimeDiffLessThanOrEqual5) {
      // For <= 5 hours case
      if (isFullDay &&
          !condition1ContractorHourlyRate &&
          !condition2ContractorHalfDay) {
        // Default full day is true and hourly/half-day are disabled
        newCARate = (appliedContractorRate * 10) / 11; // California rate
      } else {
        // Others: contractor rate == California rate
        newCARate = appliedContractorRate;
      }
    } else {
      // For > 5 hours case
      if (condition1ContractorHourlyRate ||
          condition2ContractorHalfDay ||
          condition3TimeDiffLessThanOrEqual5) {
        newCARate = appliedContractorRate;
      } else {
        newCARate = (appliedContractorRate * 10) / 11;
      }
    }

    model.californiaContractorRate = double.parse(newCARate.toStringAsFixed(2));
  }

  @override
  Widget build(BuildContext context) {
    SowDetailModel sowDetailModel = scheduleController.sowDetailModel.value;
    eventTimeZone = sowDetailModel.eventDetails?.eventTimeZone ?? "";
    return Scaffold(
        // appBar: CustomWidgets.noAppBar(),
        backgroundColor: blackColor,
        body: CustomBackgroundContainer(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(15),
              // ignore: unnecessary_null_comparison
              child: sowDetailModel.positionData == null
                  ? Column(
                      // mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                          CommonToolBar(),
                          SizedBox(
                            height: 4.h,
                          ),
                          RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(
                              style: TextStyle(
                                  color: whiteColor,
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w400),
                              children: const [
                                TextSpan(
                                    text:
                                        "This link is no longer valid, for more information please contact "),
                                TextSpan(
                                  text: "support@showphaze.com.",
                                  style: TextStyle(
                                    color: pinkColor,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ])
                  : Column(
                      children: [
                        CommonToolBar(),
                        SizedBox(
                          height: 2.h,
                        ),
                        Expanded(
                          child: SingleChildScrollView(
                            child: Column(
                              children: [
                                Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        CustomText(
                                          text: scheduleController
                                                  .isFromSow.value
                                              ? "One Invoice Per-SOW"
                                                  .toUpperCase()
                                              : (userModel.contractorType ==
                                                          "w2"
                                                      ? "One Invoice Per-TimeSheet"
                                                      : "Purchase order/TimeSheet")
                                                  .toUpperCase(),
                                          textColor: whiteColor,
                                          fontWeight: FontWeight.w400,
                                        ),
                                        if (!scheduleController
                                            .isFromSow.value) ...[
                                          SizedBox(width: 2.w),
                                          IconButton(
                                            onPressed: () {
                                              if (!Get.isRegistered<
                                                  AdminApprovedEventAndPositionsController>()) {
                                                Get.put(
                                                    AdminApprovedEventAndPositionsController());
                                              }
                                              if (scheduleController.eventId
                                                      .value.isNotEmpty &&
                                                  userModel.id != null) {
                                                showDialog(
                                                  context: context,
                                                  builder: (context) =>
                                                      POHistoryDialog(
                                                    eventId: scheduleController
                                                        .eventId.value,
                                                    contractorId: userModel.id!,
                                                  ),
                                                );
                                              } else {
                                                CustomWidgets.errorSnackBar(
                                                    content:
                                                        "Event or Contractor details missing.");
                                              }
                                            },
                                            icon: const Icon(Icons.history,
                                                color: pinkColor),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                                SizedBox(
                                  height: 2.h,
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 10),
                                  margin: const EdgeInsets.only(bottom: 10),
                                  decoration: BoxDecoration(
                                      border: Border.all(color: pinkColor),
                                      borderRadius: BorderRadius.circular(5)),
                                  child: Row(
                                    children: [
                                      Expanded(
                                          child: CustomText(
                                        text: scheduleController.isFromSow.value
                                            ? 'Contractor Name'
                                            : 'Recipient',
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w500,
                                        textSize: 10,
                                      )),
                                      Expanded(
                                          child: CustomText(
                                        text:
                                            '${sowDetailModel.contractorDetails?.contractorName ?? 'N/A'}'
                                            '${sowDetailModel.contractorDetails?.profileId != null ? ' (${sowDetailModel.contractorDetails!.profileId})' : ''}',
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w500,
                                        textSize: 10,
                                      )),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 10),
                                  margin: const EdgeInsets.only(bottom: 10),
                                  decoration: BoxDecoration(
                                      border: Border.all(color: pinkColor),
                                      borderRadius: BorderRadius.circular(5)),
                                  child: Row(
                                    children: [
                                      const Expanded(
                                          child: CustomText(
                                        text: 'Contractor Type',
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w500,
                                        textSize: 10,
                                      )),
                                      Expanded(
                                          child: CustomText(
                                        text: sowDetailModel.contractorDetails
                                                ?.contractorType ??
                                            'N/A',
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w500,
                                        textSize: 10,
                                      )),
                                    ],
                                  ),
                                ),
                                if (userModel.contractorType?.toLowerCase() ==
                                        '1099' ||
                                    userModel.contractorType?.toLowerCase() ==
                                        'v.c.')
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 10),
                                    margin: const EdgeInsets.only(bottom: 10),
                                    decoration: BoxDecoration(
                                        border: Border.all(color: pinkColor),
                                        borderRadius: BorderRadius.circular(5)),
                                    child: Row(
                                      children: [
                                        const Expanded(
                                            child: CustomText(
                                          text: 'WorkMarket ID',
                                          textColor: whiteColor,
                                          fontWeight: FontWeight.w500,
                                          textSize: 10,
                                        )),
                                        Expanded(
                                            child: CustomText(
                                          text: sowDetailModel.contractorDetails
                                                  ?.workBookId ??
                                              'N/A',
                                          textColor: whiteColor,
                                          fontWeight: FontWeight.w500,
                                          textSize: 10,
                                        )),
                                      ],
                                    ),
                                  ),

                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 10),
                                  margin: const EdgeInsets.only(bottom: 10),
                                  decoration: BoxDecoration(
                                      border: Border.all(color: pinkColor),
                                      borderRadius: BorderRadius.circular(5)),
                                  child: Row(
                                    children: [
                                      const Expanded(
                                          child: CustomText(
                                        text: 'Email',
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w500,
                                        textSize: 10,
                                      )),
                                      Expanded(
                                          child: CustomText(
                                        text: sowDetailModel
                                                .contractorDetails?.email ??
                                            'N/A',
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w500,
                                        textSize: 10,
                                      )),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 10),
                                  margin: const EdgeInsets.only(bottom: 10),
                                  decoration: BoxDecoration(
                                      border: Border.all(color: pinkColor),
                                      borderRadius: BorderRadius.circular(5)),
                                  child: Row(
                                    children: [
                                      const Expanded(
                                          child: CustomText(
                                        text: 'Phone Number',
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w500,
                                        textSize: 10,
                                      )),
                                      Expanded(
                                          child: CustomText(
                                        text: sowDetailModel
                                                .contractorDetails?.mobile ??
                                            'N/A',
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w500,
                                        textSize: 10,
                                      )),
                                    ],
                                  ),
                                ),
                                if (scheduleController.isFromSow.value)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 10),
                                    margin: const EdgeInsets.only(bottom: 10),
                                    decoration: BoxDecoration(
                                        border: Border.all(color: pinkColor),
                                        borderRadius: BorderRadius.circular(5)),
                                    child: Row(
                                      children: [
                                        const Expanded(
                                            child: CustomText(
                                          text: 'Crew Coordinator',
                                          textColor: whiteColor,
                                          fontWeight: FontWeight.w500,
                                          textSize: 10,
                                        )),
                                        Expanded(
                                            child: CustomText(
                                          text: (sowDetailModel
                                                          .contractorDetails
                                                          ?.coordinatorName !=
                                                      null &&
                                                  sowDetailModel
                                                      .contractorDetails!
                                                      .coordinatorName!
                                                      .isNotEmpty)
                                              ? sowDetailModel
                                                  .contractorDetails!
                                                  .coordinatorName!
                                                  .join(", ")
                                              : "N/A",
                                          textColor: whiteColor,
                                          fontWeight: FontWeight.w500,
                                          textSize: 10,
                                        )),
                                      ],
                                    ),
                                  ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 10),
                                  margin: const EdgeInsets.only(bottom: 10),
                                  decoration: BoxDecoration(
                                      border: Border.all(color: pinkColor),
                                      borderRadius: BorderRadius.circular(5)),
                                  child: Row(
                                    children: [
                                      const Expanded(
                                          child: CustomText(
                                        text: 'Event Name',
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w500,
                                        textSize: 10,
                                      )),
                                      Expanded(
                                          child: CustomText(
                                        text: sowDetailModel
                                                .eventDetails?.eventName ??
                                            'N/A',
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w500,
                                        textSize: 10,
                                      )),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 10),
                                  margin: const EdgeInsets.only(bottom: 10),
                                  decoration: BoxDecoration(
                                      border: Border.all(color: pinkColor),
                                      borderRadius: BorderRadius.circular(5)),
                                  child: Row(
                                    children: [
                                      const Expanded(
                                          child: CustomText(
                                        text: 'Event Venue',
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w500,
                                        textSize: 10,
                                      )),
                                      Expanded(
                                          child: CustomText(
                                        text: sowDetailModel
                                                .eventDetails?.eventVenue ??
                                            'N/A',
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w500,
                                        textSize: 10,
                                      )),
                                    ],
                                  ),
                                ),
                                if (scheduleController.isFromSow.value)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 10),
                                    margin: const EdgeInsets.only(bottom: 10),
                                    decoration: BoxDecoration(
                                        border: Border.all(color: pinkColor),
                                        borderRadius: BorderRadius.circular(5)),
                                    child: Row(
                                      children: [
                                        const Expanded(
                                            child: CustomText(
                                          text: 'Location',
                                          textColor: whiteColor,
                                          fontWeight: FontWeight.w500,
                                          textSize: 10,
                                        )),
                                        Expanded(
                                            child: CustomText(
                                          text: sowDetailModel.eventDetails
                                                  ?.eventLocation ??
                                              'N/A',
                                          textColor: whiteColor,
                                          fontWeight: FontWeight.w500,
                                          textSize: 10,
                                        )),
                                      ],
                                    ),
                                  ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 10),
                                  margin: const EdgeInsets.only(bottom: 10),
                                  decoration: BoxDecoration(
                                      border: Border.all(color: pinkColor),
                                      borderRadius: BorderRadius.circular(5)),
                                  child: Row(
                                    children: [
                                      const Expanded(
                                          child: CustomText(
                                        text: 'Date',
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w500,
                                        textSize: 10,
                                      )),
                                      Expanded(
                                          child: CustomText(
                                        text: sowDetailModel.eventDetails!
                                                        .eventStart !=
                                                    null &&
                                                sowDetailModel.eventDetails!
                                                        .eventEnd !=
                                                    null
                                            ? "${DateFormat('E MM/dd/yyyy').format(DateTime.tryParse(sowDetailModel.eventDetails!.eventStart!) ?? DateTime.now())} - ${DateFormat('E MM/dd/yyyy').format(DateTime.tryParse(sowDetailModel.eventDetails!.eventEnd!) ?? DateTime.now())}"
                                            : 'N/A',
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w500,
                                        textSize: 10,
                                      )),
                                    ],
                                  ),
                                ),
                                SizedBox(
                                  height: 2.h,
                                ),
                                Visibility(
                                    visible: scheduleController
                                            .positionDataList.isEmpty ==
                                        false,
                                    child: const CustomText(
                                      text:
                                          '*Over-Time can only be applied to approved hours\n worked, over 10 Hours.',
                                      textAlign: TextAlign.center,
                                      textColor: whiteColor,
                                      fontWeight: FontWeight.w400,
                                      textSize: 10,
                                    )),
                                SizedBox(
                                  height: 0.3.h,
                                ),
                                Visibility(
                                    visible: scheduleController
                                            .positionDataList.isEmpty ==
                                        false,
                                    child: const CustomText(
                                      text:
                                          '**Scheduled Hours are not Official Worked Hours',
                                      textAlign: TextAlign.center,
                                      textColor: whiteColor,
                                      fontWeight: FontWeight.w400,
                                      textSize: 10,
                                    )),
                                SizedBox(
                                  height: 2.h,
                                ),
                                Obx(() {
                                  if (scheduleController
                                          .positionDataList.isEmpty &&
                                      scheduleController.positionData.isEmpty) {
                                    return CustomText(
                                      text: scheduleController.isFromSow.value
                                          ? "SOW is not generated".toUpperCase()
                                          : "${userModel.contractorType == "w2" ? "TimeSheet" : "PO/TimeSheet"} is not generated"
                                              .toUpperCase(),
                                      textAlign: TextAlign.center,
                                      textColor: whiteColor,
                                      fontWeight: FontWeight.w400,
                                      textSize: 18,
                                    );
                                  } else {
                                    return Column(
                                      children: [
                                        RawScrollbar(
                                          interactive: true,
                                          thumbVisibility: true,
                                          trackVisibility: true,
                                          radius: const Radius.circular(4.0),
                                          thumbColor: pinkColor,
                                          thickness: 6.0,
                                          minThumbLength: 24.0,
                                          trackBorderColor:
                                              Colors.white.withOpacity(0.3),
                                          trackColor:
                                              Colors.black.withOpacity(0.1),
                                          controller:
                                              scheduleController.isFromSow.value
                                                  ? _sowScrollController
                                                  : _poScrollController,
                                          child: SingleChildScrollView(
                                            scrollDirection: Axis.horizontal,
                                            controller: scheduleController
                                                    .isFromSow.value
                                                ? _sowScrollController
                                                : _poScrollController,
                                            child:
                                                scheduleController
                                                        .isFromSow.value
                                                    ? Container(
                                                        decoration: BoxDecoration(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        10),
                                                            border: Border.all(
                                                                color:
                                                                    pinkColor)),
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                vertical: 5),
                                                        child: DataTable(
                                                          columns: [
                                                            const DataColumn(
                                                                label: Text(
                                                                    'Sr No',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .white))),
                                                            const DataColumn(
                                                                label: Text(
                                                                    'Date',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .white))),
                                                            const DataColumn(
                                                                label: Text(
                                                                    'Role',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .white))),
                                                            const DataColumn(
                                                                label: Text(
                                                                    'In',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .white))),
                                                            const DataColumn(
                                                                label: Text(
                                                                    'Out',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .white))),
                                                            const DataColumn(
                                                                label: Text(
                                                                    'Breaks',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .white))),
                                                            if (!scheduleController
                                                                .isCaliforniaEvent
                                                                .value)
                                                              const DataColumn(
                                                                  label: Text(
                                                                      'Rate',
                                                                      style: TextStyle(
                                                                          color:
                                                                              Colors.white))),
                                                            if (scheduleController
                                                                .isCaliforniaEvent
                                                                .value) ...[
                                                              const DataColumn(
                                                                  label: Text(
                                                                      'Rate',
                                                                      style: TextStyle(
                                                                          color:
                                                                              Colors.white))),
                                                              const DataColumn(
                                                                  label: Text(
                                                                      'OT Rate',
                                                                      style: TextStyle(
                                                                          color:
                                                                              Colors.white))),
                                                            ],
                                                            const DataColumn(
                                                                label: Text(
                                                                    'Travel Charges',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .white))),
                                                            const DataColumn(
                                                                label: Text(
                                                                    'Check-In Location',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .white))),
                                                            const DataColumn(
                                                                label: Text(
                                                                    'Onsite Contact',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .white))),
                                                            // REMOVED Attire column
                                                            const DataColumn(
                                                                label: Text(
                                                                    'Amount',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .white))),
                                                          ],
                                                          rows: [
                                                            ...scheduleController
                                                                .positionDataList
                                                                .asMap()
                                                                .entries
                                                                .map((entry) {
                                                              int index =
                                                                  entry.key;
                                                              var model =
                                                                  entry.value;

                                                              // Calculate rate

                                                              num rate = model
                                                                      .updatedContractorRate ??
                                                                  model
                                                                      .contractorRate ??
                                                                  0.0;

                                                              // Calculate hours and overtime
                                                              double hours = 0;
                                                              double overT = 0;
                                                              double overF = 0;
                                                              bool
                                                                  afterFullTime =
                                                                  true;

                                                              // Calculate break hours
                                                              DateTime? break1 =
                                                                  DateTime.tryParse(
                                                                      model.firstBreak ??
                                                                          "");
                                                              DateTime?
                                                                  break1In =
                                                                  DateTime.tryParse(
                                                                      model.afterFirstBreakIn ??
                                                                          "");
                                                              double?
                                                                  hoursDifferenceBreak1;
                                                              hoursDifferenceBreak1 =
                                                                  hourFirstBreakSow(
                                                                      model,
                                                                      hoursDifferenceBreak1,
                                                                      break1,
                                                                      break1In);
                                                              // if (break1 != null &&
                                                              //     break1In != null) {
                                                              //   int differencebreak1 =
                                                              //       break1In
                                                              //           .difference(break1)
                                                              //           .inMilliseconds;
                                                              //   int absoluteDifference1 =
                                                              //       differencebreak1.abs();
                                                              //   hoursDifferenceBreak1 =
                                                              //       absoluteDifference1 /
                                                              //           (1000 * 60 * 60);
                                                              // }

                                                              // Check for OT in California
                                                              bool hasOt =
                                                                  false;
                                                              if (scheduleController
                                                                  .isCaliforniaEvent
                                                                  .value) {
                                                                final terms =
                                                                    scheduleController
                                                                        .sowDetailModel
                                                                        .value
                                                                        .eventDetails
                                                                        ?.terms;

                                                                bool isFullDay =
                                                                    model.isFullDay ??
                                                                        false;
                                                                bool isHalfDay = (model
                                                                            .isHalfdayHours
                                                                            ?.value ??
                                                                        false)
                                                                    ? (model.positionTerms
                                                                            ?.contractorHalfDayInc ??
                                                                        terms
                                                                            ?.contractorHalfDayInc ??
                                                                        false)
                                                                    : false;
                                                                bool isHourlyRate = model
                                                                        .positionTerms
                                                                        ?.contractorHourlyRate ??
                                                                    terms
                                                                        ?.contractorHourlyRate ??
                                                                    false;
                                                                hasOt = _jsService
                                                                    .hasOtForCaliforniaEstimate(
                                                                  halfDayHours:
                                                                      (isFullDay &&
                                                                              !isHalfDay &&
                                                                              !isHourlyRate)
                                                                          ? 0
                                                                          : 5,
                                                                  fullDayHours:
                                                                      8,
                                                                  overTimeHours:
                                                                      4,
                                                                  appliedRate: rate
                                                                      .toDouble(),
                                                                  timeIn: model
                                                                      .timeIn,
                                                                  timeOut: model
                                                                      .timeOut,
                                                                  eventTimezone: scheduleController
                                                                      .sowDetailModel
                                                                      .value
                                                                      .eventDetails
                                                                      ?.eventTimeZone,
                                                                  numberOfHours:
                                                                      model.numberOfHours
                                                                              ?.toDouble() ??
                                                                          0.0,
                                                                  isHalfDay:
                                                                      isHalfDay,
                                                                  isHourlyRate:
                                                                      isHourlyRate,
                                                                  firstBreak: hoursDifferenceBreak1 !=
                                                                          null
                                                                      ? hoursDifferenceBreak1
                                                                          .round()
                                                                      : 0,
                                                                );
                                                              }

                                                              // Calculate time difference
                                                              if (model.timeIn !=
                                                                      null &&
                                                                  model.timeOut !=
                                                                      null) {
                                                                String timeIn = CustomWidgets.utcToTimezoneDateAndTime(
                                                                    model
                                                                        .timeIn!,
                                                                    scheduleController
                                                                        .sowDetailModel
                                                                        .value
                                                                        .eventDetails!
                                                                        .eventTimeZone!);
                                                                String timeOut = CustomWidgets.utcToTimezoneDateAndTime(
                                                                    model
                                                                        .timeOut!,
                                                                    scheduleController
                                                                        .sowDetailModel
                                                                        .value
                                                                        .eventDetails!
                                                                        .eventTimeZone!);

                                                                final timeDiffData =
                                                                    getDifferenceInHours(
                                                                  timeIn,
                                                                  timeOut,
                                                                  model.selectOption ??
                                                                      "",
                                                                  terms: scheduleController
                                                                      .sowDetailModel
                                                                      .value
                                                                      .eventDetails
                                                                      ?.terms!,
                                                                );

                                                                if (model.timeIn ==
                                                                        "TBD" &&
                                                                    model.timeOut ==
                                                                        "TBD") {
                                                                  hours = model
                                                                          .numberOfHours
                                                                          ?.toDouble() ??
                                                                      0;
                                                                } else {
                                                                  hours = timeDiffData[
                                                                          'timeDiff'] ??
                                                                      0;
                                                                }
                                                                afterFullTime =
                                                                    timeDiffData[
                                                                        'afterFullTime'];
                                                                overT = timeDiffData[
                                                                        'overtime'] ??
                                                                    0.0;
                                                                overF = timeDiffData[
                                                                        'overtimeHalfDay'] ??
                                                                    0.0;
                                                              }
                                                              double
                                                                  travelDaysPayable =
                                                                  getTravelDaysPay(
                                                                      model,
                                                                      rate.toDouble(),
                                                                      hours,
                                                                      overT,
                                                                      overF,
                                                                      hoursDifferenceBreak1);
                                                              // Calculate estimate
                                                              double estimate =
                                                                  0.0;
                                                              if (scheduleController
                                                                      .isCaliforniaEvent
                                                                      .value &&
                                                                  model.californiaContractorRate !=
                                                                      null) {
                                                                estimate = calculateCaliforniaEstimate(
                                                                    model,
                                                                    model
                                                                        .californiaContractorRate!,
                                                                    hours,
                                                                    overT,
                                                                    overF,
                                                                    hoursDifferenceBreak1);
                                                              } else {
                                                                estimate = calculateEstimate(
                                                                    model,
                                                                    rate.toDouble(),
                                                                    hours,
                                                                    overT,
                                                                    overF,
                                                                    hoursDifferenceBreak1);
                                                              }
                                                              return DataRow(
                                                                cells: [
                                                                  DataCell(Text(
                                                                      '${index + 1}', // Sr No starting from 1
                                                                      style: const TextStyle(
                                                                          color:
                                                                              Colors.white))),
                                                                  DataCell(Text(
                                                                      model.startDate !=
                                                                              null
                                                                          ? DateFormat('E MM/dd/yyyy').format(DateTime.tryParse(model.startDate!) ??
                                                                              DateTime
                                                                                  .now())
                                                                          : "",
                                                                      style: const TextStyle(
                                                                          color:
                                                                              Colors.white))),
                                                                  DataCell(Row(
                                                                    children: [
                                                                      Text(
                                                                          "${model.positionName ?? ""}${model.positionOrder != null && model.positionOrder != 0 ? " -${model.positionOrder}" : ""}",
                                                                          //   () {
                                                                          //   // Count occurrences of same position on same date
                                                                          //   int count = 0;
                                                                          //   // int currentIndex =
                                                                          //   //     0;
                                                                          //   for (int i = 0;
                                                                          //       i <
                                                                          //           scheduleController
                                                                          //               .positionDataList
                                                                          //               .length;
                                                                          //       i++) {
                                                                          //     var item =
                                                                          //         scheduleController
                                                                          //             .positionDataList[i];
                                                                          //     if (item.startDate ==
                                                                          //             model
                                                                          //                 .startDate &&
                                                                          //         item.positionName ==
                                                                          //             model
                                                                          //                 .positionName) {
                                                                          //       count++;
                                                                          //       // if (item.sId ==
                                                                          //       //     model
                                                                          //       //         .sId) {
                                                                          //       //   currentIndex =
                                                                          //       //       count;
                                                                          //       // }
                                                                          //     }
                                                                          //   }
                                                                          //   // Add suffix if there are duplicates
                                                                          //   if (count > 1) {
                                                                          //     return '${model.positionName ?? '-'} -${model.positionOrder}';
                                                                          //   }
                                                                          //   return model
                                                                          //           .positionName ??
                                                                          //       '-';
                                                                          // }(),
                                                                          style:
                                                                              const TextStyle(color: Colors.white)),
                                                                      const SizedBox(
                                                                        width:
                                                                            5,
                                                                      ),
                                                                      if (model.traveldayDetails != null &&
                                                                          model.traveldayDetails!.travelDetails !=
                                                                              null &&
                                                                          model.traveldayDetails!.travelDetails!.any((e) =>
                                                                              e.chargesAppliesTo?.toLowerCase() == 'both' ||
                                                                              e.chargesAppliesTo?.toLowerCase() == 'contractor'))
                                                                        Padding(
                                                                          padding: const EdgeInsets
                                                                              .only(
                                                                              right: 4,
                                                                              bottom: 4),
                                                                          child:
                                                                              InkWell(
                                                                            onTap:
                                                                                () async {
                                                                              showTravelDayViewDialog(
                                                                                context: context,
                                                                                isClient: false,
                                                                                eventId: adminSowAndPoController.eventId.value,
                                                                                positionId: model.sId,
                                                                                positionName: model.positionName,
                                                                                contractorName: model.preferredName ?? model.contractorName ?? '',
                                                                                positionStartDate: DateTime.tryParse(model.startDate ?? ''),
                                                                                traveldayDetails: {
                                                                                  'travelDayType': model.traveldayDetails!.travelDayType,
                                                                                  'numberOfDays': model.traveldayDetails!.numberOfDays,
                                                                                  'note': model.traveldayDetails!.note,
                                                                                  'travelDetails': model.traveldayDetails!.travelDetails
                                                                                      ?.map((e) => {
                                                                                            'date': e.date,
                                                                                            'rate': e.rate,
                                                                                            'customRateValue': e.customRateValue,
                                                                                            'chargesAppliesTo': e.chargesAppliesTo,
                                                                                            'customRateType': e.customRateType,
                                                                                          })
                                                                                      .toList(),
                                                                                },
                                                                              );
                                                                            },
                                                                            child: Image(
                                                                                image: const AssetImage("assets/images/calendar_aeroplane.png"),
                                                                                height: 3.h,
                                                                                color: whiteColor),
                                                                          ),
                                                                        ),
                                                                    ],
                                                                  )),
                                                                  // DataCell(Text(
                                                                  //     model.positionName ??
                                                                  //         '-',
                                                                  //     style: const TextStyle(
                                                                  //         color:
                                                                  //             Colors.white))),
                                                                  DataCell(Text(
                                                                    model.timeIn !=
                                                                            null
                                                                        ? (model.timeIn ==
                                                                                "TBD"
                                                                            ? "TBD(${model.numberOfHours} ${(model.numberOfHours != null && model.numberOfHours!.toInt() > 1) ? "Hours" : "Hour"})"
                                                                            : CustomWidgets.utcToTimezone(model.timeIn ?? "",
                                                                                scheduleController.sowDetailModel.value.eventDetails?.eventTimeZone ?? "UTC"))
                                                                        : "-",
                                                                    style: const TextStyle(
                                                                        color: Colors
                                                                            .white),
                                                                  )),
                                                                  DataCell(Text(
                                                                    model.timeOut !=
                                                                            null
                                                                        ? (model.timeOut ==
                                                                                "TBD"
                                                                            ? "TBD(${model.numberOfHours} ${(model.numberOfHours != null && model.numberOfHours!.toInt() > 1) ? "Hours" : "Hour"})"
                                                                            : CustomWidgets.utcToTimezone(model.timeOut ?? "",
                                                                                scheduleController.sowDetailModel.value.eventDetails?.eventTimeZone ?? "UTC"))
                                                                        : "-",
                                                                    style: const TextStyle(
                                                                        color: Colors
                                                                            .white),
                                                                  )),
                                                                  DataCell(Text(
                                                                    (hoursDifferenceBreak1 !=
                                                                            null)
                                                                        ? "${hoursDifferenceBreak1.toStringAsFixed(0)} Hour Break"
                                                                        : "-",
                                                                    style: const TextStyle(
                                                                        color: Colors
                                                                            .white),
                                                                  )),

                                                                  if (!scheduleController
                                                                      .isCaliforniaEvent
                                                                      .value)
                                                                    DataCell(
                                                                      Text(
                                                                        "\$${rate.toStringAsFixed(2)}",
                                                                        style: const TextStyle(
                                                                            color:
                                                                                Colors.white,
                                                                            fontSize: 14),
                                                                      ),
                                                                    ),
                                                                  if (scheduleController
                                                                      .isCaliforniaEvent
                                                                      .value) ...[
                                                                    DataCell(Text(
                                                                        "\$${model.californiaContractorRate?.toStringAsFixed(2) ?? '0.00'}",
                                                                        style: const TextStyle(
                                                                            color:
                                                                                Colors.white))),
                                                                    DataCell(Text(
                                                                        hasOt
                                                                            ? "\$${((model.californiaContractorRate ?? 0) * 1.5).toStringAsFixed(2)}"
                                                                            : "N/A",
                                                                        style: const TextStyle(
                                                                            color:
                                                                                Colors.white))),
                                                                  ],
                                                                  DataCell(Text(
                                                                      "\$${travelDaysPayable.toStringAsFixed(2)}",
                                                                      style: const TextStyle(
                                                                          color:
                                                                              Colors.white))),
                                                                  DataCell(Text(
                                                                      model.meetingLocation ??
                                                                          '-',
                                                                      style: const TextStyle(
                                                                          color:
                                                                              Colors.white))),
                                                                  DataCell(Text(
                                                                      model.sessionContactPoint ??
                                                                          'N/A',
                                                                      style: const TextStyle(
                                                                          color:
                                                                              Colors.white))),
                                                                  // REMOVED Attire cell
                                                                  DataCell(Text(
                                                                      "\$${estimate.toStringAsFixed(2)}",
                                                                      style: const TextStyle(
                                                                          color:
                                                                              Colors.white))),
                                                                ],
                                                              );
                                                            }),
                                                            DataRow(
                                                              cells: [
                                                                const DataCell(
                                                                    Text('')),
                                                                const DataCell(
                                                                    Text('')),
                                                                const DataCell(
                                                                    Text('')),
                                                                const DataCell(
                                                                    Text('')),
                                                                const DataCell(
                                                                    Text('')),
                                                                const DataCell(
                                                                    Text('')),
                                                                if (!scheduleController
                                                                    .isCaliforniaEvent
                                                                    .value)
                                                                  const DataCell(
                                                                      Text(
                                                                          '')), // Rate column
                                                                if (scheduleController
                                                                    .isCaliforniaEvent
                                                                    .value) ...[
                                                                  const DataCell(
                                                                      Text(
                                                                          '')), // CA Rate column
                                                                  const DataCell(
                                                                      Text(
                                                                          '')), // OT Rate column
                                                                ],
                                                                const DataCell(
                                                                    Text('')),
                                                                const DataCell(Text(
                                                                    '')), // Check-In Location
                                                                const DataCell(Text(
                                                                    'Grand Total',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .white,
                                                                        fontWeight:
                                                                            FontWeight.bold))),
                                                                DataCell(Text(
                                                                    "\$${grandTotalSOW().toStringAsFixed(2)}",
                                                                    style: const TextStyle(
                                                                        color: Colors
                                                                            .white,
                                                                        fontWeight:
                                                                            FontWeight.bold))),
                                                              ],
                                                            ),
                                                          ],
                                                          headingRowColor:
                                                              WidgetStateProperty
                                                                  .all(Colors
                                                                      .black),
                                                          dataRowColor:
                                                              WidgetStateProperty
                                                                  .all(Colors
                                                                      .black),
                                                          headingRowHeight:
                                                              50.0,
                                                          dataRowHeight: 50.0,
                                                          border: TableBorder(
                                                              horizontalInside:
                                                                  const BorderSide(
                                                                      color:
                                                                          pinkColor),
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          10)),
                                                          columnSpacing: 24.0,
                                                        ),
                                                      )
                                                    : Container(
                                                        decoration: BoxDecoration(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        10),
                                                            border: Border.all(
                                                                color:
                                                                    pinkColor)),
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                vertical: 5),
                                                        child: DataTable(
                                                          columns: const [
                                                            DataColumn(
                                                                label: Text(
                                                                    'Sr No',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .white))),
                                                            DataColumn(
                                                                label: Text(
                                                                    'Date',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .white))),
                                                            DataColumn(
                                                                label: Text(
                                                                    'Position',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .white))),
                                                            DataColumn(
                                                                label: Text(
                                                                    'Description',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .white))),
                                                            DataColumn(
                                                                label: Text(
                                                                    'Hours',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .white))),
                                                            DataColumn(
                                                                label: Text(
                                                                    'Rate',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .white))),
                                                            DataColumn(
                                                                label: Text(
                                                                    'MOT Hours',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .white))), // Added
                                                            DataColumn(
                                                                label: Text(
                                                                    'MOT Rate',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .white))), // Added
                                                            DataColumn(
                                                                label: Text(
                                                                    'OT Hours',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .white))),
                                                            DataColumn(
                                                                label: Text(
                                                                    'OT Rate',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .white))),
                                                            DataColumn(
                                                                label: Text(
                                                                    'DT Hours',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .white))),
                                                            DataColumn(
                                                                label: Text(
                                                                    'DT Rate',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .white))),
                                                            DataColumn(
                                                                label: Text(
                                                                    'Meal Penalty',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .white))),
                                                            DataColumn(
                                                                label: Text(
                                                                    'Travel Charges',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .white))),
                                                            DataColumn(
                                                                label: Text(
                                                                    'Total',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .white))),
                                                          ],
                                                          rows: [
                                                            ...scheduleController
                                                                .positionData
                                                                .asMap()
                                                                .entries
                                                                .map((entry) {
                                                              int index =
                                                                  entry.key;
                                                              var model =
                                                                  entry.value;

                                                              // Determine which rate to display
                                                              final num
                                                                  displayRate;
                                                              if (scheduleController
                                                                      .isCaliforniaEvent
                                                                      .value &&
                                                                  model.californiaContractorRate !=
                                                                      null) {
                                                                displayRate = model
                                                                    .californiaContractorRate!;
                                                              } else {
                                                                displayRate = model
                                                                        .updatedContractorRate ??
                                                                    model
                                                                        .contractorRate ??
                                                                    0.0;
                                                              }

                                                              // Use the calculation method (same as admin screen)
                                                              final positionTotal =
                                                                  _calculatePositionTotal(
                                                                model,
                                                                scheduleController
                                                                        .sowDetailModel
                                                                        .value
                                                                        .eventDetails
                                                                        ?.eventTimeZone ??
                                                                    "UTC",
                                                                scheduleController
                                                                    .sowDetailModel
                                                                    .value
                                                                    .eventDetails
                                                                    ?.terms,
                                                              );

                                                              final double
                                                                  ftHours =
                                                                  positionTotal[
                                                                          'ftHour'] ??
                                                                      0.0;
                                                              final double
                                                                  otHours =
                                                                  positionTotal[
                                                                          'otHour'] ??
                                                                      0.0;
                                                              final double
                                                                  dtHours =
                                                                  positionTotal[
                                                                          'dtHours'] ??
                                                                      0.0;
                                                              final double
                                                                  motHours =
                                                                  positionTotal[
                                                                          'motHours'] ??
                                                                      0.0; // Added MOT hours
                                                              final double
                                                                  estimate =
                                                                  positionTotal[
                                                                          'estimate'] ??
                                                                      0.0;

                                                              final double
                                                                  travelCharges =
                                                                  positionTotal[
                                                                          'travelAmount'] ??
                                                                      0.0;

                                                              // Calculate rates based on display rate
                                                              final double
                                                                  motRate =
                                                                  displayRate *
                                                                      0.5; // MOT is 0.5x base rate
                                                              final double
                                                                  otRate =
                                                                  displayRate *
                                                                      1.5;
                                                              final double
                                                                  dtRate =
                                                                  displayRate *
                                                                      2;

                                                              // Check if split terms
                                                              bool isSplit =
                                                                  isClientAndConPosTermsDifferent(
                                                                pos: model,
                                                                isCalifornia: scheduleController
                                                                        .sowDetailModel
                                                                        .value
                                                                        .eventDetails
                                                                        ?.terms
                                                                        ?.californiaContractorPO_SOW ??
                                                                    false,
                                                              );

                                                              // Get meal hours based on split status
                                                              double mealHours =
                                                                  0.0;
                                                              if (isSplit) {
                                                                mealHours = double.tryParse(model
                                                                            .contractorMealPenaltyHours ??
                                                                        model
                                                                            .mealPenaltyHours ??
                                                                        "0") ??
                                                                    0.0;
                                                              } else {
                                                                mealHours = double.tryParse(
                                                                        model.mealPenaltyHours ??
                                                                            "0") ??
                                                                    0.0;
                                                              }
                                                              return DataRow(
                                                                cells: [
                                                                  DataCell(Text(
                                                                      '${index + 1}',
                                                                      style: const TextStyle(
                                                                          color:
                                                                              Colors.white))),
                                                                  DataCell(Text(
                                                                      CustomWidgets.formattedStringDateMonthDayYear(
                                                                          model.startDate ??
                                                                              ""),
                                                                      style: const TextStyle(
                                                                          color:
                                                                              Colors.white))),
                                                                  DataCell(Row(
                                                                    children: [
                                                                      Text(
                                                                          "${model.positionName ?? ""}${model.positionOrder != null && model.positionOrder != 0 ? " -${model.positionOrder}" : ""}",
                                                                          //   () {
                                                                          //   // Count occurrences of same position on same date (same logic as admin)
                                                                          //   int count = 0;
                                                                          //   // int currentIndex =
                                                                          //   //     0;
                                                                          //   for (int i = 0;
                                                                          //       i <
                                                                          //           scheduleController
                                                                          //               .positionData
                                                                          //               .length;
                                                                          //       i++) {
                                                                          //     var item =
                                                                          //         scheduleController
                                                                          //             .positionData[i];
                                                                          //     if (item.startDate ==
                                                                          //             model
                                                                          //                 .startDate &&
                                                                          //         item.positionName ==
                                                                          //             model
                                                                          //                 .positionName) {
                                                                          //       count++;
                                                                          //       // if (item.sId ==
                                                                          //       //     model
                                                                          //       //         .sId) {
                                                                          //       //   currentIndex =
                                                                          //       //       count;
                                                                          //       // }
                                                                          //     }
                                                                          //   }
                                                                          //   // Add suffix if there are duplicates
                                                                          //   if (count > 1) {
                                                                          //     return '${model.positionName ?? '-'} -${model.positionOrder}';
                                                                          //   }
                                                                          //   return model
                                                                          //           .positionName ??
                                                                          //       '-';
                                                                          // }(),
                                                                          style:
                                                                              const TextStyle(color: Colors.white)),
                                                                      if (model.traveldayDetails != null &&
                                                                          model.traveldayDetails!.travelDetails !=
                                                                              null &&
                                                                          model.traveldayDetails!.travelDetails!.any((e) =>
                                                                              e.chargesAppliesTo?.toLowerCase() == 'both' ||
                                                                              e.chargesAppliesTo?.toLowerCase() == 'contractor'))
                                                                        Padding(
                                                                          padding: const EdgeInsets
                                                                              .only(
                                                                              right: 4,
                                                                              bottom: 4),
                                                                          child:
                                                                              InkWell(
                                                                            onTap:
                                                                                () async {
                                                                              showTravelDayViewDialog(
                                                                                context: context,
                                                                                isClient: false,
                                                                                eventId: adminSowAndPoController.eventId.value,
                                                                                positionId: model.sId,
                                                                                positionName: model.positionName,
                                                                                contractorName: model.preferredName ?? model.contractorName ?? '',
                                                                                positionStartDate: DateTime.tryParse(model.startDate ?? ''),
                                                                                traveldayDetails: {
                                                                                  'travelDayType': model.traveldayDetails!.travelDayType,
                                                                                  'numberOfDays': model.traveldayDetails!.numberOfDays,
                                                                                  'note': model.traveldayDetails!.note,
                                                                                  'travelDetails': model.traveldayDetails!.travelDetails
                                                                                      ?.map((e) => {
                                                                                            'date': e.date,
                                                                                            'rate': e.rate,
                                                                                            'customRateValue': e.customRateValue,
                                                                                            'chargesAppliesTo': e.chargesAppliesTo,
                                                                                            'customRateType': e.customRateType,
                                                                                          })
                                                                                      .toList(),
                                                                                },
                                                                              );

                                                                              // Get.toNamed(
                                                                              //   Routes
                                                                              //       .clientTravelDayViewScreen,
                                                                              //   arguments: {
                                                                              //     'eventId': adminSowAndPoController
                                                                              //         .eventId
                                                                              //         .value,
                                                                              //     'positionId':
                                                                              //         model.sId,
                                                                              //     'positionName':
                                                                              //         model.positionName,
                                                                              //     'contractorName':
                                                                              //         model.preferredName,
                                                                              //     'positionStartDate':
                                                                              //         DateTime.tryParse(model.startDate ??
                                                                              //             ''),
                                                                              //     'traveldayDetails':
                                                                              //         {
                                                                              //       'travelDayType': model
                                                                              //           .traveldayDetails!
                                                                              //           .travelDayType,
                                                                              //       'numberOfDays': model
                                                                              //           .traveldayDetails!
                                                                              //           .numberOfDays,
                                                                              //       'note': model
                                                                              //           .traveldayDetails!
                                                                              //           .note,
                                                                              //       'travelDetails': model
                                                                              //           .traveldayDetails!
                                                                              //           .travelDetails
                                                                              //           ?.map((e) => {
                                                                              //                 'date': e.date,
                                                                              //                 'rate': e.rate,
                                                                              //                 'customRateValue': e.customRateValue,
                                                                              //                 'chargesAppliesTo': e.chargesAppliesTo,
                                                                              //                 'customRateType': e.customRateType,
                                                                              //               })
                                                                              //           .toList(),
                                                                              //     },
                                                                              //   },
                                                                              // );
                                                                            },
                                                                            child: Image(
                                                                                image: const AssetImage("assets/images/calendar_aeroplane.png"),
                                                                                height: 3.h,
                                                                                color: whiteColor),
                                                                          ),
                                                                        ),
                                                                    ],
                                                                  )),
                                                                  DataCell(Text(
                                                                      model.notes ??
                                                                          "-",
                                                                      style: const TextStyle(
                                                                          color:
                                                                              Colors.white))),
                                                                  DataCell(Text(
                                                                    ftHours != 0
                                                                        ? '${ftHours.toStringAsFixed(2)} ${ftHours == 1 ? "Hour" : "Hours"}'
                                                                        : "N/A",
                                                                    style: const TextStyle(
                                                                        color: Colors
                                                                            .white),
                                                                  )),
                                                                  DataCell(Text(
                                                                    ftHours != 0
                                                                        ? '\$${displayRate.toStringAsFixed(2)}'
                                                                        : "N/A",
                                                                    style: const TextStyle(
                                                                        color: Colors
                                                                            .white),
                                                                  )),
                                                                  DataCell(Text(
                                                                    motHours !=
                                                                            0
                                                                        ? '${motHours.toStringAsFixed(2)} ${motHours == 1 ? "Hour" : "Hours"}'
                                                                        : "N/A",
                                                                    style: const TextStyle(
                                                                        color: Colors
                                                                            .white),
                                                                  )),
                                                                  DataCell(Text(
                                                                    motHours !=
                                                                            0
                                                                        ? '\$${motRate.toStringAsFixed(2)}'
                                                                        : "N/A",
                                                                    style: const TextStyle(
                                                                        color: Colors
                                                                            .white),
                                                                  )),
                                                                  DataCell(Text(
                                                                    otHours != 0
                                                                        ? '${otHours.toStringAsFixed(2)} ${otHours == 1 ? "Hour" : "Hours"}'
                                                                        : "N/A",
                                                                    style: const TextStyle(
                                                                        color: Colors
                                                                            .white),
                                                                  )),
                                                                  DataCell(Text(
                                                                    otHours != 0
                                                                        ? '\$${otRate.toStringAsFixed(2)}'
                                                                        : "N/A",
                                                                    style: const TextStyle(
                                                                        color: Colors
                                                                            .white),
                                                                  )),
                                                                  DataCell(Text(
                                                                    dtHours != 0
                                                                        ? '${dtHours.toStringAsFixed(2)} ${dtHours == 1 ? "Hour" : "Hours"}'
                                                                        : "N/A",
                                                                    style: const TextStyle(
                                                                        color: Colors
                                                                            .white),
                                                                  )),
                                                                  DataCell(Text(
                                                                    dtHours != 0
                                                                        ? '\$${dtRate.toStringAsFixed(2)}'
                                                                        : "N/A",
                                                                    style: const TextStyle(
                                                                        color: Colors
                                                                            .white),
                                                                  )),
                                                                  DataCell(Text(
                                                                    mealHours !=
                                                                            0
                                                                        ? '${mealHours.toStringAsFixed(0)} ${mealHours == 1 ? "Hour" : "Hours"}'
                                                                        : "N/A",
                                                                    style: const TextStyle(
                                                                        color: Colors
                                                                            .white),
                                                                  )),
                                                                  DataCell(Text(
                                                                    '\$${travelCharges.toStringAsFixed(2)}',
                                                                    style: const TextStyle(
                                                                        color: Colors
                                                                            .white),
                                                                  )),
                                                                  DataCell(Text(
                                                                    '\$${estimate.toStringAsFixed(1)}',
                                                                    style: const TextStyle(
                                                                        color: Colors
                                                                            .white),
                                                                  )),
                                                                ],
                                                              );
                                                            }),

                                                            if (scheduleController
                                                                        .sowDetailModel
                                                                        .value
                                                                        .contractorDetails
                                                                        ?.contractorType
                                                                        ?.toLowerCase() ==
                                                                    "1099" &&
                                                                scheduleController
                                                                    .isCaliforniaEvent
                                                                    .value)
                                                              DataRow(
                                                                cells: [
                                                                  const DataCell(
                                                                      Text('')),
                                                                  const DataCell(
                                                                      Text('')),
                                                                  const DataCell(
                                                                      Text('')),
                                                                  const DataCell(
                                                                      Text('')),
                                                                  const DataCell(
                                                                      Text('')),
                                                                  const DataCell(
                                                                      Text('')),
                                                                  const DataCell(
                                                                      Text('')),
                                                                  const DataCell(
                                                                      Text('')),
                                                                  const DataCell(
                                                                      Text('')),
                                                                  const DataCell(
                                                                      Text('')),
                                                                  const DataCell(
                                                                      Text('')),
                                                                  const DataCell(
                                                                      Text(
                                                                          '')), // Meal Penalty column
                                                                  const DataCell(
                                                                      Text('')),
                                                                  const DataCell(Text(
                                                                      'Total',
                                                                      style: TextStyle(
                                                                          color: Colors
                                                                              .white,
                                                                          fontWeight:
                                                                              FontWeight.bold))),

                                                                  DataCell(Text(
                                                                      '\$${calculateSubtotal(scheduleController).toStringAsFixed(2)}',
                                                                      style: const TextStyle(
                                                                          color: Colors
                                                                              .white,
                                                                          fontWeight:
                                                                              FontWeight.bold))),
                                                                ],
                                                              ),

                                                            ...(scheduleController
                                                                    .sowDetailModel
                                                                    .value
                                                                    .reimbursements
                                                                    ?.map(
                                                                        (entry) {
                                                                  return DataRow(
                                                                    cells: [
                                                                      const DataCell(
                                                                          Text(
                                                                              '')), // Sr No
                                                                      const DataCell(
                                                                          Text(
                                                                              '')), // Date
                                                                      const DataCell(
                                                                          Text(
                                                                              '')), // Position
                                                                      const DataCell(
                                                                          Text(
                                                                              '')), // Description
                                                                      const DataCell(
                                                                          Text(
                                                                              '')), // Hours
                                                                      const DataCell(
                                                                          Text(
                                                                              '')), // Rate
                                                                      const DataCell(
                                                                          Text(
                                                                              '')), // MOT Hours
                                                                      const DataCell(
                                                                          Text(
                                                                              '')), // MOT Rate
                                                                      const DataCell(
                                                                          Text(
                                                                              '')), // OT Hours
                                                                      const DataCell(
                                                                          Text(
                                                                              '')), // OT Rate
                                                                      const DataCell(
                                                                          Text(
                                                                              '')), // DT Hours
                                                                      const DataCell(
                                                                          Text(
                                                                              '')), // DT Rate
                                                                      const DataCell(
                                                                          Text(
                                                                              '')), // Meal Penalty
                                                                      DataCell(
                                                                          Text(
                                                                        'Reimbursement (${entry.reImbursementCategoryType ?? ''})',
                                                                        style:
                                                                            const TextStyle(
                                                                          color:
                                                                              Colors.white,
                                                                          fontWeight:
                                                                              FontWeight.bold,
                                                                        ),
                                                                      )),
                                                                      DataCell(
                                                                          Text(
                                                                        '\$${entry.approvedAmount?.toStringAsFixed(2)}',
                                                                        style:
                                                                            const TextStyle(
                                                                          color:
                                                                              Colors.white,
                                                                          fontWeight:
                                                                              FontWeight.bold,
                                                                        ),
                                                                      )),
                                                                    ],
                                                                  );
                                                                }).toList() ??
                                                                []),
                                                            ...(scheduleController
                                                                    .sowDetailModel
                                                                    .value
                                                                    .deductions
                                                                    ?.map(
                                                                        (entry) {
                                                                  return DataRow(
                                                                    cells: [
                                                                      const DataCell(
                                                                          Text(
                                                                              '')), // Sr No
                                                                      const DataCell(
                                                                          Text(
                                                                              '')), // Date
                                                                      const DataCell(
                                                                          Text(
                                                                              '')), // Position
                                                                      const DataCell(
                                                                          Text(
                                                                              '')), // Description
                                                                      const DataCell(
                                                                          Text(
                                                                              '')), // Hours
                                                                      const DataCell(
                                                                          Text(
                                                                              '')), // Rate
                                                                      const DataCell(
                                                                          Text(
                                                                              '')), // MOT Hours
                                                                      const DataCell(
                                                                          Text(
                                                                              '')), // MOT Rate
                                                                      const DataCell(
                                                                          Text(
                                                                              '')), // OT Hours
                                                                      const DataCell(
                                                                          Text(
                                                                              '')), // OT Rate
                                                                      const DataCell(
                                                                          Text(
                                                                              '')), // DT Hours
                                                                      const DataCell(
                                                                          Text(
                                                                              '')), // DT Rate
                                                                      const DataCell(
                                                                          Text(
                                                                              '')), // Meal Penalty
                                                                      DataCell(
                                                                          Text(
                                                                        'Deduction (${entry.deductionCategoryType ?? ''})',
                                                                        style:
                                                                            const TextStyle(
                                                                          color:
                                                                              Colors.white,
                                                                          fontWeight:
                                                                              FontWeight.bold,
                                                                        ),
                                                                      )),
                                                                      DataCell(
                                                                          Text(
                                                                        '-\$${entry.deductionAmount.toStringAsFixed(2)}',
                                                                        style:
                                                                            const TextStyle(
                                                                          color:
                                                                              Colors.white,
                                                                          fontWeight:
                                                                              FontWeight.bold,
                                                                        ),
                                                                      )),
                                                                    ],
                                                                  );
                                                                }).toList() ??
                                                                []),

                                                            // Add Non-Resident Tax row if California 1099
                                                            if (scheduleController
                                                                        .sowDetailModel
                                                                        .value
                                                                        .contractorDetails
                                                                        ?.contractorType
                                                                        ?.toLowerCase() ==
                                                                    "1099" &&
                                                                scheduleController
                                                                    .isCaliforniaEvent
                                                                    .value)
                                                              DataRow(
                                                                cells: [
                                                                  const DataCell(
                                                                      Text('')),
                                                                  const DataCell(
                                                                      Text('')),
                                                                  const DataCell(
                                                                      Text('')),
                                                                  const DataCell(
                                                                      Text('')),
                                                                  const DataCell(
                                                                      Text('')),
                                                                  const DataCell(
                                                                      Text('')),
                                                                  const DataCell(
                                                                      Text('')),
                                                                  const DataCell(
                                                                      Text('')),
                                                                  const DataCell(
                                                                      Text('')),
                                                                  const DataCell(
                                                                      Text('')),
                                                                  const DataCell(
                                                                      Text('')),
                                                                  const DataCell(
                                                                      Text('')),
                                                                  const DataCell(
                                                                      Text('')),
                                                                  const DataCell(Text(
                                                                      'Non-Resident Tax',
                                                                      style: TextStyle(
                                                                          color: Colors
                                                                              .white,
                                                                          fontWeight:
                                                                              FontWeight.bold))),
                                                                  // Meal Penalty column
                                                                  DataCell(
                                                                    Obx(() =>
                                                                        Text(
                                                                          scheduleController.isPoDeducted.value
                                                                              ? '\$${(calculateSubtotal(scheduleController) * 0.07).toStringAsFixed(2)}'
                                                                              : 'N/A',
                                                                          style: const TextStyle(
                                                                              color: Colors.white,
                                                                              fontWeight: FontWeight.bold),
                                                                        )),
                                                                  ),
                                                                ],
                                                              ),

                                                            // Grand Total row (existing, but wrap in Obx)
                                                            DataRow(
                                                              cells: [
                                                                const DataCell(
                                                                    Text('')),
                                                                const DataCell(
                                                                    Text('')),
                                                                const DataCell(
                                                                    Text('')),
                                                                const DataCell(
                                                                    Text('')),
                                                                const DataCell(
                                                                    Text('')),
                                                                const DataCell(
                                                                    Text('')),
                                                                const DataCell(
                                                                    Text('')),
                                                                const DataCell(
                                                                    Text('')),
                                                                const DataCell(
                                                                    Text('')),
                                                                const DataCell(
                                                                    Text('')),
                                                                const DataCell(
                                                                    Text('')),
                                                                const DataCell(Text(
                                                                    '')), // Meal Penalty column
                                                                const DataCell(
                                                                    Text('')),
                                                                const DataCell(Text(
                                                                    'Grand Total',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .white,
                                                                        fontWeight:
                                                                            FontWeight.bold))),

                                                                DataCell(
                                                                  Obx(() => Text(
                                                                      '\$${grandTotalPO(scheduleController).toStringAsFixed(2)}',
                                                                      style: const TextStyle(
                                                                          color: Colors
                                                                              .white,
                                                                          fontWeight:
                                                                              FontWeight.bold))),
                                                                ),
                                                              ],
                                                            ),
                                                          ],
                                                          headingRowColor:
                                                              WidgetStateProperty
                                                                  .all(Colors
                                                                      .black),
                                                          dataRowColor:
                                                              WidgetStateProperty
                                                                  .all(Colors
                                                                      .black),
                                                          headingRowHeight:
                                                              50.0,
                                                          dataRowHeight: 50.0,
                                                          border: TableBorder(
                                                            horizontalInside:
                                                                const BorderSide(
                                                                    color: Colors
                                                                        .pink),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        10),
                                                          ),
                                                          columnSpacing: 24.0,
                                                        ),
                                                      ),
                                          ),
                                        ),
                                        const CustomText(
                                          text: "Scroll right to see more",
                                          textColor: whiteColor,
                                          textSize: 10,
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    );
                                  }
                                }),

                                SizedBox(
                                  height: 2.h,
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 5),
                                  margin: const EdgeInsets.only(bottom: 10),
                                  decoration: BoxDecoration(
                                      border: Border.all(color: pinkColor),
                                      borderRadius: BorderRadius.circular(5)),
                                  child: const Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                          child: CustomText(
                                        text: 'Payment Schedule',
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w500,
                                        textSize: 10,
                                      )),
                                      Expanded(
                                          child: CustomText(
                                        text:
                                            'Expect payment as early as fourteen (14) days and up to thirty (30) days from the date the PO is approved.',
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w500,
                                        textSize: 10,
                                      )),
                                    ],
                                  ),
                                ),
                                if (scheduleController
                                        .isCaliforniaEvent.value ||
                                    (sowDetailModel.eventDetails?.eventState ==
                                            "CA" ||
                                        sowDetailModel
                                                .eventDetails?.eventState ==
                                            "California"))
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 5),
                                    margin: const EdgeInsets.only(bottom: 10),
                                    decoration: BoxDecoration(
                                        border: Border.all(color: pinkColor),
                                        borderRadius: BorderRadius.circular(5)),
                                    child: const Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                            child: CustomText(
                                          text: 'California Compliance Notice:',
                                          textColor: whiteColor,
                                          fontWeight: FontWeight.w500,
                                          textSize: 10,
                                        )),
                                        Expanded(
                                            child: CustomText(
                                          text:
                                              'Services performed in California will be engaged and paid in compliance with California labor laws. Where applicable, individuals will be classified as W-2 employees and paid on a biweekly payroll schedule.',
                                          textColor: whiteColor,
                                          fontWeight: FontWeight.w500,
                                          textSize: 10,
                                        )),
                                      ],
                                    ),
                                  ),
                                if (sowDetailModel.contractorDetails
                                            ?.isGustoApproved !=
                                        true &&
                                    scheduleController.isFromSow.value)
                                  const CustomText(
                                    text:
                                        "This statement of work is only valid once you have been fully onboarded in HR. Please complete that process as soon as possible to secure this offer.",
                                    textColor: greenColor,
                                    textSize: 10,
                                    textAlign: TextAlign.center,
                                  ),
                                SizedBox(
                                  height: 2.h,
                                ),
                                SizedBox(
                                  height: 2.h,
                                ),
                                // for (var data in scheduleController.positionData)

                                reimbursementList(
                                    scheduleController.positionData),
                                SizedBox(
                                  height: 2.h,
                                ),
                                deductionsList(scheduleController.positionData),
                                SizedBox(
                                  height: 2.h,
                                ),
                                // generate pdf button
                                _isLoading
                                    ? const CupertinoActivityIndicator(
                                        color: whiteColor, radius: 12)
                                    : CustomButton(
                                        title: "Generate PDF",
                                        color: pinkColor,
                                        onTap: () {
                                          scheduleController.isFromSow.value
                                              ? generatePdfSOW()
                                              : generatePdfPO();
                                        },
                                      ),
                                SizedBox(
                                  height: 2.h,
                                ),
                                if (!scheduleController.isFromSow.value)
                                  Obx(
                                    () => (scheduleController
                                                .sowDetailModel.value.poStatus
                                                ?.toLowerCase() ==
                                            'approved')
                                        ? CustomText(
                                            text:
                                                "${userModel.contractorType == "w2" ? "TimeSheet" : "Purchase Order/TimeSheet"} is accepted by you",
                                            textColor: greenColor,
                                            fontWeight: FontWeight.w600,
                                          )
                                        : (scheduleController.sowDetailModel
                                                    .value.poStatus
                                                    ?.toLowerCase() ==
                                                'rejected')
                                            ? CustomText(
                                                text:
                                                    "${userModel.contractorType == "w2" ? "TimeSheet" : "Purchase Order/TimeSheet"} is rejected by you",
                                                textColor: redColor,
                                                fontWeight: FontWeight.w600,
                                              )
                                            : Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  CustomButton(
                                                    width: 45.w,
                                                    title: "Accept",
                                                    color: darkGreen,
                                                    onTap: () async {
                                                      UserModel userModel = Get
                                                              .find<Storage>()
                                                          .restoreUserData();
                                                      if (scheduleController
                                                          .isPORegenerated
                                                          .value) {
                                                        await scheduleController
                                                            .hitReGenStatusPOApi(
                                                                eventID:
                                                                    scheduleController
                                                                        .eventId
                                                                        .value,
                                                                contractorId:
                                                                    userModel
                                                                        .id!,
                                                                isFromReject:
                                                                    false);
                                                      } else {
                                                        scheduleController
                                                            .hitAcceptPOApi(
                                                                eventID:
                                                                    scheduleController
                                                                        .eventId
                                                                        .value,
                                                                contractorId:
                                                                    userModel
                                                                        .id!);
                                                      }
                                                    },
                                                  ),
                                                  CustomButton(
                                                    width: 45.w,
                                                    title: "Reject",
                                                    color: redColor,
                                                    onTap: () async {
                                                      UserModel userModel = Get
                                                              .find<Storage>()
                                                          .restoreUserData();

                                                      _showReasonDialog(
                                                          eventID:
                                                              scheduleController
                                                                  .eventId
                                                                  .value,
                                                          contractorId:
                                                              userModel.id);
                                                    },
                                                  ),
                                                ],
                                              ),
                                  ),
                                Obx(() =>
                                    scheduleController.isPORegenerated.value ==
                                                true &&
                                            scheduleController
                                                    .PoRegenStatus.value ==
                                                "Pending"
                                        ? CustomText(
                                            text:
                                                "${userModel.contractorType == "w2" ? "TimeSheet" : "Purchase Order/TimeSheet"} is regenerated",
                                            textColor: whiteColor,
                                            fontWeight: FontWeight.w600,
                                          )
                                        : const SizedBox.shrink()),
                                Obx(() => scheduleController
                                                .sowDetailModel.value.poStatus
                                                ?.toLowerCase() !=
                                            'approved' &&
                                        scheduleController
                                                .sowDetailModel.value.poStatus
                                                ?.toLowerCase() !=
                                            'rejected'
                                    ? CustomText(
                                        text:
                                            "${userModel.contractorType == "w2" ? "TimeSheet" : "Purchase Order/TimeSheet"} will be auto accepted within 48 hours.",
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w600,
                                        textSize: 10,
                                      )
                                    : const SizedBox.shrink()),

                                SizedBox(
                                  height: 2.h,
                                ),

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
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ));
  }

  String noteTextCondition() {
    final position = scheduleController.sowDetailModel.value.positionData;
    final reimbursement =
        scheduleController.sowDetailModel.value.reimbursements;
    final bool isTravelDayPresent =
        position != null && position.any((pos) => pos.traveldayDetails != null);

    final deduction = scheduleController.sowDetailModel.value.deductions;
    if (scheduleController.isFromSow.value == false &&
        position != null &&
        ((reimbursement != null && reimbursement.isNotEmpty) ||
            (deduction != null && deduction.isNotEmpty)) &&
        isTravelDayPresent) {
      return "Note: We have observed reimbursement/deducation and travel dates to view those refer PDF";
    } else if (scheduleController.isFromSow.value == false &&
        position != null &&
        ((reimbursement != null && reimbursement.isNotEmpty) ||
            (deduction != null && deduction.isNotEmpty))) {
      return "Note: We have observed reimbursement/deducation to view those refer PDF";
    } else if (position != null && isTravelDayPresent) {
      return "Note: We have observed travel dates to view those refer PDF ";
    } else {
      return "";
    }
  }

  double? hourFirstBreakSow(PositionDataModel model,
      double? hoursDifferenceBreak1, DateTime? break1, DateTime? break1In) {
    if (model.selectOption?.toLowerCase() == "1 hour walk away") {
      // 2. Check if times are TBD
      if (model.timeIn == "TBD" && model.timeOut == "TBD") {
        // Check if numberOfHours > 5
        if (model.numberOfHours != null && model.numberOfHours! > 5) {
          // Return 1 hour as first break
          hoursDifferenceBreak1 = 1.0;
        }
        // If numberOfHours <= 5, hoursDifferenceBreak1 remains null
      } else {
        // 3. Times are not TBD, calculate actual break difference
        if (break1 != null && break1In != null) {
          int differencebreak1 = break1In.difference(break1).inMilliseconds;
          int absoluteDifference1 = differencebreak1.abs();
          // Convert milliseconds to hours
          hoursDifferenceBreak1 = absoluteDifference1 / (1000 * 60 * 60);
        }
        // If break times are null, hoursDifferenceBreak1 remains null
      }
    }
    return hoursDifferenceBreak1;
  }

  double grandTotalSOW() {
    double total = 0.0;

    for (int index = 0;
        index < scheduleController.positionDataList.length;
        index++) {
      var model = scheduleController.positionDataList[index];

      // Get rate from controller or model
      num rate = model.updatedContractorRate ?? model.contractorRate ?? 0.0;

      // Calculate hours and overtime
      double hours = 0;
      double overT = 0;
      double overF = 0;
      bool afterFullTime = true;

      // Calculate break hours
      DateTime? break1 = DateTime.tryParse(model.firstBreak ?? "");
      DateTime? break1In = DateTime.tryParse(model.afterFirstBreakIn ?? "");
      double? hoursDifferenceBreak1;
      hoursDifferenceBreak1 =
          hourFirstBreakSow(model, hoursDifferenceBreak1, break1, break1In);

      // Calculate time difference
      if (model.timeIn != null && model.timeOut != null) {
        String timeIn = CustomWidgets.utcToTimezoneDateAndTime(
            model.timeIn!,
            scheduleController
                .sowDetailModel.value.eventDetails!.eventTimeZone!);
        String timeOut = CustomWidgets.utcToTimezoneDateAndTime(
            model.timeOut!,
            scheduleController
                .sowDetailModel.value.eventDetails!.eventTimeZone!);

        final timeDiffData = getDifferenceInHours(
          timeIn,
          timeOut,
          model.selectOption ?? "",
          terms: scheduleController.sowDetailModel.value.eventDetails?.terms!,
        );

        if (model.timeIn == "TBD" && model.timeOut == "TBD") {
          hours = model.numberOfHours?.toDouble() ?? 0;
        } else {
          hours = timeDiffData['timeDiff'] ?? 0;
        }
        afterFullTime = timeDiffData['afterFullTime'];
        overT = timeDiffData['overtime'] ?? 0.0;
        overF = timeDiffData['overtimeHalfDay'] ?? 0.0;
      }

      // Calculate estimate using the same methods as the table
      double estimate = 0.0;
      if (scheduleController.isCaliforniaEvent.value &&
          model.californiaContractorRate != null) {
        estimate = calculateCaliforniaEstimate(
            model,
            model.californiaContractorRate!,
            hours,
            overT,
            overF,
            hoursDifferenceBreak1);
      } else {
        estimate = calculateEstimate(
            model, rate.toDouble(), hours, overT, overF, hoursDifferenceBreak1);
      }

      total += estimate;
    }

    return total;
  }

/* old code(grandTotalSOW)
  double grandTotalSOW() {
    double total = 0.0;

    for (int index = 0;
        index < scheduleController.positionDataList.length;
        index++) {
      var model = scheduleController.positionDataList[index];

      num rate = model.updatedContractorRate ?? model.contractorRate ?? 0.0;

      double hours = 0;

      if (model.timeIn != null && model.timeOut != null) {
        hours = getDifferenceInHours(model.timeIn!, model.timeOut!);
      }
      if (hours <= 5) {
        hours = 5;
      } else if (hours > 5 && hours < 10) {
        hours = 10;
      }

      double otHours = 0.0;
      double dtHours = 0.0;

      if (hours > 10) {
        double extraHours = hours - 10;

        otHours = extraHours <= (model.terms?.overTimeHours ?? 2).toDouble()
            ? extraHours
            : (model.terms?.overTimeHours ?? 2).toDouble();

        dtHours = extraHours > (model.terms?.overTimeHours ?? 2).toDouble()
            ? extraHours - otHours
            : 0.0;
        hours = 10;
      }

      double otHoursRate = rate * 1.5 * otHours;
      double dtHoursRate = rate * 2 * dtHours;

      double totalCount = (rate * hours) + otHoursRate + dtHoursRate;

      total += totalCount;
    }
    return total;
  }
*/
  void generatePdfSOW() async {
    setState(() => _isLoading = true);
    try {
      await ApiService.downloadSowPDF(
        contractorId: userModel.id!,
        token: Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "",
        eventId: scheduleController.eventId.value,
        isAdmin: false,
        fileName:
            'SOW_${scheduleController.sowDetailModel.value.contractorDetails?.contractorName ?? ''}',
      );
      setState(() => _isLoading = false);
    } catch (e) {
      setState(() => _isLoading = false);
      // Handle error
    }
  }

  void generatePdfPO() async {
    setState(() => _isLoading = true);
    try {
      await ApiService.downloadPoPDF(
        contractorId: userModel.id!,
        token: Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "",
        eventId: scheduleController.eventId.value,
        fileName:
            '${scheduleController.sowDetailModel.value.eventDetails?.eventName ?? 'PO'}-PO',
      );
      setState(() => _isLoading = false);
    } catch (e) {
      setState(() => _isLoading = false);
      // Handle error
    }
  }

  double grandTotalPO(ScheduleController controller) {
    double subtotal = calculateSubtotal(controller);
    double reimbursementTotal = 0;
    double deductionTotal = 0;

    // Add reimbursement amounts
    controller.sowDetailModel.value.reimbursements?.forEach((expense) {
      if (expense.reImbursementStatus == "Accepted") {
        final amount =
            double.tryParse(expense.approvedAmount.toString()) ?? 0.0;
        reimbursementTotal += amount;
      }
    });

    // Subtract deduction amounts
    controller.sowDetailModel.value.deductions?.forEach((deduction) {
      final amount =
          double.tryParse(deduction.deductionAmount.toString()) ?? 0.0;
      deductionTotal += amount;
    });

    // Apply non-resident tax if applicable
    if (controller.sowDetailModel.value.contractorDetails?.contractorType
                ?.toLowerCase() ==
            "1099" &&
        controller.isCaliforniaEvent.value &&
        controller.isPoDeducted.value) {
      return subtotal - (subtotal * 0.07) + reimbursementTotal - deductionTotal;
    }

    return subtotal + reimbursementTotal - deductionTotal;
  }

  Map<String, double> getGroupedReimbursements(List<PositionDataModel> data) {
    final Map<String, double> groupedAmounts = {};

    for (var item in data) {
      for (var expense in item.reImbursement!) {
        if (expense.reImbursementType != null &&
            expense.reImbursementStatus == "Accepted") {
          final category = expense.reImbursementCategoryType ?? "Unknown";
          final amount =
              double.tryParse(expense.approvedAmount.toString()) ?? 0.0;
          groupedAmounts[category] = (groupedAmounts[category] ?? 0) + amount;
        }
      }
    }
    return groupedAmounts;
  }

  Map<String, dynamic> _calculatePositionTotal(
      PositionDataModel position, dynamic eventTimeZone, dynamic terms) {
    // Determine which rate to use
    final double rate;

    if (scheduleController.isCaliforniaEvent.value) {
      // For California events, use californiaContractorRate
      rate = position.californiaContractorRate?.toDouble() ??
          position.updatedContractorRate?.toDouble() ??
          position.contractorRate?.toDouble() ??
          0.0;
    } else {
      // For non-California events, use regular rate
      rate = position.updatedContractorRate?.toDouble() ??
          position.contractorRate?.toDouble() ??
          0.0;
    }

    bool isSplit = isClientAndConPosTermsDifferent(
      pos: position,
      isCalifornia: terms?.californiaContractorPO_SOW ?? false,
    );

    // Calculate break durations (keep existing break calculation code)
    double? hoursDifferenceBreak1;
    double? hoursDifferenceBreak2;
    if (isSplit) {
      DateTime? break1 = DateTime.tryParse(
          position.contractorFirstBreak ?? position.firstBreak ?? "");
      DateTime? break1In = DateTime.tryParse(
          position.contractorAfterFirstBreakIn ??
              position.afterFirstBreakIn ??
              "");
      DateTime? break2 = DateTime.tryParse(
          position.contractorSecondBreak ?? position.secondBreak ?? "");
      DateTime? break2In = DateTime.tryParse(
          position.contractorAfterSecondBreakIn ??
              position.afterSecondBreakIn ??
              "");
      if (break1 != null && break1In != null) {
        int differencebreak1 = break1In.difference(break1).inMilliseconds;
        int absoluteDifference1 = differencebreak1.abs();
        if (position.selectOption != "meal provided" &&
            position.selectOption != "NA") {
          hoursDifferenceBreak1 = absoluteDifference1 / (1000 * 60 * 60);
        }
      }

      if (break2 != null && break2In != null) {
        int differencebreak2 = break2In.difference(break2).inMilliseconds;
        int absoluteDifference2 = differencebreak2.abs();
        if (position.selectOption != "meal provided" &&
            position.selectOption != "NA") {
          hoursDifferenceBreak2 = absoluteDifference2 / (1000 * 60 * 60);
        }
      }
    } else {
      DateTime? break1 = DateTime.tryParse(position.firstBreak ?? "");
      DateTime? break1In = DateTime.tryParse(position.afterFirstBreakIn ?? "");
      DateTime? break2 = DateTime.tryParse(position.secondBreak ?? "");
      DateTime? break2In = DateTime.tryParse(position.afterSecondBreakIn ?? "");
      if (break1 != null && break1In != null) {
        int differencebreak1 = break1In.difference(break1).inMilliseconds;
        int absoluteDifference1 = differencebreak1.abs();
        if (position.selectOption != "meal provided" &&
            position.selectOption != "NA") {
          hoursDifferenceBreak1 = absoluteDifference1 / (1000 * 60 * 60);
        }
      }

      if (break2 != null && break2In != null) {
        int differencebreak2 = break2In.difference(break2).inMilliseconds;
        int absoluteDifference2 = differencebreak2.abs();
        if (position.selectOption != "meal provided" &&
            position.selectOption != "NA") {
          hoursDifferenceBreak2 = absoluteDifference2 / (1000 * 60 * 60);
        }
      }
    }

    // Use JS calculation for PO
    Map<String, dynamic> result;

    if (scheduleController.isCaliforniaEvent.value) {
      // California PO calculation using JS
      if (isSplit) {
        bool isFullDay = position.isFullDay ?? false;
        bool isHalfDay = (position.isHalfdayHours?.value ?? false)
            ? (position.positionTerms?.contractorHalfDayInc ??
                terms?.contractorHalfDayInc ??
                false)
            : false;
        bool isHourlyRate = position.positionTerms?.contractorHourlyRate ??
            terms?.contractorHourlyRate ??
            false;
        result = _jsService.calcEstimateForCaliforniaPO(
          halfDayHours: (isFullDay && !isHalfDay && !isHourlyRate) ? 0 : 5,
          halfDayHoursData: 5,
          fullDayHours: 8,
          overTimeHours: 4,
          appliedRate: rate,
          travelDays: position.traveldayDetails,
          isClient: false,
          timeIn: position.contractorActualStart ?? position.timeIn,
          timeOut: position.contractorActualEnd ?? position.timeOut,
          eventTimezone: eventTimeZone,
          numberOfHours: position.numberOfHours?.toDouble(),
          isHalfDay: isHalfDay,
          isHourlyRate: isHourlyRate,
          firstBreak: hoursDifferenceBreak1?.toInt() ?? 0,
          secondBreak: hoursDifferenceBreak2?.toInt() ?? 0,
          givenOt: (position.contractorOT?.toString().isEmpty ?? true)
              ? "0"
              : position.contractorOT.toString(),
          givenDt: (position.contractorDT?.toString().isEmpty ?? true)
              ? "0"
              : position.contractorDT.toString(),
          givenMOt:
              (position.contractorActualMidnightOT?.toString().isEmpty ?? true)
                  ? "0"
                  : position.contractorActualMidnightOT.toString(),
          isFullDayPos:
              (isFullDay && !isHalfDay && !isHourlyRate) ? true : false,
        );
      } else {
        bool isFullDay = position.isFullDay ?? false;
        bool isHalfDay = (position.isHalfdayHours?.value ?? false)
            ? (position.positionTerms?.contractorHalfDayInc ??
                terms?.contractorHalfDayInc ??
                false)
            : false;
        bool isHourlyRate = position.positionTerms?.contractorHourlyRate ??
            terms?.contractorHourlyRate ??
            false;
        result = _jsService.calcEstimateForCaliforniaPO(
          halfDayHours: (isFullDay && !isHalfDay && !isHourlyRate) ? 0 : 5,
          halfDayHoursData: 5,
          fullDayHours: 8,
          overTimeHours: 4,
          appliedRate: rate,
          travelDays: position.traveldayDetails,
          isClient: false,
          timeIn: position.actualStart ?? position.timeIn,
          timeOut: position.actualEnd ?? position.timeOut,
          eventTimezone: eventTimeZone,
          numberOfHours: position.numberOfHours?.toDouble(),
          isHalfDay: isHalfDay,
          isHourlyRate: isHourlyRate,
          firstBreak: hoursDifferenceBreak1?.toInt() ?? 0,
          secondBreak: hoursDifferenceBreak2?.toInt() ?? 0,
          givenOt: (position.oT?.toString().isEmpty ?? true)
              ? "0"
              : position.oT.toString(),
          givenDt: (position.dT?.toString().isEmpty ?? true)
              ? "0"
              : position.dT.toString(),
          givenMOt: (position.actualMidnightOT?.toString().isEmpty ?? true)
              ? "0"
              : position.actualMidnightOT.toString(),
          isFullDayPos:
              (isFullDay && !isHalfDay && !isHourlyRate) ? true : false,
        );
      }
    } else {
      if (isSplit) {
        // Use contractor values when available for non-California
        bool isFullDay = position.isFullDay ?? false;
        bool isHalfDay = (position.isHalfdayHours?.value ?? false)
            ? (position.positionTerms?.contractorHalfDayInc ??
                terms?.contractorHalfDayInc ??
                false)
            : false;
        bool isHourlyRate = position.positionTerms?.contractorHourlyRate ??
            terms?.contractorHourlyRate ??
            false;
        result = _jsService.calcEstimateForPO(
          halfDayHours: (isFullDay && !isHalfDay && !isHourlyRate)
              ? 0
              : (position.positionTerms?.termsForContractor ?? false)
                  ? position.positionTerms?.halfDayHours
                  : terms?.halfDayHours,
          halfDayHoursData:
              (position.positionTerms?.termsForContractor ?? false)
                  ? position.positionTerms?.halfDayHours
                  : terms?.halfDayHours,
          fullDayHours: (position.positionTerms?.termsForContractor ?? false)
              ? position.positionTerms?.fullDayHours
              : terms?.fullDayHours,
          overTimeHours: (position.positionTerms?.termsForContractor ?? false)
              ? position.positionTerms?.overTimeHours
              : terms?.overTimeHours,
          appliedRate: rate,
          travelDays: position.traveldayDetails,
          isClient: false,
          timeIn: position.contractorActualStart ?? position.timeIn,
          timeOut: position.contractorActualEnd ?? position.timeOut,
          eventTimezone: eventTimeZone,
          numberOfHours: position.numberOfHours?.toDouble(),
          isHalfDay: isHalfDay,
          isHourlyRate: isHourlyRate,
          firstBreak: hoursDifferenceBreak1?.toInt() ?? 0,
          secondBreak: hoursDifferenceBreak2?.toInt() ?? 0,
          givenOt: (position.contractorOT?.toString().isEmpty ?? true)
              ? "0"
              : position.contractorOT.toString(),
          givenDt: (position.contractorDT?.toString().isEmpty ?? true)
              ? "0"
              : position.contractorDT.toString(),
          givenMOt:
              (position.contractorActualMidnightOT?.toString().isEmpty ?? true)
                  ? "0"
                  : position.contractorActualMidnightOT.toString(),
        );
      } else {
        // Use regular values when contractor values not available
        bool isFullDay = position.isFullDay ?? false;
        bool isHalfDay = (position.isHalfdayHours?.value ?? false)
            ? (position.positionTerms?.contractorHalfDayInc ??
                terms?.contractorHalfDayInc ??
                false)
            : false;
        bool isHourlyRate = position.positionTerms?.contractorHourlyRate ??
            terms?.contractorHourlyRate ??
            false;
        result = _jsService.calcEstimateForPO(
          halfDayHours: (isFullDay && !isHalfDay && !isHourlyRate)
              ? 0
              : (position.positionTerms?.termsForContractor ?? false)
                  ? position.positionTerms?.halfDayHours
                  : terms?.halfDayHours,
          halfDayHoursData:
              (position.positionTerms?.termsForContractor ?? false)
                  ? position.positionTerms?.halfDayHours
                  : terms?.halfDayHours,
          fullDayHours: (position.positionTerms?.termsForContractor ?? false)
              ? position.positionTerms?.fullDayHours
              : terms?.fullDayHours,
          overTimeHours: (position.positionTerms?.termsForContractor ?? false)
              ? position.positionTerms?.overTimeHours
              : terms?.overTimeHours,
          appliedRate: rate,
          travelDays: position.traveldayDetails,
          isClient: false,
          timeIn: position.actualStart ?? position.timeIn,
          timeOut: position.actualEnd ?? position.timeOut,
          eventTimezone: eventTimeZone,
          numberOfHours: position.numberOfHours?.toDouble(),
          isHalfDay: isHalfDay,
          isHourlyRate: isHourlyRate,
          firstBreak: hoursDifferenceBreak1?.toInt() ?? 0,
          secondBreak: hoursDifferenceBreak2?.toInt() ?? 0,
          givenOt: (position.oT?.toString().isEmpty ?? true)
              ? "0"
              : position.oT.toString(),
          givenDt: (position.dT?.toString().isEmpty ?? true)
              ? "0"
              : position.dT.toString(),
          givenMOt: (position.actualMidnightOT?.toString().isEmpty ?? true)
              ? "0"
              : position.actualMidnightOT.toString(),
        );
      }
    }
    var mealHours = 0.0;
    // Calculate meal penalty
    if (isSplit) {
      mealHours = double.tryParse(position.contractorMealPenaltyHours ??
              position.mealPenaltyHours ??
              "0") ??
          0.0;
    } else {
      mealHours = double.tryParse(
              position.mealPenaltyHours ?? position.mealPenaltyHours ?? "0") ??
          0.0;
    }
    final mealPenalty = mealHours * rate * 1.5;

    // Add meal penalty to estimate
    final totalEstimate = (result["estimate"] ?? 0.0) + mealPenalty;

    return {
      "estimate": totalEstimate,
      "posname": position.positionName,
      "ftHour": result["ftHours"] ?? 0.0,
      "otHour": result["otHours"] ?? 0.0,
      "dtHours": result["dtHours"] ?? 0.0,
      "motHours": result["overT"] ?? 0.0,
      "travelAmount": result["travelAmount"] ?? 0.0,
      "totalHours": result["totalHours"] ?? 0.0,
    };
  }

  String formatPhoneNumber(String phoneNumber) {
    if (phoneNumber.length == 10) {
      return '(${phoneNumber.substring(0, 3)}) ${phoneNumber.substring(3, 6)}-${phoneNumber.substring(6)}';
    } else {
      return phoneNumber;
    }
  }

/*
  double getDifferenceInHours(String start, String end) {
    final DateTime startTime = DateTime.parse(start);
    final DateTime endTime = DateTime.parse(end);
    final Duration difference = endTime.difference(startTime);
    return difference.inHours.toDouble() +
        difference.inMinutes.remainder(60) / 60.0;
  }
*/

  Map<String, dynamic> getDifferenceInHours(
    String utcDate1,
    String utcDate2,
    String WA, {
    Terms? terms,
  }) {
    try {
      // 1. Validate inputs.
      if (utcDate1.isEmpty || utcDate2.isEmpty || WA.isEmpty) {
        throw Exception("Missing required inputs");
      }

      // 2. Parse the UTC date strings.
      DateTime? date1 = DateTime.tryParse(utcDate1);
      DateTime? date2 = DateTime.tryParse(utcDate2);
      if (date1 == null || date2 == null) {
        throw Exception("Invalid date format");
      }

      // 3. Adjust if date2 is before date1 (overnight shift adjustment).
      if (!date2.isAfter(date1)) {
        // If date2 is before or exactly equal to date1, add one day
        date2 = date2.add(const Duration(days: 1));
      }

      // 4. Calculate the total time difference in hours.
      int differenceInMs = date2.difference(date1).inMilliseconds;
      double totalHours = differenceInMs / (1000 * 60 * 60);
      double timeDiff = double.parse(totalHours.toStringAsFixed(2));

      // 5. Determine the "full day" end time.
      // Convert the full day threshold (in hours) into milliseconds.
      int fullDayMilliseconds = (terms?.fullDayHours)! * 60 * 60 * 1000;
      // Use whichever comes first: date1 + fullDay or date2.
      DateTime candidateFullDay =
          date1.add(Duration(milliseconds: fullDayMilliseconds));
      DateTime fullTimeEnd =
          candidateFullDay.isBefore(date2) ? candidateFullDay : date2;

      // 6. Determine the overtime window (midnight to 8 AM).
      // Decide which day's midnight to use: if the shift is at least 24 hours,
      // use the day of date1; otherwise, use the day of date2.
      const int dayInMs = 24 * 60 * 60 * 1000;
      DateTime midnight;
      if (date2.difference(date1).inMilliseconds >= dayInMs) {
        midnight = DateTime(date1.year, date1.month, date1.day);
      } else {
        midnight = DateTime(date2.year, date2.month, date2.day);
      }
      DateTime midnightTo6amStart = midnight;
      DateTime midnightTo6amEnd = midnight.add(const Duration(hours: 6));

      // 7. Calculate the effective overlap between the shift and the overtime window.
      // In the JavaScript version, the end of the overlap is taken as the earlier of
      // midnight+8 hours and fullTimeEnd.
      DateTime overlapStart =
          date1.isAfter(midnightTo6amStart) ? date1 : midnightTo6amStart;
      DateTime overlapEnd = fullTimeEnd.isBefore(midnightTo6amEnd)
          ? fullTimeEnd
          : midnightTo6amEnd;

      double overtimeHours = 0.0;
      if (overlapEnd.isAfter(overlapStart)) {
        overtimeHours = overlapEnd.difference(overlapStart).inMilliseconds /
            (1000 * 60 * 60);
        overtimeHours = double.parse(overtimeHours.toStringAsFixed(2));
      }

      // 8. Determine if the shift is "after full time"
      // (i.e. the full-time period ends before the overtime window begins).
      bool afterFullTime = false;

      if (fullTimeEnd.hour <= midnightTo6amStart.hour) {
        afterFullTime = true;
      }

      return {
        "timeDiff": timeDiff,
        "afterFullTime": afterFullTime,
        "overtime": overtimeHours,
      };
    } catch (error) {
      // In case of any error, return safe defaults.
      return {
        "timeDiff": null,
        "afterFullTime": true,
        "overtime": 0.00,
      };
    }
  }

  double calcEstimate(
      Map<String, double> terms, double appliedRate, double timeDiff) {
    final double halfDay = terms['halfDay'] ?? 0;
    final double fullDay = terms['fullDay'] ?? 0;
    final double overTime = terms['overTime'] ?? 0;

    double estimate = 0;

    if (halfDay == 0 && fullDay == 0 && overTime == 0) {
      return 0;
    }

    if (timeDiff <= halfDay) {
      estimate = appliedRate * halfDay;
    } else if (timeDiff <= fullDay) {
      estimate = appliedRate * fullDay;
    } else if (timeDiff <= fullDay + overTime) {
      estimate =
          appliedRate * fullDay + (timeDiff - fullDay) * (appliedRate * 1.5);
    } else {
      estimate = appliedRate * fullDay +
          overTime * (appliedRate * 1.5) +
          (timeDiff - fullDay - overTime) * (appliedRate * 2);
    }

    return estimate;
  }

  double calculateSubtotal(ScheduleController controller) {
    double total = 0;

    for (final model in controller.positionData) {
      final positionTotal = _calculatePositionTotal(
          model,
          controller.sowDetailModel.value.eventDetails?.eventTimeZone ?? "UTC",
          controller.sowDetailModel.value.eventDetails?.terms);

      final double estimate = positionTotal['estimate'] ?? 0;
      total += estimate;
    }

    return total;
  }

// Widget to display grouped reimbursements
  Widget reimbursementList(List<PositionDataModel> data) {
    List<ReimbursementModel> reImbursement =
        scheduleController.sowDetailModel.value.reimbursements ?? [];
    PositionDataModel positionsDetails = PositionDataModel();
    ContractorDetails contractorDetails =
        scheduleController.sowDetailModel.value.contractorDetails!;
    // Grouping reimbursements by type
    final Map<String, int> groupedData = {};
    final Map<String, String> groupedIds = {};

    for (var item in data) {
      // for (var expense in item.reImbursement!) {
      //   if (expense.reImbursementType != null &&
      //       expense.reImbursementStatus == "Accepted") {
      //     groupedData[expense.reImbursementType!] =
      //         (groupedData[expense.reImbursementType!] ?? 0) + 1;
      //     groupedIds[expense.id!] = expense.id!;
      //   }
      // }
      // reImbursement.addAll(item.reImbursement!
      //     .where((expense) => expense.reImbursementStatus == "Accepted"));
      positionsDetails = item;
    }

    // final bool isEmpty = groupedData.isEmpty;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        border: Border.all(color: pinkColor),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CustomText(
            text: "Reimbursable Expenses: ",
            textColor: whiteColor,
            fontWeight: FontWeight.w500,
            textSize: 12,
          ),
          SizedBox(
            width: 8.w,
          ),
          reImbursement.isEmpty
              ? const CustomText(
                  text: "N/A",
                  textColor: whiteColor,
                  fontWeight: FontWeight.w500,
                  textSize: 12,
                )
              : Expanded(
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: reImbursement.map((expense) {
                      return GestureDetector(
                        onTap: () async {
                          Get.toNamed(Routes.adminReimbursementSOW, arguments: {
                            'reimbursementData': reImbursement,
                            "positionData": positionsDetails,
                            "ConractorData": contractorDetails,
                            "sessionId": scheduleController.sessionId.value,
                            "eventId": scheduleController.eventId.value,
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: pinkColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            "${expense.expanseDate} - ${expense.reImbursementCategoryType} - \$${expense.approvedAmount}",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                )
        ],
      ),
    );

    // return Container(
    //   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    //   margin: const EdgeInsets.only(bottom: 10),
    //   decoration: BoxDecoration(
    //     border: Border.all(color: pinkColor),
    //     borderRadius: BorderRadius.circular(5),
    //   ),
    //   child: Column(
    //     crossAxisAlignment: CrossAxisAlignment.start,
    //     children: [
    //       if (!isEmpty)
    //         ...groupedData.entries.map((entry) {
    //           return Padding(
    //             padding: const EdgeInsets.symmetric(vertical: 8.0),
    //             child: Row(
    //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
    //               children: [
    //                 Text(
    //                   "${entry.key}:",
    //                   style: const TextStyle(
    //                     color: Colors.white,
    //                     fontSize: 16,
    //                     fontWeight: FontWeight.bold,
    //                   ),
    //                 ),
    //                 Container(
    //                   padding: const EdgeInsets.symmetric(
    //                       horizontal: 12, vertical: 6),
    //                   decoration: BoxDecoration(
    //                     color: Colors.cyanAccent,
    //                     borderRadius: BorderRadius.circular(8),
    //                   ),
    //                   child: Text(
    //                     "${entry.value}",
    //                     style: const TextStyle(
    //                       color: Colors.black,
    //                       fontSize: 14,
    //                       fontWeight: FontWeight.bold,
    //                     ),
    //                   ),
    //                 ),
    //               ],
    //             ),
    //           );
    //         }),
    //       const SizedBox(height: 16),
    //       if (isEmpty)
    //         Row(
    //           crossAxisAlignment: CrossAxisAlignment.start,
    //           children: [
    //             const CustomText(
    //               text: "Reimbursable Expenses: ",
    //               textColor: whiteColor,
    //               fontWeight: FontWeight.w500,
    //               textSize: 12,
    //             ),
    //             SizedBox(
    //               width: 8.w,
    //             ),
    //             const CustomText(
    //               text: "N/A",
    //               textColor: whiteColor,
    //               fontWeight: FontWeight.w500,
    //               textSize: 12,
    //             ),
    //           ],
    //         )
    //       else
    //         const CustomText(
    //           text: "Reimbursable Expenses: ",
    //           textColor: whiteColor,
    //           fontWeight: FontWeight.w500,
    //           textSize: 12,
    //         ),
    //       const SizedBox(height: 12),
    //       if (!isEmpty)
    //         Wrap(
    //           spacing: 10,
    //           runSpacing: 10,
    //           children: groupedIds.entries.map((expense) {
    //             return GestureDetector(
    //               onTap: () async {
    //                 Get.toNamed(Routes.adminReimbursementSOW, arguments: {
    //                   'reimbursementData': reImbursement,
    //                   "positionData": positionsDetails,
    //                   "ConractorData": contractorDetails,
    //                   "sessionId": scheduleController.sessionId.value,
    //                   "eventId": scheduleController.eventId.value,
    //                 });
    //               },
    //               child: Container(
    //                 padding:
    //                     const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    //                 decoration: BoxDecoration(
    //                   color: pinkColor,
    //                   borderRadius: BorderRadius.circular(8),
    //                 ),
    //                 child: Text(
    //                   expense.key,
    //                   style: const TextStyle(
    //                     color: Colors.white,
    //                     fontSize: 12,
    //                     fontWeight: FontWeight.w500,
    //                   ),
    //                 ),
    //               ),
    //             );
    //           }).toList(),
    //         )
    //     ],
    //   ),
    // );
  }

  Widget deductionsList(List<PositionDataModel> data) {
    List<DeductionModel> deductions =
        scheduleController.sowDetailModel.value.deductions ?? [];
    PositionDataModel positionsDetails = PositionDataModel();
    ContractorDetails contractorDetails =
        scheduleController.sowDetailModel.value.contractorDetails!;
    // Grouping reimbursements by type
    final Map<String, int> groupedData = {};
    final Map<String, String> groupedIds = {};

    for (var item in data) {
      // for (var expense in item.reImbursement!) {
      //   if (expense.reImbursementType != null &&
      //       expense.reImbursementStatus == "Accepted") {
      //     groupedData[expense.reImbursementType!] =
      //         (groupedData[expense.reImbursementType!] ?? 0) + 1;
      //     groupedIds[expense.id!] = expense.id!;
      //   }
      // }
      // reImbursement.addAll(item.reImbursement!
      //     .where((expense) => expense.reImbursementStatus == "Accepted"));
      positionsDetails = item;
    }

    // final bool isEmpty = groupedData.isEmpty;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        border: Border.all(color: pinkColor),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CustomText(
            text: "Deductions: ",
            textColor: whiteColor,
            fontWeight: FontWeight.w500,
            textSize: 12,
          ),
          SizedBox(
            width: 8.w,
          ),
          deductions.isEmpty
              ? const CustomText(
                  text: "N/A",
                  textColor: whiteColor,
                  fontWeight: FontWeight.w500,
                  textSize: 12,
                )
              : Expanded(
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: deductions.map((expense) {
                      return GestureDetector(
                        onTap: () async {
                          //                      Routes.deductionDetailScreen,
                          // arguments: {
                          //   'contractorName': contractor?.contractorName ?? '',
                          //   'contractorId': contractor?.id ?? '',
                          //   'eventId': adminSowAndPoController.eventId.value,
                          //   'positionId': null,
                          //   'deductions': contractorDeductions,
                          // },
                          Get.toNamed(Routes.deductionDetailScreen, arguments: {
                            'contractorName':
                                contractorDetails.contractorName ?? '',
                            'contractorId': contractorDetails.id ?? '',
                            'eventId': adminSowAndPoController.eventId.value,
                            'positionId': null,
                            'deductions': deductions,
                            'fromContractor': true
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: pinkColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            "${expense.deductionCategoryType} - \$${expense.deductionAmount}",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                )
        ],
      ),
    );
  }

  void _showReasonDialog({eventID, contractorId}) {
    // TextEditingController controller = TextEditingController();

    scheduleController.reasonController.clear();
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          height: 38.h,
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              const CustomText(
                text: "Reason for the changes",
                textColor: whiteColor,
              ),
              SizedBox(
                height: 2.h,
              ),
              CustomTextField(
                controller: scheduleController.reasonController,
                heading: "Please enter your reason:",
                hintText: "State your reason here, within 200 characters",
                maxLines: 4,
              ),
              SizedBox(
                height: 2.5.h,
              ),
              Row(
                children: [
                  Expanded(
                      child: CustomButton(
                          onTap: () async {
                            if (scheduleController.reasonController.text
                                .trim()
                                .isEmpty) {
                              CustomWidgets.errorSnackBar(
                                  content: "Reason is Required");
                              return;
                            } else {
                              Get.back();
                              if (scheduleController.isPORegenerated.value) {
                                await scheduleController.hitReGenStatusPOApi(
                                    eventID: eventID,
                                    contractorId: contractorId,
                                    isFromReject: true);
                              } else {
                                scheduleController.hitRejectPOApi(
                                    eventID: eventID,
                                    contractorId: contractorId);
                              }

                              // hitAddLogHoursApi(model, isEdited);
                            }
                          },
                          color: pinkColor,
                          title: "Save")),
                  SizedBox(
                    width: 2.w,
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

  bool isClientAndConPosTermsDifferent({
    required pos,
    bool isCalifornia = false,
  }) {
    if (isCalifornia) {
      return true;
    }
    final termsForContractor =
        isCalifornia ? false : (pos.positionTerms?.termsForContractor ?? false);
    return (pos.positionTerms?.termsForClient ?? false) != termsForContractor ||
        (pos.positionTerms?.clientHourlyRate ?? false) !=
            (pos.positionTerms?.contractorHourlyRate ?? false) ||
        (pos.positionTerms?.clientHalfDayInc ?? false) !=
            (pos.positionTerms?.contractorHalfDayInc ?? false);
  }
}
