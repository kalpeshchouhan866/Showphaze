import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/model/duplicate_contractor_booking_model.dart';
import 'package:get/get.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';

void showDuplicateBookingDialog(
    {DuplicateBookingResponse? booking, DuplicateBookingResponse? holdDown}) {
  showDialog(
    context: Get.context!,
    builder: (BuildContext context) {
      return Wrap(
        runAlignment: WrapAlignment.center,
        children: [
          Container(
            margin: const EdgeInsets.all(15),
            decoration: BoxDecoration(
                color: blackColor,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: pinkColor, width: 1)),
            child: AlertDialog(
              backgroundColor: Colors.black,
              insetPadding: EdgeInsets.zero,
              title: const CustomText(
                text: 'Success',
                textSize: 14,
                fontWeight: FontWeight.w600,
                textColor: pinkColor,
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (booking != null) buildTableBox(booking),
                    if (holdDown != null) const SizedBox(height: 16),
                    if (holdDown != null) buildTableBox(holdDown)
                  ],
                ),
              ),
              actions: [
                CustomStrokeBtn(onTap: () => Get.back(), title: "Close")
              ],
            ),
          ),
        ],
      );
    },
  );
}

Widget buildTableBox(DuplicateBookingResponse booking) {
  return Column(
    children: [
      CustomText(
        text: booking.message,
        textSize: 10,
        textColor: whiteColor,
      ),
      const SizedBox(height: 16),
      Table(
        columnWidths: const {
          0: FlexColumnWidth(1.5),
          1: FlexColumnWidth(1.5),
        },
        border: TableBorder.all(color: whiteColor),
        children: [
          const TableRow(
            decoration: BoxDecoration(color: dimGray),
            children: [
              Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Center(
                    child: CustomText(
                  text: 'Contractor Name',
                  textSize: 10,
                  fontWeight: FontWeight.bold,
                  textColor: whiteColor,
                )),
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Center(
                    child: CustomText(
                  text: 'Date',
                  textSize: 10,
                  fontWeight: FontWeight.bold,
                  textColor: whiteColor,
                )),
              ),
            ],
          ),
          ...booking.contractors.map((booking) {
            final formattedDate =
                DateFormat('EEE MM/dd/yyyy').format(booking.date);
            return TableRow(
              decoration: const BoxDecoration(
                color: Colors.black,
              ),
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                  child: Center(
                    child: CustomText(
                      text: booking.name,
                      textSize: 9,
                      textColor: whiteColor,
                    ),
                  ),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                  child: Center(
                    child: CustomText(
                        text: formattedDate,
                        textSize: 9,
                        textColor: whiteColor),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    ],
  );
}
