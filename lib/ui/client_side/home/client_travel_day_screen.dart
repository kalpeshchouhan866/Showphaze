import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:sizer/sizer.dart';

import '../../admin/home/approved_events/controller/travel_day_controller.dart';

class ClientTravelDayViewDialog extends StatefulWidget {
  final String? contractorName;
  final String? positionName;
  final String? eventId;
  final String? positionId;
  final DateTime? positionStartDate;
  final Map<String, dynamic>? traveldayDetails;
  // final bool isMultiplePosition;
  final List<dynamic>? positionIdList;
  final bool isClient;

  const ClientTravelDayViewDialog({
    super.key,
    this.contractorName,
    this.positionName,
    this.eventId,
    this.positionId,
    this.positionStartDate,
    this.traveldayDetails,
    // this.isMultiplePosition = false,
    this.positionIdList,
    required this.isClient,
  });

  @override
  State<ClientTravelDayViewDialog> createState() =>
      _ClientTravelDayViewDialogState();
}

class _ClientTravelDayViewDialogState extends State<ClientTravelDayViewDialog> {
  late DateTime? positionStartDate;

  // Display values
  String _travelDayType = 'Proceeding Position';
  String _numberOfDays = '1';
  String _rate = 'Full Day';
  String _customAmountType = 'Per Day';
  String _customAmount = '';
  String _note = '';

  bool _hasPerDiem = false;
  final List<Map<String, dynamic>> _perDiemRows = [];

  final TravelDayController _travelDayController =
      Get.put(TravelDayController());

  @override
  void initState() {
    super.initState();
    positionStartDate = widget.positionStartDate;

    // For multiple positions
    // if (widget.isMultiplePosition &&
    //     widget.positionIdList != null &&
    //     widget.positionIdList!.isNotEmpty) {
    //   _initializeMultiplePositions();
    // } else {
    positionStartDate ??= DateTime.now();
    if (widget.traveldayDetails != null) {
      _prefillData();
    }
    // }
  }

  void _prefillData() {
    if (widget.traveldayDetails == null) return;

    _travelDayType = _travelDayController.convertTravelDayTypeFromApi(
        widget.traveldayDetails!['travelDayType'] ?? 'both');

    _numberOfDays = (widget.traveldayDetails!['numberOfDays'] ?? 1).toString();

    _note = widget.traveldayDetails!['note'] ?? '';

    List<dynamic>? travelDetails = widget.traveldayDetails!['travelDetails'];

    if (_travelDayType == 'Both' &&
        travelDetails != null &&
        travelDetails.isNotEmpty) {
      bool allSameSettings = _checkAllSameSettings(travelDetails);

      if (allSameSettings) {
        _hasPerDiem = false;
        final firstDetail = travelDetails.first;
        _rate = _travelDayController
            .convertRateFromApi(firstDetail['rate'] ?? 'fullDay');

        if (firstDetail['rate'] == 'custom') {
          _customAmount = (firstDetail['customRateValue'] ?? 0).toString();
          _customAmountType = _travelDayController.convertCustomRateTypeFromApi(
              firstDetail['customRateType'] ?? 'perDay');
        }
      } else {
        _hasPerDiem = true;
        _generatePerDiemRowsFromExisting(travelDetails);
      }
    } else if (travelDetails != null && travelDetails.isNotEmpty) {
      _hasPerDiem = false;
      final firstDetail = travelDetails.first;
      _rate = _travelDayController
          .convertRateFromApi(firstDetail['rate'] ?? 'fullDay');

      if (firstDetail['rate'] == 'custom') {
        _customAmount = (firstDetail['customRateValue'] ?? 0).toString();
        _customAmountType = _travelDayController.convertCustomRateTypeFromApi(
            firstDetail['customRateType'] ?? 'perDay');
      }
    }

    setState(() {});
  }

