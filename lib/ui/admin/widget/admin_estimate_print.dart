import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'dart:math' as math;
import 'package:share_plus/share_plus.dart';
import 'package:showphaze/utils/calculationInbackgroundTask.dart';
import 'package:showphaze/network/model/configured_estimate_model.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/utils/calculator.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/phone_formatter.dart';

final PdfColor pinkPdfColor = PdfColor.fromHex('#D175B6');
final PdfColor whitePdfColor = PdfColor.fromHex('#ffffff');

void generatePdfEstimate(
    EventData eventData,
    List<SessionData> sessionData,
    ContactInformationData contactInformationData,
    Map<String, List<PositionsDetails>> sessionPositions,
    CalculationResult result,
    [Configuration? configuration,
    String? estimateNumber,
    String? poNumber]) async {
  configuration ??= Configuration();
  final pdf = pw.Document();
  final logo = pw.MemoryImage(
    (await rootBundle.load('assets/images/ic_splash_logo4.png'))
        .buffer
        .asUint8List(),
  );
  final double totalWidth = PdfPageFormat.a4.width - 20;
  final double columnWidth = totalWidth / 7;

  pdf.addPage(
    pw.MultiPage(
      pageTheme: const pw.PageTheme(
        margin: pw.EdgeInsets.all(10.0),
      ),
      build: (pw.Context context) => <pw.Widget>[
        _buildHeader(logo, eventData, contactInformationData, poNumber ?? '',
            totalWidth, columnWidth),
        pw.SizedBox(height: 20),
        pw.Container(
          width: double.infinity,
          alignment: pw.Alignment.center,
          child: pw.Column(
            children: [
              pw.Text(
                'Estimate',
                style: pw.TextStyle(
                  fontSize: 26,
                  color: pinkPdfColor,
                  fontWeight: pw.FontWeight.bold,
                ),
                textAlign: pw.TextAlign.center,
              ),
              if (estimateNumber != null && estimateNumber.isNotEmpty)
                pw.Text(
                  'Estimate Number: $estimateNumber',
                  style: pw.TextStyle(
                    fontSize: 12,
                    color: PdfColors.black,
                    fontWeight: pw.FontWeight.normal,
                  ),
                  textAlign: pw.TextAlign.center,
                ),
            ],
          ),
        ),
        pw.SizedBox(height: 10),
        pw.Divider(color: PdfColors.black, thickness: 1),
        pw.Container(
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: pinkPdfColor),
            borderRadius: pw.BorderRadius.circular(5),
          ),
          child: pw.Column(
            children: [
              // Table Header
              pw.Container(
                decoration: const pw.BoxDecoration(
                  color: PdfColor.fromInt(0xffD175B6),
                  borderRadius: pw.BorderRadius.only(
                      topRight: pw.Radius.circular(5),
                      topLeft: pw.Radius.circular(5)),
                ),
                padding: const pw.EdgeInsets.all(8),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
                  children: [
                    invoicePdfRow(columnWidth, 'Date'),
                    invoicePdfRow(columnWidth, 'Position'),
                    invoicePdfRow(columnWidth, 'Time'),
                    invoicePdfRow(columnWidth, 'Description'),
                    invoicePdfRow(columnWidth, 'Qty'),
                    invoicePdfRow(columnWidth, 'Rate'),
                    invoicePdfRow(columnWidth, 'Amount'),
                  ],
                ),
              ),
              pw.SizedBox(height: 10),
              // Sessions and Rows
              ..._buildSessionContent(sessionData, sessionPositions, eventData,
                  configuration!, columnWidth),
            ],
          ),
        ),
        pw.Divider(color: pinkPdfColor, thickness: 1),
        pw.SizedBox(height: 20),
        _buildFooter(eventData, result, sessionData, configuration),
      ],
    ),
  );

  // // Save and share the PDF
  final String dir = (await Directory.systemTemp.createTemp('estimate')).path;
  final String path = '$dir/${eventData.eventName}-Estimate.pdf';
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
}

