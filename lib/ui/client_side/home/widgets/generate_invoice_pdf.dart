import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
// import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:share_plus/share_plus.dart';
import 'package:showphaze/network/model/configured_estimate_model.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_controller.dart';
import 'package:showphaze/utils/calculator.dart';
import 'package:showphaze/ui/client_side/home/controller/client_config_controller.dart';
import 'package:showphaze/ui/client_side/home/controller/submitted_event_controller.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/phone_formatter.dart';
import 'package:pdf/widgets.dart' as pw;

final PdfColor pinkPdfColor = PdfColor.fromHex('#D175B6');
final PdfColor whitePdfColor = PdfColor.fromHex('#ffffff');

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

void generatePdfInvoiceClient(
    EventData eventData,
    List<SessionData> sessionData,
    ContactInformationData contactInformationData,
    [Configuration? configuration,
    String? invoiceNumber,
    String? invoicePoNumber] // <-- add this parameter
    ) async {
  try {
    SubmittedEventsController submittedEventsController =
        Get.put(SubmittedEventsController());
    final clientConfigController = Get.put(ClientConfigController());

    AdminApprovedEventController adminApprovedEventController =
        Get.put(AdminApprovedEventController());
    final pdf = pw.Document();
    final logo = pw.MemoryImage(
      (await rootBundle.load('assets/images/ic_splash_logo4.png'))
          .buffer
          .asUint8List(),
    );
    final double totalWidth = PdfPageFormat.a4.width - 20;
    final double columnWidth = totalWidth / 5;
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
            (clientConfigController.clientSessionPositions[session.sId]?.fold(
                    0.0,
                    (s, p) => s! + _calculatePositionTotal(p, eventData)) ??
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
                    style: const pw.TextStyle(
                      fontSize: 10,
                      // fontWeight: pw.FontWeight.bold,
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
        clientConfigController.clientSessionPositions[session.sId]
            ?.forEach((position) {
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
            terms: submittedEventsController
                .newRequestDetailModel.value.eventData?.terms,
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

          for (var position in positions) {
            double baseRate = position['rate'] as double;

            if (position['ftHours'] > 0) {
              double ftHours = position['ftHours'] as double;
              double amount = ftHours * baseRate;
              rows.add(invoicePdfRowData(
                columnWidth: columnWidth,
                date: formattedDate,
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
              activity: '',
              quantity: '',
              rate: 'Sub Total',
              amount: groupTotal.toStringAsFixed(2),
            ));
          }
        });
      } else {
        final positionGroups = <String, Map<String, dynamic>>{};
        clientConfigController.clientSessionPositions[session.sId]
            ?.forEach((position) {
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
            terms: submittedEventsController
                .newRequestDetailModel.value.eventData?.terms,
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
            };
          }
        });

        positionGroups.forEach((key, group) {
          double baseRate = group['rate'] as double;
          double groupTotal = 0.0;
          String formattedDate =
              CustomWidgets.formattedStringDateTimeWithFormatIOS(
                  group['date'], "E MM/dd/yyyy");

          if (group['ftHours'] > 0) {
            double ftHours = group['ftHours'] as double;
            double amount = ftHours * baseRate;
            groupTotal += amount;
            rows.add(invoicePdfRowData(
              columnWidth: columnWidth,
              date: formattedDate,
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
          if (context.pageNumber != context.pagesCount) return pw.SizedBox();
          return pw.Container(
            alignment: pw.Alignment.centerRight,
            margin: const pw.EdgeInsets.only(top: 10, right: 10),
            child: pw.Text(
              getLastGeneratedOnText(adminApprovedEventController),
              style: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.black,
              ),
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
