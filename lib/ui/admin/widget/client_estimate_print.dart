import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'dart:math' as math;
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:showphaze/utils/calculationInbackgroundTask.dart';
import 'package:showphaze/network/model/estimate_response_model.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/submitted_estimate_model.dart';
import 'package:showphaze/utils/calculator.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/phone_formatter.dart';

final PdfColor pinkPdfColor = PdfColor.fromHex('#D175B6');
final PdfColor whitePdfColor = PdfColor.fromHex('#ffffff');

void generatePdfEstimateClient(
    EventData eventData,
    List<SessionData> sessionData,
    ContactInformationData contactInformationData,
    List<Session> sessionPositions,
    CalculationResult result,
    [Configurations? configuration,
    String? poNumber,
    String? estimateNumber]) async {
  configuration ??= Configurations();
  final pdf = pw.Document();
  final logo = pw.MemoryImage(
    (await rootBundle.load('assets/images/ic_splash_logo4.png'))
        .buffer
        .asUint8List(),
  );
  final double totalWidth = PdfPageFormat.a4.width - 20;
  final double columnWidth = totalWidth / 6;

  pdf.addPage(
    pw.MultiPage(
      pageTheme: const pw.PageTheme(
        margin: pw.EdgeInsets.all(10.0),
      ),
      build: (pw.Context context) => <pw.Widget>[
        _buildHeader(logo, eventData, contactInformationData, totalWidth,
            columnWidth, poNumber ?? ""),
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
    List<Session> sessionPositions,
    EventData eventData,
    Configurations configuration,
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

    final positions = sessionPositions.first.positions ?? [];
    final positionsByDate = _groupPositionsByDate(positions);
    final dateGroups = positionsByDate.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    for (final dateGroup in dateGroups) {
      final date = dateGroup.key;
      final positions = dateGroup.value;

      // Group positions
      // final List<PositionsDetails> tbdPositions = [];
      final Map<String, List<PositionSubmitted>> nonTbdGroups = {};

      for (final position in positions) {
        // if (position.timeIn == "TBD" || position.timeIn == null) {
        //   tbdPositions.add(position);
        // } else {
        final formattedIn = position.timeIn ?? "";
        final formattedOut = position.timeOut ?? "";
        final rate = position.estimateAppliedRate ??
            position.positionData.defaultRate ??
            0;
        final numberOfHours = position.numberOfHours ?? "0";
        String groupKey;
        // if (position.timeIn == null || position.timeIn == "TBD") {
        //   groupKey = '${position.positionId}_${date}_$numberOfHours';
        // } else {
        //   groupKey =
        //       '${position.positionId}_${date}_${formattedIn}_${formattedOut}_$rate';
        // }
        if (position.timeIn == "TBD") {
          groupKey = [
            position.positionId ?? "N/A",
            position.startDate ?? "N/A",
            position.oT?.toString() ?? "0",
            rate,
            numberOfHours,
            position.isHalfdayHours.value.toString() ?? "false",
            position.isHalfDayManualOverride.value.toString() ?? "false",
            position.assignedContractor ?? "N/A",
            "${position.firstBreak?.toString() ?? "0"}_${position.secondBreak?.toString() ?? "0"}",
          ].join('_');
        } else {
          groupKey = [
            position.positionId ?? "N/A",
            position.startDate ?? "N/A",
            position.oT?.toString() ?? "0",
            rate,
            position.isHalfdayHours.value.toString() ?? "false",
            position.isHalfDayManualOverride.value.toString() ?? "false",
            position.assignedContractor ?? "N/A",
            "${position.firstBreak?.toString() ?? "0"}_${position.secondBreak?.toString() ?? "0"}",
          ].join('_');

          nonTbdGroups.putIfAbsent(groupKey, () => []).add(position);
        }
      }

      // Date Row
      content.add(
        pw.Container(
          decoration: pw.BoxDecoration(
              border: pw.Border(
                  bottom: pw.BorderSide(color: pinkPdfColor),
                  top: pw.BorderSide(color: pinkPdfColor))),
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
      );

      // Process TBD Positions
      // if (tbdPositions.isNotEmpty) {
      //   final Map<String, List<PositionsDetails>> tbdGroups = {};
      //   for (final position in tbdPositions) {
      //     final numberOfHours = position.numberOfHours ?? "";
      //     final groupKey = '${position.positionId}_${date}_${numberOfHours}';
      //     tbdGroups.putIfAbsent(groupKey, () => []).add(position);
      //   }

      //   for (final group in tbdGroups.entries) {
      //     final positionsInGroup = group.value;
      //     final firstPosition = positionsInGroup.first;
      //     final appliedRate = firstPosition.estimateAppliedRate ??
      //         firstPosition.positionData?.defaultRate ??
      //         0;
      //     final totalHours = 10 * positionsInGroup.length;

      //     content.add(_buildPositionRow(
      //       date: date,
      //       positionName: firstPosition.positionName ?? "",
      //       description: "${positionsInGroup.length} @ 10hrs (TBD)",
      //       quantity: totalHours.toDouble(),
      //       rate: appliedRate.toDouble(),
      //       amount: totalHours.toDouble() * appliedRate.toDouble(),
      //       columnWidth: columnWidth,
      //       showTotalHours: true,
      //       isFirstRow: true,
      //     ));
      //   }
      // }

      // Process Non-TBD Positions
      for (final group in nonTbdGroups.entries) {
        final positionsInGroup = group.value;
        final firstPosition = positionsInGroup.first;
        final double estimateAppliedRate =
            firstPosition.estimateAppliedRate!.toDouble();
        final double defaultRate =
            firstPosition.positionData.defaultRate?.toDouble() ?? 0.0;

// Use defaultRate if estimateAppliedRate is null OR 0
        final appliedRate = (estimateAppliedRate == 0)
            ? (defaultRate ?? 0.0)
            : estimateAppliedRate;

// Add validation to prevent $0 rates
        if (appliedRate <= 0) {
          debugPrint('Invalid rate for position ${firstPosition.positionId}');
          continue; // Skip this position
        }
        final isTbd =
            firstPosition.timeIn == "TBD" || firstPosition.timeOut == "TBD";

        double timeDiff = 0;
        final times = formattedTime(firstPosition.timeIn ?? "",
            firstPosition.timeOut ?? "", eventData.eventTimeZone);

        final timeDiffData = Calculator.calculateTimeDiffNew(
            times['timeIn'], times['timeOut'], firstPosition.selectOption ?? "",
            isHalfday: firstPosition.isHalfdayHours?.value ?? false,
            terms: eventData.terms);
        if (isTbd) {
          timeDiff =
              double.tryParse(firstPosition.numberOfHours.toString() ?? "0") ??
                  0;
        } else {
          timeDiff = timeDiffData['timeDiff'] ?? 0;
        }
        bool afterFullTime = timeDiffData['afterFullTime'] ?? true;
        double midnightHours =
            timeDiffData['overtime'] ?? 0; // Renamed from overT

        final double fullDayHours = eventData.terms!.fullDayHours!.toDouble();
        final double overtimeCap = eventData.terms!.overTimeHours!.toDouble();

        // Calculate hours with separate tracking
        double regularHours =
            _calculateRegularHours(timeDiff, midnightHours, fullDayHours);
        double regularOvertime = _calculateRegularOvertime(
            timeDiff, midnightHours, overtimeCap, fullDayHours);
        double doubleTimeHours = _calculateDoubleTimeHours(
            timeDiff, regularHours, regularOvertime, midnightHours);
        // Add rows for each rate type
        if (regularHours > 0) {
          content.add(_buildPositionRow(
            date: date,
            positionName: firstPosition.positionName ?? "",
            description:
                "${positionsInGroup.length} @ ${regularHours.toStringAsFixed(0)}hrs",
            quantity: regularHours,
            rate: appliedRate.toDouble(),
            amount: regularHours * appliedRate,
            columnWidth: columnWidth,
            isFirstRow: true,
          ));
        }

        if (midnightHours > 0) {
          content.add(_buildPositionRow(
            date: date,
            positionName: "",
            description:
                "After Midnight Rate - ${positionsInGroup.length} @ ${midnightHours.toStringAsFixed(0)}hrs",
            quantity: midnightHours,
            rate: appliedRate * 1.5,
            amount: midnightHours * appliedRate * 1.5,
            columnWidth: columnWidth,
          ));
        }

        if (regularOvertime > 0) {
          content.add(_buildPositionRow(
            date: date,
            positionName: "",
            description:
                "Over Time Rate - ${positionsInGroup.length} @ ${regularOvertime.toStringAsFixed(0)}hrs",
            quantity: regularOvertime,
            rate: appliedRate * 1.5,
            amount: regularOvertime * appliedRate * 1.5,
            columnWidth: columnWidth,
          ));
        }

        if (doubleTimeHours > 0) {
          content.add(_buildPositionRow(
            date: date,
            positionName: "",
            description:
                "Double Time Rate - ${positionsInGroup.length} @ ${doubleTimeHours.toStringAsFixed(0)}hrs",
            quantity: doubleTimeHours,
            rate: appliedRate * 2,
            amount: doubleTimeHours * appliedRate * 2,
            columnWidth: columnWidth,
          ));
        }
        // content.add(pw.SizedBox(height: 10));
        // // Add a divider after each group of positions
        content.add(
          pw.Divider(color: pinkPdfColor, thickness: 1),
        );
      }
    }
  }
  return content;
}

// New helper methods
double _calculateRegularHours(
    double timeDiff, double midnightHours, double fullDayHours) {
  double nonMidnightTime = timeDiff - midnightHours;
  double availableRegular = fullDayHours - midnightHours;
  return math.min(nonMidnightTime, availableRegular).clamp(0, fullDayHours);
}

double _calculateRegularOvertime(double timeDiff, double midnightHours,
    double overtimeCap, double fullDayHours) {
  double nonMidnightTime = timeDiff - midnightHours;
  double regularHours =
      _calculateRegularHours(timeDiff, midnightHours, fullDayHours);
  return (nonMidnightTime - regularHours).clamp(0, overtimeCap); // 2-hour cap
}

double _calculateDoubleTimeHours(double timeDiff, double regularHours,
    double regularOvertime, double midnightHours) {
  return (timeDiff - regularHours - regularOvertime - midnightHours)
      .clamp(0, double.infinity);
}

pw.Widget _buildPositionRow({
  required String date,
  required String positionName,
  required String description,
  required double quantity,
  required double rate,
  required double amount,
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
          invoicePdfRow2(columnWidth, description),
          invoicePdfRow2(columnWidth, quantity.toStringAsFixed(0)),
          invoicePdfRow2(columnWidth, "\$${rate.toStringAsFixed(2)}"),
          invoicePdfRow2(columnWidth, "\$${amount.toStringAsFixed(2)}"),
        ],
      ),
    ),
  );
}

