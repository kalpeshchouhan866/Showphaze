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
                                text: 'PO is not generated',
                                textAlign: TextAlign.center,
                                textColor: whiteColor,
                                fontWeight: FontWeight.w400,
                                textSize: 18,
                              );
                            } else {
                              return Center(
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Container(
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(color: pinkColor)),
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 5),
                                    child: DataTable(
                                      columns: const [
                                        DataColumn(
                                            label: Text('Event Date',
                                                style: TextStyle(
                                                    color: Colors.white))),
                                        DataColumn(
                                            label: Text('In',
                                                style: TextStyle(
                                                    color: Colors.white))),
                                        DataColumn(
                                            label: Text('Out',
                                                style: TextStyle(
                                                    color: Colors.white))),
                                        DataColumn(
                                            label: Text('Role',
                                                style: TextStyle(
                                                    color: Colors.white))),
                                        DataColumn(
                                            label: Text('Rate',
                                                style: TextStyle(
                                                    color: Colors.white))),
                                        DataColumn(
                                            label: Text('Check-In Location',
                                                style: TextStyle(
                                                    color: Colors.white))),
                                        DataColumn(
                                            label: Text('Onsite Contact',
                                                style: TextStyle(
                                                    color: Colors.white))),
                                        DataColumn(
                                            label: Text('Attire',
                                                style: TextStyle(
                                                    color: Colors.white))),
                                        DataColumn(
                                            label: Text('Amount',
                                                style: TextStyle(
                                                    color: Colors.white))),
                                      ],
                                      rows: scheduleController.positionDataList
                                          .map((model) => DataRow(
                                                cells: [
                                                  DataCell(Text(
                                                      model.startDate ?? "",
                                                      style: const TextStyle(
                                                          color:
                                                              Colors.white))),
                                                  DataCell(Text(
                                                      model.timeIn != null
                                                          ? CustomWidgets
                                                              .formattedStringDateTimeWithFormatIOS(
                                                                  model.timeIn ??
                                                                      "",
                                                                  "hh:mm a")
                                                          : "-",
                                                      style: const TextStyle(
                                                          color:
                                                              Colors.white))),
                                                  DataCell(Text(
                                                      model.timeIn != null
                                                          ? CustomWidgets
                                                              .formattedStringDateTimeWithFormatIOS(
                                                                  model.timeOut ??
                                                                      "",
                                                                  "hh:mm a")
                                                          : "-",
                                                      style: const TextStyle(
                                                          color:
                                                              Colors.white))),
                                                  DataCell(Text(
                                                      model.positionName ?? '-',
                                                      style: const TextStyle(
                                                          color:
                                                              Colors.white))),
                                                  DataCell(Text(
                                                      "\$${model.updatedContractorRate ?? 0}",
                                                      style: const TextStyle(
                                                          color:
                                                              Colors.white))),
                                                  DataCell(Text(
                                                      sowDetailModel
                                                              .sessionDetails
                                                              ?.sessionLocation ??
                                                          '-',
                                                      style: const TextStyle(
                                                          color:
                                                              Colors.white))),
                                                  DataCell(Text(
                                                      sowDetailModel
                                                              .sessionDetails
                                                              ?.sessionContactPoint ??
                                                          '-',
                                                      style: const TextStyle(
                                                          color:
                                                              Colors.white))),
                                                  DataCell(Text(
                                                      model.attire ?? "-",
                                                      style: const TextStyle(
                                                          color:
                                                              Colors.white))),
                                                  DataCell(Text(
                                                      "\$${model.totalAmount ?? 0}",
                                                      style: const TextStyle(
                                                          color:
                                                              Colors.white))),
                                                ],
                                              ))
                                          .toList(),
                                      headingRowColor:
                                          MaterialStateProperty.all(
                                              Colors.black),
                                      dataRowColor: MaterialStateProperty.all(
                                          Colors.black),
                                      headingRowHeight: 50.0,
                                      dataRowHeight: 50.0,
                                      border: TableBorder(
                                          horizontalInside: const BorderSide(
                                              color: pinkColor),
                                          borderRadius:
                                              BorderRadius.circular(10)),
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
}
