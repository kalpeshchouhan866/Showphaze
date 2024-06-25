import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/sow_detail_model.dart';
import 'package:showphaze/ui/home/schedule/controller/schedule_controller.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:sizer/sizer.dart';
import '../../../widgets/colors.dart';
import '../../../widgets/custom_widgets.dart';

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
                            if (scheduleController.positionDataList.isEmpty) {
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
                                                                    ? CustomWidgets.formattedStringDateTimeWithFormatIOS(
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
                                                                    ? CustomWidgets.formattedStringDateTimeWithFormatIOS(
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
                                              num rate = model
                                                      .positionData
                                                      ?.first
                                                      .updatedContractorRate ??
                                                  model.positionData?.first
                                                      .contractorRate ??
                                                  0.0;
                                              double hours = 0;

                                              // Calculate hours based on actual start/end or time in/out
                                              if (model.positionData?.first
                                                          .actualStart !=
                                                      null &&
                                                  model.positionData?.first
                                                          .actualEnd !=
                                                      null) {
                                                hours = getDifferenceInHours(
                                                    model.positionData!.first
                                                        .actualStart!,
                                                    model.positionData!.first
                                                        .actualEnd!);
                                              } else if (model.positionData
                                                          ?.first.timeIn !=
                                                      null &&
                                                  model.positionData?.first
                                                          .timeOut !=
                                                      null) {
                                                hours = getDifferenceInHours(
                                                    model.positionData!.first
                                                        .timeIn!,
                                                    model.positionData!.first
                                                        .timeOut!);
                                              }

                                              double otHours = double.parse(
                                                  model.positionData?.first
                                                          .oT ??
                                                      '0');
                                              double dtHours = double.parse(
                                                  model.positionData?.first
                                                          .dT ??
                                                      '0');

                                              // Adjust hours based on overtime and double time
                                              if (model.positionData?.first
                                                          .oT !=
                                                      null ||
                                                  model.positionData?.first
                                                          .dT !=
                                                      null) {
                                                hours =
                                                    hours - otHours - dtHours;
                                                if (hours <=
                                                    (model.eventDetails?.terms
                                                                ?.halfDayHours ??
                                                            0)
                                                        .toDouble()) {
                                                  hours = (model
                                                              .eventDetails
                                                              ?.terms
                                                              ?.halfDayHours ??
                                                          0)
                                                      .toDouble();
                                                } else if (hours <=
                                                    (model.eventDetails?.terms
                                                                ?.fullDayHours ??
                                                            0)
                                                        .toDouble()) {
                                                  hours = (model
                                                              .eventDetails
                                                              ?.terms
                                                              ?.fullDayHours ??
                                                          0)
                                                      .toDouble();
                                                }
                                              } else {
                                                if (hours <=
                                                    (model.eventDetails?.terms
                                                                ?.halfDayHours ??
                                                            0)
                                                        .toDouble()) {
                                                  hours = (model
                                                              .eventDetails
                                                              ?.terms
                                                              ?.halfDayHours ??
                                                          0)
                                                      .toDouble();
                                                  otHours = 0;
                                                  dtHours = 0;
                                                } else if (hours <=
                                                    (model.eventDetails?.terms
                                                                ?.fullDayHours ??
                                                            0)
                                                        .toDouble()) {
                                                  hours = (model
                                                              .eventDetails
                                                              ?.terms
                                                              ?.fullDayHours ??
                                                          0)
                                                      .toDouble();
                                                  otHours = 0;
                                                  dtHours = 0;
                                                } else if (hours >=
                                                    (model.eventDetails?.terms
                                                                ?.fullDayHours ??
                                                            0)
                                                        .toDouble()) {
                                                  double rest = hours -
                                                      (model.eventDetails?.terms
                                                                  ?.fullDayHours ??
                                                              0)
                                                          .toDouble();
                                                  hours = (model
                                                              .eventDetails
                                                              ?.terms
                                                              ?.fullDayHours ??
                                                          0)
                                                      .toDouble();
                                                  if (rest <=
                                                      (model.eventDetails?.terms
                                                                  ?.overTimeHours ??
                                                              0)
                                                          .toDouble()) {
                                                    otHours = rest;
                                                  } else {
                                                    otHours = (model
                                                                .eventDetails
                                                                ?.terms
                                                                ?.overTimeHours ??
                                                            0)
                                                        .toDouble();
                                                    dtHours = rest -
                                                        (model
                                                                    .eventDetails
                                                                    ?.terms
                                                                    ?.overTimeHours ??
                                                                0)
                                                            .toDouble();
                                                  }
                                                }
                                              }

                                              double otHoursRate =
                                                  rate * 1.5;
                                              double dtHoursRate =
                                                   rate * 2;

                                              double totalCount = rate * hours + otHoursRate * otHours + dtHoursRate * dtHours;

                                              String total =
                                                  totalCount.toStringAsFixed(2);

                                              return DataRow(
                                                cells: [
                                                  DataCell(Text(
                                                      model.positionData?.first
                                                              .startDate ??
                                                          "-",
                                                      style: const TextStyle(
                                                          color:
                                                              Colors.white))),
                                                  DataCell(Text(
                                                      model.positionData?.first
                                                              .positionName ??
                                                          "-",
                                                      style: const TextStyle(
                                                          color:
                                                              Colors.white))),
                                                  DataCell(Text(
                                                      model.positionData?.first
                                                              .notes ??
                                                          "-",
                                                      style: const TextStyle(
                                                          color:
                                                              Colors.white))),
                                                  DataCell(Text(
                                                    hours != 0
                                                        ? '${hours.toStringAsFixed(2)} ${hours == 1 ? "Hour" : "Hours"}'
                                                        : "N/A",
                                                    style: const TextStyle(
                                                        color: Colors.white),
                                                  )),
                                                  DataCell(Text(
                                                    hours != 0
                                                        ? '\$${rate.toStringAsFixed(2)}'
                                                        : "N/A",
                                                    style: const TextStyle(
                                                        color: Colors.white),
                                                  )),
                                                  DataCell(Text(
                                                    otHours != 0
                                                        ? '${otHours.toStringAsFixed(2)} ${otHours == 1 ? "Hour" : "Hours"}'
                                                        : "N/A",
                                                    style: const TextStyle(
                                                        color: Colors.white),
                                                  )),
                                                  DataCell(Text(
                                                    otHours != 0
                                                        ? '\$${(otHoursRate).toStringAsFixed(2)}'
                                                        : "N/A",
                                                    style: const TextStyle(
                                                        color: Colors.white),
                                                  )),
                                                  DataCell(Text(
                                                    dtHours != 0
                                                        ? '${dtHours.toStringAsFixed(2)} ${dtHours == 1 ? "Hour" : "Hours"}'
                                                        : "N/A",
                                                    style: const TextStyle(
                                                        color: Colors.white),
                                                  )),
                                                  DataCell(Text(
                                                    dtHours != 0
                                                        ? '\$${(dtHoursRate).toStringAsFixed(2)}'
                                                        : "N/A",
                                                    style: const TextStyle(
                                                        color: Colors.white),
                                                  )),
                                                  DataCell(Text('\$${total}',
                                                      style: const TextStyle(
                                                          color:
                                                              Colors.white))),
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
