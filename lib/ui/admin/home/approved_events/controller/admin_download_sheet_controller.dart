// import 'package:flutter/cupertino.dart';
// import 'package:get/get.dart';
// import 'package:showphaze/network/client/api_url.dart';
// import 'package:showphaze/network/client/dio_client.dart';
// import 'package:showphaze/network/model/admin_model/admin_download_signin_sheet_model.dart';
// import 'package:showphaze/network/model/common_models/list_response.dart';
// import 'package:showphaze/widgets/colors.dart';
// import 'package:showphaze/widgets/custom_widgets.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pw;
// import 'package:path_provider/path_provider.dart';
// import 'dart:io';
// import 'package:intl/intl.dart';

// class AdminDownloadSheetController extends GetxController {
//   Future<void> downloadSigninSheet(String eventId) async {
//     CustomWidgets.showLoader();
//     try {
//       final response = await DioClient().get(
//         "${ApiUrls.getSessionDetails}?eventId=$eventId",
//       );

//       final data = ListResponse<AdminDownloadSigninSheetModel>.fromJson(
//         response?.data,
//         (json) => AdminDownloadSigninSheetModel.fromJson(json),
//       );

//       if (data.success ?? false) {
//         final eventName = data.data!.first.eventName ?? "Event";
//         // CORRECTED: Call the right method
//         await generateAndSaveContractorListPdf(data.data!, eventName);
//       } else {
//         CustomWidgets.errorSnackBar(content: data.message ?? "No data found");
//       }
//     } catch (e) {
//       debugPrint("Error: $e");
//       CustomWidgets.errorSnackBar(content: "Failed to generate PDF");
//     } finally {
//       CustomWidgets.hideLoader();
//     }
//   }

//   Future<void> generateAndSaveContractorListPdf(
//       List<AdminDownloadSigninSheetModel> sessions, String eventName) async {
//     final pdf = pw.Document();

//     final pinkColor = PdfColor.fromHex('#D175B6');

//     // Get coordinators from first session
//     final coordinators = sessions.isNotEmpty
//         ? sessions.first.coordinators ?? <Coordinator>[]
//         : <Coordinator>[];

//     // 1. Group positions by date FIRST
//     final Map<String, List<Position>> positionsByDate = {};

//     for (var session in sessions) {
//       for (var position in session.positions ?? []) {
//         String dateKey =
//             _formatContractorDate(position.startDate) ?? 'Unknown Date';
//         positionsByDate.putIfAbsent(dateKey, () => []).add(position);
//       }
//     }

//     // 2. Group positions by session for each date
//     final Map<String, Map<String, List<Position>>> sessionData = {};

//     for (var session in sessions) {
//       String sessionName = session.sessionName ?? 'Unknown Session';
//       sessionData[sessionName] = {};

//       for (var position in session.positions ?? []) {
//         String dateKey =
//             _formatContractorDate(position.startDate) ?? 'Unknown Date';
//         sessionData[sessionName]!.putIfAbsent(dateKey, () => []).add(position);
//       }
//     }

//     int currentPage = 0;
//     int totalPages = _calculateTotalPages(sessionData);

//     // 3. Create pages - Follow the exact structure from the sample PDF
//     for (var sessionEntry in sessionData.entries) {
//       final sessionName = sessionEntry.key;
//       final dateMap = sessionEntry.value;

//       // Sort dates chronologically
//       final sortedDates = dateMap.keys.toList()
//         ..sort((a, b) => _compareDates(a, b));

//       for (var date in sortedDates) {
//         currentPage++;

//         pdf.addPage(
//           pw.Page(
//             pageFormat: PdfPageFormat.a4,
//             margin: const pw.EdgeInsets.all(30),
//             build: (context) {
//               final positions = dateMap[date] ?? [];

//               return pw.Column(
//                 crossAxisAlignment: pw.CrossAxisAlignment.start,
//                 children: [
//                   // Event Name Header
//                   pw.Center(
//                     child: pw.Text(
//                       'Event: $eventName',
//                       style: pw.TextStyle(
//                         fontSize: 14,
//                         fontWeight: pw.FontWeight.bold,
//                       ),
//                     ),
//                   ),