Map<String, List<PositionSubmitted>> _groupPositionsByDate(
    List<PositionSubmitted> positions) {
  final Map<String, List<PositionSubmitted>> grouped = {};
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
    double totalWidth,
    double columnWidth,
    String poNumber) {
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
}

pw.Widget _buildFooter(EventData eventData, CalculationResult result,
    List<SessionData> sessionData, configuration) {
  return pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Expanded(
        flex: 1,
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
    flex: 1,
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
          _buildSummaryLine("Total (exc. OT/DT) :", "",
              "\$${configExcOTDT.toStringAsFixed(2)}"),
          // _buildSummaryLine("Estimate OT/DT:", "", "\$${result.totalOTDT}"),
          // _buildSummaryLine("Estimate OT/DT:", "", "\$$configOTDT"),
          // _buildSummaryLine("Tax (0%)", "+", "\$${result.vatAmount}"),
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
    mainAxisAlignment: pw.MainAxisAlignment.end,
    children: [
      pw.Text(
        label,
        style: pw.TextStyle(
          fontSize: 10,
          fontWeight: isTotal ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
      pw.SizedBox(width: 10),
      pw.Text(
        prefix,
        style: pw.TextStyle(
          fontSize: 10,
          fontWeight: isTotal ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
      pw.SizedBox(width: 5),
      pw.Text(
        value,
        style: pw.TextStyle(
          fontSize: isTotal ? 12 : 10,
          fontWeight: isTotal ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: isTotal ? pinkPdfColor : PdfColors.black,
        ),
      ),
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

Map formattedTime(String timeIn, String timeOut, eventTimeZone) {
  if (timeIn.isNotEmpty && timeOut.isNotEmpty) {
    timeIn =
        CustomWidgets.utcToTimezoneDateAndTime(timeIn, eventTimeZone ?? "");

    timeOut =
        CustomWidgets.utcToTimezoneDateAndTime(timeOut, eventTimeZone ?? "");
  }
  return {"timeIn": timeIn, "timeOut": timeOut};
}
