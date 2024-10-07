import 'dart:developer';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:showphaze/network/model/sow_detail_model.dart';
import 'package:showphaze/ui/home/schedule/controller/schedule_controller.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/phone_formatter.dart';
import 'package:sizer/sizer.dart';
import '../../../widgets/colors.dart';
import '../../../widgets/custom_widgets.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share/share.dart';

class ScheduleSowScreen extends StatefulWidget {
  const ScheduleSowScreen({super.key});

  @override
  State<ScheduleSowScreen> createState() => _ScheduleSowScreenState();
}

class _ScheduleSowScreenState extends State<ScheduleSowScreen> {
  ScheduleController scheduleController = Get.put(ScheduleController());

  @override
  Widget build(BuildContext context) {
    SowDetailModel sowDetailModel = scheduleController.sowDetailModel.value;

    return Scaffold(
        // appBar: CustomWidgets.noAppBar(),
        backgroundColor: blackColor,
        body: Container(
          height: double.infinity,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: const AssetImage("assets/images/ic_loginbg.png"),
              fit: BoxFit.cover,
              colorFilter: ColorFilter.mode(
                Colors.black.withOpacity(0.7),
                BlendMode.darken,
              ),
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                children: [
                  Row(
                    children: [
                      InkWell(
                        onTap: () {
                          Get.back();
                        },
                        child: Image(
                          image: const AssetImage("assets/images/ic_back.png"),
                          height: 4.h,
                        ),
                      ),
                      Expanded(
                          child: Align(
                        alignment: Alignment.centerRight,
                        child: Image(
                          image: const AssetImage(
                              "assets/images/ic_splash_logo.png"),
                          height: 5.h,
                        ),
                      ))
                    ],
                  ),
                  SizedBox(
                    height: 2.h,
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          Column(
                            children: [
                              CustomText(
                                text: scheduleController.isFromSow.value
                                    ? "One Invoice Per-SOW".toUpperCase()
                                    : "One Invoice Per-PO".toUpperCase(),
                                textColor: whiteColor,
                                fontWeight: FontWeight.w400,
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
                                  text: 'Contractor Name',
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.w500,
                                  textSize: 10,
                                )),
                                Expanded(
                                    child: CustomText(
                                  text: sowDetailModel
                                          .contractorDetails?.contractorName ??
                                      '',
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
                                Expanded(
                                    child: CustomText(
                                  text: 'Email',
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.w500,
                                  textSize: 10,
                                )),
                                Expanded(
                                    child: CustomText(
                                  text:
                                      sowDetailModel.contractorDetails?.email ??
                                          '',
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
                                Expanded(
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
                                      '',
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
                                Expanded(
                                    child: CustomText(
                                  text: 'Crew Coordinator',
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.w500,
                                  textSize: 10,
                                )),
                                Expanded(
                                    child: CustomText(
                                  text: (sowDetailModel.contractorDetails
                                              ?.coordinatorName ??
                                          [])
                                      .toString()
                                      .replaceAll("[", "")
                                      .replaceAll("]", ""),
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
                                Expanded(
                                    child: CustomText(
                                  text: 'Event Name',
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.w500,
                                  textSize: 10,
                                )),
                                Expanded(
                                    child: CustomText(
                                  text:
                                      sowDetailModel.eventDetails?.eventName ??
                                          '',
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
                                Expanded(
                                    child: CustomText(
                                  text: 'Event Venue',
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.w500,
                                  textSize: 10,
                                )),
                                Expanded(
                                    child: CustomText(
                                  text:
                                      sowDetailModel.eventDetails?.eventVenue ??
                                          '',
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
                                Expanded(
                                    child: CustomText(
                                  text: 'Location',
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.w500,
                                  textSize: 10,
                                )),
                                Expanded(
                                    child: CustomText(
                                  text: sowDetailModel
                                          .eventDetails?.eventLocation ??
                                      '',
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
                                Expanded(
                                    child: CustomText(
                                  text: 'Client',
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.w500,
                                  textSize: 10,
                                )),
                                Expanded(
                                    child: CustomText(
                                  text: sowDetailModel.clientName ?? '',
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
                              visible:
                                  scheduleController.positionDataList.isEmpty ==
                                      false,
                              child: CustomText(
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
                              visible:
                                  scheduleController.positionDataList.isEmpty ==
                                      false,
                              child: CustomText(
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
                            if (scheduleController.positionDataList.isEmpty &&
                                scheduleController.positionData.isEmpty) {
                              return CustomText(
                                text: scheduleController.isFromSow.value
                                    ? "SOW is not generated".toUpperCase()
                                    : "PO is not generated".toUpperCase(),
                                textAlign: TextAlign.center,
                                textColor: whiteColor,
                                fontWeight: FontWeight.w400,
                                textSize: 18,
                              );
                            } else {
                              return Center(
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: scheduleController.isFromSow.value
                                      ? Container(
                                          decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              border:
                                                  Border.all(color: pinkColor)),
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 5),
                                          child: DataTable(
                                            columns: const [
                                              DataColumn(
                                                  label: Text('Event Date',
                                                      style: TextStyle(
                                                          color:
                                                              Colors.white))),
                                              DataColumn(
                                                  label: Text('In',
                                                      style: TextStyle(
                                                          color:
                                                              Colors.white))),
                                              DataColumn(
                                                  label: Text('Out',
                                                      style: TextStyle(
                                                          color:
                                                              Colors.white))),
                                              DataColumn(
                                                  label: Text('Role',
                                                      style: TextStyle(
                                                          color:
                                                              Colors.white))),
                                              DataColumn(
                                                  label: Text('Rate',
                                                      style: TextStyle(
                                                          color:
                                                              Colors.white))),
                                              DataColumn(
                                                  label: Text(
                                                      'Check-In Location',
                                                      style: TextStyle(
                                                          color:
                                                              Colors.white))),
                                              DataColumn(
                                                  label: Text('Onsite Contact',
                                                      style: TextStyle(
                                                          color:
                                                              Colors.white))),
                                              DataColumn(
                                                  label: Text('Attire',
                                                      style: TextStyle(
                                                          color:
                                                              Colors.white))),
                                              DataColumn(
                                                  label: Text('Amount',
                                                      style: TextStyle(
                                                          color:
                                                              Colors.white))),
                                            ],
                                            rows:
                                                scheduleController
                                                    .positionDataList
                                                    .map((model) => DataRow(
                                                          cells: [
                                                            DataCell(Text(
                                                                model.startDate ??
                                                                    "",
                                                                style: const TextStyle(
                                                                    color: Colors
                                                                        .white))),
                                                            DataCell(Text(
                                                                model.timeIn !=
                                                                        null
                                                                    ? CustomWidgets.formattedStringDateTimeWithFormatIOSNotification(
                                                                        model.timeIn ??
                                                                            "",
                                                                        "hh:mm a")
                                                                    : "-",
                                                                style: const TextStyle(
                                                                    color: Colors
                                                                        .white))),
                                                            DataCell(Text(
                                                                model.timeIn !=
                                                                        null
                                                                    ? CustomWidgets.formattedStringDateTimeWithFormatIOSNotification(
                                                                        model.timeOut ??
                                                                            "",
                                                                        "hh:mm a")
                                                                    : "-",
                                                                style: const TextStyle(
                                                                    color: Colors
                                                                        .white))),
                                                            DataCell(Text(
                                                                model.positionName ??
                                                                    '-',
                                                                style: const TextStyle(
                                                                    color: Colors
                                                                        .white))),
                                                            DataCell(Text(
                                                                "\$${model.updatedContractorRate ?? "${model.contractorRate ?? 0}"}",
                                                                style: const TextStyle(
                                                                    color: Colors
                                                                        .white))),
                                                            DataCell(Text(
                                                                model.sessionLocation ??
                                                                    '-',
                                                                style: const TextStyle(
                                                                    color: Colors
                                                                        .white))),
                                                            DataCell(Text(
                                                                model.sessionContactPoint ??
                                                                    '-',
                                                                style: const TextStyle(
                                                                    color: Colors
                                                                        .white))),
                                                            DataCell(Text(
                                                                model.attire ??
                                                                    "-",
                                                                style: const TextStyle(
                                                                    color: Colors
                                                                        .white))),
                                                            DataCell(Text(
                                                                "\$${model.totalAmount ?? 0}",
                                                                style: const TextStyle(
                                                                    color: Colors
                                                                        .white))),
                                                          ],
                                                        ))
                                                    .toList(),
                                            headingRowColor:
                                                MaterialStateProperty.all(
                                                    Colors.black),
                                            dataRowColor:
                                                MaterialStateProperty.all(
                                                    Colors.black),
                                            headingRowHeight: 50.0,
                                            dataRowHeight: 50.0,
                                            border: TableBorder(
                                                horizontalInside:
                                                    const BorderSide(
                                                        color: pinkColor),
                                                borderRadius:
                                                    BorderRadius.circular(10)),
                                            columnSpacing: 24.0,
                                          ),
                                        )
                                      : Container(
                                          decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              border:
                                                  Border.all(color: pinkColor)),
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 5),
                                          child: DataTable(
                                            columns: const [
                                              DataColumn(
                                                  label: Text('Date',
                                                      style: TextStyle(
                                                          color:
                                                              Colors.white))),
                                              DataColumn(
                                                  label: Text('Position',
                                                      style: TextStyle(
                                                          color:
                                                              Colors.white))),
                                              DataColumn(
                                                  label: Text('Description',
                                                      style: TextStyle(
                                                          color:
                                                              Colors.white))),
                                              DataColumn(
                                                  label: Text('Hours',
                                                      style: TextStyle(
                                                          color:
                                                              Colors.white))),
                                              DataColumn(
                                                  label: Text('Rate',
                                                      style: TextStyle(
                                                          color:
                                                              Colors.white))),
                                              DataColumn(
                                                  label: Text('OT Hours',
                                                      style: TextStyle(
                                                          color:
                                                              Colors.white))),
                                              DataColumn(
                                                  label: Text('OT Rate',
                                                      style: TextStyle(
                                                          color:
                                                              Colors.white))),
                                              DataColumn(
                                                  label: Text('DT Hours',
                                                      style: TextStyle(
                                                          color:
                                                              Colors.white))),
                                              DataColumn(
                                                  label: Text('DT Rate',
                                                      style: TextStyle(
                                                          color:
                                                              Colors.white))),
                                              DataColumn(
                                                  label: Text('Total',
                                                      style: TextStyle(
                                                          color:
                                                              Colors.white))),
                                            ],
                                            rows: scheduleController
                                                .positionData
                                                .map((model) {
                                              num rate =
                                                  model.updatedContractorRate ??
                                                      model.contractorRate ??
                                                      0.0;
                                              dynamic hours = 0;

                                              // Calculate hours based on actual start/end or time in/out
                                              if (model.actualStart != null &&
                                                  model.actualEnd != null) {
                                                hours = getDifferenceInHours(
                                                    model.actualStart!,
                                                    model.actualEnd!);
                                              } else if (model.timeIn != null &&
                                                  model.timeOut != null) {
                                                hours = getDifferenceInHours(
                                                    model.timeIn!,
                                                    model.timeOut!);
                                              }

                                              dynamic otHours = 0.0;
                                              dynamic dtHours = 0.0;

                                              // Parse ot and dt hours only if they are provided and valid
                                              if (model.oT != null) {
                                                try {
                                                  otHours =
                                                      double.parse(model.oT!);
                                                } catch (e) {
                                                  print(
                                                      'Error parsing OT hours: $e');
                                                  otHours =
                                                      0.0; // Set default value if parsing fails
                                                }
                                              }

                                              if (model.dT != null) {
                                                try {
                                                  dtHours =
                                                      double.parse(model.dT!);
                                                } catch (e) {
                                                  print(
                                                      'Error parsing DT hours: $e');
                                                  dtHours =
                                                      0.0; // Set default value if parsing fails
                                                }
                                              }

                                              // Adjust hours based on overtime and double time
                                              if (model.oT != null ||
                                                  model.dT != null) {
                                                hours =
                                                    hours - otHours - dtHours;
                                                if (hours <=
                                                    (model.terms?.halfDayHours ??
                                                            0)
                                                        .toDouble()) {
                                                  hours = (model.terms
                                                              ?.halfDayHours ??
                                                          0)
                                                      .toDouble();
                                                } else if (hours <=
                                                    (model.terms?.fullDayHours ??
                                                            0)
                                                        .toDouble()) {
                                                  hours = (model.terms
                                                              ?.fullDayHours ??
                                                          0)
                                                      .toDouble();
                                                }
                                              } else {
                                                if (hours <=
                                                    (model.terms?.halfDayHours ??
                                                            0)
                                                        .toDouble()) {
                                                  hours = (model.terms
                                                              ?.halfDayHours ??
                                                          0)
                                                      .toDouble();
                                                  otHours = 0;
                                                  dtHours = 0;
                                                } else if (hours <=
                                                    (model.terms?.fullDayHours ??
                                                            0)
                                                        .toDouble()) {
                                                  hours = (model.terms
                                                              ?.fullDayHours ??
                                                          0)
                                                      .toDouble();
                                                  otHours = 0;
                                                  dtHours = 0;
                                                } else if (hours >=
                                                    (model.terms?.fullDayHours ??
                                                            0)
                                                        .toDouble()) {
                                                  double rest = hours -
                                                      (model.terms?.fullDayHours ??
                                                              0)
                                                          .toDouble();
                                                  hours = (model.terms
                                                              ?.fullDayHours ??
                                                          0)
                                                      .toDouble();
                                                  if (rest <=
                                                      (model.terms?.overTimeHours ??
                                                              0)
                                                          .toDouble()) {
                                                    otHours = rest;
                                                  } else {
                                                    otHours = (model.terms
                                                                ?.overTimeHours ??
                                                            0)
                                                        .toDouble();
                                                    dtHours = rest -
                                                        (model.terms?.overTimeHours ??
                                                                0)
                                                            .toDouble();
                                                  }
                                                }
                                              }

                                              double otHoursRate = rate * 1.5;
                                              double dtHoursRate = rate * 2;

                                              double totalCount = rate * hours +
                                                  otHoursRate * otHours +
                                                  dtHoursRate * dtHours;

                                              String total =
                                                  totalCount.toStringAsFixed(2);

                                              return DataRow(
                                                cells: [
                                                  DataCell(Text(
                                                      model.startDate ?? "-",
                                                      style: const TextStyle(
                                                          color:
                                                              Colors.white))),
                                                  DataCell(Text(
                                                      model.positionName ?? "-",
                                                      style: const TextStyle(
                                                          color:
                                                              Colors.white))),
                                                  DataCell(Text(
                                                      model.notes ?? "-",
                                                      style: const TextStyle(
                                                          color:
                                                              Colors.white))),
                                                  DataCell(
                                                    Text(
                                                      hours != 0
                                                          ? '${hours.toStringAsFixed(2)} ${hours == 1 ? "Hour" : "Hours"}'
                                                          : "N/A",
                                                      style: const TextStyle(
                                                          color: Colors.white),
                                                    ),
                                                  ),
                                                  DataCell(
                                                    Text(
                                                      hours != 0
                                                          ? '\$${rate.toStringAsFixed(2)}'
                                                          : "N/A",
                                                      style: const TextStyle(
                                                          color: Colors.white),
                                                    ),
                                                  ),
                                                  DataCell(
                                                    Text(
                                                      otHours != 0
                                                          ? '${otHours.toStringAsFixed(2)} ${otHours == 1 ? "Hour" : "Hours"}'
                                                          : "N/A",
                                                      style: const TextStyle(
                                                          color: Colors.white),
                                                    ),
                                                  ),
                                                  DataCell(
                                                    Text(
                                                      otHours != 0
                                                          ? '\$${(otHoursRate).toStringAsFixed(2)}'
                                                          : "N/A",
                                                      style: const TextStyle(
                                                          color: Colors.white),
                                                    ),
                                                  ),
                                                  DataCell(
                                                    Text(
                                                      dtHours != 0
                                                          ? '${dtHours.toStringAsFixed(2)} ${dtHours == 1 ? "Hour" : "Hours"}'
                                                          : "N/A",
                                                      style: const TextStyle(
                                                          color: Colors.white),
                                                    ),
                                                  ),
                                                  DataCell(
                                                    Text(
                                                      dtHours != 0
                                                          ? '\$${(dtHoursRate).toStringAsFixed(2)}'
                                                          : "N/A",
                                                      style: const TextStyle(
                                                          color: Colors.white),
                                                    ),
                                                  ),
                                                  DataCell(
                                                    Text(
                                                      '\$$total',
                                                      style: const TextStyle(
                                                          color: Colors.white),
                                                    ),
                                                  ),
                                                ],
                                              );
                                            }).toList(),
                                            headingRowColor:
                                                MaterialStateProperty.all(
                                                    Colors.black),
                                            dataRowColor:
                                                MaterialStateProperty.all(
                                                    Colors.black),
                                            headingRowHeight: 50.0,
                                            dataRowHeight: 50.0,
                                            border: TableBorder(
                                              horizontalInside:
                                                  const BorderSide(
                                                      color: Colors.pink),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            columnSpacing: 24.0,
                                          ),
                                        ),
                                ),
                              );
                            }
                          }),
                          SizedBox(
                            height: 2.h,
                          ),
                          // generate pdf button
                          CustomButton(
                            title: "Generate PDF",
                            color: pinkColor,
                            onTap: () {
                              scheduleController.isFromSow.value
                                  ? generatePdfSOW()
                                  : generatePdfPO();
                            },
                          ),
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

  void generatePdfSOW() async {
    final pdf = pw.Document();

    final List<List<String>> commonData = [
      [
        'Contractor Name',
        scheduleController
                .sowDetailModel.value.contractorDetails?.contractorName ??
            ''
      ],
      [
        'Email',
        scheduleController.sowDetailModel.value.contractorDetails?.email ?? ''
      ],
      [
        'Phone Number',
        scheduleController.sowDetailModel.value.contractorDetails?.mobile ?? ''
      ],
      [
        'Crew Coordinator',
        scheduleController
                .sowDetailModel.value.contractorDetails?.coordinatorName
                ?.map((e) => e)
                .toString() ??
            ''
      ],
      [
        'Event Name',
        scheduleController.sowDetailModel.value.eventDetails?.eventName ?? ''
      ],
      [
        'Event Venue',
        scheduleController.sowDetailModel.value.eventDetails?.eventVenue ?? ''
      ],
      [
        'Location',
        scheduleController.sowDetailModel.value.eventDetails?.eventLocation ??
            ''
      ],
      [
        'Client',
        scheduleController.sowDetailModel.value.clientName ?? '',
      ],
    ];

    String header() {
      // Event Thursday and 27th June 2021
      // final DateTime eventDate = DateTime.parse(
      //     scheduleController.sowDetailModel.value.eventDetails?.eventStart ??
      //         '');
      // final String dayName = DateFormat('EEEE').format(eventDate);
      // final String date = DateFormat("dd'th' MMMM yyyy").format(eventDate);
      return '${scheduleController.sowDetailModel.value.eventDetails?.eventName} (${scheduleController.sowDetailModel.value.eventDetails?.eventVenue})';
    }

    pdf.addPage(
      pw.MultiPage(
        pageTheme: const pw.PageTheme(
          // pageFormat: PdfPageFormat.a4.landscape,
          // orientation: pw.PageOrientation.landscape,
          margin: pw.EdgeInsets.all(10.0),
        ),
        build: (pw.Context context) => <pw.Widget>[
          pw.Text(
            header(),
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 2.h),
          pw.Text(
            scheduleController.isFromSow.value
                ? "One Invoice Per-SOW".toUpperCase()
                : "One Invoice Per-PO".toUpperCase(),
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 2.h),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Column(
                children: [
                  ...commonData.sublist(0, 4).map(
                        (row) => pw.Container(
                          width: PdfPageFormat.a4.width / 2 - 20,
                          decoration: pw.BoxDecoration(
                            border: pw.Border.all(color: PdfColors.black),
                            borderRadius: pw.BorderRadius.circular(5),
                          ),
                          padding: const pw.EdgeInsets.all(8),
                          margin: const pw.EdgeInsets.only(bottom: 10),
                          child: pw.Row(
                            children: [
                              pw.Container(
                                width: PdfPageFormat.a4.width / 4 - 20,
                                child: pw.Text(
                                  row[0],
                                  style: pw.TextStyle(
                                    fontSize: 10,
                                    fontWeight: pw.FontWeight.bold,
                                  ),
                                ),
                              ),
                              pw.Container(
                                width: PdfPageFormat.a4.width / 4 - 20,
                                child: pw.Text(
                                  row[1],
                                  style: pw.TextStyle(
                                    fontSize: 10,
                                    fontWeight: pw.FontWeight.normal,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                ],
              ),
              pw.Column(
                children: [
                  ...commonData.sublist(4).map(
                        (row) => pw.Container(
                          width: PdfPageFormat.a4.width / 2 - 20,
                          decoration: pw.BoxDecoration(
                            border: pw.Border.all(color: PdfColors.black),
                            borderRadius: pw.BorderRadius.circular(5),
                          ),
                          padding: const pw.EdgeInsets.all(8),
                          margin: const pw.EdgeInsets.only(bottom: 10),
                          child: pw.Row(
                            children: [
                              pw.Container(
                                width: PdfPageFormat.a4.width / 4 - 20,
                                child: pw.Text(
                                  row[0],
                                  style: pw.TextStyle(
                                    fontSize: 10,
                                    fontWeight: pw.FontWeight.bold,
                                  ),
                                ),
                              ),
                              pw.Container(
                                width: PdfPageFormat.a4.width / 4 - 20,
                                child: pw.Text(
                                  row[1],
                                  style: pw.TextStyle(
                                    fontSize: 10,
                                    fontWeight: pw.FontWeight.normal,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 2.h),
          pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.black),
              borderRadius: pw.BorderRadius.circular(5),
            ),
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
              children: [
                pw.Padding(
                  padding: const pw.EdgeInsets.all(8),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
                    children: [
                      pw.Container(
                        width: PdfPageFormat.a4.width / 10,
                        alignment: pw.Alignment.center,
                        child: pw.Text(
                          'Event Date',
                          style: pw.TextStyle(
                            fontSize: 8,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                      pw.Container(
                        width: PdfPageFormat.a4.width / 10,
                        alignment: pw.Alignment.center,
                        child: pw.Text(
                          'In',
                          style: pw.TextStyle(
                            fontSize: 8,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                      pw.Container(
                        width: PdfPageFormat.a4.width / 10,
                        alignment: pw.Alignment.center,
                        child: pw.Text(
                          'Out',
                          style: pw.TextStyle(
                            fontSize: 8,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                      pw.Container(
                        width: PdfPageFormat.a4.width / 10,
                        alignment: pw.Alignment.center,
                        child: pw.Text(
                          'Role',
                          style: pw.TextStyle(
                            fontSize: 8,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                      pw.Container(
                        width: PdfPageFormat.a4.width / 10,
                        alignment: pw.Alignment.center,
                        child: pw.Text(
                          'Rate',
                          style: pw.TextStyle(
                            fontSize: 8,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                      pw.Container(
                        width: PdfPageFormat.a4.width / 10,
                        alignment: pw.Alignment.center,
                        child: pw.Text(
                          'Check-In Location',
                          style: pw.TextStyle(
                            fontSize: 8,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                      pw.Container(
                        width: PdfPageFormat.a4.width / 10,
                        alignment: pw.Alignment.center,
                        child: pw.Text(
                          'Onsite Contact',
                          style: pw.TextStyle(
                            fontSize: 8,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                      pw.Container(
                        width: PdfPageFormat.a4.width / 10,
                        alignment: pw.Alignment.center,
                        child: pw.Text(
                          'Attire',
                          style: pw.TextStyle(
                            fontSize: 8,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                      pw.Container(
                        width: PdfPageFormat.a4.width / 10,
                        alignment: pw.Alignment.center,
                        child: pw.Text(
                          'Total Amount',
                          style: pw.TextStyle(
                            fontSize: 8,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                pw.Divider(
                  color: PdfColors.black,
                  thickness: 1,
                ),
                ...scheduleController.positionDataList.map(
                  (model) => pw.Column(children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
                      children: [
                        pw.Container(
                          width: PdfPageFormat.a4.width / 10,
                          alignment: pw.Alignment.center,
                          child: pw.Text(
                            model.startDate ?? '',
                            style: pw.TextStyle(
                              fontSize: 8,
                              fontWeight: pw.FontWeight.normal,
                            ),
                          ),
                        ),
                        pw.Container(
                          width: PdfPageFormat.a4.width / 10,
                          alignment: pw.Alignment.center,
                          child: pw.Text(
                            model.timeIn != null
                                ? CustomWidgets
                                    .formattedStringDateTimeWithFormatIOS(
                                        model.timeIn ?? "", "hh:mm a")
                                : "-",
                            style: pw.TextStyle(
                              fontSize: 8,
                              fontWeight: pw.FontWeight.normal,
                            ),
                          ),
                        ),
                        pw.Container(
                          width: PdfPageFormat.a4.width / 10,
                          alignment: pw.Alignment.center,
                          child: pw.Text(
                            model.timeIn != null
                                ? CustomWidgets
                                    .formattedStringDateTimeWithFormatIOS(
                                        model.timeOut ?? "", "hh:mm a")
                                : "-",
                            style: pw.TextStyle(
                              fontSize: 8,
                              fontWeight: pw.FontWeight.normal,
                            ),
                          ),
                        ),
                        pw.Container(
                          width: PdfPageFormat.a4.width / 10,
                          alignment: pw.Alignment.center,
                          child: pw.Text(
                            model.positionName ?? '-',
                            style: pw.TextStyle(
                              fontSize: 8,
                              fontWeight: pw.FontWeight.normal,
                            ),
                          ),
                        ),
                        pw.Container(
                          width: PdfPageFormat.a4.width / 10,
                          alignment: pw.Alignment.center,
                          decoration: pw.BoxDecoration(
                            border: pw.Border.all(color: PdfColors.black),
                            borderRadius: pw.BorderRadius.circular(5),
                          ),
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(
                            "\$${model.updatedContractorRate ?? "${model.contractorRate ?? 0}"}",
                            style: pw.TextStyle(
                              fontSize: 8,
                              fontWeight: pw.FontWeight.normal,
                            ),
                          ),
                        ),
                        pw.Container(
                          width: PdfPageFormat.a4.width / 10,
                          alignment: pw.Alignment.center,
                          child: pw.Text(
                            model.sessionLocation ?? '-',
                            style: pw.TextStyle(
                              fontSize: 8,
                              fontWeight: pw.FontWeight.normal,
                            ),
                          ),
                        ),
                        pw.Container(
                          width: PdfPageFormat.a4.width / 10,
                          alignment: pw.Alignment.center,
                          child: pw.Text(
                            model.sessionContactPoint ?? '-',
                            style: pw.TextStyle(
                              fontSize: 8,
                              fontWeight: pw.FontWeight.normal,
                            ),
                          ),
                        ),
                        pw.Container(
                          width: PdfPageFormat.a4.width / 10,
                          alignment: pw.Alignment.center,
                          child: pw.Text(
                            model.attire ?? "-",
                            style: pw.TextStyle(
                              fontSize: 8,
                              fontWeight: pw.FontWeight.normal,
                            ),
                          ),
                        ),
                        pw.Container(
                          width: PdfPageFormat.a4.width / 10,
                          alignment: pw.Alignment.center,
                          child: pw.Text(
                            "\$${double.parse((model.totalAmount ?? 0).toString()).toStringAsFixed(2)}",
                            style: pw.TextStyle(
                              fontSize: 8,
                              fontWeight: pw.FontWeight.normal,
                            ),
                          ),
                        ),
                      ],
                    ),
                    // not last item
                    (scheduleController.positionDataList.last != model)
                        ? pw.Divider(
                            color: PdfColors.black,
                            thickness: 1,
                          )
                        : pw.SizedBox(
                            height: 8,
                          ),
                  ]),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 2.h),
          // Payment Schedule
          pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.black),
              borderRadius: pw.BorderRadius.circular(5),
            ),
            padding: const pw.EdgeInsets.all(8),
            child: pw.Row(
              children: [
                pw.Container(
                  width: PdfPageFormat.a4.width * (1 / 3) - 20,
                  child: pw.Text(
                    'Payment Schedule',
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.Container(
                  width: PdfPageFormat.a4.width * (2 / 3) - 20,
                  child: pw.Text(
                    'Expect payment within (15) days of invoice submission after Gusto Profile Setup',
                    style: const pw.TextStyle(
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 2.h),
          pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.black),
              borderRadius: pw.BorderRadius.circular(5),
            ),
            padding: const pw.EdgeInsets.all(8),
            child: pw.Row(
              children: [
                pw.Container(
                  width: (PdfPageFormat.a4.width * (1 / 3)) - 20,
                  child: pw.Text(
                    'Reimbursable Expenses',
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.Container(
                  width: (PdfPageFormat.a4.width * (2 / 3)) - 20,
                  child: pw.Text(
                    'N/A',
                    style: const pw.TextStyle(
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 2.h),
          pw.Container(
            width: double.infinity,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Text(
                  '*Over-Time can only be applied to approved hours worked, over 10 Hours.',
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.normal,
                  ),
                  textAlign: pw.TextAlign.center,
                ),
                pw.SizedBox(height: 0.3.h),
                pw.Text(
                  '**Scheduled Hours are not Official Worked Hours',
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.normal,
                  ),
                  textAlign: pw.TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
    // Download the pdf
    final String dir = (await Directory.systemTemp.createTemp('invoice')).path;
    final String path =
        '$dir/${scheduleController.sowDetailModel.value.eventDetails?.eventName ?? 'SOW'}-SOW.pdf';
    final File file = File.fromUri(Uri.parse(path));
    await file.writeAsBytes(await pdf.save());
    log('PDF saved to $path');
    // share the pdf
    Share.shareFiles([path]);
  }

  void generatePdfPO() async {
    final pdf = pw.Document();
    final logo = pw.MemoryImage(
      (await rootBundle
              .load('assets/images/Showphaze_Rebrand_Ampersand_Black.png'))
          .buffer
          .asUint8List(),
    );

    pdf.addPage(
      pw.MultiPage(
        pageTheme: const pw.PageTheme(
          // pageFormat: PdfPageFormat.a4.landscape,
          // orientation: pw.PageOrientation.landscape,
          margin: pw.EdgeInsets.all(10.0),
        ),
        build: (pw.Context context) => <pw.Widget>[
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Container(
                width: PdfPageFormat.a4.width / 2 - 20,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    // common data
                    pw.Text(
                      'Date: ${DateFormat('MMM dd, yyyy').format(DateTime.tryParse(scheduleController.positionData.first.startDate ?? '') ?? DateTime.now())}',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 10),
                    pw.Text(
                      'Recipient: ${scheduleController.sowDetailModel.value.contractorDetails?.contractorName ?? ''}',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 10),
                    pw.Text(
                      'Event: ${scheduleController.sowDetailModel.value.eventDetails?.eventName ?? ''} - ${scheduleController.sowDetailModel.value.eventDetails?.eventVenue ?? ''}',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 10),
                    pw.Text(
                      'Email: ${scheduleController.sowDetailModel.value.contractorDetails?.email ?? ''}',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 10),
                    pw.Text(
                      'Phone: ${formatPhoneNumber(scheduleController.sowDetailModel.value.contractorDetails?.mobile ?? '')}',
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
                    // showphaze logo
                    pw.Container(
                      width: PdfPageFormat.a4.width * 0.25,
                      alignment: pw.Alignment.centerRight,
                      child: pw.Image(
                        logo,
                      ),
                    ),
                    // Address
                    pw.SizedBox(height: 10),
                    pw.Text(
                      '1801 E 51st Street STE 365-266\nAustin, TX 78723\n(512) 365-0440\ninvoices@showphaze.com',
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
          ),
          pw.SizedBox(height: 2.h),
          pw.Container(
            width: double.infinity,
            alignment: pw.Alignment.center,
            child: pw.Text(
              'Purchase Order',
              style: pw.TextStyle(
                fontSize: 26,
                fontWeight: pw.FontWeight.bold,
              ),
              textAlign: pw.TextAlign.center,
            ),
          ),

          pw.SizedBox(height: 1.h),
          pw.Divider(
            color: PdfColors.black,
            thickness: 1,
          ),
          pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.black),
              borderRadius: pw.BorderRadius.circular(5),
            ),
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
              children: [
                pw.Padding(
                  padding: const pw.EdgeInsets.all(8),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
                    children: [
                      pw.Container(
                        width: (PdfPageFormat.a4.width - 20) * 0.1,
                        alignment: pw.Alignment.center,
                        child: pw.Text(
                          'Date',
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                      pw.Container(
                        alignment: pw.Alignment.center,
                        width: (PdfPageFormat.a4.width - 20) * 0.1,
                        child: pw.Text(
                          'Position',
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                      pw.Container(
                        width: (PdfPageFormat.a4.width - 20) * 0.1,
                        alignment: pw.Alignment.center,
                        child: pw.Text(
                          'Description',
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                      pw.Container(
                        width: (PdfPageFormat.a4.width - 20) * 0.1,
                        alignment: pw.Alignment.center,
                        child: pw.Text(
                          'Hours',
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                      pw.Container(
                        width: (PdfPageFormat.a4.width - 20) * 0.1,
                        alignment: pw.Alignment.center,
                        child: pw.Text(
                          'Rate',
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                      pw.Container(
                        width: (PdfPageFormat.a4.width - 20) * 0.1,
                        alignment: pw.Alignment.center,
                        child: pw.Text(
                          'OT Hours',
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                      pw.Container(
                        width: (PdfPageFormat.a4.width - 20) * 0.1,
                        alignment: pw.Alignment.center,
                        child: pw.Text(
                          'OT Rate',
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                      pw.Container(
                        width: (PdfPageFormat.a4.width - 20) * 0.1,
                        alignment: pw.Alignment.center,
                        child: pw.Text(
                          'DT Hours',
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                      pw.Container(
                        width: (PdfPageFormat.a4.width - 20) * 0.1,
                        alignment: pw.Alignment.center,
                        child: pw.Text(
                          'DT Rate',
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                      pw.Container(
                        width: (PdfPageFormat.a4.width - 20) * 0.1,
                        alignment: pw.Alignment.center,
                        child: pw.Text(
                          'Total',
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                pw.Divider(
                  color: PdfColors.black,
                  thickness: 1,
                ),
                ...scheduleController.positionData.map(
                  (model) {
                    num rate = model.updatedContractorRate ??
                        model.contractorRate ??
                        0.0;
                    dynamic hours = 0;

                    // Calculate hours based on actual start/end or time in/out
                    if (model.actualStart != null && model.actualEnd != null) {
                      hours = getDifferenceInHours(
                          model.actualStart!, model.actualEnd!);
                    } else if (model.timeIn != null && model.timeOut != null) {
                      hours =
                          getDifferenceInHours(model.timeIn!, model.timeOut!);
                    }

                    dynamic otHours = 0.0;
                    dynamic dtHours = 0.0;

                    // Parse ot and dt hours only if they are provided and valid
                    if (model.oT != null) {
                      try {
                        otHours = double.parse(model.oT!);
                      } catch (e) {
                        print('Error parsing OT hours: $e');
                        otHours = 0.0; // Set default value if parsing fails
                      }
                    }

                    if (model.dT != null) {
                      try {
                        dtHours = double.parse(model.dT!);
                      } catch (e) {
                        print('Error parsing DT hours: $e');
                        dtHours = 0.0; // Set default value if parsing fails
                      }
                    }

                    // Adjust hours based on overtime and double time
                    if (model.oT != null || model.dT != null) {
                      hours = hours - otHours - dtHours;
                      if (hours <=
                          (model.terms?.halfDayHours ?? 0).toDouble()) {
                        hours = (model.terms?.halfDayHours ?? 0).toDouble();
                      } else if (hours <=
                          (model.terms?.fullDayHours ?? 0).toDouble()) {
                        hours = (model.terms?.fullDayHours ?? 0).toDouble();
                      }
                    } else {
                      if (hours <=
                          (model.terms?.halfDayHours ?? 0).toDouble()) {
                        hours = (model.terms?.halfDayHours ?? 0).toDouble();
                        otHours = 0;
                        dtHours = 0;
                      } else if (hours <=
                          (model.terms?.fullDayHours ?? 0).toDouble()) {
                        hours = (model.terms?.fullDayHours ?? 0).toDouble();
                        otHours = 0;
                        dtHours = 0;
                      } else if (hours >=
                          (model.terms?.fullDayHours ?? 0).toDouble()) {
                        double rest =
                            hours - (model.terms?.fullDayHours ?? 0).toDouble();
                        hours = (model.terms?.fullDayHours ?? 0).toDouble();
                        if (rest <=
                            (model.terms?.overTimeHours ?? 0).toDouble()) {
                          otHours = rest;
                        } else {
                          otHours =
                              (model.terms?.overTimeHours ?? 0).toDouble();
                          dtHours = rest -
                              (model.terms?.overTimeHours ?? 0).toDouble();
                        }
                      }
                    }

                    double otHoursRate = rate * 1.5;
                    double dtHoursRate = rate * 2;

                    double totalCount = rate * hours +
                        otHoursRate * otHours +
                        dtHoursRate * dtHours;

                    String total = totalCount.toStringAsFixed(2);

                    return pw.Column(children: [
                      pw.Container(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
                          children: [
                            pw.Container(
                              width: (PdfPageFormat.a4.width - 20) * 0.1,
                              alignment: pw.Alignment.center,
                              child: pw.Text(
                                model.startDate ?? '',
                                style: pw.TextStyle(
                                  fontSize: 8,
                                  fontWeight: pw.FontWeight.normal,
                                ),
                              ),
                            ),
                            pw.Container(
                              width: (PdfPageFormat.a4.width - 20) * 0.1,
                              alignment: pw.Alignment.center,
                              child: pw.Text(
                                model.positionName ?? '-',
                                style: pw.TextStyle(
                                  fontSize: 8,
                                  fontWeight: pw.FontWeight.normal,
                                ),
                              ),
                            ),
                            pw.Container(
                              width: (PdfPageFormat.a4.width - 20) * 0.1,
                              alignment: pw.Alignment.center,
                              child: pw.Text(
                                model.notes ?? '-',
                                style: pw.TextStyle(
                                  fontSize: 8,
                                  fontWeight: pw.FontWeight.normal,
                                ),
                              ),
                            ),
                            pw.Container(
                              width: (PdfPageFormat.a4.width - 20) * 0.1,
                              alignment: pw.Alignment.center,
                              child: pw.Text(
                                hours != 0
                                    ? '${hours.toStringAsFixed(2)} ${hours == 1 ? "Hour" : "Hours"}'
                                    : "N/A",
                                style: pw.TextStyle(
                                  fontSize: 8,
                                  fontWeight: pw.FontWeight.normal,
                                ),
                              ),
                            ),
                            pw.Container(
                              width: (PdfPageFormat.a4.width - 20) * 0.1,
                              alignment: pw.Alignment.center,
                              child: pw.Text(
                                hours != 0
                                    ? '\$${rate.toStringAsFixed(2)}'
                                    : "N/A",
                                style: pw.TextStyle(
                                  fontSize: 8,
                                  fontWeight: pw.FontWeight.normal,
                                ),
                              ),
                            ),
                            pw.Container(
                              width: (PdfPageFormat.a4.width - 20) * 0.1,
                              alignment: pw.Alignment.center,
                              child: pw.Text(
                                otHours != 0
                                    ? '${otHours.toStringAsFixed(2)} ${otHours == 1 ? "Hour" : "Hours"}'
                                    : "N/A",
                                style: pw.TextStyle(
                                  fontSize: 8,
                                  fontWeight: pw.FontWeight.normal,
                                ),
                              ),
                            ),
                            pw.Container(
                              width: (PdfPageFormat.a4.width - 20) * 0.1,
                              alignment: pw.Alignment.centerRight,
                              child: pw.Text(
                                otHours != 0
                                    ? '\$${(otHoursRate).toStringAsFixed(2)}'
                                    : "N/A",
                                style: pw.TextStyle(
                                    fontSize: 8,
                                    fontWeight: pw.FontWeight.normal),
                              ),
                            ),
                            pw.Container(
                              width: (PdfPageFormat.a4.width - 20) * 0.1,
                              alignment: pw.Alignment.center,
                              child: pw.Text(
                                dtHours != 0
                                    ? '${dtHours.toStringAsFixed(2)} ${dtHours == 1 ? "Hour" : "Hours"}'
                                    : "N/A",
                                style: pw.TextStyle(
                                  fontSize: 8,
                                  fontWeight: pw.FontWeight.normal,
                                ),
                              ),
                            ),
                            pw.Container(
                              width: (PdfPageFormat.a4.width - 20) * 0.1,
                              alignment: pw.Alignment.centerRight,
                              child: pw.Text(
                                dtHours != 0
                                    ? '\$${(dtHoursRate).toStringAsFixed(2)}'
                                    : "N/A",
                                style: pw.TextStyle(
                                  fontSize: 8,
                                  fontWeight: pw.FontWeight.normal,
                                ),
                              ),
                            ),
                            pw.Container(
                              width: (PdfPageFormat.a4.width - 20) * 0.1,
                              alignment: pw.Alignment.center,
                              child: pw.Text(
                                '\$$total',
                                style: pw.TextStyle(
                                  fontSize: 8,
                                  fontWeight: pw.FontWeight.normal,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      pw.Divider(
                        color: PdfColors.black,
                        thickness: 1,
                      ),
                    ]);
                  },
                ),
                // Total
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
                      pw.SizedBox(
                        width: 20,
                      ),
                      pw.Container(
                        // width: PdfPageFormat.a4.width / 10,
                        child: pw.Text(
                          '\$${grandTotalPO(scheduleController).toStringAsFixed(2)}',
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
            ),
          ),
          pw.SizedBox(height: 2.h),
          // Payment Schedule
          pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.black),
              borderRadius: pw.BorderRadius.circular(5),
            ),
            padding: const pw.EdgeInsets.all(8),
            child: pw.Row(
              children: [
                pw.Container(
                  width: PdfPageFormat.a4.width * (1 / 3) - 20,
                  child: pw.Text(
                    'Payment Schedule',
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.Container(
                  width: PdfPageFormat.a4.width * (2 / 3) - 20,
                  child: pw.Text(
                    'Expect payment within (15) days of invoice submission after Gusto Profile Setup',
                    style: const pw.TextStyle(
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 1.h),
          pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.black),
              borderRadius: pw.BorderRadius.circular(5),
            ),
            padding: const pw.EdgeInsets.all(8),
            child: pw.Row(
              children: [
                pw.Container(
                  width: (PdfPageFormat.a4.width * (1 / 3)) - 20,
                  child: pw.Text(
                    'Reimbursable Expenses',
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.Container(
                  width: (PdfPageFormat.a4.width * (2 / 3)) - 20,
                  child: pw.Text(
                    'N/A',
                    style: const pw.TextStyle(
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 2.h),

          pw.SizedBox(height: 2.h),
          pw.Container(
            width: double.infinity,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Text(
                  '*Over-Time can only be applied to approved hours worked, over 10 Hours.',
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.normal,
                  ),
                  textAlign: pw.TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );

    // Download the pdf
    final String dir = (await Directory.systemTemp.createTemp('invoice')).path;
    final String path =
        '$dir/${scheduleController.sowDetailModel.value.contractorDetails?.contractorName ?? 'PO'}-PO.pdf';
    final File file = File.fromUri(Uri.parse(path));
    await file.writeAsBytes(await pdf.save());
    log('PDF saved to $path');
    // share the pdf
    Share.shareFiles([path]);
  }

  double grandTotalPO(ScheduleController controller) {
    double total = 0;
    for (final model in controller.positionData) {
      num rate = model.updatedContractorRate ?? model.contractorRate ?? 0.0;
      double hours = 0;

      // Calculate hours based on actual start/end or time in/out
      if (model.actualStart != null && model.actualEnd != null) {
        hours = getDifferenceInHours(model.actualStart!, model.actualEnd!);
      } else if (model.timeIn != null && model.timeOut != null) {
        hours = getDifferenceInHours(model.timeIn!, model.timeOut!);
      }

      double otHours = 0.0;
      double dtHours = 0.0;

      // Parse ot and dt hours only if they are provided and valid
      if (model.oT != null) {
        try {
          otHours = double.parse(model.oT!);
        } catch (e) {
          print('Error parsing OT hours: $e');
          otHours = 0.0; // Set default value if parsing fails
        }
      }

      if (model.dT != null) {
        try {
          dtHours = double.parse(model.dT!);
        } catch (e) {
          print('Error parsing DT hours: $e');
          dtHours = 0.0; // Set default value if parsing fails
        }
      }

      // Adjust hours based on overtime and double time
      if (model.oT != null || model.dT != null) {
        hours = hours - otHours - dtHours;
        if (hours <= (model.terms?.halfDayHours ?? 0).toDouble()) {
          hours = (model.terms?.halfDayHours ?? 0).toDouble();
        } else if (hours <= (model.terms?.fullDayHours ?? 0).toDouble()) {
          hours = (model.terms?.fullDayHours ?? 0).toDouble();
        }
      } else {
        if (hours <= (model.terms?.halfDayHours ?? 0).toDouble()) {
          hours = (model.terms?.halfDayHours ?? 0).toDouble();
          otHours = 0;
          dtHours = 0;
        } else if (hours <= (model.terms?.fullDayHours ?? 0).toDouble()) {
          hours = (model.terms?.fullDayHours ?? 0).toDouble();
          otHours = 0;
          dtHours = 0;
        } else if (hours >= (model.terms?.fullDayHours ?? 0).toDouble()) {
          double rest = hours - (model.terms?.fullDayHours ?? 0).toDouble();
          hours = (model.terms?.fullDayHours ?? 0).toDouble();
          if (rest <= (model.terms?.overTimeHours ?? 0).toDouble()) {
            otHours = rest;
          } else {
            otHours = (model.terms?.overTimeHours ?? 0).toDouble();
            dtHours = rest - (model.terms?.overTimeHours ?? 0).toDouble();
          }
        }

        double otHoursRate = rate * 1.5;
        double dtHoursRate = rate * 2;

        double totalCount =
            rate * hours + otHoursRate * otHours + dtHoursRate * dtHours;

        total += totalCount;
      }
    }
    return total;
  }

  String formatPhoneNumber(String phoneNumber) {
    if (phoneNumber.length == 10) {
      return '(${phoneNumber.substring(0, 3)}) ${phoneNumber.substring(3, 6)}-${phoneNumber.substring(6)}';
    } else {
      return phoneNumber;
    }
  }

  double getDifferenceInHours(String start, String end) {
    final DateTime startTime = DateTime.parse(start);
    final DateTime endTime = DateTime.parse(end);
    final Duration difference = endTime.difference(startTime);
    return difference.inHours.toDouble() +
        difference.inMinutes.remainder(60) / 60.0;
  }

  double calcEstimate(
      Map<String, double> terms, double appliedRate, double timeDiff) {
    final double halfDay = terms['halfDay'] ?? 0;
    final double fullDay = terms['fullDay'] ?? 0;
    final double overTime = terms['overTime'] ?? 0;

    double estimate = 0;

    if (halfDay == 0 || fullDay == 0 || overTime == 0) {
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
}