List<pw.Widget> _buildSessionContent(
    List<SessionData> allSessions,
    Map<String, List<PositionsDetails>> sessionPositions,
    EventData eventData,
    Configuration configuration,
    double columnWidth) {
  List<pw.Widget> content = [];
  final configuredSessions = allSessions
      .where(
          (session) => configuration.sessionId?.contains(session.sId) ?? false)
      .toList();

  configuredSessions
      .sort((a, b) => (a.sessionStart ?? "").compareTo(b.sessionStart ?? ""));

  for (var session in configuredSessions) {
    content.add(
      pw.Column(
        children: [
          pw.Container(
            padding: const pw.EdgeInsets.only(left: 8),
            child: pw.Text(
              "${session.sessionName} (${CustomWidgets.formattedStringDates(session.sessionStart ?? "")} - ${CustomWidgets.formattedStringDates(session.sessionEnd ?? "")})",
              style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.Divider(color: pinkPdfColor, thickness: 1),
        ],
      ),
    );

    final positions = sessionPositions[session.sId] ?? [];

    if (positions.isEmpty) {
      // Show "No Positions Available" row
      content.add(
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(vertical: 8, horizontal: 10),
          child: pw.Text(
            "No Positions Available",
            style: pw.TextStyle(fontSize: 9, fontStyle: pw.FontStyle.italic),
          ),
        ),
      );
      content.add(pw.Divider(color: pinkPdfColor, thickness: 1));
      continue; // Skip to next session
    }
    final positionsByDate = _groupPositionsByDate(positions);
    final dateGroups = positionsByDate.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    for (final dateGroup in dateGroups) {
      final date = dateGroup.key;
      final positions = dateGroup.value;

      // Group positions using the new key logic
      final Map<String, Map<String, dynamic>> positionGroups = {};

      for (final position in positions) {
        final double? estimateAppliedRate =
            position.estimateAppliedRate?.toDouble();
        final double? defaultRate = position.defaultRate?.toDouble();
        final appliedRate =
            (estimateAppliedRate == null || estimateAppliedRate == 0)
                ? (defaultRate ?? 0.0)
                : estimateAppliedRate;

        // Skip invalid rates
        // if (appliedRate <= 0) {
        //   debuglog('Invalid rate for position ${position.positionId}');
        //   continue;
        // }

        final isTbd = position.timeIn == null ||
            position.timeIn == "TBD" ||
            position.timeOut == null ||
            position.timeOut == "TBD";

        // Calculate time difference
        double timeDiff = 0;
        bool afterFullTime = true;
        double overT = 0;
        double overF = 0;
        Map times = {};
        if (!isTbd) {
          times = formattedTime(position.timeIn ?? "", position.timeOut ?? "",
              eventData.eventTimeZone ?? "");
        }
        final timeDiffData = Calculator.calculateTimeDiffNew(
            times['timeIn'].toString(),
            times['timeOut'].toString(),
            position.selectOption ?? "",
            isHalfday: position.isHalfdayHours?.value ?? false,
            terms: eventData.terms);
        if (isTbd) {
          timeDiff =
              double.tryParse(position.numberOfHours.toString() ?? "0") ?? 0;
        } else {
          timeDiff = timeDiffData['timeDiff'] ?? 0;
          afterFullTime = timeDiffData['afterFullTime'];
          overT = timeDiffData['overtime'];
          overF = timeDiffData['overtimeHalfDay'];
        }

        // Prepare terms for calcEstimateFOROTDT
        // final terms = {
        //   'fullDayHours': (position.isHalfdayHours?.value ?? false)
        //       ? eventData.terms?.halfDayHours
        //       : eventData.terms?.fullDayHours,
        //   'halfDayHours': (position.isHalfdayHours?.value ?? false)
        //       ? 0
        //       : eventData.terms?.halfDayHours,
        //   'overTimeHours': eventData.terms?.overTimeHours,
        // };

        // Calculate hours and estimates using calcEstimateFOROTDT
        final estimateData = Calculator.calcEstimateFOROTDT(
          eventData.terms,
          appliedRate,
          timeDiff,
          afterFullTime: afterFullTime,
          overT: (position.isHalfdayHours?.value ?? false)
              ? overF
              : overT, // overtimeForHalfDay: overF,
          isHalfDay: position.isHalfdayHours?.value,
          isHDOverride: position.isHalfDayManualOverride?.value,
          breaks:
              "${position.firstBreak?.toString() ?? "0"}_${position.secondBreak?.toString() ?? "0"}",
          position: position,
        );

        double regularHours = estimateData['hours'] ?? 0;
        double midnightHours = estimateData['overT'] ?? 0;
        double otHours = estimateData['otHours'] ?? 0;
        double dtHours = estimateData['dtHours'] ?? 0;
        // double mealHours = (position.firstBreak?.toDouble() ?? 0) + (position.secondBreak?.toDouble() ?? 0);
        double total = (estimateData['regular'] ?? 0) +
            (estimateData['overtime'] ?? 0) +
            (estimateData['doubleTime'] ?? 0);

        // Create the grouping key
        final key = [
          position.positionId ?? "N/A",
          position.startDate ?? "N/A",
          position.oT?.toString() ?? "0",
          regularHours.toString(),
          midnightHours.toString(),
          otHours.toString(),
          dtHours.toString(),
          position.isHalfdayHours?.value.toString() ?? "false",
          position.isHalfDayManualOverride?.value.toString() ?? "false",
          position.assignedContractor ?? "N/A",
          appliedRate.toString(),
          "${position.firstBreak?.toString() ?? "0"}_${position.secondBreak?.toString() ?? "0"}",
        ].join('_');

        // Update positionGroups
        double quantity = 1; // Each position counts as one unit
        if (positionGroups.containsKey(key)) {
          positionGroups[key] = {
            'quantity': positionGroups[key]!['quantity'] + quantity,
            'normalHours': regularHours,
            'ftHours': positionGroups[key]!['ftHours'] + regularHours,
            'otHours': positionGroups[key]!['otHours'] + otHours,
            'dtHours': positionGroups[key]!['dtHours'] + dtHours,
            'total': positionGroups[key]!['total'] + total,
            'midnightHours':
                positionGroups[key]!['midnightHours'] + midnightHours,
            'startTime': !isTbd
                ? CustomWidgets.utcToTimezone(
                        position.timeIn ?? "", eventData.eventTimeZone ?? "") ??
                    ""
                : "",
            'endTime': !isTbd
                ? CustomWidgets.utcToTimezone(position.timeOut ?? "",
                        eventData.eventTimeZone ?? "") ??
                    ""
                : "",
            'isTbd': isTbd,
            'numberOfHours': position.numberOfHours?.toInt() ?? 0,
            'rate': positionGroups[key]!['rate'] ?? appliedRate,
            'name': position.positionName,
            'date': position.startDate,
            'isHalfdayHours': position.isHalfdayHours?.value ?? false,
            'isHalfDayManualOverride':
                position.isHalfDayManualOverride?.value ?? false,
            'assignedContractor': position.assignedContractor ?? "N/A",
            'breaks':
                "${position.firstBreak?.toString() ?? "0"}_${position.secondBreak?.toString() ?? "0"}",
          };
        } else {
          positionGroups[key] = {
            'quantity': quantity,
            'normalHours': regularHours,
            'ftHours': regularHours,
            'otHours': otHours,
            'dtHours': dtHours,
            'midnightHours': midnightHours,
            'total': total,
            'rate': appliedRate,
            'startTime': !isTbd
                ? CustomWidgets.utcToTimezone(
                        position.timeIn ?? "", eventData.eventTimeZone ?? "") ??
                    ""
                : "",
            'endTime': !isTbd
                ? CustomWidgets.utcToTimezone(position.timeOut ?? "",
                        eventData.eventTimeZone ?? "") ??
                    ""
                : "",
            'isTbd': isTbd,
            'numberOfHours': position.numberOfHours?.toInt() ?? 0,
            'name': position.positionName,
            'date': position.startDate,
            'isHalfdayHours': position.isHalfdayHours?.value ?? false,
            'isHalfDayManualOverride':
                position.isHalfDayManualOverride?.value ?? false,
            'assignedContractor': position.assignedContractor ?? "N/A",
            'breaks':
                "${position.firstBreak?.toString() ?? "0"}_${position.secondBreak?.toString() ?? "0"}",
          };
        }
      }

      // Date Row
      content.add(pw.Column(children: [
        pw.Container(
          child: pw.Row(children: [
            pw.Expanded(
              child: pw.Padding(
                padding:
                    const pw.EdgeInsets.symmetric(vertical: 4, horizontal: 10),
                child: pw.Text(
                  CustomWidgets.formattedStringDates(date),
                  style:
                      pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9),
                ),
              ),
            ),
            ...List.generate(10, (index) => pw.Container()),
          ]),
        ),
        pw.Divider(color: pinkPdfColor, thickness: 1),
      ]));

      // Process grouped positions
      for (final group in positionGroups.entries) {
        final groupData = group.value;
        final normalHours = groupData['normalHours'] as double;
        final quantity = groupData['quantity'] as double;
        final ftHours = groupData['ftHours'] as double;
        final otHours = groupData['otHours'] as double;
        final dtHours = groupData['dtHours'] as double;
        final midnightHours = groupData['midnightHours'] as double;
        final total = groupData['total'] as double;
        final rate = groupData['rate'] as double;
        final positionName = groupData['name'] as String?;
        final isHalfdayHours = groupData['isHalfdayHours'] as bool;

        // Regular hours row
        if (ftHours > 0) {
          content.add(_buildPositionRow(
            date: date,
            positionName: positionName ?? "",
            isTbd: groupData['isTbd'] as bool,
            startTime: groupData['startTime'] as String,
            endTime: groupData['endTime'] as String,
            numberOfHours: groupData['numberOfHours'] as int,
            description: isHalfdayHours
                ? "Half Day Rate - ${quantity.toStringAsFixed(0)} @ ${normalHours.toStringAsFixed(0)}hrs"
                : "${quantity.toStringAsFixed(0)} @ ${normalHours.toStringAsFixed(0)}hrs",
            quantity: ftHours,
            rate: rate,
            amount: ftHours * rate,
            columnWidth: columnWidth,
            isFirstRow: true,
          ));
        }

        // Midnight hours row
        if (midnightHours > 0) {
          content.add(_buildPositionRow(
            date: date,
            positionName: "",
            isTbd: false,
            startTime: "",
            endTime: "",
            numberOfHours: 0,
            description:
                "After Midnight Rate - ${quantity.toStringAsFixed(0)} @ ${midnightHours.toStringAsFixed(1)}hrs",
            quantity: midnightHours,
            rate: rate * 1.5,
            amount: midnightHours * rate * 1.5,
            columnWidth: columnWidth,
          ));
        }

        // Overtime hours row
        if (otHours > 0) {
          content.add(_buildPositionRow(
            date: date,
            positionName: "",
            isTbd: false,
            startTime: "",
            endTime: "",
            numberOfHours: 0,
            description:
                "Over Time Rate - ${quantity.toStringAsFixed(0)} @ ${otHours.toStringAsFixed(0)}hrs",
            quantity: otHours,
            rate: rate * 1.5,
            amount: otHours * rate * 1.5,
            columnWidth: columnWidth,
          ));
        }

        // Double time hours row
        if (dtHours > 0) {
          content.add(_buildPositionRow(
            date: date,
            positionName: "",
            isTbd: false,
            startTime: "",
            endTime: "",
            numberOfHours: 0,
            description:
                "Double Time Rate - ${quantity.toStringAsFixed(0)} @ ${dtHours.toStringAsFixed(0)}hrs",
            quantity: dtHours,
            rate: rate * 2,
            amount: dtHours * rate * 2,
            columnWidth: columnWidth,
          ));
        }

        content.add(pw.Divider(color: pinkPdfColor, thickness: 1));
      }
    }
  }
  return content;
}