  bool _checkAllSameSettings(List<dynamic> travelDetails) {
    if (travelDetails.isEmpty || travelDetails.length == 1) return true;

    final firstDetail = travelDetails.first;
    String firstRate = firstDetail['rate'] ?? 'fullDay';
    String firstCharges = firstDetail['chargesAppliesTo'] ?? 'contractor';
    num firstCustomValue = firstDetail['customRateValue'] ?? 0;
    String firstCustomType = firstDetail['customRateType'] ?? 'perDay';

    for (var detail in travelDetails.skip(1)) {
      String rate = detail['rate'] ?? 'fullDay';
      String charges = detail['chargesAppliesTo'] ?? 'contractor';
      num customValue = detail['customRateValue'] ?? 0;
      String customType = detail['customRateType'] ?? 'perDay';

      if (rate != firstRate || charges != firstCharges) {
        return false;
      }

      if (rate == 'custom' &&
          (customValue != firstCustomValue || customType != firstCustomType)) {
        return false;
      }
    }

    return true;
  }

  void _generatePerDiemRowsFromExisting(List<dynamic> travelDetails) {
    _perDiemRows.clear();

    int slNo = 1;
    for (var detail in travelDetails) {
      DateTime date;
      if (detail['date'] is DateTime) {
        date = detail['date'];
      } else {
        date = DateTime.tryParse(detail['date'] ?? '') ?? DateTime.now();
      }

      _perDiemRows.add({
        'slNo': slNo++,
        'positionName': widget.positionName ?? '',
        'contractorName': widget.contractorName ?? '',
        'date': date,
        'rate': _travelDayController
            .convertRateFromApi(detail['rate'] ?? 'fullDay'),
        'customAmount': (detail['customRateValue'] ?? '').toString(),
        'customAmountType': _travelDayController
            .convertCustomRateTypeFromApi(detail['customRateType'] ?? 'perDay'),
        'chargesAppliedTo': _travelDayController
            .convertChargesFromApi(detail['chargesAppliesTo'] ?? 'contractor'),
        'type': _determineTravelType(date),
      });
    }
  }