//                   pw.SizedBox(height: 4),

//                   // "Contractor List" Title
//                   pw.Center(
//                     child: pw.Text(
//                       'Contractor List',
//                       style: pw.TextStyle(
//                         fontSize: 18,
//                         fontWeight: pw.FontWeight.bold,
//                       ),
//                     ),
//                   ),

//                   pw.SizedBox(height: 12),

//                   // Coordinator Info Section - Top Right
//                   pw.Row(
//                     mainAxisAlignment: pw.MainAxisAlignment.end,
//                     children: [
//                       pw.Column(
//                         crossAxisAlignment: pw.CrossAxisAlignment.start,
//                         children: [
//                           pw.Text(
//                             'Coordinator Info',
//                             style: pw.TextStyle(
//                               fontSize: 10,
//                               fontWeight: pw.FontWeight.bold,
//                             ),
//                           ),
//                           ...coordinators.expand((coordinator) => [
//                                 pw.SizedBox(height: 2),
//                                 pw.Text(
//                                   coordinator.name ?? '',
//                                   style: const pw.TextStyle(fontSize: 9),
//                                 ),
//                                 pw.Text(
//                                   _formatPhoneNumber(coordinator.mobile ?? ''),
//                                   style: const pw.TextStyle(fontSize: 9),
//                                 ),
//                               ]),
//                         ],
//                       ),
//                     ],
//                   ),

//                   pw.SizedBox(height: 16),

//                   // Session Header with Pink Background
//                   pw.Text(
//                     'Session: $sessionName - $date',
//                     style: pw.TextStyle(
//                       color: PdfColors.black,
//                       fontWeight: pw.FontWeight.bold,
//                       fontSize: 12,
//                     ),
//                     textAlign: pw.TextAlign.center,
//                   ),

//                   pw.SizedBox(height: 12),

//                   // Table Header
//                   pw.Table(
//                     border: pw.TableBorder.all(
//                       color: PdfColors.grey300,
//                       width: 0.5,
//                     ),
//                     columnWidths: {
//                       0: const pw.FixedColumnWidth(70), // Date
//                       1: const pw.FixedColumnWidth(90), // Position
//                       2: const pw.FixedColumnWidth(100), // Name
//                       3: const pw.FixedColumnWidth(130), // Email
//                       4: const pw.FixedColumnWidth(85), // Phone
//                       5: const pw.FixedColumnWidth(60), // Time In
//                       6: const pw.FixedColumnWidth(60), // Time Out
//                     },
//                     children: [
//                       // Header Row
//                       pw.TableRow(
//                         decoration: pw.BoxDecoration(
//                           color: pinkColor,
//                         ),
//                         children: [
//                           _buildTableHeaderCell('Date'),
//                           _buildTableHeaderCell('Position'),
//                           _buildTableHeaderCell('Name'),
//                           _buildTableHeaderCell('Email'),
//                           _buildTableHeaderCell('Phone'),
//                           _buildTableHeaderCell('Time In'),
//                           _buildTableHeaderCell('Time Out'),
//                         ],
//                       ),
//                     ],
//                   ),

//                   // Table Rows
//                   pw.Table(
//                     border: pw.TableBorder.all(
//                       color: PdfColors.grey300,
//                       width: 0.5,
//                     ),
//                     columnWidths: {
//                       0: const pw.FixedColumnWidth(70),
//                       1: const pw.FixedColumnWidth(90),
//                       2: const pw.FixedColumnWidth(100),
//                       3: const pw.FixedColumnWidth(130),
//                       4: const pw.FixedColumnWidth(85),
//                       5: const pw.FixedColumnWidth(60),
//                       6: const pw.FixedColumnWidth(60),
//                     },
//                     children: positions.map((position) {
//                       return pw.TableRow(
//                         children: [
//                           _buildTableCell(date),
//                           _buildTableCell(position.positionName ?? ''),
//                           _buildTableCell(
//                             position.preferredName ??
//                                 position.contractorName ??
//                                 '',
//                           ),
//                           _buildTableCell(position.email ?? ''),
//                           _buildTableCell(
//                               _formatPhoneNumber(position.mobile ?? '')),
//                           _buildTableCell(_formatTime(position.timeIn)),
//                           _buildTableCell(_formatTime(position.timeOut)),
//                         ],
//                       );
//                     }).toList(),
//                   ),