// New helper methods
// double _calculateRegularHours(
//     double timeDiff, double midnightHours, double fullDayHours) {
//   double nonMidnightTime = timeDiff - midnightHours;
//   double availableRegular = fullDayHours - midnightHours;
//   return math.min(nonMidnightTime, availableRegular).clamp(0, fullDayHours);
// }

// double _calculateRegularOvertime(double timeDiff, double midnightHours,
//     double overtimeCap, double fullDayHours) {
//   double nonMidnightTime = timeDiff - midnightHours;
//   double regularHours =
//       _calculateRegularHours(timeDiff, midnightHours, fullDayHours);
//   return (nonMidnightTime - regularHours).clamp(0, overtimeCap); // 2-hour cap
// }

// double _calculateDoubleTimeHours(double timeDiff, double regularHours,
//     double regularOvertime, double midnightHours) {
//   return (timeDiff - regularHours - regularOvertime - midnightHours)
//       .clamp(0, double.infinity);
// }

pw.Widget _buildPositionRow({
  required String date,
  required String positionName,
  required String description,
  required double quantity,
  required bool isTbd,
  required String startTime,
  required String endTime,
  required double rate,
  required double amount,
  required int numberOfHours,
  required double columnWidth,
  bool isFirstRow = false,
}) {
  return pw.Container(
    // decoration: pw.BoxDecoration(
    //   border: pw.Border(top: pw.BorderSide(color: pinkPdfColor, width: 0.5)),
    // ),
    child: pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.start,
        children: [
          invoicePdfRow2(columnWidth,
              isFirstRow ? CustomWidgets.formattedStringDates(date) : ""),
          invoicePdfRow2(columnWidth, isFirstRow ? positionName : ""),
          invoicePdfRow2(
              columnWidth,
              isFirstRow
                  ? (isTbd
                      ? "TBD ($numberOfHours Hours)"
                      : "$startTime - $endTime")
                  : ""),
          invoicePdfRow2(columnWidth, description),
          invoicePdfRow2(columnWidth, quantity.toStringAsFixed(1)),
          invoicePdfRow2(columnWidth, "\$${rate.toStringAsFixed(2)}"),
          invoicePdfRow2(columnWidth, "\$${amount.toStringAsFixed(2)}"),
        ],
      ),
    ),
  );
}