  String _determineTravelType(DateTime date) {
    if (positionStartDate == null) return 'proceeding';
    return date.isBefore(positionStartDate!) ? 'proceeding' : 'following';
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 3.h),
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: pinkColor),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: appColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Title
            const Center(
              child: CustomText(
                text: "Travel Day",
                textColor: Color(0xFF4DD0E1),
                textSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),

            SizedBox(height: 2.h),

            // Content - Scrollable
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Show table if has per diem data
                    if (_hasPerDiem && _perDiemRows.isNotEmpty) ...[
                      _buildInfoRow(
                        'Travel day type:',
                        _travelDayType +
                            (_travelDayType == 'Both'
                                ? ' (Proceeding and Following Position)'
                                : ''),
                      ),
                      SizedBox(height: 1.h),
                      _buildInfoRow('Number of Days:', _numberOfDays),
                      SizedBox(height: 2.h),

                      // Table
                      _buildPerDiemTable(),
                    ] else ...[
                      // Simple view without table
                      _buildInfoRow('Travel Day Type:', _travelDayType),
                      SizedBox(height: 1.5.h),
                      _buildRateRow(),
                    ],

                    // Note section
                    if (_note.isNotEmpty) ...[
                      SizedBox(height: 2.h),
                      _buildInfoRow('Note:', _note),
                    ],
                  ],
                ),
              ),
            ),

            SizedBox(height: 2.h),

            // Close Button
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 35.w,
                  child: CustomStrokeBtn(
                    onTap: () => Get.back(),
                    title: "Close",
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(
          color: whiteColor,
          fontSize: 13,
          fontWeight: FontWeight.w400,
        ),
        children: [
          TextSpan(
            text: '$label ',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          TextSpan(text: value),
        ],
      ),
    );
  }

  String _getRateDisplay() {
    if (_rate == 'Custom Amount') {
      return '$_rate   Amount: \$$_customAmount ($_customAmountType)';
    }
    return _rate;
  }

  // Widget _buildPerDiemTable() {
  //   // Filter rows based on isClient parameter
  //   final filteredRows = _perDiemRows.where((row) {
  //     final chargesAppliedTo =
  //         (row['chargesAppliedTo'] ?? '').toString().toLowerCase();

  //     if (widget.isClient) {
  //       // Show rows where charges apply to client or both
  //       return chargesAppliedTo == 'client' || chargesAppliedTo == 'both';
  //     } else {
  //       // Show rows where charges apply to contractor or both
  //       return chargesAppliedTo == 'contractor' || chargesAppliedTo == 'both';
  //     }
  //   }).toList();

  //   // If no rows match the filter, show a message
  //   if (filteredRows.isEmpty) {
  //     return Center(
  //       child: Padding(
  //         padding: EdgeInsets.symmetric(vertical: 2.h),
  //         child: CustomText(
  //           text: widget.isClient
  //               ? "No travel charges applicable to client"
  //               : "No travel charges applicable to contractor",
  //           textColor: whiteColor,
  //           textSize: 12,
  //         ),
  //       ),
  //     );
  //   }
  //   return SingleChildScrollView(
  //     scrollDirection: Axis.horizontal,
  //     child: Container(
  //       decoration: BoxDecoration(
  //         borderRadius: BorderRadius.circular(8),
  //         border: Border.all(color: pinkColor),
  //       ),
  //       child: DataTable(
  //         columnSpacing: 12,
  //         // headingRowColor: WidgetStateProperty.all(pinkColor),
  //         dataRowColor: WidgetStateProperty.resolveWith((states) {
  //           return rowColor1; // Alternate color if needed
  //         }),
  //         columns: [
  //           _buildHeaderColumn('Sl. No'),
  //           _buildHeaderColumn('Position Name'),
  //           _buildHeaderColumn('Date'),
  //           _buildHeaderColumn('Rate'),
  //         ],
  //         rows: List.generate(_perDiemRows.length, (index) {
  //           Map<String, dynamic> row = _perDiemRows[index];
  //           final rowColor = index % 2 == 0 ? rowColor1 : rowColor2;

  //           return DataRow(
  //             color: WidgetStatePropertyAll(rowColor),
  //             cells: [
  //               DataCell(
  //                 Center(
  //                   child: CustomText(
  //                     text: row['slNo'].toString(),
  //                     textColor: whiteColor,
  //                     textSize: 9,
  //                   ),
  //                 ),
  //               ),
  //               DataCell(
  //                 Center(
  //                   child: CustomText(
  //                     text: row['positionName'] ?? '',
  //                     textColor: whiteColor,
  //                     textSize: 9,
  //                   ),
  //                 ),
  //               ),
  //               DataCell(
  //                 Center(
  //                   child: CustomText(
  //                     text: DateFormat('E MM/dd/yyyy').format(row['date']),
  //                     textColor: whiteColor,
  //                     textSize: 9,
  //                   ),
  //                 ),
  //               ),
  //               DataCell(
  //                 Center(
  //                   child: CustomText(
  //                     text: _getRowRateDisplay(row),
  //                     textColor: whiteColor,
  //                     textSize: 9,
  //                   ),
  //                 ),
  //               ),
  //             ],
  //           );
  //         }),
  //       ),
  //     ),
  //   );
  // }
  Widget _buildPerDiemTable() {
    // Filter rows based on isClient parameter
    final filteredRows = _perDiemRows.where((row) {
      final chargesAppliedTo =
          (row['chargesAppliedTo'] ?? '').toString().toLowerCase();

      if (widget.isClient) {
        // Show rows where charges apply to client or both
        return chargesAppliedTo == 'customer only' ||
            chargesAppliedTo == 'both';
      } else {
        // Show rows where charges apply to contractor or both
        return chargesAppliedTo == 'contractor only' ||
            chargesAppliedTo == 'both';
      }
    }).toList();

    // If no rows match the filter, show a message
    if (filteredRows.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 2.h),
          child: CustomText(
            text: widget.isClient
                ? "No travel charges applicable to client"
                : "No travel charges applicable to contractor",
            textColor: whiteColor,
            textSize: 12,
          ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: pinkColor),
        ),
        child: DataTable(
          columnSpacing: 12,
          dataRowColor: WidgetStateProperty.resolveWith((states) {
            return rowColor1;
          }),
          columns: [
            _buildHeaderColumn('Sl. No'),
            _buildHeaderColumn('Position Name'),
            _buildHeaderColumn('Date'),
            _buildHeaderColumn('Rate'),
            // _buildHeaderColumn('Charges Applied To'), // NEW COLUMN
          ],
          rows: List.generate(filteredRows.length, (index) {
            Map<String, dynamic> row = filteredRows[index];
            final rowColor = index % 2 == 0 ? rowColor1 : rowColor2;

            return DataRow(
              color: WidgetStatePropertyAll(rowColor),
              cells: [
                DataCell(
                  Center(
                    child: CustomText(
                      text: (index + 1).toString(),
                      textColor: whiteColor,
                      textSize: 9,
                    ),
                  ),
                ),
                DataCell(
                  Center(
                    child: CustomText(
                      text: row['positionName'] ?? '',
                      textColor: whiteColor,
                      textSize: 9,
                    ),
                  ),
                ),
                DataCell(
                  Center(
                    child: CustomText(
                      text: DateFormat('E MM/dd/yyyy').format(row['date']),
                      textColor: whiteColor,
                      textSize: 9,
                    ),
                  ),
                ),
                DataCell(
                  Center(
                    child: CustomText(
                      text: _getRowRateDisplay(row),
                      textColor: whiteColor,
                      textSize: 9,
                    ),
                  ),
                ),
                // DataCell( // NEW CELL
                //   Center(
                //     child: CustomText(
                //       text: row['chargesAppliedTo'] ?? 'N/A',
                //       textColor: whiteColor,
                //       textSize: 9,
                //     ),
                //   ),
                // ),
              ],
            );
          }),
        ),
      ),
    );
  }

  DataColumn _buildHeaderColumn(String text) {
    return DataColumn(
      headingRowAlignment: MainAxisAlignment.center,
      label: CustomText(
        text: text,
        textColor: whiteColor,
        textSize: 12,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  String _getRowRateDisplay(Map<String, dynamic> row) {
    if (row['rate'] == 'Custom Amount') {
      String amount = row['customAmount'] ?? '0';
      return '\$$amount';
    }
    return row['rate'] ?? 'Full Day';
  }

  Widget _buildRateRow() {
    if (_rate == 'Custom Amount') {
      return RichText(
        text: TextSpan(
          style: const TextStyle(
            color: whiteColor,
            fontSize: 13,
            fontWeight: FontWeight.w400,
          ),
          children: [
            const TextSpan(
              text: 'Rate: ',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            TextSpan(text: '$_rate   '),
            const TextSpan(
              text: 'Amount: ',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            TextSpan(text: '\$$_customAmount ($_customAmountType)'),
          ],
        ),
      );
    }
    return _buildInfoRow('Rate:', _rate);
  }
}

// Helper function to show the dialog
void showTravelDayViewDialog({
  required BuildContext context,
  String? contractorName,
  String? positionName,
  String? eventId,
  String? positionId,
  DateTime? positionStartDate,
  Map<String, dynamic>? traveldayDetails,
  // bool isMultiplePosition = false,
  List<dynamic>? positionIdList,
  required bool isClient,
}) {
  Get.dialog(
    ClientTravelDayViewDialog(
      contractorName: contractorName,
      positionName: positionName,
      eventId: eventId,
      positionId: positionId,
      positionStartDate: positionStartDate,
      traveldayDetails: traveldayDetails,
      // isMultiplePosition: isMultiplePosition,
      positionIdList: positionIdList, isClient: isClient,
    ),
    barrierDismissible: true,
  );
}
