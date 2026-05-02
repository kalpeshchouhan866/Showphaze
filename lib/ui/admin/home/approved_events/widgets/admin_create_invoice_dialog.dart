import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
// import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:share_plus/share_plus.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/configured_estimate_model.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_and_positions_controller.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_controller.dart';
import 'package:showphaze/utils/calculator.dart';
import 'package:showphaze/ui/admin/home/estimate/widgets/dialouge.dart';
import 'package:showphaze/ui/admin/home/estimate/widgets/send_client_estimate_with_email_dialog.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_dropdown.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/phone_formatter.dart';
import 'package:sizer/sizer.dart';
import 'package:pdf/widgets.dart' as pw;

final PdfColor pinkPdfColor = PdfColor.fromHex('#D175B6');
final PdfColor whitePdfColor = PdfColor.fromHex('#ffffff');

void adminCreateInvoiceDialog(
    EventData eventData,
    List<SessionData> sessionData,
    ContactInformationData contactInformationData,
    Client client,
    ) {
  AdminApprovedEventAndPositionsController controller =
      Get.put(AdminApprovedEventAndPositionsController());
  AdminApprovedEventController adminApprovedEventController =
      Get.put(AdminApprovedEventController());
  // Add this controller here, outside showDialog/builder:
  final TextEditingController poNumberController = TextEditingController(
    text: adminApprovedEventController.currentConfig?.PONumber ?? "",
  );
  String invoicePoNumber =
      adminApprovedEventController.currentConfig?.PONumber ?? "";

  UserModel? userModel = Get.find<Storage>().restoreUserData();
  final ScrollController scrollController = ScrollController();
  // int count = 1;
// Calculate totals first
  WidgetsBinding.instance.addPostFrameCallback((_) {
    scrollController
        .animateTo(
      50, // Small scroll distance for dialog
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    )
        .then((_) {
      scrollController.animateTo(
        0, // Scroll back to start
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });
  });
  showDialog(
      context: Get.context!,
      builder: (_) {
        return Obx(() {
          final currentSessionIds =
              adminApprovedEventController.currentConfig?.sessionId ?? [];
          adminApprovedEventController.selectedInvoiceType.value =
              adminApprovedEventController.currentConfig?.invoiceType ??
                  "perPosition";

          final filteredSessions = sessionData
                  .where((session) => currentSessionIds.contains(session.sId))
                  .toList() ??
              [];
          double subtotalAmount = (filteredSessions.fold(
              0.0,
              (sum, session) =>
                  sum +
                  (controller.sessionPositions[session.sId]?.fold(
                          0.0,
                          (s, p) =>
                              s! +
                              _calculatePositionTotal(
                                  p,
                                  controller.newRequestDetailModel.value
                                      .eventData)) ??
                      0.0)));
          double reimbursementTotal = adminApprovedEventController
              .reimbursementAmountList
              .where((element) => filteredSessions
                  .any((session) => session.sId == element.sessionId))
              .expand((element) => element.reimbursements ?? [])
              .fold(0.0, (sum, r) => sum + (r.totalApprovedAmount ?? 0.0));
          double vatAmount =
              (subtotalAmount * eventData.tax!.taxValue!.toDouble()) / 100.0;

          double grandTotal = subtotalAmount + reimbursementTotal + vatAmount;

          return Dialog(
            insetPadding: EdgeInsets.zero,
            backgroundColor: Colors.black,
            child: Container(
              width: double.infinity,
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
                    // Image.asset(
                    //   'assets/images/ic_splash_logo.png',
                    //   height: 5.h,
                    // ),
                    const CustomText(
                      text: "Invoice",
                      textColor: whiteColor,
                      textSize: 12,
                    ),
                    SizedBox(
                      height: 1.5.h,
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Obx(() {
                            final configs = adminApprovedEventController
                                    .submittedConfiguredEstimateModel
                                    .value
                                    .configurations ??
                                [];

                            final reorderedConfigs = [
                              ...configs.where(
                                  (c) => c.estimateName == "Event Estimate"),
                              ...configs.where(
                                  (c) => c.estimateName != "Event Estimate"),
                            ];

                            adminApprovedEventController
                                .submittedConfiguredEstimateModel
                                .value
                                .configurations = reorderedConfigs;

                            return Flexible(
                              child: Container(
                                // height: 5.4.h,

                                padding: const EdgeInsets.all(0),
                                decoration: BoxDecoration(
                                    border:
                                        Border.all(color: pinkColor, width: 2),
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
                                  onTap: (index) {
                                    adminApprovedEventController
                                        .updateTabIndex(index);
                                    // Update PO Number field for the new config
                                    final poNumber =
                                        adminApprovedEventController
                                                .currentConfig?.PONumber ??
                                            "";
                                    poNumberController.text = poNumber;
                                    // Update invoice number for the new config
                                    invoicePoNumber =
                                        adminApprovedEventController
                                                .currentConfig?.PONumber ??
                                            "";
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
                                  controller: adminApprovedEventController
                                      .configuredEstimateTabController,
                                  tabs: reorderedConfigs.map((config) {
                                        final index = configs.indexOf(config);
                                        final isSelected =
                                            adminApprovedEventController
                                                    .selectedConfigIndex
                                                    .value ==
                                                index;

                                        return Tab(
                                          child: Container(
                                            padding: const EdgeInsets.all(0),
                                            child: CustomText(
                                              text: 
                                              config.estimateName ==
                                                      "Event Estimate"
                                                  ? "Event Invoice"
                                                  : config.estimateName ?? "",
                                              textColor:
                                                  // adminApprovedEventController
                                                  //             ?.selectedConfigIndex
                                                  //             .value ==
                                                  //         adminApprovedEventController
                                                  //             ?.submittedConfiguredEstimateModel
                                                  //             .value
                                                  //             ?.configurations
                                                  //             ?.indexOf(config)
                                                  // ?
                                                  whiteColor,
                                              // : adminApprovedEventController
                                              //     ?.getTabColor(config),
                                              textSize: 12,
                                            ),
                                          ),
                                        );
                                      }).toList() ??
                                      [], // if configurations is null, fallback to empty list
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Obx(() {
                          return MappedDropdownButton(
                            valueDisplayMap: const {
                              'perDay': 'Per Day',
                              'perPosition': 'Per Position',
                              'hideSubTotal': 'Hide Subtotal',
                            },
                            onValueChanged: (value) async {
                              if (value == null) return;
                              adminApprovedEventController
                                  .selectedInvoiceType.value = value;

                              final configId = adminApprovedEventController
                                  .currentConfig?.id;
                              final eventId = eventData.sId;
                              if (configId == null || eventId == null) return;

                              await adminApprovedEventController
                                  .updateConfigureInvoiceType(
                                configurationId: configId,
                                config: adminApprovedEventController
                                        .currentConfig ??
                                    Configuration(),
                                eventId: eventId,
                                invoiceType: value,
                              );
                            },
                            selectedKey: adminApprovedEventController
                                .selectedInvoiceType.value,
                            placeholderText: "Sub Total",
                            outlineWidth: 1,
                            width: MediaQuery.of(Get.context!).size.width * 0.6,
                            labelText: 'Sub Total',
                          );
                        }),
                        InkWell(
                          onTap: () async {
                            await adminApprovedEventController
                                .hitGetAllSubmittedInvoiceApi(
                                    eventData.sId, true, true)
                                .then((value) => {
                                      if (value == true)
                                        {
                                          EstimateBoxes
                                              .showHistoryInvoiceDialog(
                                                  Get.context!,
                                                  adminApprovedEventController
                                                      .getAllGeneratedInvoices,
                                                  controller,
                                                  true)
                                        }
                                    });
                          },
                          child: Container(
                            alignment: Alignment.center,
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: pinkColor,
                            ),
                            child: Icon(
                              Icons.history,
                              color: whiteColor,
                              size: 3.5.h,
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(
                      height: 1.5.h,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              infoTitleValue('Date: ', "Feb 5, 2025"),
                              infoTitleValue('Recipient: ',
                                  "${contactInformationData.company?.isNotEmpty == true ? contactInformationData.company : '${contactInformationData.firstName} ${contactInformationData.lastName}'}"),
                              infoTitleValue('Event: ',
                                  "${eventData.eventName} - ${eventData.eventVenue}"),
                              // --- PO Number field as per image ---
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  const CustomText(
                                    text: 'PO Number: ',
                                    textColor: Colors.lightBlueAccent,
                                    textSize: 9,
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Container(
                                      height: 28,
                                      alignment: Alignment.centerLeft,
                                      decoration: BoxDecoration(
                                        color: Colors.transparent,
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(
                                            color: Colors.pink.shade100
                                                .withOpacity(0.2)),
                                      ),
                                      child: TextFormField(
                                        textAlignVertical:
                                            TextAlignVertical.center,
                                            keyboardType: TextInputType.number,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        controller: poNumberController,
                                        onFieldSubmitted: (value) async {
                                          final enteredPONumber = value.trim();
                                          if (enteredPONumber.isNotEmpty &&
                                              enteredPONumber !=
                                                  (adminApprovedEventController
                                                          .currentConfig
                                                          ?.PONumber ??
                                                      "")) {
                                            await adminApprovedEventController
                                                .editEstimatePONumber(
                                              configurationId:
                                                  adminApprovedEventController
                                                          .currentConfig?.id ??
                                                      "",
                                              invoicePONumber: enteredPONumber,
                                            );
                                            // Update local config value
                                            adminApprovedEventController
                                                .currentConfig
                                                ?.PONumber = enteredPONumber;
                                          }
                                        },
                                        decoration: InputDecoration(
                                          isDense: true,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 6,
                                                  horizontal:
                                                      12), // Adjust as needed

                                          hintText: '#000000',
                                          hintStyle: const TextStyle(
                                            color: Colors.grey,
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(4),
                                            borderSide: const BorderSide(
                                                color: pinkColor, width: 1),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(4),
                                            borderSide: const BorderSide(
                                                color: pinkColor, width: 1),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(4),
                                            borderSide: const BorderSide(
                                                color: pinkColor, width: 2),
                                          ),
                                          fillColor: Colors.transparent,
                                          filled: true,
                                        ),
                                        onChanged: (val) {
                                          adminApprovedEventController
                                              .currentConfig?.PONumber = val;
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              infoTitleValue('Email: ',
                                  contactInformationData.email ?? "N/A"),
                              infoTitleValue(
                                  'Phone: ',
                                  CustomWidgets.formatMobileNumber(
                                      contactInformationData.mobile)),
                            ],
                          ),
                        ),
                        Expanded(
                            child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Image.asset(
                              'assets/images/ic_splash_logo.png',
                              height: 5.h,
                              fit: BoxFit.contain,
                            ),
                            const CustomText(
                              text:
                                  '1801 E 51st Street STE 365-266\nAustin, TX 78723\n(512) 365-0440\ninvoices@showphaze.com',
                              textAlign: TextAlign.end,
                              textColor: whiteColor,
                              textSize: 10,
                            ),
                          ],
                        )),
                      ],
                    ),
                    SizedBox(height: 1.h),
                    const Center(
                        child: CustomText(
                      text: "Invoice",
                      textSize: 14,
                      textColor: Colors.lightBlueAccent,
                      fontWeight: FontWeight.bold,
                    )),
                    const Divider(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const CustomText(
                          text: "Scroll right to see more",
                          textColor: whiteColor,
                          textSize: 10,
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 0.5.h),
                        Stack(
                          children: [
                            ScrollbarTheme(
                              data: ScrollbarThemeData(
                                interactive:
                                    true, // Allow dragging the scrollbar thumb
                                thumbVisibility: WidgetStateProperty.all(
                                    true), // Always show thumb
                                trackVisibility: WidgetStateProperty.all(
                                    true), // Show track for border
                                radius: const Radius.circular(
                                    4.0), // Rounded thumb for compact look
                                thumbColor: WidgetStateProperty.all(
                                    const Color(0xFFD175B6)), // Pink thumb
                                thickness: WidgetStateProperty.all(
                                    6.0), // 1.5x default (~6.0 * 1.5)
                                minThumbLength: 24.0, // Half of default (~48.0)
                                trackBorderColor: WidgetStateProperty.all(
                                  Colors.white.withOpacity(
                                      0.3), // Thin, transparent white border
                                ),
                                trackColor: WidgetStateProperty.all(
                                  Colors.black.withOpacity(
                                      0.1), // Subtle track background
                                ),
                              ),
                              child: Scrollbar(
                                controller: scrollController,
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  controller: scrollController,
                                  child: Container(
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(color: pinkColor)),
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 5),
                                    child: Semantics(
                                      label:
                                          'Scrollable invoice table, swipe left or right to view more',
                                      child: DataTable(
                                        headingRowColor:
                                            const WidgetStatePropertyAll(
                                                pinkColor),
                                        columns: [
                                          tableColum('Date'),
                                          tableColum('Time'),
                                          tableColum('Activity'),
                                          tableColum('Quantity'),
                                          // tableColum('FT'),
                                          // tableColum('OT'),
                                          // tableColum('DT'),
                                          // tableColum('MP'),
                                          tableColum('Rate'),
                                          tableColum('Amount'),
                                        ],
                                        rows: [
                                          if (adminApprovedEventController
                                                  .selectedInvoiceType.value ==
                                              "perDay")
                                            ...filteredSessions
                                                .expand((session) {
                                              // Group positions by start date for perDay
                                              final dayGroups = <String,
                                                  Map<String, dynamic>>{};
                                              // Get reimbursements for this session
                                              final sessionReimbursements =
                                                  adminApprovedEventController
                                                      .reimbursementAmountList
                                                      .where((element) =>
                                                          element.sessionId ==
                                                          session.sId)
                                                      .expand((e) =>
                                                          e.reimbursements ??
                                                          [])
                                                      .toList();

                                              controller
                                                  .sessionPositions[session.sId]
                                                  ?.forEach((position) {
                                                final rate = (position
                                                                .estimateAppliedRate
                                                                ?.toDouble() ??
                                                            0) >
                                                        0
                                                    ? position
                                                            .estimateAppliedRate
                                                            ?.toDouble() ??
                                                        0.0
                                                    : position.defaultRate
                                                            ?.toDouble() ??
                                                        0.0;
                                                final quantity =
                                                    position.quantity ?? 1;

                                                // Calculate break durations
                                                DateTime? break1 =
                                                    DateTime.tryParse(
                                                        position.firstBreak ??
                                                            "");
                                                DateTime? break1In =
                                                    DateTime.tryParse(position
                                                            .afterFirstBreakIn ??
                                                        "");
                                                DateTime? break2 =
                                                    DateTime.tryParse(
                                                        position.secondBreak ??
                                                            "");
                                                DateTime? break2In =
                                                    DateTime.tryParse(position
                                                            .afterSecondBreakIn ??
                                                        "");

                                                double? hoursDifferenceBreak1;
                                                double? hoursDifferenceBreak2;
                                                if (break1 != null &&
                                                    break1In != null) {
                                                  int differencebreak1 =
                                                      break1In
                                                          .difference(break1)
                                                          .inMilliseconds;
                                                  int absoluteDifference1 =
                                                      differencebreak1.abs();
                                                  hoursDifferenceBreak1 =
                                                      absoluteDifference1 /
                                                          (1000 * 60 * 60);
                                                }

                                                if (break2 != null &&
                                                    break2In != null) {
                                                  int differencebreak2 =
                                                      break2In
                                                          .difference(break2)
                                                          .inMilliseconds;
                                                  int absoluteDifference2 =
                                                      differencebreak2.abs();
                                                  hoursDifferenceBreak2 =
                                                      absoluteDifference2 /
                                                          (1000 * 60 * 60);
                                                }

                                                double firstBreak = 0;
                                                double secondBreak = 0;
                                                if ((position.selectOption ??
                                                        "")
                                                    .contains(
                                                        "1 hour walk away")) {
                                                  firstBreak =
                                                      hoursDifferenceBreak1 ??
                                                          0;
                                                  secondBreak =
                                                      hoursDifferenceBreak2 ??
                                                          0;
                                                }

                                                final timeIn =
                                                    position.actualStart ??
                                                        position.timeIn;

                                                final timeOut =
                                                    position.actualEnd ??
                                                        position.timeOut;

                                                final timeInFormatted =
                                                    CustomWidgets.utcToTimezone(
                                                        timeIn ?? '',
                                                        eventData
                                                                .eventTimeZone ??
                                                            "");
                                                final timeOutFormatted =
                                                    CustomWidgets.utcToTimezone(
                                                        timeOut ?? '',
                                                        eventData
                                                                .eventTimeZone ??
                                                            "");
                                                final timeDiffData =
                                                    getDifferenceInHours(
                                                  CustomWidgets
                                                      .utcToTimezoneDateAndTime(
                                                          timeIn!,
                                                          controller
                                                                  .newRequestDetailModel
                                                                  .value
                                                                  .eventData
                                                                  ?.eventTimeZone ??
                                                              ""),
                                                  CustomWidgets
                                                      .utcToTimezoneDateAndTime(
                                                          timeOut!,
                                                          controller
                                                                  .newRequestDetailModel
                                                                  .value
                                                                  .eventData
                                                                  ?.eventTimeZone ??
                                                              ""),
                                                  position.selectOption ?? "",
                                                  terms: controller
                                                      .newRequestDetailModel
                                                      .value
                                                      .eventData
                                                      ?.terms,
                                                );

                                                final breaks = {
                                                  "firstBreak": firstBreak,
                                                  "secondBreak": secondBreak,
                                                };

                                                final data = Calculator
                                                    .calcEstimateForInvoice(
                                                  terms: controller
                                                      .newRequestDetailModel
                                                      .value
                                                      .eventData
                                                      ?.terms,
                                                  appliedRate: rate.toDouble(),
                                                  isHalfDay: (position
                                                          .isHalfdayHours
                                                          ?.value ??
                                                      false),
                                                  isHDOverride: (position
                                                          .isHalfDayManualOverride
                                                          ?.value ??
                                                      false),
                                                  timeDiffData: timeDiffData,
                                                  breaks: breaks,
                                                  numberOfHours: position
                                                          .numberOfHours
                                                          ?.toDouble() ??
                                                      0,
                                                  givenOtAndDt: {
                                                    "givenOt": position.oT,
                                                    "givenDt": position.dT,
                                                  },
                                                );

                                                final ftHours =
                                                    (data["ftHours"] ?? 0.0) *
                                                        quantity;
                                                final otHours =
                                                    (data["otHours"] ?? 0.0) *
                                                        quantity;
                                                final dtHours =
                                                    (data["dtHours"] ?? 0.0) *
                                                        quantity;
                                                final mealHours =
                                                    (double.tryParse(position
                                                                    .mealPenaltyHours ??
                                                                "0") ??
                                                            0) *
                                                        quantity;
                                                final total =
                                                    ((data["estimate"] ?? 0.0) +
                                                            (mealHours *
                                                                rate *
                                                                1.5)) *
                                                        quantity;

                                                final key =
                                                    position.startDate ?? "N/A";

                                                if (dayGroups
                                                    .containsKey(key)) {
                                                  dayGroups[key] = {
                                                    'positions': [
                                                      ...dayGroups[key]![
                                                          'positions'],
                                                      {
                                                        'name':
                                                            "${position.positionName} ${(position.isHalfDayManualOverride?.value ?? false) ? "(HD)" : ""}",
                                                        'ftHours': ftHours,
                                                        'otHours': otHours,
                                                        'dtHours': dtHours,
                                                        'mealHours': mealHours,
                                                        'total': total,
                                                        'rate': rate,
                                                        'quantity': quantity,
                                                        'timeIn':
                                                            timeInFormatted,
                                                        'timeOut':
                                                            timeOutFormatted,
                                                      },
                                                    ],
                                                    'total': dayGroups[key]![
                                                            'total'] +
                                                        total,
                                                  };
                                                } else {
                                                  dayGroups[key] = {
                                                    'positions': [
                                                      {
                                                        'name':
                                                            "${position.positionName} ${(position.isHalfDayManualOverride?.value ?? false) ? "(HD)" : ""}",
                                                        'ftHours': ftHours,
                                                        'otHours': otHours,
                                                        'dtHours': dtHours,
                                                        'mealHours': mealHours,
                                                        'total': total,
                                                        'rate': rate,
                                                        'quantity': quantity,
                                                        'timeIn':
                                                            timeInFormatted,
                                                        'timeOut':
                                                            timeOutFormatted,
                                                      },
                                                    ],
                                                    'total': total,
                                                  };
                                                }
                                              });

                                              return [
                                                sessionNameRow(
                                                    session.sessionName ??
                                                        "N/A"),
                                                ...dayGroups.entries
                                                    .expand((entry) {
                                                  final date = entry.key;
                                                  final group = entry.value;
                                                  final positions =
                                                      group['positions']
                                                          as List;
                                                  final groupTotal =
                                                      group['total'] as double;
                                                  final formattedDate =
                                                      CustomWidgets
                                                          .formattedStringDateTimeWithFormatIOS(
                                                              date,
                                                              "E MM/dd/yyyy");

                                                  List<DataRow> rows = [];

                                                  for (var position
                                                      in positions) {
                                                    double baseRate =
                                                        position['rate']
                                                            as double;

                                                    // Format timeIn and timeOut
                                                    final timeInFormatted =
                                                        group['timeIn'];

                                                    final timeOutFormatted =
                                                        group['timeOut'];

                                                    final timeDisplay =
                                                        "${(timeInFormatted)} - ${(timeOutFormatted)}";

                                                    // FT Row
                                                    double ftHours =
                                                        position['ftHours']
                                                            as double;
                                                    if (ftHours > 0) {
                                                      double amount =
                                                          ftHours * baseRate;
                                                      rows.add(DataRow(
                                                        cells: [
                                                          DataCell(CustomText(
                                                            text: formattedDate,
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 9,
                                                          )),
                                                          DataCell(CustomText(
                                                              text: timeDisplay,
                                                              textColor:
                                                                  whiteColor,
                                                              textSize:
                                                                  9)), // New Time column
                                                          DataCell(CustomText(
                                                            text: position[
                                                                    'name'] ??
                                                                "N/A",
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 9,
                                                          )),
                                                          DataCell(CustomText(
                                                            text: ftHours
                                                                .toStringAsFixed(
                                                                    2),
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 9,
                                                          )),
                                                          DataCell(CustomText(
                                                            text: baseRate
                                                                .toStringAsFixed(
                                                                    2),
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 9,
                                                          )),
                                                          DataCell(CustomText(
                                                            text: amount
                                                                .toStringAsFixed(
                                                                    2),
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 9,
                                                          )),
                                                        ],
                                                      ));
                                                    }

                                                    // OT Row
                                                    double otHours =
                                                        position['otHours']
                                                            as double;
                                                    if (otHours > 0) {
                                                      double otRate =
                                                          baseRate * 1.5;
                                                      double amount =
                                                          otHours * otRate;
                                                      rows.add(DataRow(
                                                        cells: [
                                                          DataCell(CustomText(
                                                            text: formattedDate,
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 9,
                                                          )),
                                                          DataCell(
                                                              Container()), // Empty Time column for OT
                                                          const DataCell(
                                                              CustomText(
                                                            text: 'OT',
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 9,
                                                          )),
                                                          DataCell(CustomText(
                                                            text: otHours
                                                                .toStringAsFixed(
                                                                    2),
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 9,
                                                          )),
                                                          DataCell(CustomText(
                                                            text:
                                                                '\$${otRate.toStringAsFixed(2)}',
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 9,
                                                          )),
                                                          DataCell(CustomText(
                                                            text:
                                                                '\$${amount.toStringAsFixed(2)}',
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 9,
                                                          )),
                                                        ],
                                                      ));
                                                    }

                                                    // DT Row
                                                    double dtHours =
                                                        position['dtHours']
                                                            as double;
                                                    if (dtHours > 0) {
                                                      double dtRate =
                                                          baseRate * 2.0;
                                                      double amount =
                                                          dtHours * dtRate;
                                                      rows.add(DataRow(
                                                        cells: [
                                                          DataCell(CustomText(
                                                            text: formattedDate,
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 9,
                                                          )),
                                                          DataCell(
                                                              Container()), // Empty Time column for OT
                                                          const DataCell(
                                                              CustomText(
                                                            text: 'DT',
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 9,
                                                          )),
                                                          DataCell(CustomText(
                                                            text: dtHours
                                                                .toStringAsFixed(
                                                                    2),
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 9,
                                                          )),
                                                          DataCell(CustomText(
                                                            text:
                                                                '\$${dtRate.toStringAsFixed(2)}',
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 9,
                                                          )),
                                                          DataCell(CustomText(
                                                            text:
                                                                '\$${amount.toStringAsFixed(2)}',
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 9,
                                                          )),
                                                        ],
                                                      ));
                                                    }

                                                    // MP Row
                                                    double mealHours =
                                                        position['mealHours']
                                                            as double;
                                                    if (mealHours > 0) {
                                                      double mpRate =
                                                          baseRate * 1.5;
                                                      double amount =
                                                          mealHours * mpRate;
                                                      rows.add(DataRow(
                                                        cells: [
                                                          DataCell(CustomText(
                                                            text: formattedDate,
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 9,
                                                          )),
                                                          DataCell(
                                                              Container()), // Empty Time column for OT
                                                          const DataCell(
                                                              CustomText(
                                                            text: 'MP',
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 9,
                                                          )),
                                                          DataCell(CustomText(
                                                            text: mealHours
                                                                .toStringAsFixed(
                                                                    2),
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 9,
                                                          )),
                                                          DataCell(CustomText(
                                                            text:
                                                                '\$${mpRate.toStringAsFixed(2)}',
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 9,
                                                          )),
                                                          DataCell(CustomText(
                                                            text:
                                                                '\$${amount.toStringAsFixed(2)}',
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 9,
                                                          )),
                                                        ],
                                                      ));
                                                    }
                                                  }

                                                  // Sub Total Row for the day
                                                  rows.add(DataRow(
                                                    cells: [
                                                      DataCell(Container()),
                                                      DataCell(Container()),
                                                      DataCell(Container()),
                                                      DataCell(
                                                          Container()), // Empty Time column for OT
                                                      const DataCell(CustomText(
                                                        text: 'Sub Total',
                                                        textColor: whiteColor,
                                                        textSize: 9,
                                                      )),
                                                      DataCell(CustomText(
                                                        text:
                                                            '\$${groupTotal.toStringAsFixed(2)}',
                                                        textColor: whiteColor,
                                                        textSize: 9,
                                                      )),
                                                    ],
                                                  ));

                                                  return rows;
                                                }),
                                              ];
                                            })
                                          else
                                            ...filteredSessions
                                                .expand((session) {
                                              final positionGroups = <String,
                                                  Map<String, dynamic>>{};
                                              // Get reimbursements for this session
                                              final sessionReimbursements =
                                                  adminApprovedEventController
                                                      .reimbursementAmountList
                                                      .where((element) =>
                                                          element.sessionId ==
                                                          session.sId)
                                                      .expand((e) =>
                                                          e.reimbursements ??
                                                          [])
                                                      .toList();

                                              controller
                                                  .sessionPositions[session.sId]
                                                  ?.forEach((position) {
                                                // Calculate individual position metrics first
                                                final rate = (position
                                                                .estimateAppliedRate
                                                                ?.toDouble() ??
                                                            0) >
                                                        0
                                                    ? position
                                                            .estimateAppliedRate
                                                            ?.toDouble() ??
                                                        0.0
                                                    : position.defaultRate
                                                            ?.toDouble() ??
                                                        0.0;
                                                final quantity =
                                                    position.quantity ?? 1;

                                                // Calculate break durations
                                                DateTime? break1 =
                                                    DateTime.tryParse(
                                                        position.firstBreak ??
                                                            "");
                                                DateTime? break1In =
                                                    DateTime.tryParse(position
                                                            .afterFirstBreakIn ??
                                                        "");
                                                DateTime? break2 =
                                                    DateTime.tryParse(
                                                        position.secondBreak ??
                                                            "");
                                                DateTime? break2In =
                                                    DateTime.tryParse(position
                                                            .afterSecondBreakIn ??
                                                        "");

                                                double? hoursDifferenceBreak2;
                                                double? hoursDifferenceBreak1;
                                                if (break1 != null &&
                                                    break1In != null) {
                                                  int differencebreak1 =
                                                      break1In
                                                          .difference(break1)
                                                          .inMilliseconds;
                                                  int absoluteDifference1 =
                                                      differencebreak1.abs();
                                                  // Convert milliseconds to hours
                                                  hoursDifferenceBreak1 =
                                                      absoluteDifference1 /
                                                          (1000 * 60 * 60);
                                                }

                                                if (break2 != null &&
                                                    break2In != null) {
                                                  int differencebreak2 =
                                                      break2In
                                                          .difference(break2)
                                                          .inMilliseconds;
                                                  int absoluteDifference2 =
                                                      differencebreak2.abs();
                                                  // Convert milliseconds to hours
                                                  hoursDifferenceBreak2 =
                                                      absoluteDifference2 /
                                                          (1000 * 60 * 60);
                                                }

                                                // Get the absolute value of the time difference
                                                double firstBreak = 0;
                                                double secondBreak = 0;
                                                if ((position.selectOption ??
                                                        "")
                                                    .contains(
                                                        "1 hour walk away")) {
                                                  if (position.timeIn ==
                                                          "TBD" ||
                                                      position.timeOut ==
                                                          "TBD") {
                                                    firstBreak =
                                                        hoursDifferenceBreak1 ??
                                                            0;
                                                    secondBreak =
                                                        hoursDifferenceBreak2 ??
                                                            0;
                                                  } else {
                                                    firstBreak =
                                                        hoursDifferenceBreak1 ??
                                                            0;
                                                    secondBreak =
                                                        hoursDifferenceBreak2 ??
                                                            0;
                                                  }
                                                }
                                                // Calculate time differences
                                                final timeIn =
                                                    position.actualStart ??
                                                        position.timeIn;
                                                final timeOut =
                                                    position.actualEnd ??
                                                        position.timeOut;

                                                final timeInFormatted =
                                                    CustomWidgets.utcToTimezone(
                                                        timeIn ?? '',
                                                        eventData
                                                                .eventTimeZone ??
                                                            "");
                                                final timeOutFormatted =
                                                    CustomWidgets.utcToTimezone(
                                                        timeOut ?? '',
                                                        eventData
                                                                .eventTimeZone ??
                                                            "");

                                                final timeDiffData =
                                                    getDifferenceInHours(
                                                  CustomWidgets
                                                      .utcToTimezoneDateAndTime(
                                                          timeIn!,
                                                          controller
                                                                  .newRequestDetailModel
                                                                  .value
                                                                  .eventData
                                                                  ?.eventTimeZone ??
                                                              ""),
                                                  CustomWidgets
                                                      .utcToTimezoneDateAndTime(
                                                          timeOut!,
                                                          controller
                                                                  .newRequestDetailModel
                                                                  .value
                                                                  .eventData
                                                                  ?.eventTimeZone ??
                                                              ""),
                                                  position.selectOption ?? "",
                                                  terms: controller
                                                      .newRequestDetailModel
                                                      .value
                                                      .eventData
                                                      ?.terms,
                                                );

                                                final breaks = {
                                                  "firstBreak": firstBreak,
                                                  "secondBreak": secondBreak,
                                                };

                                                // Get calculation data
                                                final data = Calculator
                                                    .calcEstimateForInvoice(
                                                  terms: controller
                                                      .newRequestDetailModel
                                                      .value
                                                      .eventData
                                                      ?.terms,
                                                  appliedRate: rate.toDouble(),
                                                  isHalfDay: (position
                                                          .isHalfdayHours
                                                          ?.value ??
                                                      false),
                                                  isHDOverride: (position
                                                          .isHalfDayManualOverride
                                                          ?.value ??
                                                      false),
                                                  timeDiffData: timeDiffData,
                                                  breaks: breaks,
                                                  numberOfHours: position
                                                          .numberOfHours
                                                          ?.toDouble() ??
                                                      0,
                                                  givenOtAndDt: {
                                                    "givenOt": position.oT,
                                                    "givenDt": position.dT,
                                                  },
                                                );

                                                // Calculate metrics
                                                final ftHours =
                                                    (data["ftHours"] ?? 0.0) *
                                                        quantity;
                                                final otHours =
                                                    (data["otHours"] ?? 0.0) *
                                                        quantity;
                                                final dtHours =
                                                    (data["dtHours"] ?? 0.0) *
                                                        quantity;
                                                final mealHours =
                                                    (double.tryParse(position
                                                                    .mealPenaltyHours ??
                                                                "0") ??
                                                            0) *
                                                        quantity;
                                                final total =
                                                    ((data["estimate"] ?? 0.0) +
                                                            (mealHours *
                                                                rate *
                                                                1.5)) *
                                                        quantity;

                                                // Group by position ID (or name if ID not available)
                                                // final key = position.positionId ??
                                                //     position.positionName ??
                                                //     "N/A";
                                                final key = [
                                                  position.positionId ?? "N/A",
                                                  position.startDate ?? "N/A",
                                                  position.oT?.toString() ??
                                                      "0",
                                                  ftHours.toString(),
                                                  otHours.toString(),
                                                  dtHours.toString(),
                                                  position.isHalfdayHours?.value
                                                          .toString() ??
                                                      "false",
                                                  position.isHalfDayManualOverride
                                                          ?.value
                                                          .toString() ??
                                                      "false",
                                                  position.assignedContractor ??
                                                      "N/A",
                                                  mealHours.toString(),
                                                  "${firstBreak}_$secondBreak",
                                                ].join('_');

                                                if (positionGroups
                                                    .containsKey(key)) {
                                                  positionGroups[key] = {
                                                    'quantity': positionGroups[
                                                            key]!['quantity'] +
                                                        quantity,
                                                    'ftHours': positionGroups[
                                                            key]!['ftHours'] +
                                                        ftHours,
                                                    'otHours': positionGroups[
                                                            key]!['otHours'] +
                                                        otHours,
                                                    'dtHours': positionGroups[
                                                            key]!['dtHours'] +
                                                        dtHours,
                                                    'mealHours': positionGroups[
                                                            key]!['mealHours'] +
                                                        mealHours,
                                                    'total': positionGroups[
                                                            key]!['total'] +
                                                        total,
                                                    'rate': rate,
                                                    'name':
                                                        position.positionName,
                                                    'date': position.startDate,
                                                    'isHalfdayHours': position
                                                            .isHalfdayHours
                                                            ?.value ??
                                                        false,
                                                    'isHalfDayManualOverride':
                                                        position.isHalfDayManualOverride
                                                                ?.value ??
                                                            false,
                                                    'assignedContractor': position
                                                            .assignedContractor ??
                                                        "N/A",
                                                    'breaks': breaks,
                                                    'timeIn': timeInFormatted,
                                                    'timeOut': timeOutFormatted,
                                                  };
                                                } else {
                                                  positionGroups[key] = {
                                                    'quantity': quantity,
                                                    'ftHours': ftHours,
                                                    'otHours': otHours,
                                                    'dtHours': dtHours,
                                                    'mealHours': mealHours,
                                                    'total': total,
                                                    'rate': rate,
                                                    'name':
                                                        position.positionName,
                                                    'date': position.startDate,
                                                    'isHalfdayHours': position
                                                            .isHalfdayHours
                                                            ?.value ??
                                                        false,
                                                    'isHalfDayManualOverride':
                                                        position.isHalfDayManualOverride
                                                                ?.value ??
                                                            false,
                                                    'assignedContractor': position
                                                            .assignedContractor ??
                                                        "N/A",
                                                    'breaks': breaks,
                                                    'timeIn': timeInFormatted,
                                                    'timeOut': timeOutFormatted,
                                                  };
                                                }

                                                // sessionTotal += total;
                                              });

                                              // Build rows for this session
                                              int count = 1;
                                              return [
                                                sessionNameRow(
                                                    session.sessionName ??
                                                        "N/A"),
                                                ...positionGroups.values
                                                    .expand((group) {
                                                  List<DataRow> rows = [];
                                                  double baseRate =
                                                      group['rate'] as double;
                                                  // Format timeIn and timeOut for FT row only
                                                  // Format timeIn and timeOut
                                                  final timeInFormatted =
                                                      group['timeIn'];

                                                  final timeOutFormatted =
                                                      group['timeOut'];
                                                  final timeDisplay =
                                                      "${(timeInFormatted)} - ${(timeOutFormatted)}";
                                                  String formattedDate =
                                                      CustomWidgets
                                                          .formattedStringDateTimeWithFormatIOS(
                                                              group['date'],
                                                              "E MM/dd/yyyy");

                                                  double groupTotal = 0.0;

                                                  // FT Row
                                                  double ftHours =
                                                      group['ftHours']
                                                          as double;
                                                  if (ftHours > 0) {
                                                    double amount =
                                                        ftHours * baseRate;
                                                    groupTotal += amount;
                                                    rows.add(DataRow(
                                                      cells: [
                                                        DataCell(CustomText(
                                                          text: formattedDate,
                                                          textColor: whiteColor,
                                                          textSize: 9,
                                                        )),
                                                        DataCell(CustomText(
                                                          text: timeDisplay,
                                                          textColor: whiteColor,
                                                          textSize: 9,
                                                        )),
                                                        DataCell(CustomText(
                                                          text: group['name'] ??
                                                              "N/A",
                                                          textColor: whiteColor,
                                                          textSize: 9,
                                                        )),
                                                        DataCell(CustomText(
                                                          text: ftHours
                                                              .toStringAsFixed(
                                                                  2),
                                                          textColor: whiteColor,
                                                          textSize: 9,
                                                        )),
                                                        DataCell(CustomText(
                                                          text: baseRate
                                                              .toStringAsFixed(
                                                                  2),
                                                          textColor: whiteColor,
                                                          textSize: 9,
                                                        )),
                                                        DataCell(CustomText(
                                                          text: amount
                                                              .toStringAsFixed(
                                                                  2),
                                                          textColor: whiteColor,
                                                          textSize: 9,
                                                        )),
                                                      ],
                                                    ));
                                                  }

                                                  // OT Row
                                                  double otHours =
                                                      group['otHours']
                                                          as double;
                                                  if (otHours > 0) {
                                                    double otRate =
                                                        baseRate * 1.5;
                                                    double amount =
                                                        otHours * otRate;
                                                    groupTotal += amount;
                                                    rows.add(DataRow(
                                                      cells: [
                                                        DataCell(CustomText(
                                                          text: formattedDate,
                                                          textColor: whiteColor,
                                                          textSize: 9,
                                                        )),
                                                        DataCell(
                                                            Container()), // Empty Time column for OT
                                                        const DataCell(
                                                            CustomText(
                                                          text: 'OT',
                                                          textColor: whiteColor,
                                                          textSize: 9,
                                                        )),
                                                        DataCell(CustomText(
                                                          text: otHours
                                                              .toStringAsFixed(
                                                                  2),
                                                          textColor: whiteColor,
                                                          textSize: 9,
                                                        )),
                                                        DataCell(CustomText(
                                                          text:
                                                              '\$${otRate.toStringAsFixed(2)}',
                                                          textColor: whiteColor,
                                                          textSize: 9,
                                                        )),
                                                        DataCell(CustomText(
                                                          text:
                                                              '\$${amount.toStringAsFixed(2)}',
                                                          textColor: whiteColor,
                                                          textSize: 9,
                                                        )),
                                                      ],
                                                    ));
                                                  }

                                                  // DT Row
                                                  double dtHours =
                                                      group['dtHours']
                                                          as double;
                                                  if (dtHours > 0) {
                                                    double dtRate =
                                                        baseRate * 2.0;
                                                    double amount =
                                                        dtHours * dtRate;
                                                    groupTotal += amount;
                                                    rows.add(DataRow(
                                                      cells: [
                                                        DataCell(CustomText(
                                                          text: formattedDate,
                                                          textColor: whiteColor,
                                                          textSize: 9,
                                                        )),
                                                        DataCell(
                                                            Container()), // Empty Time column for OT
                                                        const DataCell(
                                                            CustomText(
                                                          text: 'DT',
                                                          textColor: whiteColor,
                                                          textSize: 9,
                                                        )),
                                                        DataCell(CustomText(
                                                          text: dtHours
                                                              .toStringAsFixed(
                                                                  2),
                                                          textColor: whiteColor,
                                                          textSize: 9,
                                                        )),
                                                        DataCell(CustomText(
                                                          text:
                                                              '\$${dtRate.toStringAsFixed(2)}',
                                                          textColor: whiteColor,
                                                          textSize: 9,
                                                        )),
                                                        DataCell(CustomText(
                                                          text:
                                                              '\$${amount.toStringAsFixed(2)}',
                                                          textColor: whiteColor,
                                                          textSize: 9,
                                                        )),
                                                      ],
                                                    ));
                                                  }

                                                  // MP Row
                                                  double mealHours =
                                                      group['mealHours']
                                                          as double;
                                                  if (mealHours > 0) {
                                                    double mpRate =
                                                        baseRate * 1.5;
                                                    double amount =
                                                        mealHours * mpRate;
                                                    groupTotal += amount;
                                                    rows.add(DataRow(
                                                      cells: [
                                                        DataCell(CustomText(
                                                          text: formattedDate,
                                                          textColor: whiteColor,
                                                          textSize: 9,
                                                        )),
                                                        DataCell(
                                                            Container()), // Empty Time column for OT
                                                        const DataCell(
                                                            CustomText(
                                                          text: 'MP',
                                                          textColor: whiteColor,
                                                          textSize: 9,
                                                        )),
                                                        DataCell(CustomText(
                                                          text: mealHours
                                                              .toStringAsFixed(
                                                                  2),
                                                          textColor: whiteColor,
                                                          textSize: 9,
                                                        )),
                                                        DataCell(CustomText(
                                                          text:
                                                              '\$${mpRate.toStringAsFixed(2)}',
                                                          textColor: whiteColor,
                                                          textSize: 9,
                                                        )),
                                                        DataCell(CustomText(
                                                          text:
                                                              '\$${amount.toStringAsFixed(2)}',
                                                          textColor: whiteColor,
                                                          textSize: 9,
                                                        )),
                                                      ],
                                                    ));
                                                  }

                                                  // Sub Total Row
                                                  if (adminApprovedEventController
                                                          .selectedInvoiceType
                                                          .value !=
                                                      "hideSubTotal") {
                                                    rows.add(DataRow(
                                                      cells: [
                                                        DataCell(Container()),
                                                        DataCell(Container()),
                                                        DataCell(Container()),
                                                        DataCell(
                                                            Container()), // Empty Time column for OT
                                                        const DataCell(
                                                            CustomText(
                                                          text: 'Sub Total',
                                                          textColor: whiteColor,
                                                          textSize: 9,
                                                        )),
                                                        DataCell(CustomText(
                                                          text:
                                                              '\$${groupTotal.toStringAsFixed(2)}',
                                                          textColor: whiteColor,
                                                          textSize: 9,
                                                        )),
                                                      ],
                                                    ));
                                                  }

                                                  // Add Reimbursements

                                                  return rows;
                                                }),
                                              ];
                                            }),
                                          // Add ALL reimbursements AFTER ALL sessions' subtotals
                                          ...adminApprovedEventController
                                              .reimbursementAmountList
                                              .where((element) =>
                                                  filteredSessions.any(
                                                      (session) =>
                                                          session.sId ==
                                                          element.sessionId))
                                              .expand((element) {
                                            // Get session name for these reimbursements

                                            return element.reimbursements
                                                    ?.map((reimbursement) {
                                                      if (reimbursement
                                                              .totalApprovedAmount ==
                                                          null) {
                                                        return null;
                                                      }
                                                      return DataRow(
                                                        cells: [
                                                          DataCell(Container()),
                                                          DataCell(Container()),
                                                          DataCell(Container()),
                                                          DataCell(
                                                              Container()), // Empty Time column for OT
                                                          DataCell(CustomText(
                                                            text:
                                                                'Reimbursement (${reimbursement.reImbursementCategoryType})',
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 9,
                                                          )),
                                                          DataCell(CustomText(
                                                            text:
                                                                '\$${reimbursement.totalApprovedAmount!.toStringAsFixed(2)}',
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 9,
                                                          )),
                                                        ],
                                                      );
                                                    })
                                                    .where((row) => row != null)
                                                    .cast<DataRow>() ??
                                                [];
                                          }),
                                          positionTaxAndTotal(
                                            "Tax(${eventData.tax?.taxValue}%)",
                                            "\$${(vatAmount ?? 0.0).toStringAsFixed(2)}",
                                          ),
                                          positionTaxAndTotal(
                                            "Grand Total",
                                            "\$$grandTotal",
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              left: 0,
                              top: 0,
                              bottom: 0,
                              width: 15,
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.black.withOpacity(0.5),
                                      Colors.transparent
                                    ],
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              right: 0,
                              top: 0,
                              bottom: 0,
                              width: 15,
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.transparent,
                                      Colors.black.withOpacity(0.5)
                                    ],
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    // After DataTable and before buttons
                    SizedBox(height: 2.h),
// Add Remarks Section Here

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Builder(builder: (context) {
                          List<InlineSpan> remarkSpans = [];
                          int remarkCount = 0;

                          // Loop through all sessions and positions to collect remarks
                          for (var session in filteredSessions) {
                            final positions =
                                controller.sessionPositions[session.sId] ?? [];

                            for (var position in positions) {
                              final timeIn =
                                  position.actualStart ?? position.timeIn;
                              final timeOut =
                                  position.actualEnd ?? position.timeOut;
                              final terms = controller
                                  .newRequestDetailModel.value.eventData?.terms;
                              final halfDayHours = terms?.halfDayHours ??
                                  5; // Use 5 to match React output

                              // Skip if timeIn or timeOut is null
                              if (timeIn == null || timeOut == null) {
                                // log(
                                //     'Skipping position ${position.positionName} due to null timeIn or timeOut');
                                continue;
                              }

                              final timeDiffData = getDifferenceInHours(
                                CustomWidgets.utcToTimezoneDateAndTime(
                                    timeIn, eventData.eventTimeZone ?? ""),
                                CustomWidgets.utcToTimezoneDateAndTime(
                                    timeOut, eventData.eventTimeZone ?? ""),
                                position.selectOption ?? "",
                                terms: terms,
                              );

                              final totalHours = timeDiffData['timeDiff'] ?? 0;

                              final isHalfDayManualOverride =
                                  position.isHalfDayManualOverride?.value ??
                                      false;
                              final isHalfdayHours =
                                  position.isHalfdayHours?.value ?? false;

                              // Check if position qualifies for a remark
                              if (position.isHalfDayManualOverride?.value ==
                                      true ||
                                  (isHalfdayHours &&
                                      totalHours > halfDayHours + 1)) {
                                remarkCount++;
                                final positionText =
                                    'Position ${position.positionName} on ${DateFormat('EEE MM/dd/yyyy').format(DateTime.parse(position.startDate!))}';
                                final message = isHalfDayManualOverride
                                    ? '$positionText is marked as Half Day (Manual Override) despite exceeding ($halfDayHours + 1 hour) hours. '
                                    : '$positionText was automatically upgraded to a Full Day due to exceeding ($halfDayHours + 1 hour) hours. ';
                                final clickText = isHalfDayManualOverride
                                    ? 'to calculate using half-day logic with extended hours.'
                                    : 'to revert and calculate as Half Day manually.';

                                // Add spans for each remark
                                remarkSpans
                                    .add(TextSpan(text: '$remarkCount. '));
                                remarkSpans.add(TextSpan(text: message));
                                remarkSpans.add(WidgetSpan(
                                  child: GestureDetector(
                                    onTap: () {
                                      position.isHalfDayManualOverride?.value =
                                          !isHalfDayManualOverride;
                                      adminApprovedEventController
                                          .handleHalfDayOverrideForSinglePosition(
                                        !isHalfDayManualOverride,
                                        sessionData: session,
                                        eventTimeZone:
                                            eventData.eventTimeZone ?? "",
                                        eventId: eventData.sId,
                                        positionData: position,
                                        controller: controller,
                                        positionId: position.sId ?? "",
                                      );
                                      controller.update();
                                    },
                                    child: const Text(
                                      'Click here',
                                      style: TextStyle(
                                        color: Colors.purpleAccent,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ),
                                ));
                                remarkSpans
                                    .add(TextSpan(text: ' $clickText\n\n'));
                              }
                            }
                          }

                          if (remarkSpans.isEmpty) {
                            return const SizedBox.shrink();
                          }

                          // Wrap all remarks in a single container
                          return Container(
                            margin: const EdgeInsets.symmetric(vertical: 8.0),
                            padding: const EdgeInsets.all(12.0),
                            decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(8.0),
                              border: Border.all(
                                  color: Colors.purple.shade200, width: 1),
                            ),
                            child: RichText(
                              text: TextSpan(
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 14),
                                children: [
                                  const TextSpan(
                                    text: 'Remarks\n\n',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  ...remarkSpans,
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),

                    SizedBox(height: 2.h),
                    Obx(
                      () => CustomText(
                        text:
                            "Last Generated On: ${CustomWidgets.utcDateAndTimeToTimezone(adminApprovedEventController.currentConfig?.invoiceGeneratedOn ?? "", adminApprovedEventController.submittedConfiguredEstimateModel.value.eventTimezone ?? "UTC", 'E MM/dd/yyyy, \'at\' hh:mm a')}",
                        textColor: whiteColor,
                        textSize: isTab() ? 10 : 9,
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                            child: CustomButton(
                                onTap: () {
                                  generatePdInvoice(
                                    eventData,
                                    sessionData,
                                    contactInformationData,
                                    adminApprovedEventController.currentConfig,
                                  );
                                },
                                color: nameColor,
                                title: 'Download PDF')),
                        SizedBox(width: 2.w),
                        Expanded(
                          child: CustomButton(
                            onTap: () async {
                              SendClientEstimateWithEmailDialog
                                  .showClientEstimateWithEmailDialog(
                                eventData.sId ?? "",
                                (Map<String, dynamic> result) async {
                                  await submitEventCompletion(
                                      eventData.sId ?? "",
                                      adminApprovedEventController
                                          .currentConfig?.id,
                                      controller,
                                      adminApprovedEventController,
                                      sessionData,
                                      contactInformationData,
                                      eventData,
                                      adminApprovedEventController
                                          .submittedConfiguredEstimateModel,
                                      controller.submittedEstimateData.value
                                              .estimatedProfit
                                              ?.toDouble() ??
                                          0.0,
                                      controller.submittedEstimateData.value
                                              .grandTotalEstimate
                                              ?.toDouble() ??
                                          0.0,
                                      grandTotal,
                                      adminApprovedEventController
                                          .selectedInvoiceType.value,
                                      adminApprovedEventController
                                          .reimbursementAmountList,
                                      userModel.id ?? "",
                                      isMasterConfig:
                                          adminApprovedEventController
                                                  .currentConfig
                                                  ?.estimateName ==
                                              "Event Estimate",
                                      PONumber: poNumberController.text,
                                      additionalData: result);
                                },
                                [
                                  ...controller.newRequestDetailModel.value
                                          .secClientData ??
                                      []
                                    ..add(controller.newRequestDetailModel.value
                                            .client ??
                                        Client())
                                ],
                                eventData.extraContactEmails ?? [],
                                (responseData) {
                                  var extraEmails = responseData['data']
                                      ['extraContactEmails'];
                                  controller.newRequestDetailModel
                                      .update((val) {
                                    if (val?.eventData != null) {
                                      val!.eventData!.extraContactEmails =
                                          extraEmails
                                              .map<ExtraContactEmail>((email) {
                                        return ExtraContactEmail(
                                          name: email['name'],
                                          email: email['email'],
                                          id: email['_id'],
                                        );
                                      }).toList();
                                    }
                                  });
                                },
                                client.businessProfileId?.clientDetails?.emails?.estimateEmails ?? [],
                              );
                            },
                            color: nameColor,
                            title: 'Submit',
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 2.h),
                    CustomButton(
                        onTap: () {
                          // controller .isChecked(false);
                          Get.back();
                        },
                        color: nameColor,
                        title: 'Cancel'),
                  ],
                ),
              ),
            ),
          );
        });
      }).then((value) {
    // controller .isChecked(false);

    scrollController.dispose();
    // Get.delete<AdminApprovedEventController>();
  });
}

Future<void> submitEventCompletion(
    String eventId,
    String? configId,
    AdminApprovedEventAndPositionsController controller,
    AdminApprovedEventController adminApprovedEventController,
    List<SessionData> sessionData,
    dynamic contactInformation,
    EventData data,
    Rx<ConfiguredEstimate> configuredEstimate,
    double profit,
    double grandTotalEstimate,
    double grandTotalInvoice,
    String invoiceType,
    List<dynamic> reimbursementAmountList,
    String userId,
    {required bool isMasterConfig,
    String? PONumber,
    Map<String, dynamic>? additionalData}) async {
  Get.back(); // Close any existing dialog
  CustomWidgets.showLoader();

  try {
    await controller.hitSubmitInvoiceApi(
        sessionData,
        data,
        contactInformation,
        configuredEstimate,
        profit,
        grandTotalEstimate,
        grandTotalInvoice,
        invoiceType,
        reimbursementAmountList,
        userId,
        isMasterConfig: isMasterConfig,
        PONumber: PONumber,
        configId: adminApprovedEventController.currentConfig?.id);
    await controller.hitGetActionRequiredDetailApi(eventId, isEventsTab: true);
    await adminApprovedEventController.hitGetSubmittedConfiguredEstimateApi(
      eventId,
      false,
    );
    final response = await DioClient().patch(
      "${ApiUrls.markEventComplete}/$eventId",
      {"markEventComplete": true},
    );

    await DioClient().put(
      "${ApiUrls.updateConfiguredEstimateApproval}?eventId=$eventId&configurationId=$configId&isInvoiceGenerated=true",
      {},
    );

    CustomWidgets.hideLoader();

    if (response?.data != null) {
      if (response?.data["success"] == true) {
        // CustomWidgets.successSnackBar(content: response?.data['message']);
      } else {
        // CustomWidgets.errorSnackBar(content: response?.data["message"]);
      }
    }
  } catch (e) {
    CustomWidgets.hideLoader();
    CustomWidgets.errorSnackBar(content: "Error: ${e.toString()}");
  }
}

double grandTotalPO(List<PositionsDetails> positionData) {
  double total = 0;
  AdminApprovedEventAndPositionsController controller =
      Get.put(AdminApprovedEventAndPositionsController());
  for (final model in positionData) {
    num rate = model.updatedContractorRate ?? model.contractorRate ?? 0.0;
    double hours = 0;
    double overT = 0;
    bool? afterFullTime;
    DateTime? break1 = DateTime.tryParse(model.firstBreak ?? "");
    DateTime? break1In = DateTime.tryParse(model.afterFirstBreakIn ?? "");
    double? hoursDifferenceBreak1;
    if (break1 != null && break1In != null) {
      int differencebreak1 = break1In.difference(break1).inMilliseconds;
      int absoluteDifference1 = differencebreak1.abs();
      // Convert milliseconds to hours
      hoursDifferenceBreak1 = absoluteDifference1 / (1000 * 60 * 60);
    }

    // Calculate hours based on actual start/end or time in/out
    if (model.actualStart != null && model.actualEnd != null) {
      // hours = getDifferenceInHours(
      //     model.actualStart!, model.actualEnd!, model.selectOption!);
      String timeIn = "";
      String timeOut = "";
      timeIn = CustomWidgets.utcToTimezoneDateAndTime(
          model.actualStart!,
          controller.newRequestDetailModel.value.eventData?.eventTimeZone ??
              "");

      timeOut = CustomWidgets.utcToTimezoneDateAndTime(
          model.actualEnd!,
          controller.newRequestDetailModel.value.eventData?.eventTimeZone ??
              "");

      final timeDiffData = getDifferenceInHours(
        timeIn ?? "",
        timeOut ?? "",
        model.selectOption ?? "",
        terms: controller.newRequestDetailModel.value.eventData?.terms,
      );
      hours = timeDiffData['timeDiff'] ?? 0;
      afterFullTime = timeDiffData['afterFullTime'];
      overT = timeDiffData['overtime'];
    } else if (model.timeIn != null && model.timeOut != null) {
      // hours = getDifferenceInHours(
      //     model.timeIn!, model.timeOut!, model.selectOption!);
      String timeIn = "";
      String timeOut = "";
      timeIn = CustomWidgets.utcToTimezoneDateAndTime(
          model.timeIn!,
          controller.newRequestDetailModel.value.eventData?.eventTimeZone ??
              "");

      timeOut = CustomWidgets.utcToTimezoneDateAndTime(
          model.timeOut!,
          controller.newRequestDetailModel.value.eventData?.eventTimeZone ??
              "");

      final timeDiffData = getDifferenceInHours(
        timeIn ?? "",
        timeOut ?? "",
        model.selectOption ?? "",
        terms: controller.newRequestDetailModel.value.eventData?.terms,
      );
      hours = timeDiffData['timeDiff'] ?? 0;
      afterFullTime = timeDiffData['afterFullTime'];
      overT = timeDiffData['overtime'];
    }

    // Adjust hours based on conditions

    // Handle OT and DT calculations
    double otHours = 0.0;
    double dtHours = 0.0;
    double mealHours = 0.0;
    if (model.oT != null && model.oT.toString().isNotEmpty ||
            model.dT != null && model.dT.toString().isNotEmpty
        //  ||
        // model.mealPenaltyHours != null &&
        //     model.mealPenaltyHours.toString().isNotEmpty &&
        //     !model.mealPenaltyHours!.contains("0")
        ) {
      otHours = double.parse(model.oT ?? "0");
      dtHours = double.parse(model.dT ?? "0");
      mealHours = double.parse(model.mealPenaltyHours!);

      final hour = otHours + dtHours;
      hours = hours - (hoursDifferenceBreak1 ?? 0) - hour; //- (overT)
    } else {
      if (hours > 10) {
        mealHours = double.parse(model.mealPenaltyHours ?? "0");
        double extraHours = 0;
        extraHours = hours - 10; // Extra hours over 10

        if (afterFullTime == false && model.oT == null) {
          otHours = overT;
        } else {
          // Calculate overtime hours (up to 2 hours or the specified overtime limit)
          otHours = extraHours <=
                  (controller.newRequestDetailModel.value.eventData?.terms
                              ?.overTimeHours ??
                          2)
                      .toDouble()
              ? extraHours
              : (controller.newRequestDetailModel.value.eventData?.terms
                          ?.overTimeHours ??
                      2)
                  .toDouble();
          // Calculate double time hours for anything beyond overtime
          dtHours = extraHours >
                  (controller.newRequestDetailModel.value.eventData?.terms
                              ?.overTimeHours ??
                          2)
                      .toDouble()
              ? extraHours - otHours
              : 0.0;
        }

        // Cap regular hours to 10
        if (afterFullTime == false) {
          hours = 10 - overT;
        } else {
          hours = 10;
        }
      }
    }
    if (hours <= 5) {
      mealHours = double.parse(model.mealPenaltyHours ?? "0");

      if (afterFullTime == false) {
        hours = 5;
        // otHours = overT;
      } else {
        hours = 5;
      }
    } else if (hours > 5 && hours < 10) {
      mealHours = double.parse(model.mealPenaltyHours ?? "0");

      if (afterFullTime == false) {
        hours = 10 - overT;

        // otHours = overT;
      } else {
        hours = 10;
      }
    }

    // Calculate OT and DT rates
    double otHoursRate = rate * 1.5 * otHours;
    double dtHoursRate = rate * 2 * dtHours;
    double mealPenalty = mealHours * rate * 1.5;

    // Calculate total for the current position
    double totalCount =
        (rate * hours) + otHoursRate + dtHoursRate + mealPenalty;

    // Add to the grand total
    total += totalCount;
  }

  return total;
}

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
// 3. Adjust if date2 is before or equal to date1 (overnight shift adjustment).
    if (!date2.isAfter(date1)) {
      // If date2 is before or exactly equal to date1, add one day
      date2 = date2.add(const Duration(days: 1));
    }

    // 4. Calculate the total time difference in hours.
    int differenceInMs = date2.difference(date1).inMilliseconds;
    double totalHours = differenceInMs / (1000 * 60 * 60);
    double timeDiff = double.parse(totalHours.toStringAsFixed(2));

    // 5. Determine the "full day" and "half day" end times.
    // Convert the full day threshold (in hours) into milliseconds.
    int fullDayMilliseconds = (terms?.fullDayHours)! * 60 * 60 * 1000;

    int halfDayMilliseconds = (terms?.halfDayHours)! * 60 * 60 * 1000;

    // Use whichever comes first: date1 + fullDay or date2.
    DateTime candidateFullDay =
        date1.add(Duration(milliseconds: fullDayMilliseconds));
    DateTime fullTimeEnd =
        candidateFullDay.isBefore(date2) ? candidateFullDay : date2;

    DateTime candidateHalfTimeEnd =
        date1.add(Duration(milliseconds: halfDayMilliseconds));
    DateTime halfTimeEnd =
        candidateHalfTimeEnd.isBefore(date2) ? candidateHalfTimeEnd : date2;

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
    DateTime overlapEnd =
        fullTimeEnd.isBefore(midnightTo6amEnd) ? fullTimeEnd : midnightTo6amEnd;

    DateTime overlapHalfDayEnd =
        halfTimeEnd.isBefore(midnightTo6amEnd) ? halfTimeEnd : midnightTo6amEnd;

    double overtimeHours = 0.0;
    double overtimeHalfDay = 0.0;

    if (overlapEnd.isAfter(overlapStart)) {
      overtimeHours =
          overlapEnd.difference(overlapStart).inMilliseconds / (1000 * 60 * 60);
      overtimeHours = double.parse(overtimeHours.toStringAsFixed(2));

      overtimeHalfDay =
          overlapHalfDayEnd.difference(overlapStart).inMilliseconds /
              (1000 * 60 * 60);
      overtimeHalfDay = double.parse(overtimeHalfDay.toStringAsFixed(2));
    }

    // 8. Determine if the shift is "after full time"
    // (i.e. the full-time period ends before the overtime window begins).
    bool afterFullTime = !fullTimeEnd.isAfter(midnightTo6amStart);

    return {
      "timeDiff": timeDiff,
      "afterFullTime": afterFullTime,
      "overtime": overtimeHours,
      "overtimeHalfDay": overtimeHalfDay,
    };
  } catch (error) {
    // In case of any error, return safe defaults.
    return {
      "timeDiff": 0.00,
      "afterFullTime": true,
      "overtime": 0.00,
      "overtimeHalfDay": 0.00,
    };
  }
}

DataColumn tableColum(String value) {
  return DataColumn(
      label: CustomText(
    text: value,
    textColor: whiteColor,
    textSize: 9,
  ));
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

DataRow positionTaxAndTotal(String field, String value) {
  return DataRow(color: const WidgetStatePropertyAll(blackColor), cells: [
    const DataCell(SizedBox.shrink()),
    const DataCell(SizedBox.shrink()),
    const DataCell(SizedBox.shrink()),
    const DataCell(SizedBox.shrink()),
    // const DataCell(SizedBox.shrink()),
    // const DataCell(SizedBox.shrink()),
    // const DataCell(SizedBox.shrink()),
    // const DataCell(SizedBox.shrink()),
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

Widget infoTitleValue(String title, String value) {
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
      SizedBox(
        height: 0.5.h,
      )
    ],
  );
}

double _calculatePositionTotal(PositionsDetails position, dynamic eventData) {
  final rate = (position.estimateAppliedRate?.toDouble() ?? 0) > 0
      ? position.estimateAppliedRate?.toDouble() ?? 0.0
      : position.defaultRate?.toDouble() ?? 0.0;

  final quantity = position.quantity ?? 1;

  // Calculate break durations
  DateTime? break1 = DateTime.tryParse(position.firstBreak ?? "");
  DateTime? break1In = DateTime.tryParse(position.afterFirstBreakIn ?? "");
  DateTime? break2 = DateTime.tryParse(position.secondBreak ?? "");
  DateTime? break2In = DateTime.tryParse(position.afterSecondBreakIn ?? "");

  double? hoursDifferenceBreak2;
  double? hoursDifferenceBreak1;
  if (break1 != null && break1In != null) {
    int differencebreak1 = break1In.difference(break1).inMilliseconds;
    int absoluteDifference1 = differencebreak1.abs();
    // Convert milliseconds to hours
    hoursDifferenceBreak1 = absoluteDifference1 / (1000 * 60 * 60);
  }

  if (break2 != null && break2In != null) {
    int differencebreak2 = break2In.difference(break2).inMilliseconds;
    int absoluteDifference2 = differencebreak2.abs();
    // Convert milliseconds to hours
    hoursDifferenceBreak2 = absoluteDifference2 / (1000 * 60 * 60);
  }

  // Get the absolute value of the time difference
  double firstBreak = 0;
  double secondBreak = 0;
  if ((position.selectOption ?? "").contains("1 hour walk away")) {
    if (position.timeIn == "TBD" || position.timeOut == "TBD") {
      firstBreak = hoursDifferenceBreak1 ?? 0;
      secondBreak = hoursDifferenceBreak2 ?? 0;
    } else {
      firstBreak = hoursDifferenceBreak1 ?? 0;
      secondBreak = hoursDifferenceBreak2 ?? 0;
    }
  }
  // Calculate time differences
  final timeIn = position.actualStart ?? position.timeIn;
  final timeOut = position.actualEnd ?? position.timeOut;
  final timeDiffData = getDifferenceInHours(
    CustomWidgets.utcToTimezoneDateAndTime(
        timeIn!, eventData?.eventTimeZone ?? ""),
    CustomWidgets.utcToTimezoneDateAndTime(
        timeOut!, eventData?.eventTimeZone ?? ""),
    position.selectOption ?? "",
    terms: eventData?.terms,
  );

  final breaks = {
    "firstBreak": firstBreak,
    "secondBreak": secondBreak,
  };

  // Get calculation data
  final data = Calculator.calcEstimateForInvoice(
    terms: eventData?.terms,
    appliedRate: rate.toDouble(),
    isHalfDay: (position.isHalfdayHours?.value ?? false),
    isHDOverride: (position.isHalfDayManualOverride?.value ?? false),
    timeDiffData: timeDiffData,
    breaks: breaks,
    numberOfHours: position.numberOfHours?.toDouble() ?? 0,
    givenOtAndDt: {
      "givenOt": position.oT,
      "givenDt": position.dT,
    },
  );

  // Calculate totals
  final estimate = (data["estimate"] ?? 0.0) * quantity;
  final mealHours = double.tryParse(position.mealPenaltyHours ?? "0") ?? 0.0;
  final mealPenalty = mealHours * rate * 1.5;

  return estimate + mealPenalty;
}

void generatePdInvoice(EventData eventData, List<SessionData> sessionData,
    ContactInformationData contactInformationData,
    [Configuration? configuration,
    String? invoiceNumber,
    String? invoicePoNumber] // <-- add this parameter
    ) async {
  try {
    AdminApprovedEventAndPositionsController controller =
        Get.put(AdminApprovedEventAndPositionsController());
    AdminApprovedEventController adminApprovedEventController =
        Get.put(AdminApprovedEventController());
    final pdf = pw.Document();
    final logo = pw.MemoryImage(
      (await rootBundle.load('assets/images/ic_splash_logo4.png'))
          .buffer
          .asUint8List(),
    );
    final double totalWidth = PdfPageFormat.a4.width - 20;
    final double columnWidth = totalWidth / 6;
    const int rowsPerPage = 25; // Adjust based on content density
    double grandTotal = 0.0;

    // Calculate totals
    final currentSessionIds = configuration?.sessionId ?? [];
    final filteredSessions = sessionData
        .where((session) => currentSessionIds.contains(session.sId))
        .toList();
    final invoiceType = adminApprovedEventController.selectedInvoiceType.value;

    double subtotalAmount = filteredSessions.fold(
        0.0,
        (sum, session) =>
            sum +
            (controller.sessionPositions[session.sId]?.fold(
                    0.0,
                    (s, p) =>
                        s! +
                        _calculatePositionTotal(
                            p,
                            controller
                                .newRequestDetailModel.value.eventData)) ??
                0.0));
    final reimbursementItems = adminApprovedEventController
        .reimbursementAmountList
        .where((element) =>
            filteredSessions.any((session) => session.sId == element.sessionId))
        .expand((element) => element.reimbursements ?? [])
        .toList();

    double reimbursementTotal = reimbursementItems.fold(
        0.0, (sum, r) => sum + (r.totalApprovedAmount ?? 0.0));
    double vatAmount =
        (subtotalAmount * (eventData.tax?.taxValue?.toDouble() ?? 0)) / 100.0;
    grandTotal = subtotalAmount + reimbursementTotal + vatAmount;

    // Header widget
    pw.Widget buildHeader() => pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Container(
              width: PdfPageFormat.a4.width / 2 - 20,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Date: ${DateFormat('MMM dd, yyyy').format(DateTime.tryParse(eventData.eventEnd ?? '') ?? DateTime.now())}',
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 10),
                  pw.Text(
                    'Recipient: ${contactInformationData.company?.isNotEmpty == true ? '${contactInformationData.company}' : '${contactInformationData.firstName ?? ''} ${contactInformationData.lastName ?? ''}'}',
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 10),
                  pw.Text(
                    'Event: ${eventData.eventName ?? ''} - ${eventData.eventVenue ?? ''}',
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 10),
                  if (invoicePoNumber != null && invoicePoNumber.isNotEmpty)
                    pw.Text(
                      'PO Number: ${invoicePoNumber ?? ''}',
                      style: pw.TextStyle(
                        fontSize: 10,
                        color: PdfColors.black,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  if (invoicePoNumber != null && invoicePoNumber.isNotEmpty)
                    pw.SizedBox(height: 10),
                  pw.Text(
                    'Email: ${contactInformationData.email ?? ''}',
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 10),
                  pw.Text(
                    'Phone: ${PhoneNumberFormatter.formattedPhoneNumber(contactInformationData.mobile ?? '')}',
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            pw.Container(
              width: PdfPageFormat.a4.width / 2 - 20,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Container(
                    width: PdfPageFormat.a4.width * 0.25,
                    alignment: pw.Alignment.centerRight,
                    child: pw.Image(logo),
                  ),
                  pw.SizedBox(height: 10),
                  pw.Text(
                    '8817 Burleson Manor Rd\nManor, TX 78653\n(512) 365-0440\naccounts@showphaze.com',
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                      lineSpacing: 1.5,
                    ),
                    textAlign: pw.TextAlign.right,
                  ),
                ],
              ),
            ),
          ],
        );

    // Table header
    pw.Widget buildTableHeader() => pw.Container(
          decoration: const pw.BoxDecoration(
            color: PdfColor.fromInt(0xffD175B6),
            borderRadius: pw.BorderRadius.only(
              topRight: pw.Radius.circular(5),
              topLeft: pw.Radius.circular(5),
            ),
          ),
          padding: const pw.EdgeInsets.all(8),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
            children: [
              invoicePdfRow(columnWidth, 'Date'),
              invoicePdfRow(columnWidth, 'Time'),
              invoicePdfRow(columnWidth, 'Activity'),
              invoicePdfRow(columnWidth, 'Quantity'),
              invoicePdfRow(columnWidth, 'Rate'),
              invoicePdfRow(columnWidth, 'Amount'),
            ],
          ),
        );

    // Footer
    pw.Widget buildFooter() => pw.Column(
          children: [
            pw.Container(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Container(
                    width: PdfPageFormat.a4.width / 10,
                    child: pw.Text(
                      'Tax (${eventData.tax?.taxValue?.toStringAsFixed(0) ?? '0'}%)',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                  pw.SizedBox(width: 20),
                  pw.Container(
                    child: pw.Text(
                      '\$${vatAmount.toStringAsFixed(2)}',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            pw.Divider(color: PdfColors.black, thickness: 1),
            pw.Container(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Container(
                    width: PdfPageFormat.a4.width / 10,
                    child: pw.Text(
                      'Grand Total',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                  pw.SizedBox(width: 20),
                  pw.Container(
                    child: pw.Text(
                      '\$${grandTotal.toStringAsFixed(2)}',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );

    // Generate rows for a session
    List<pw.TableRow> generateSessionRows(SessionData session) {
      final rows = <pw.TableRow>[];
      if (invoiceType == 'perDay') {
        final dayGroups = <String, Map<String, dynamic>>{};
        controller.sessionPositions[session.sId]?.forEach((position) {
          final rate = (position.estimateAppliedRate?.toDouble() ?? 0) > 0
              ? position.estimateAppliedRate?.toDouble() ?? 0.0
              : position.defaultRate?.toDouble() ?? 0.0;
          final quantity = position.quantity ?? 1;

          DateTime? break1 = DateTime.tryParse(position.firstBreak ?? "");
          DateTime? break1In =
              DateTime.tryParse(position.afterFirstBreakIn ?? "");
          DateTime? break2 = DateTime.tryParse(position.secondBreak ?? "");
          DateTime? break2In =
              DateTime.tryParse(position.afterSecondBreakIn ?? "");

          double? hoursDifferenceBreak1;
          double? hoursDifferenceBreak2;
          if (break1 != null && break1In != null) {
            hoursDifferenceBreak1 =
                break1In.difference(break1).inMilliseconds.abs() /
                    (1000 * 60 * 60);
          }
          if (break2 != null && break2In != null) {
            hoursDifferenceBreak2 =
                break2In.difference(break2).inMilliseconds.abs() /
                    (1000 * 60 * 60);
          }

          double firstBreak = 0;
          double secondBreak = 0;
          if ((position.selectOption ?? "").contains("1 hour walk away")) {
            firstBreak = hoursDifferenceBreak1 ?? 0;
            secondBreak = hoursDifferenceBreak2 ?? 0;
          }

          final timeIn = position.actualStart ?? position.timeIn;
          final timeOut = position.actualEnd ?? position.timeOut;

          final timeInFormatted = CustomWidgets.utcToTimezone(
              timeIn ?? '', eventData.eventTimeZone ?? "");
          final timeOutFormatted = CustomWidgets.utcToTimezone(
              timeOut ?? '', eventData.eventTimeZone ?? "");

          final timeDiffData = getDifferenceInHours(
            CustomWidgets.utcToTimezoneDateAndTime(
                timeIn ?? '', eventData.eventTimeZone ?? ""),
            CustomWidgets.utcToTimezoneDateAndTime(
                timeOut ?? '', eventData.eventTimeZone ?? ""),
            position.selectOption ?? "",
            terms: eventData.terms,
          );

          final breaks = {"firstBreak": firstBreak, "secondBreak": secondBreak};
          final data = Calculator.calcEstimateForInvoice(
            terms: controller.newRequestDetailModel.value.eventData?.terms,
            appliedRate: rate.toDouble(),
            isHalfDay: (position.isHalfdayHours?.value ?? false),
            isHDOverride: (position.isHalfDayManualOverride?.value ?? false),
            timeDiffData: timeDiffData,
            breaks: breaks,
            numberOfHours: position.numberOfHours?.toDouble() ?? 0,
            givenOtAndDt: {
              "givenOt": position.oT,
              "givenDt": position.dT,
            },
          );

          final ftHours = (data["ftHours"] ?? 0.0) * quantity;
          final otHours = (data["otHours"] ?? 0.0) * quantity;
          final dtHours = (data["dtHours"] ?? 0.0) * quantity;
          final mealHours =
              (double.tryParse(position.mealPenaltyHours ?? "0") ?? 0) *
                  quantity;
          final total =
              ((data["estimate"] ?? 0.0) + (mealHours * rate * 1.5)) * quantity;

          final key = position.startDate ?? "N/A";
          if (dayGroups.containsKey(key)) {
            dayGroups[key] = {
              'positions': [
                ...dayGroups[key]!['positions'],
                {
                  'name': position.positionName,
                  'ftHours': ftHours,
                  'otHours': otHours,
                  'dtHours': dtHours,
                  'mealHours': mealHours,
                  'total': total,
                  'rate': rate,
                  'quantity': quantity,
                  'timeIn': timeInFormatted,
                  'timeOut': timeOutFormatted,
                },
              ],
              'total': dayGroups[key]!['total'] + total,
            };
          } else {
            dayGroups[key] = {
              'positions': [
                {
                  'name': position.positionName,
                  'ftHours': ftHours,
                  'otHours': otHours,
                  'dtHours': dtHours,
                  'mealHours': mealHours,
                  'total': total,
                  'rate': rate,
                  'quantity': quantity,
                  'timeIn': timeInFormatted,
                  'timeOut': timeOutFormatted,
                },
              ],
              'total': total,
            };
          }
        });

        dayGroups.forEach((date, group) {
          final positions = group['positions'] as List;
          final groupTotal = group['total'] as double;
          final formattedDate =
              CustomWidgets.formattedStringDateTimeWithFormatIOS(
                  date, "E MM/dd/yyyy");
          // Format timeIn and timeOut
          final timeInFormatted = group['timeIn'];

          final timeOutFormatted = group['timeOut'];

          final timeDisplay = "${(timeInFormatted)} - ${(timeOutFormatted)}";

          for (var position in positions) {
            double baseRate = position['rate'] as double;

            if (position['ftHours'] > 0) {
              double ftHours = position['ftHours'] as double;
              double amount = ftHours * baseRate;
              rows.add(invoicePdfRowData(
                columnWidth: columnWidth,
                date: formattedDate,
                time: timeDisplay,
                activity: position['name'] ?? "N/A",
                quantity: ftHours.toStringAsFixed(2),
                rate: baseRate.toStringAsFixed(2),
                amount: amount.toStringAsFixed(2),
              ));
            }

            if (position['otHours'] > 0) {
              double otHours = position['otHours'] as double;
              double otRate = baseRate * 1.5;
              double amount = otHours * otRate;
              rows.add(invoicePdfRowData(
                columnWidth: columnWidth,
                date: formattedDate,
                time: "",
                activity: 'OT',
                quantity: otHours.toStringAsFixed(2),
                rate: otRate.toStringAsFixed(2),
                amount: amount.toStringAsFixed(2),
              ));
            }

            if (position['dtHours'] > 0) {
              double dtHours = position['dtHours'] as double;
              double dtRate = baseRate * 2.0;
              double amount = dtHours * dtRate;
              rows.add(invoicePdfRowData(
                columnWidth: columnWidth,
                date: formattedDate,
                time: "",
                activity: 'DT',
                quantity: dtHours.toStringAsFixed(2),
                rate: dtRate.toStringAsFixed(2),
                amount: amount.toStringAsFixed(2),
              ));
            }

            if (position['mealHours'] > 0) {
              double mealHours = position['mealHours'] as double;
              double mpRate = baseRate * 1.5;
              double amount = mealHours * mpRate;
              rows.add(invoicePdfRowData(
                columnWidth: columnWidth,
                date: formattedDate,
                time: "",
                activity: 'MP',
                quantity: mealHours.toStringAsFixed(2),
                rate: mpRate.toStringAsFixed(2),
                amount: amount.toStringAsFixed(2),
              ));
            }
          }

          if (invoiceType != 'hideSubTotal') {
            rows.add(invoicePdfRowData(
              columnWidth: columnWidth,
              date: '',
              time: "",
              activity: '',
              quantity: '',
              rate: 'Sub Total',
              amount: groupTotal.toStringAsFixed(2),
            ));
          }
        });
      } else {
        final positionGroups = <String, Map<String, dynamic>>{};
        controller.sessionPositions[session.sId]?.forEach((position) {
          final rate = (position.estimateAppliedRate?.toDouble() ?? 0) > 0
              ? position.estimateAppliedRate?.toDouble() ?? 0.0
              : position.defaultRate?.toDouble() ?? 0.0;
          final quantity = position.quantity ?? 1;

          DateTime? break1 = DateTime.tryParse(position.firstBreak ?? "");
          DateTime? break1In =
              DateTime.tryParse(position.afterFirstBreakIn ?? "");
          DateTime? break2 = DateTime.tryParse(position.secondBreak ?? "");
          DateTime? break2In =
              DateTime.tryParse(position.afterSecondBreakIn ?? "");

          double? hoursDifferenceBreak1;
          double? hoursDifferenceBreak2;
          if (break1 != null && break1In != null) {
            hoursDifferenceBreak1 =
                break1In.difference(break1).inMilliseconds.abs() /
                    (1000 * 60 * 60);
          }
          if (break2 != null && break2In != null) {
            hoursDifferenceBreak2 =
                break2In.difference(break2).inMilliseconds.abs() /
                    (1000 * 60 * 60);
          }

          double firstBreak = 0;
          double secondBreak = 0;
          if ((position.selectOption ?? "").contains("1 hour walk away")) {
            firstBreak = hoursDifferenceBreak1 ?? 0;
            secondBreak = hoursDifferenceBreak2 ?? 0;
          }

          final timeIn = position.actualStart ?? position.timeIn;
          final timeOut = position.actualEnd ?? position.timeOut;

          final timeInFormatted = CustomWidgets.utcToTimezone(
              timeIn ?? '', eventData.eventTimeZone ?? "");
          final timeOutFormatted = CustomWidgets.utcToTimezone(
              timeOut ?? '', eventData.eventTimeZone ?? "");
          final timeDiffData = getDifferenceInHours(
            CustomWidgets.utcToTimezoneDateAndTime(
                timeIn ?? '', eventData.eventTimeZone ?? ""),
            CustomWidgets.utcToTimezoneDateAndTime(
                timeOut ?? '', eventData.eventTimeZone ?? ""),
            position.selectOption ?? "",
            terms: eventData.terms,
          );

          final breaks = {"firstBreak": firstBreak, "secondBreak": secondBreak};
          final data = Calculator.calcEstimateForInvoice(
            terms: controller.newRequestDetailModel.value.eventData?.terms,
            appliedRate: rate.toDouble(),
            isHalfDay: (position.isHalfdayHours?.value ?? false),
            isHDOverride: (position.isHalfDayManualOverride?.value ?? false),
            timeDiffData: timeDiffData,
            breaks: breaks,
            numberOfHours: position.numberOfHours?.toDouble() ?? 0,
            givenOtAndDt: {
              "givenOt": position.oT,
              "givenDt": position.dT,
            },
          );

          final ftHours = (data["ftHours"] ?? 0.0) * quantity;
          final otHours = (data["otHours"] ?? 0.0) * quantity;
          final dtHours = (data["dtHours"] ?? 0.0) * quantity;
          final mealHours =
              (double.tryParse(position.mealPenaltyHours ?? "0") ?? 0) *
                  quantity;
          final total =
              ((data["estimate"] ?? 0.0) + (mealHours * rate * 1.5)) * quantity;

          // Construct the grouping key using provided attributes
          final key = [
            position.positionId ?? "N/A",
            position.startDate ?? "N/A",
            position.oT?.toString() ?? "0",
            ftHours.toString(),
            otHours.toString(),
            dtHours.toString(),
            position.isHalfdayHours?.value.toString() ?? "false",
            position.isHalfDayManualOverride?.value.toString() ?? "false",
            position.assignedContractor ?? "N/A",
            mealHours.toString(),
            "${firstBreak}_$secondBreak",
          ].join('_');

          if (positionGroups.containsKey(key)) {
            positionGroups[key] = {
              'quantity': positionGroups[key]!['quantity'] + quantity,
              'ftHours': positionGroups[key]!['ftHours'] + ftHours,
              'otHours': positionGroups[key]!['otHours'] + otHours,
              'dtHours': positionGroups[key]!['dtHours'] + dtHours,
              'mealHours': positionGroups[key]!['mealHours'] + mealHours,
              'total': positionGroups[key]!['total'] + total,
              'rate': rate,
              'name': position.positionName,
              'date': position.startDate,
              'isHalfdayHours': position.isHalfdayHours?.value ?? false,
              'isHalfDayManualOverride':
                  position.isHalfDayManualOverride?.value ?? false,
              'assignedContractor': position.assignedContractor ?? "N/A",
              'breaks': breaks,
              'timeIn': timeInFormatted,
              'timeOut': timeOutFormatted,
            };
          } else {
            positionGroups[key] = {
              'quantity': quantity,
              'ftHours': ftHours,
              'otHours': otHours,
              'dtHours': dtHours,
              'mealHours': mealHours,
              'total': total,
              'rate': rate,
              'name': position.positionName,
              'date': position.startDate,
              'isHalfdayHours': position.isHalfdayHours?.value ?? false,
              'isHalfDayManualOverride':
                  position.isHalfDayManualOverride?.value ?? false,
              'assignedContractor': position.assignedContractor ?? "N/A",
              'breaks': breaks,
              'timeIn': timeInFormatted,
              'timeOut': timeOutFormatted,
            };
          }
        });

        positionGroups.forEach((key, group) {
          double baseRate = group['rate'] as double;
          double groupTotal = 0.0;
          String formattedDate =
              CustomWidgets.formattedStringDateTimeWithFormatIOS(
                  group['date'], "E MM/dd/yyyy");
          // Format timeIn and timeOut for FT row only
          final timeInFormatted = group['timeIn'];

          final timeOutFormatted = group['timeOut'];

          final timeDisplay = "${(timeInFormatted)} - ${(timeOutFormatted)}";

          if (group['ftHours'] > 0) {
            double ftHours = group['ftHours'] as double;
            double amount = ftHours * baseRate;
            groupTotal += amount;
            rows.add(invoicePdfRowData(
              columnWidth: columnWidth,
              date: formattedDate,
              time: timeDisplay,
              activity: group['name'] ?? "N/A",
              quantity: ftHours.toStringAsFixed(2),
              rate: baseRate.toStringAsFixed(2),
              amount: amount.toStringAsFixed(2),
            ));
          }

          if (group['otHours'] > 0) {
            double otHours = group['otHours'] as double;
            double otRate = baseRate * 1.5;
            double amount = otHours * otRate;
            groupTotal += amount;
            rows.add(invoicePdfRowData(
              columnWidth: columnWidth,
              date: formattedDate,
              time: "",
              activity: 'OT',
              quantity: otHours.toStringAsFixed(2),
              rate: otRate.toStringAsFixed(2),
              amount: amount.toStringAsFixed(2),
            ));
          }

          if (group['dtHours'] > 0) {
            double dtHours = group['dtHours'] as double;
            double dtRate = baseRate * 2.0;
            double amount = dtHours * dtRate;
            groupTotal += amount;
            rows.add(invoicePdfRowData(
              columnWidth: columnWidth,
              date: formattedDate,
              time: "",
              activity: 'DT',
              quantity: dtHours.toStringAsFixed(2),
              rate: dtRate.toStringAsFixed(2),
              amount: amount.toStringAsFixed(2),
            ));
          }

          if (group['mealHours'] > 0) {
            double mealHours = group['mealHours'] as double;
            double mpRate = baseRate * 1.5;
            double amount = mealHours * mpRate;
            groupTotal += amount;
            rows.add(invoicePdfRowData(
              columnWidth: columnWidth,
              date: formattedDate,
              time: "",
              activity: 'MP',
              quantity: mealHours.toStringAsFixed(2),
              rate: mpRate.toStringAsFixed(2),
              amount: amount.toStringAsFixed(2),
            ));
          }

          if (invoiceType != 'hideSubTotal') {
            rows.add(invoicePdfRowData(
              columnWidth: columnWidth,
              date: '',
              time: "",
              activity: '',
              quantity: '',
              rate: 'Sub Total',
              amount: groupTotal.toStringAsFixed(2),
            ));
          }
        });
      }
      return rows;
    }

// Returns the formatted "Last Generated On" string for the PDF footer
    String getLastGeneratedOnText(AdminApprovedEventController controller) {
      final generatedOn = controller.currentConfig?.invoiceGeneratedOn ?? "";
      final timezone =
          controller.submittedConfiguredEstimateModel.value.eventTimezone ??
              "UTC";
      final formatted = CustomWidgets.utcDateAndTimeToTimezone(
        generatedOn,
        timezone,
        "E MM/dd/yyyy, 'at' hh:mm a",
      );
      return "Last Generated On: $formatted";
    }

    // Build pages
    pdf.addPage(
      pw.MultiPage(
        pageTheme: const pw.PageTheme(margin: pw.EdgeInsets.all(10.0)),
        build: (pw.Context context) {
          List<pw.Widget> content = [];

          content.add(buildHeader());
          content.add(pw.SizedBox(height: 20));
          content.add(
            pw.Container(
              width: double.infinity,
              alignment: pw.Alignment.center,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.Text(
                    'Invoice',
                    style: pw.TextStyle(
                      fontSize: 26,
                      fontWeight: pw.FontWeight.bold,
                      color: pinkPdfColor,
                    ),
                    textAlign: pw.TextAlign.center,
                  ),
                  if ((invoiceNumber ?? '').isNotEmpty)
                    pw.Padding(
                      padding: const pw.EdgeInsets.only(top: 4),
                      child: pw.Text(
                        'Invoice No.: $invoiceNumber',
                        style: pw.TextStyle(
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.black,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
          content.add(pw.SizedBox(height: 10));
          content.add(pw.Divider(color: PdfColors.black, thickness: 2));

          for (int i = 0; i < filteredSessions.length; i++) {
            var session = filteredSessions[i];
            final isLastSession = i == filteredSessions.length - 1;

            final sessionRows = generateSessionRows(session);
            final sessionName = session.sessionName ?? "N/A";
            final startDate =
                CustomWidgets.formattedStringDateTimeWithFormatIOS(
                    session.sessionStart ?? "", "E MM/dd/yyyy");
            final endDate = CustomWidgets.formattedStringDateTimeWithFormatIOS(
                session.sessionEnd ?? "", "E MM/dd/yyyy");

            // Create one table per session including header, session name row, and data rows
            final tableRows = <pw.TableRow>[];

            // Table header
            tableRows.add(
              pw.TableRow(children: [buildTableHeader()]),
            );

            // Session name using existing pdfSessionName builder
            tableRows.add(
              pw.TableRow(
                children: [
                  pw.Container(
                      padding: const pw.EdgeInsets.all(6),
                      alignment: pw.Alignment.centerLeft,
                      child: pdfSessionName(
                          columnWidth, '$sessionName ($startDate - $endDate)')),
                  pw.Container(),
                  pw.Container(),
                  pw.Container(),
                  pw.Container(),
                  pw.Container(),
                  pw.Divider(color: PdfColors.black, thickness: 1)
                ],
              ),
            );
// Divider row with bottom border on entire row
            tableRows.add(
              pw.TableRow(
                decoration: pw.BoxDecoration(
                  border: pw.Border(
                    top: pw.BorderSide.none,
                    left: pw.BorderSide.none,
                    right: pw.BorderSide.none,
                    bottom: pw.BorderSide(color: pinkPdfColor),
                  ),
                ),
                children: [
                  pw.Container(),
                  pw.Container(),
                  pw.Container(),
                  pw.Container(),
                  pw.Container(),
                  pw.Container(),
                ],
              ),
            );

            // All rows generated for the session
            tableRows.addAll(sessionRows);

            // Add Reimbursements section
            if (isLastSession) {
              // Group reimbursements by category
              final reimbursementGroups = <String, double>{};

              adminApprovedEventController.reimbursementAmountList
                  .where((element) => filteredSessions
                      .any((session) => session.sId == element.sessionId))
                  .expand((element) => element.reimbursements ?? [])
                  .forEach((reimbursement) {
                final category =
                    reimbursement.reImbursementCategoryType ?? 'N/A';
                final amount = reimbursement.totalApprovedAmount ?? 0.0;
                reimbursementGroups[category] =
                    (reimbursementGroups[category] ?? 0.0) + amount;
              });

              if (reimbursementGroups.isNotEmpty) {
                // Add Reimbursements header
                tableRows.add(
                  invoicePdfRowData(
                    columnWidth: columnWidth,
                    date: '',
                    time: "",
                    activity: 'REIMBURSEMENTS',
                    quantity: '',
                    rate: '',
                    amount: '',
                  ),
                );

                // Add grouped reimbursements
                reimbursementGroups.forEach((category, total) {
                  tableRows.add(invoicePdfRowData(
                    columnWidth: columnWidth,
                    date: '',
                    time: "",
                    activity: 'Reimbursement ($category)',
                    quantity: '',
                    rate: '',
                    amount: total.toStringAsFixed(2),
                  ));
                });

                // Add empty row before totals
              }
            }
            if (isLastSession) {
              tableRows.add(pw.TableRow(children: [buildFooter()]));
            }
            content.add(
              pw.Table(
                border: pw.TableBorder(
                  top: pw.BorderSide.none,
                  bottom: pw.BorderSide(color: pinkPdfColor),
                  left: pw.BorderSide(color: pinkPdfColor),
                  right: pw.BorderSide(color: pinkPdfColor),
                ),
                children: tableRows,
              ),
            );
          }

          // content.add(buildFooter());
          content.add(pw.SizedBox(height: 20));
          content.add(
            pw.Center(
              child: pw.Text(
                'This is a computer generated invoice. No signature is required.',
                style:
                    pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
              ),
            ),
          );

          return content;
        },
        footer: (pw.Context context) {
          return pw.Container(
            margin: const pw.EdgeInsets.only(top: 10),
            child: pw.Stack(
              children: [
                pw.Align(
                  alignment: pw.Alignment.bottomCenter,
                  child: pw.Text(
                    'Page ${context.pageNumber} of ${context.pagesCount}',
                    style: pw.TextStyle(
                      fontSize: 11,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.grey,
                    ),
                  ),
                ),
                if (context.pageNumber == context.pagesCount)
                  pw.Align(
                    alignment: pw.Alignment.bottomRight,
                    child: pw.Text(
                      getLastGeneratedOnText(adminApprovedEventController),
                      style: pw.TextStyle(
                        fontSize: 9,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.black,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );

    // Save and share
    final String dir = (await Directory.systemTemp.createTemp('invoice')).path;
    final String path = '$dir/${eventData.eventName ?? 'PO'}-Invoice.pdf';
    final File file = File.fromUri(Uri.parse(path));
    await file.writeAsBytes(await pdf.save());
    log('PDF saved to $path');
    final box = Get.context!.findRenderObject() as RenderBox?;
    if (await file.exists()) {
      log('File exists: $path');
      Share.shareXFiles([XFile(path)],
          sharePositionOrigin: box!.localToGlobal(Offset.zero) & box.size);
    } else {
      log('File not found: $path');
    }
  } catch (e, stackTrace) {
    log('Error generating PDF: $e', stackTrace: stackTrace);
    Get.snackbar('Error', 'Failed to generate PDF. Dataset may be too large.');
  }
}

pw.TableRow invoicePdfRowData({
  required double columnWidth,
  // required String itemCount,
  // required String description,
  // required String quantity,
  // required String ft,
  // required String ot,
  // required String dt,
  // required String mp,
  // required String rate,
  // required String amount
  required String date,
  required String time,
  required String activity,
  required String quantity,
  required String rate,
  required String amount,
}) {
  return pw.TableRow(children: [
    pw.Column(children: [
      pw.Container(
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
          children: [
            // invoicePdfRow2(columnWidth, itemCount),
            // invoicePdfRow2(columnWidth, description),
            // invoicePdfRow2(columnWidth, quantity),
            // invoicePdfRow2(columnWidth, ft),
            // invoicePdfRow2(columnWidth, ot),
            // invoicePdfRow2(columnWidth, dt),
            // invoicePdfRow2(columnWidth, mp),
            // invoicePdfRow2(columnWidth, rate),
            // invoicePdfRow2(columnWidth, amount),
            invoicePdfRow2(columnWidth, date),
            invoicePdfRow2(columnWidth, time),
            invoicePdfRow2(columnWidth, activity),
            invoicePdfRow2(columnWidth, quantity),
            invoicePdfRow2(columnWidth, rate),
            invoicePdfRow2(columnWidth, amount),
          ],
        ),
      ),
      pw.Divider(
        color: pinkPdfColor,
        thickness: 1,
      ),
    ])
  ]);
}

pw.Container invoicePdfRow(double columnWidth, String title) {
  return pw.Container(
    width: columnWidth,
    alignment: pw.Alignment.center,
    child: pw.Text(
      title,
      style: pw.TextStyle(
        fontSize: 10,
        fontWeight: pw.FontWeight.bold,
      ),
    ),
  );
}

pw.Container invoicePdfRow2(double columnWidth, String title) {
  return pw.Container(
    width: columnWidth,
    alignment: pw.Alignment.center,
    child: pw.Text(
      title,
      textAlign: pw.TextAlign.center,
      style: pw.TextStyle(
        fontSize: 8,
        fontWeight: pw.FontWeight.normal,
      ),
    ),
  );
}

pw.Container pdfSessionName(double columnWidth, String title) {
  return pw.Container(
    padding: const pw.EdgeInsets.only(left: 8),
    child: pw.Text(
      title,
      style: pw.TextStyle(
        fontSize: 8,
        fontWeight: pw.FontWeight.normal,
      ),
    ),
  );
}