Map<String, List<PositionsDetails>> _groupPositionsByDate(
    List<PositionsDetails> positions) {
  final Map<String, List<PositionsDetails>> grouped = {};
  for (var position in positions) {
    final dateKey = position.startDate ?? "";
    if (!grouped.containsKey(dateKey)) {
      grouped[dateKey] = [];
    }
    grouped[dateKey]!.add(position);
  }
  return grouped;
}

pw.Widget _buildHeader(
    pw.ImageProvider logo,
    EventData eventData,
    ContactInformationData contactInformationData,
    String poNumber,
    double totalWidth,
    double columnWidth) {
  return pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Container(
        width: PdfPageFormat.a4.width / 2 - 20,
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'Date: ${CustomWidgets.formattedStringDates((eventData.estimateGeneratedAt ?? DateTime.now()).toString())}',
              style: const pw.TextStyle(
                fontSize: 10,
                // fontWeight: pw.FontWeight.bold,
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
              style: const pw.TextStyle(
                fontSize: 10,
                // fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 10),
            if (poNumber.isNotEmpty)
              pw.Text(
                'PO Number: ${poNumber ?? ''}',
                style: pw.TextStyle(
                  fontSize: 10,
                  color: PdfColors.black,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            if (poNumber.isNotEmpty) pw.SizedBox(height: 10),
            pw.Text(
              'Email: ${contactInformationData.email ?? ''}',
              style: const pw.TextStyle(
                fontSize: 10,
                // fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 10),
            pw.Text(
              'Phone: ${PhoneNumberFormatter.formattedPhoneNumber(contactInformationData.mobile ?? '')}',
              style: const pw.TextStyle(
                fontSize: 10,
                // fontWeight: pw.FontWeight.bold,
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
}

pw.Widget _buildFooter(EventData eventData, CalculationResult result,
    List<SessionData> sessionData, configuration) {
  return pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Expanded(
        flex: 7,
        child: _buildTermsSection(eventData),
      ),
      buildEstimateSummary(result, sessionData ?? [], configuration, eventData),
    ],
  );
}

pw.Container invoicePdfRow(double columnWidth, String title) {
  return pw.Container(
    width: columnWidth,
    alignment: pw.Alignment.center,
    child: pw.Text(
      title,
      style: pw.TextStyle(
        fontSize: 8,
        color: whitePdfColor,
        fontWeight: pw.FontWeight.bold,
      ),
      textAlign: pw.TextAlign.center,
    ),
  );
}

pw.Widget _buildTermsSection(EventData event) {
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.SizedBox(height: 16),
      pw.Text('Terms:',
          style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold, color: pinkPdfColor)),
      pw.Text('Half day hours:    ${event.terms?.halfDayHours ?? 0} Hours'),
      pw.Text('Full day hours:    ${event.terms?.fullDayHours ?? 0} Hours'),
      pw.Text('Overtime hours:   ${event.terms?.overTimeHours ?? 0} Hours'),
      pw.Text('Note: Rest of the hours will be double time hours',
          style: pw.TextStyle(fontStyle: pw.FontStyle.italic)),
    ],
  );
}

pw.Container invoicePdfRow2(double columnWidth, String title) {
  return pw.Container(
    height: 14,
    width: columnWidth,
    alignment: pw.Alignment.center,
    child: pw.Center(
        child: pw.Text(
      title,
      textAlign: pw.TextAlign.center,
      style: pw.TextStyle(
        fontSize: 8,
        fontWeight: pw.FontWeight.normal,
      ),
    )),
  );
}

pw.Widget buildEstimateSummary(CalculationResult result,
    List<SessionData> sessions, configuration, eventData) {
  double configRegularTotal = 0;
  double configExcOTDT = 0;
  double configOTDT = 0;
  configuration.sessionId?.forEach((sessionId) {
    if (result.positionEachSessionTotals![sessionId]?['totalExcOTDT'] != null) {
      configExcOTDT +=
          result.positionEachSessionTotals![sessionId]!['totalExcOTDT']!;
    }
    if (result.positionEachSessionTotals![sessionId]?['totalOTDT'] != null) {
      configOTDT += result.positionEachSessionTotals![sessionId]!['totalOTDT']!;
    }
    if (result.positionEachSessionTotals![sessionId]?['regular'] != null) {
      configRegularTotal +=
          result.positionEachSessionTotals![sessionId]!['regular']!;
    }
  });
  // Calculate VAT based on current configuration's total and tax rate
  final taxRate = eventData.tax?.taxValue ?? 0;
  final vatAmount = configRegularTotal * (taxRate / 100);
  final grandTotal = configRegularTotal + vatAmount;

  final filterredSessions = sessions
      .where((sessions) =>
          configuration.sessionId?.contains(sessions.sId) ?? false)
      .toList();

  return pw.Expanded(
    flex: 3,
    child: pw.Container(
      alignment: pw.Alignment.topRight,
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          for (var session in filterredSessions)
            // _buildSummaryLine("${session.sessionName} (exc. OT/DT):", "+",
            //     "\$${result.positionEachSessionTotals![session.sId]?['totalExcOTDT']?.toStringAsFixed(2) ?? "0"}"),
            _buildSummaryLine("${session.sessionName} :", "+",
                "\$${result.positionEachSessionTotals![session.sId]?['regular']?.toStringAsFixed(2) ?? "0"}"),
          // for (var session in filterredSessions)
          //   _buildSummaryLine("${session.sessionName} (OT/DT):", "+",
          //       "\$${result.positionEachSessionTotals![session.sId]?['totalOTDT']?.toStringAsFixed(2) ?? "0"}"),
          pw.SizedBox(height: 8),
          pw.Divider(
            color: PdfColor.fromHex("#d48acb"),
            thickness: 1,
          ),
          pw.SizedBox(height: 8),
          // _buildSummaryLine(
          //     "Estimate (exc. OT/DT):", "", "\$${result.totalExcOTDT}"),
          // _buildSummaryLine("Estimate (exc. OT/DT):", "", "\$$configExcOTDT"),
          // _buildSummaryLine("Estimate :", "", "\$$configRegularTotal"),
          _buildSummaryLine("Total (exc. OT/DT) :", "",
              "\$${configExcOTDT.toStringAsFixed(2)}"),
          // _buildSummaryLine("Estimate OT/DT:", "", "\$${result.totalOTDT}"),
          // _buildSummaryLine("Estimate OT/DT:", "", "\$$configOTDT"),
          // _buildSummaryLine("Tax (0%)", "+", "\$${result.vatAmount}"),
          // _buildSummaryLine(
          //     "VAT ($taxRate%)", "+", "\$${vatAmount.toStringAsFixed(2)}"),
          _buildSummaryLine(
              "Total OT/DT:", "", "\$${configOTDT.toStringAsFixed(2)}"),
          pw.SizedBox(height: 10),
          // _buildSummaryLine("Grand Total:", "", "\$${result.grandTotal}",
          //     isTotal: true),
          _buildSummaryLine("Grand Total:", "", "\$$grandTotal", isTotal: true),
        ],
      ),
    ),
  );
}

pw.Widget _buildSummaryLine(String label, String prefix, String value,
    {bool isTotal = false}) {
  return pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    children: [
      pw.Text(
        label,
        style: pw.TextStyle(
          fontSize: 10,
          fontWeight: isTotal ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
      // pw.SizedBox(width: 10),
      pw.Row(children: [
        pw.Text(
          prefix,
          style: pw.TextStyle(
            fontSize: 10,
            fontWeight: isTotal ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
        // pw.SizedBox(width: 5),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: isTotal ? 12 : 10,
            fontWeight: isTotal ? pw.FontWeight.bold : pw.FontWeight.normal,
            color: isTotal ? pinkPdfColor : PdfColors.black,
          ),
        ),
      ])
    ],
  );
}

pw.Container pdfSessionName(double columnWidth, String title) {
  return pw.Container(
      padding: const pw.EdgeInsets.only(left: 8),
      child: pw.Center(
        child: pw.Text(
          title,
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(
            fontSize: 10,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ));
}

Map<String, DateTime?> formattedTime(
    String timeIn, String timeOut, String eventTimeZone) {
  DateTime? timeInDT;
  DateTime? timeOutDT;

  if (timeIn.isNotEmpty && timeOut.isNotEmpty) {
    timeInDT =
        CustomWidgets.utcToLocalDateTime(DateTime.parse(timeIn), eventTimeZone);
    timeOutDT = CustomWidgets.utcToLocalDateTime(
        DateTime.parse(timeOut), eventTimeZone);
  }

  return {"timeIn": timeInDT, "timeOut": timeOutDT};
}
