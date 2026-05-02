import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import 'package:showphaze/network/model/invoice_reponse_model.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/utils/calculator.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/phone_formatter.dart';

class GenerateInvoicePDF {
  static Future<void> generate(
      {required EventData eventData,
      required List<Session> sessionData,
      required ContactInformationData contactInformationData,
      required String invoiceType,
      required double subtotalAmount,
      required double vatAmount,
      required double grandTotal,
      required String? invoiceNumber,
      required String? PONumber,
      required List<Map<String, dynamic>> reimbursementTotals}) async {
    try {
      final pdf = pw.Document();
      final logo = pw.MemoryImage(
        (await rootBundle.load('assets/images/ic_splash_logo4.png'))
            .buffer
            .asUint8List(),
      );
      final double totalWidth = PdfPageFormat.a4.width - 20;
      final double columnWidth = totalWidth / 6;
      const pinkPdfColor = PdfColor.fromInt(0xFFD175B6);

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
                      'Recipient: ${contactInformationData.firstName ?? ''} ${contactInformationData.lastName ?? ''}',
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
                    if (PONumber != null && PONumber.isNotEmpty)
                      pw.Text(
                        'PO Number: $PONumber',
                        style: pw.TextStyle(
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    if (PONumber != null && PONumber.isNotEmpty)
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
              color: pinkPdfColor,
              borderRadius: pw.BorderRadius.only(
                topRight: pw.Radius.circular(5),
                topLeft: pw.Radius.circular(5),
              ),
            ),
            padding: const pw.EdgeInsets.all(8),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
              children: [
                _invoicePdfRow(columnWidth, 'Date'),
                _invoicePdfRow(columnWidth, 'Time'),
                _invoicePdfRow(columnWidth, 'Activity'),
                _invoicePdfRow(columnWidth, 'Quantity'),
                _invoicePdfRow(columnWidth, 'Rate'),
                _invoicePdfRow(columnWidth, 'Amount'),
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
              pw.Divider(color: PdfColors.black, thickness: 2),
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
      List<pw.TableRow> generateSessionRows(Session session) {
        final rows = <pw.TableRow>[];
        if (invoiceType == 'perDay') {
          final dayGroups = <String, Map<String, dynamic>>{};
          session.positions?.forEach((position) {
            final rate = (position.estimateAppliedRate?.toDouble() ?? 0) > 0
                ? position.estimateAppliedRate?.toDouble() ?? 0.0
                : position?.defaultRate?.toDouble() ?? 0.0;
            final quantity = position.quantity ?? 1;

            // Break calculations
            double firstBreak = 0;
            double secondBreak = 0;
            if ((position.selectOption ?? "").contains("1 hour walk away")) {
              firstBreak = _calculateBreakDuration(
                  position.firstBreak, position.afterFirstBreakIn);
              secondBreak = _calculateBreakDuration(
                  position.secondBreak, position.afterSecondBreakIn);
            }

            // Time calculations
            final timeIn = position.actualStart ?? position.timeIn;
            final timeOut = position.actualEnd ?? position.timeOut;
            final timeInFormatted = CustomWidgets.utcToTimezone(
                timeIn ?? '', eventData.eventTimeZone ?? "");
            final timeOutFormatted = CustomWidgets.utcToTimezone(
                timeOut ?? '', eventData.eventTimeZone ?? "");
            final timeDiffData = Calculator.calculateTimeDiffNew(
              CustomWidgets.utcToTimezoneDateAndTime(
                  timeIn ?? '', eventData.eventTimeZone ?? ""),
              CustomWidgets.utcToTimezoneDateAndTime(
                  timeOut ?? '', eventData.eventTimeZone ?? ""),
              position.selectOption ?? "",
              terms: eventData.terms,
            );

            final data = Calculator.calcEstimateForInvoice(
              terms: eventData?.terms,
              appliedRate: rate.toDouble(),
              isHalfDay: (position.isHalfdayHours?.value ?? false),
              isHDOverride: (position.isHalfDayManualOverride?.value ?? false),
              timeDiffData: timeDiffData,
              breaks: {"firstBreak": firstBreak, "secondBreak": secondBreak},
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
                ((data["estimate"] ?? 0.0) + (mealHours * rate * 1.5)) *
                    quantity;

            final key = position.startDate ?? "N/A";
            dayGroups[key] ??= {
              'positions': [],
              'total': 0.0,
            };

            dayGroups[key]!['positions']!.add({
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
            });
            dayGroups[key]!['total'] = dayGroups[key]!['total']! + total;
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
                rows.add(_invoicePdfRowData(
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
                rows.add(_invoicePdfRowData(
                  columnWidth: columnWidth,
                  date: formattedDate,
                  time: '',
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
                rows.add(_invoicePdfRowData(
                  columnWidth: columnWidth,
                  date: formattedDate,
                  time: '',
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
                rows.add(_invoicePdfRowData(
                  columnWidth: columnWidth,
                  date: formattedDate,
                  time: '',
                  activity: 'MP',
                  quantity: mealHours.toStringAsFixed(2),
                  rate: mpRate.toStringAsFixed(2),
                  amount: amount.toStringAsFixed(2),
                ));
              }
            }

            if (invoiceType != 'hideSubTotal') {
              rows.add(_invoicePdfRowData(
                columnWidth: columnWidth,
                date: '',
                time: '',
                activity: '',
                quantity: '',
                rate: 'Sub Total',
                amount: groupTotal.toStringAsFixed(2),
              ));
            }
          });
        } else {
          final positionGroups = <String, Map<String, dynamic>>{};
          session.positions?.forEach((position) {
            final rate = (position.estimateAppliedRate?.toDouble() ?? 0) > 0
                ? position.estimateAppliedRate?.toDouble() ?? 0.0
                : position?.defaultRate?.toDouble() ?? 0.0;
            final quantity = position.quantity ?? 1;

            // Break calculations
            double firstBreak = 0;
            double secondBreak = 0;
            if ((position.selectOption ?? "").contains("1 hour walk away")) {
              firstBreak = _calculateBreakDuration(
                  position.firstBreak, position.afterFirstBreakIn);
              secondBreak = _calculateBreakDuration(
                  position.secondBreak, position.afterSecondBreakIn);
            }

            // Time calculations
            final timeIn = position.actualStart ?? position.timeIn;
            final timeOut = position.actualEnd ?? position.timeOut;

            final timeInFormatted = CustomWidgets.utcToTimezone(
                timeIn ?? '', eventData.eventTimeZone ?? "");
            final timeOutFormatted = CustomWidgets.utcToTimezone(
                timeOut ?? '', eventData.eventTimeZone ?? "");
            final timeDiffData = Calculator.calculateTimeDiffNew(
              CustomWidgets.utcToTimezoneDateAndTime(
                  timeIn ?? '', eventData.eventTimeZone ?? ""),
              CustomWidgets.utcToTimezoneDateAndTime(
                  timeOut ?? '', eventData.eventTimeZone ?? ""),
              position.selectOption ?? "",
              terms: eventData.terms,
            );

            final data = Calculator.calcEstimateForInvoice(
              terms: eventData?.terms,
              appliedRate: rate.toDouble(),
              isHalfDay: (position.isHalfdayHours?.value ?? false),
              isHDOverride: (position.isHalfDayManualOverride?.value ?? false),
              timeDiffData: timeDiffData,
              breaks: {"firstBreak": firstBreak, "secondBreak": secondBreak},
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
                ((data["estimate"] ?? 0.0) + (mealHours * rate * 1.5)) *
                    quantity;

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

            positionGroups[key] ??= {
              'quantity': 0,
              'ftHours': 0.0,
              'otHours': 0.0,
              'dtHours': 0.0,
              'mealHours': 0.0,
              'total': 0.0,
              'rate': rate,
              'name': position.positionName,
              'date': position.startDate,
              'isHalfdayHours': position.isHalfdayHours?.value ?? false,
              'isHalfDayManualOverride':
                  position.isHalfDayManualOverride?.value ?? false,
              'assignedContractor': position.assignedContractor ?? "N/A",
              'timeIn': timeInFormatted,
              'timeOut': timeOutFormatted,
            };

            positionGroups[key]!['quantity'] =
                positionGroups[key]!['quantity']! + quantity;
            positionGroups[key]!['ftHours'] =
                positionGroups[key]!['ftHours']! + ftHours;
            positionGroups[key]!['otHours'] =
                positionGroups[key]!['otHours']! + otHours;
            positionGroups[key]!['dtHours'] =
                positionGroups[key]!['dtHours']! + dtHours;
            positionGroups[key]!['mealHours'] =
                positionGroups[key]!['mealHours']! + mealHours;
            positionGroups[key]!['total'] =
                positionGroups[key]!['total']! + total;
          });

          positionGroups.forEach((key, group) {
            double baseRate = group['rate'] as double;
            double groupTotal = 0.0;
            String formattedDate =
                CustomWidgets.formattedStringDateTimeWithFormatIOS(
                    group['date'], "E MM/dd/yyyy");

            // Format timeIn and timeOut
            final timeInFormatted = group['timeIn'];

            final timeOutFormatted = group['timeOut'];

            final timeDisplay = "${(timeInFormatted)} - ${(timeOutFormatted)}";

            if (group['ftHours'] > 0) {
              double ftHours = group['ftHours'] as double;
              double amount = ftHours * baseRate;
              groupTotal += amount;
              rows.add(_invoicePdfRowData(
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
              rows.add(_invoicePdfRowData(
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
              rows.add(_invoicePdfRowData(
                columnWidth: columnWidth,
                date: formattedDate,
                time: '',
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
              rows.add(_invoicePdfRowData(
                columnWidth: columnWidth,
                date: formattedDate,
                time: '',
                activity: 'MP',
                quantity: mealHours.toStringAsFixed(2),
                rate: mpRate.toStringAsFixed(2),
                amount: amount.toStringAsFixed(2),
              ));
            }

            if (invoiceType != 'hideSubTotal') {
              rows.add(_invoicePdfRowData(
                columnWidth: columnWidth,
                date: '',
                time: '',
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

      // Add pages to PDF
      pdf.addPage(
        pw.MultiPage(
          pageTheme: const pw.PageTheme(margin: pw.EdgeInsets.all(10.0)),
          footer: (pw.Context context) {
            return pw.Container(
              alignment: pw.Alignment.center,
              child: pw.Text(
                'Page ${context.pageNumber} of ${context.pagesCount}',
                style: const pw.TextStyle(
                  fontSize: 10,
                  color: PdfColors.grey,
                ),
              ),
            );
          },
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

            for (int i = 0; i < sessionData.length; i++) {
              var session = sessionData[i];
              final isLastSession = i == sessionData.length - 1;

              final sessionRows = generateSessionRows(session);
              final sessionName = session.sessionName ?? "N/A";
              final startDate =
                  CustomWidgets.formattedStringDateTimeWithFormatIOS(
                      session.sessionStart ?? "", "E MM/dd/yyyy");
              final endDate =
                  CustomWidgets.formattedStringDateTimeWithFormatIOS(
                      session.sessionEnd ?? "", "E MM/dd/yyyy");

              final tableRows = <pw.TableRow>[];
              if (i == 0) {
                tableRows.add(pw.TableRow(children: [buildTableHeader()]));
              }
              tableRows.add(
                pw.TableRow(
                  children: [
                    _pdfSessionName(
                      columnWidth,
                      '$sessionName ($startDate - $endDate)',
                    ),
                    pw.Container(),
                    pw.Container(),
                    pw.Container(),
                    pw.Container(),
                  ],
                ),
              );
              tableRows.add(
                pw.TableRow(
                  decoration: const pw.BoxDecoration(
                    border: pw.Border(
                      bottom: pw.BorderSide(color: pinkPdfColor),
                    ),
                  ),
                  children: List.filled(5, pw.Container()),
                ),
              );
              tableRows.addAll(sessionRows);

              // Add Reimbursements section
              // Add Reimbursements section
              if (isLastSession) {
                // Group reimbursements by category
                if (reimbursementTotals.isNotEmpty) {
                  // Add grouped reimbursements using a for loop
                  for (var entry in reimbursementTotals.asMap().entries) {
                    tableRows.add(_invoicePdfRowData(
                      columnWidth: columnWidth,
                      date: '',
                      time: '',
                      activity: '',
                      quantity: '',
                      rate: 'Reimbursement (${entry.value['categoryType']})',
                      amount: entry.value['total'].toString(),
                    ));
                  }

                  // Add empty row before totals
                }
              }
              if (isLastSession) {
                tableRows.add(pw.TableRow(children: [buildFooter()]));
              }
              content.add(
                pw.Table(
                  border: const pw.TableBorder(
                    left: pw.BorderSide(color: pinkPdfColor),
                    right: pw.BorderSide(color: pinkPdfColor),
                    bottom: pw.BorderSide(color: pinkPdfColor),
                  ),
                  children: tableRows,
                ),
              );
            }

            content.add(pw.SizedBox(height: 20));
            content.add(
              pw.Center(
                child: pw.Text(
                  'This is a computer generated invoice. No signature is required.',
                  style: pw.TextStyle(
                      fontSize: 10, fontWeight: pw.FontWeight.bold),
                ),
              ),
            );

            return content;
          },
        ),
      );

      // Save and share
      final String dir =
          (await Directory.systemTemp.createTemp('invoice')).path;
      final String path = '$dir/${eventData.eventName ?? 'PO'}-Invoice.pdf';
      final File file = File.fromUri(Uri.parse(path));
      await file.writeAsBytes(await pdf.save());
      if (await file.exists()) {
        Share.shareXFiles([XFile(path)]);
      } else {
        Get.snackbar('Error', 'Failed to save PDF file');
      }
    } catch (e, stackTrace) {
      Get.snackbar('Error', 'Failed to generate PDF: ${e.toString()}');
    }
  }

  // Helper functions
  static double _calculateBreakDuration(String? start, String? end) {
    final startTime = DateTime.tryParse(start ?? "");
    final endTime = DateTime.tryParse(end ?? "");
    if (startTime != null && endTime != null) {
      return endTime.difference(startTime).inMilliseconds.abs() /
          (1000 * 60 * 60);
    }
    return 0.0;
  }

  static pw.Container _invoicePdfRow(double columnWidth, String title) {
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

  static pw.TableRow _invoicePdfRowData({
    required double columnWidth,
    required String date,
    required String time,
    required String activity,
    required String quantity,
    required String rate,
    required String amount,
  }) {
    return pw.TableRow(children: [
      pw.Container(
        padding: const pw.EdgeInsets.symmetric(vertical: 4),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
          children: [
            _invoicePdfRow2(columnWidth, date),
            _invoicePdfRow2(columnWidth, time),
            _invoicePdfRow2(columnWidth, activity),
            _invoicePdfRow2(columnWidth, quantity),
            _invoicePdfRow2(columnWidth, rate),
            _invoicePdfRow2(columnWidth, amount),
          ],
        ),
      ),
    ]);
  }

  static pw.Container _invoicePdfRow2(double columnWidth, String title) {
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

  static pw.Widget _pdfSessionName(double columnWidth, String title) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(6),
      alignment: pw.Alignment.centerLeft,
      child: pw.Text(
        title,
        style: pw.TextStyle(
          fontSize: 8,
          fontWeight: pw.FontWeight.normal,
        ),
      ),
    );
  }
}