//                   pw.Spacer(),

//                   // Page Number
//                   pw.Center(
//                     child: pw.Text(
//                       'Page $currentPage of $totalPages',
//                       style: pw.TextStyle(
//                         fontSize: 10,
//                         color: PdfColors.grey600,
//                       ),
//                     ),
//                   ),
//                 ],
//               );
//             },
//           ),
//         );
//       }
//     }

//     // Save PDF
//     try {
//       final dir = await getApplicationDocumentsDirectory();
//       String newPath = "${dir.path}/ShowPhaze";

//       final myDir = Directory(newPath);
//       if (!await myDir.exists()) {
//         await myDir.create(recursive: true);
//       }
//       final fileName =
//           '${eventName.replaceAll(' ', '_')}_${DateTime.now().millisecondsSinceEpoch}.pdf';
//       final file = File('${myDir.path}/$fileName');
//       await file.writeAsBytes(await pdf.save());

//       CustomWidgets.successSnackBar(content: 'PDF saved: ${file.path}');
//     } catch (e) {
//       debugPrint("File Save Error: $e");
//       CustomWidgets.errorSnackBar(content: "Failed to save PDF file");
//     }
//   }

//   // Helper Methods

//   pw.Widget _buildTableHeaderCell(String text) {
//     return pw.Container(
//       padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 4),
//       child: pw.Text(
//         text,
//         style: pw.TextStyle(
//           color: PdfColors.white,
//           fontSize: 10,
//           fontWeight: pw.FontWeight.bold,
//         ),
//         textAlign: pw.TextAlign.center,
//       ),
//     );
//   }

//   pw.Widget _buildTableCell(String text) {
//     return pw.Container(
//       padding: pw.EdgeInsets.symmetric(vertical: 6, horizontal: 4),
//       child: pw.Text(
//         text.isEmpty ? '-' : text,
//         style: pw.TextStyle(fontSize: 9),
//         maxLines: 2,
//         textAlign: pw.TextAlign.center,
//       ),
//     );
//   }

//   String _formatContractorDate(String? isoDate) {
//     if (isoDate == null || isoDate.isEmpty) return 'Unknown Date';
//     try {
//       final date = DateTime.parse(isoDate);
//       return DateFormat('EEE, MMM d').format(date); // Tue, Jan 6
//     } catch (e) {
//       return isoDate;
//     }
//   }

//   String _formatTime(String? time) {
//     if (time == null || time.isEmpty) return 'TBD';
//     try {
//       // Handle different time formats
//       if (time.contains('T')) {
//         // ISO format
//         final dateTime = DateTime.parse(time);
//         return DateFormat('hh:mm a').format(dateTime).toUpperCase();
//       } else {
//         // Already formatted time
//         return time.toUpperCase();
//       }
//     } catch (e) {
//       return time;
//     }
//   }

//   String _formatPhoneNumber(String phone) {
//     if (phone.isEmpty) return '-';
//     // Format: XXX-XXX-XXXX
//     final cleaned = phone.replaceAll(RegExp(r'[^\d]'), '');
//     if (cleaned.length >= 10) {
//       return '${cleaned.substring(0, 3)}-${cleaned.substring(3, 6)}-${cleaned.substring(6, 10)}';
//     }
//     return phone;
//   }

//   int _compareDates(String a, String b) {
//     try {
//       final format = DateFormat('EEE, MMM d');
//       return format.parse(a).compareTo(format.parse(b));
//     } catch (e) {
//       return a.compareTo(b);
//     }
//   }

//   int _calculateTotalPages(
//       Map<String, Map<String, List<Position>>> sessionData) {
//     int total = 0;
//     for (var session in sessionData.values) {
//       total += session.keys.length;
//     }
//     return total;
//   }
// }
