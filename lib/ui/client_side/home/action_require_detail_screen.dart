import 'dart:developer';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/model/content_model.dart';
import 'package:showphaze/network/model/event_logs_model.dart';
import 'package:showphaze/network/model/new_request_estimate_comment.dart';
import 'package:showphaze/network/model/position_info_data_model.dart';
import 'package:showphaze/network/model/session_info_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/phone_formatter.dart';
import 'package:sizer/sizer.dart';
import '../../../../widgets/colors.dart';
import '../../../../widgets/custom_button.dart';
import '../../../../widgets/custom_storke_btn.dart';
import '../../../../widgets/custom_text_field.dart';
import '../../../network/model/new_request_detail_model.dart';
import 'controller/submitted_event_controller.dart';
import 'package:dio/dio.dart' as Dio;
import '../../../network/client/api_url.dart';
import '../../../network/client/dio_client.dart';
import '../../../network/model/common_models/single_model.dart';

class ActionRequireDetailScreen extends StatefulWidget {
  const ActionRequireDetailScreen({super.key});

  @override
  State<ActionRequireDetailScreen> createState() =>
      _ActionRequireDetailScreenState();
}

class _ActionRequireDetailScreenState extends State<ActionRequireDetailScreen>
    with TickerProviderStateMixin {
  late TabController tabController, tabController1;
  final submittedEventsController = Get.put(SubmittedEventsController());
  final searchController = TextEditingController();

  final sessionNameController = TextEditingController();
  final sessionStartDateController = TextEditingController();
  final sessionEndDateController = TextEditingController();
  final sessionPointOfContact = TextEditingController();
  final sessionContactPhoneController = TextEditingController();
  final sessionCheckInLocation = TextEditingController();

  final sessionNameEditController = TextEditingController();
  final sessionStartDateEditController = TextEditingController();
  final sessionEndDateEditController = TextEditingController();
  final sessionPointOfContactEditController = TextEditingController();
  final sessionContactPhoneEditController = TextEditingController();
  final sessionCheckInLocationEditController = TextEditingController();
  String sId = "";
  @override
  void initState() {
    tabController = TabController(length: 4, vsync: this);
    tabController.addListener(() {
      setState(() {});
    });
    tabController1 = TabController(length: 2, vsync: this);
    tabController1.addListener(() {
      setState(() {});
    });
    sId = Get.arguments as String;
    submittedEventsController.hitGetActionRequiredDetailApi(sId);
    submittedEventsController.hitGetSessionsApi();
    submittedEventsController.hitGetNewRequestEstimateCommentApi();
    submittedEventsController.hitGetScheduleApi();
    submittedEventsController.hitGetEventLogsApi();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomWidgets.noAppBar(),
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
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Column(
            children: [
              CommonToolBar(),
              SizedBox(
                height: 2.h,
              ),
              Obx(() {
                NewRequestDetailModel model =
                    submittedEventsController.newRequestDetailModel.value;

                final sessionsEstimate =
                    model.eventData?.sessionsEstimate ?? [];
                double totalEstimate = submittedEventsController.sessionsList
                        .map((session) {
                      return session.position?.map((a) {
                            return a.positionData?.map((e) {
                                  double timeDiff =
                                      (e.timeIn != null && e.timeOut != null)
                                          ? calculateTimeDiff(
                                              e.timeIn ?? "", e.timeOut ?? "")
                                          : 0;
                                  double estimate = calcEstimate(
                                      model.eventData?.terms ?? Terms(),
                                      e.defaultRate,
                                      timeDiff);
                                  return estimate;
                                }).fold(
                                    0.0,
                                    (previousValue, element) =>
                                        (previousValue) + element) ??
                                0;
                          }).fold(
                              0.0,
                              (previousValue, element) =>
                                  (previousValue) + element) ??
                          0;
                    }).fold(
                            0.0,
                            (previousValue, element) =>
                                (previousValue ?? 0.0) + element) ??
                    0;
                // double totalEstimate = 0.0;
                String taxName = model.eventData?.tax?.taxName ?? "";
                double vatPercentage =
                    model.eventData?.tax?.taxValue?.toDouble() ?? 0;
                double vatAmount = (totalEstimate * vatPercentage) / 100;
                double grandTotal = totalEstimate + vatAmount;
                return submittedEventsController.isLoading.value
                    ? CustomWidgets.showScreenLoader()
                    : Expanded(
                        child: Column(
                          children: [
                            Container(
                              height: 5.5.h,
                              decoration: BoxDecoration(
                                  border:
                                      Border.all(color: pinkColor, width: 2),
                                  borderRadius: BorderRadius.circular(5)),
                              child: TabBar(
                                  onTap: (index) {
                                    if (index == 2) {
                                      submittedEventsController
                                          .hitGetScheduleApi();
                                    }
                                  },
                                  indicatorSize: TabBarIndicatorSize.tab,
                                  labelStyle: TextStyle(
                                      fontSize: isTab() ? 8.sp : 8.sp,
                                      fontWeight: FontWeight.w500,
                                      fontFamily: "Kanit"),
                                  dividerColor: Colors.transparent,
                                  indicator: const BoxDecoration(
                                    color: pinkColor,
                                  ),
                                  labelColor: whiteColor,
                                  unselectedLabelColor: whiteColor,
                                  controller: tabController,
                                  tabs: const [
                                    Tab(
                                      text: 'Event \nInformation',
                                    ),
                                    Tab(
                                      text: 'Estimate',
                                    ),
                                    Tab(
                                      text: 'Resources',
                                    ),
                                    Tab(
                                      text: 'Events Logs',
                                    ),
                                  ]),
                            ),
                            SizedBox(
                              height: 2.h,
                            ),
                            Expanded(
                                child: TabBarView(
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    controller: tabController,
                                    children: [
                                  SingleChildScrollView(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        (model.eventData?.isEventEditedAfterEstimate ==
                                                    true &&
                                                model.eventData
                                                        ?.isNewEstimateRequest ==
                                                    false)
                                            ? Container(
                                                width: double.infinity,
                                                padding:
                                                    const EdgeInsets.all(4),
                                                margin: const EdgeInsets.only(
                                                    bottom: 4),
                                                decoration: BoxDecoration(
                                                  color: pinkColor,
                                                  border: Border.all(
                                                      color: pinkColor),
                                                  borderRadius:
                                                      BorderRadius.circular(5),
                                                ),
                                                child: RichText(
                                                  text: TextSpan(
                                                    children: [
                                                      TextSpan(
                                                        text:
                                                            'This event has been edited after generation of this estimate. You can request a fresh estimate from ',
                                                        style: TextStyle(
                                                          color: whiteColor,
                                                          fontSize: 11.sp,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                        ),
                                                      ),
                                                      WidgetSpan(
                                                        alignment:
                                                            PlaceholderAlignment
                                                                .baseline,
                                                        baseline: TextBaseline
                                                            .alphabetic,
                                                        child: InkWell(
                                                          onTap: () async {
                                                            var map = {
                                                              "isNewEstimateRequest":
                                                                  true,
                                                            };
                                                            await DioClient()
                                                                .patch(
                                                                    "${ApiUrls.newEstimateRequest}/${submittedEventsController.eventId.value}",
                                                                    map)
                                                                .then((value) {
                                                              submittedEventsController
                                                                  .sessionsList
                                                                  .refresh();
                                                              submittedEventsController
                                                                  .hitGetActionRequiredDetailApi(
                                                                      sId);
                                                            });
                                                          },
                                                          child: CustomText(
                                                            text: "here",
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 11.sp,
                                                            underline: true,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              )
                                            : SizedBox.shrink(),
                                        model.eventData?.isNewEstimateRequest ==
                                                true
                                            ? Container(
                                                width: double.infinity,
                                                padding:
                                                    const EdgeInsets.all(4),
                                                margin: const EdgeInsets.only(
                                                    bottom: 4),
                                                decoration: BoxDecoration(
                                                  color: pinkColor,
                                                  border: Border.all(
                                                      color: pinkColor),
                                                  borderRadius:
                                                      BorderRadius.circular(5),
                                                ),
                                                child: CustomText(
                                                  text:
                                                      "Request for new estimate has been sent.",
                                                  textColor: whiteColor,
                                                  textSize: 7.sp,
                                                ),
                                              )
                                            : SizedBox.shrink(),
                                        SizedBox(
                                          height: 1.h,
                                        ),
                                        CustomText(
                                          text: "Event Information",
                                          textColor: whiteColor,
                                          textSize: 15,
                                        ),
                                        SizedBox(
                                          height: 0.5.h,
                                        ),
                                        Container(
                                          width: double.infinity,
                                          decoration: BoxDecoration(
                                              border:
                                                  Border.all(color: pinkColor),
                                              borderRadius:
                                                  BorderRadius.circular(5)),
                                          padding: const EdgeInsets.all(15),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              CustomText(
                                                text: "Event Name:",
                                                textColor: pinkColor,
                                                textSize: 11,
                                              ),
                                              CustomText(
                                                text: model
                                                        .eventData?.eventName ??
                                                    "",
                                                textColor: whiteColor,
                                                textSize: 12,
                                              ),
                                              SizedBox(
                                                height: 0.5.h,
                                              ),
                                              CustomText(
                                                text: "Venue Address: ",
                                                textColor: pinkColor,
                                                textSize: 11,
                                              ),
                                              CustomText(
                                                text: model.eventData
                                                        ?.eventVenue ??
                                                    "",
                                                textColor: whiteColor,
                                                textSize: 12,
                                              ),
                                              SizedBox(
                                                height: 0.5.h,
                                              ),
                                              Divider(
                                                color: pinkColor,
                                                height: 2.h,
                                              ),
                                              Row(
                                                children: [
                                                  Expanded(
                                                      child: Row(
                                                    children: [
                                                      CustomText(
                                                        text: "Start: ",
                                                        textColor: pinkColor,
                                                        textSize: 11,
                                                      ),
                                                      CustomText(
                                                        text: CustomWidgets
                                                            .formattedStringDateTimeWithFormatIOS(
                                                                model.eventData
                                                                        ?.eventStart ??
                                                                    "",
                                                                "MM/dd/yyyy"),
                                                        textColor: whiteColor,
                                                        textSize: 12,
                                                      ),
                                                    ],
                                                  )),
                                                  Expanded(
                                                      child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.end,
                                                    children: [
                                                      CustomText(
                                                        text: "Ends: ",
                                                        textColor: pinkColor,
                                                        textSize: 11,
                                                      ),
                                                      CustomText(
                                                        text: CustomWidgets
                                                            .formattedStringDateTimeWithFormatIOS(
                                                                model.eventData
                                                                        ?.eventEnd ??
                                                                    "",
                                                                "MM/dd/yyyy"),
                                                        textColor: whiteColor,
                                                        textSize: 12,
                                                      ),
                                                    ],
                                                  ))
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(
                                          height: 1.h,
                                        ),
                                        CustomText(
                                          text: "Coordinator Information",
                                          textColor: whiteColor,
                                          textSize: 15,
                                        ),
                                        SizedBox(
                                          height: 0.5.h,
                                        ),
                                        Column(
                                          children: [
                                            ...model.coordinatorData?.map(
                                                  (e) {
                                                    return Container(
                                                        width: double.infinity,
                                                        decoration: BoxDecoration(
                                                            border: Border.all(
                                                                color:
                                                                    pinkColor),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        5)),
                                                        padding:
                                                            const EdgeInsets
                                                                .all(15),
                                                        child: Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              CustomText(
                                                                text:
                                                                    "Coordinator Name:",
                                                                textColor:
                                                                    pinkColor,
                                                                textSize: 11,
                                                              ),
                                                              CustomText(
                                                                text:
                                                                    e.fullName ??
                                                                        "N/A",
                                                                textColor:
                                                                    whiteColor,
                                                                textSize: 12,
                                                              ),
                                                              SizedBox(
                                                                height: 1.h,
                                                              ),
                                                              Row(
                                                                children: [
                                                                  Expanded(
                                                                      child:
                                                                          Row(
                                                                    children: [
                                                                      CustomText(
                                                                        text:
                                                                            "Phone: ",
                                                                        textColor:
                                                                            pinkColor,
                                                                        textSize:
                                                                            11,
                                                                      ),
                                                                      CustomText(
                                                                        text: e.mobile ??
                                                                            "N/A",
                                                                        textColor:
                                                                            whiteColor,
                                                                        textSize:
                                                                            12,
                                                                      ),
                                                                    ],
                                                                  )),
                                                                  Expanded(
                                                                      child:
                                                                          Row(
                                                                    mainAxisAlignment:
                                                                        MainAxisAlignment
                                                                            .start,
                                                                    children: [
                                                                      CustomText(
                                                                        text:
                                                                            "Emails: ",
                                                                        textColor:
                                                                            pinkColor,
                                                                        textSize:
                                                                            11,
                                                                      ),
                                                                      Expanded(
                                                                        child:
                                                                            CustomText(
                                                                          text: e.email ??
                                                                              "N/A",
                                                                          textColor:
                                                                              whiteColor,
                                                                          textSize:
                                                                              12,
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ))
                                                                ],
                                                              ),
                                                            ]));
                                                  },
                                                ) ??
                                                [],
                                          ],
                                        ),
                                        SizedBox(
                                          height: 1.h,
                                        ),
                                        submittedEventsController
                                                .sessionsList.isNotEmpty
                                            ? Row(
                                                children: [
                                                  CustomText(
                                                    text: "Sessions",
                                                    textColor: whiteColor,
                                                    textSize: 15,
                                                  ),
                                                  const Spacer(),
                                                  InkWell(
                                                    onTap: () {
                                                      _showAddSessionDialog(
                                                          model.eventData
                                                              ?.eventStart,
                                                          model.eventData
                                                              ?.eventEnd);
                                                    },
                                                    child: Container(
                                                      height: 5.h,
                                                      width: 5.h,
                                                      margin:
                                                          const EdgeInsets.only(
                                                              bottom: 5),
                                                      decoration: BoxDecoration(
                                                        gradient:
                                                            const LinearGradient(
                                                                colors: [
                                                                  Color(
                                                                      0xFFFF00FF),
                                                                  Color(
                                                                      0xFF8F00FF),
                                                                ],
                                                                begin:
                                                                    FractionalOffset(
                                                                        0.0,
                                                                        0.0),
                                                                end:
                                                                    FractionalOffset(
                                                                        1.0,
                                                                        0.0),
                                                                stops: [
                                                                  0.0,
                                                                  1.0
                                                                ],
                                                                tileMode:
                                                                    TileMode
                                                                        .clamp),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(5),
                                                        border: Border.all(
                                                            color: whiteColor),
                                                      ),
                                                      child: const Center(
                                                        child: Icon(
                                                          Icons.add,
                                                          color: whiteColor,
                                                          size: 25,
                                                        ),
                                                      ),
                                                    ),
                                                  )
                                                ],
                                              )
                                            : const SizedBox.shrink(),
                                        SizedBox(
                                          height: 1.h,
                                        ),
                                        ListView.builder(
                                            shrinkWrap: true,
                                            physics:
                                                const NeverScrollableScrollPhysics(),
                                            itemCount: submittedEventsController
                                                .sessionsList.length,
                                            itemBuilder: (context, index) {
                                              SessionInfoModel? sessionModel =
                                                  submittedEventsController
                                                      .sessionsList[index];
                                              return InkWell(
                                                onTap: () {
                                                  submittedEventsController
                                                          .sessionId.value =
                                                      sessionModel.sId ?? "";
                                                  Get.toNamed(
                                                    Routes
                                                        .clientSessionInfoScreen,
                                                    arguments: {
                                                      'startDate': sessionModel
                                                          .sessionStart,
                                                      'endDate': sessionModel
                                                          .sessionEnd,
                                                      'number': 2,
                                                    },
                                                  );
                                                  /*submittedEventsController.setCurrentSessionIndex(index);
                                                  submittedEventsController.hitGetSpecificEventApi2(hideLoader: true, sessionList: sessionModel.sId);*/
                                                },
                                                child: /*Obx(() {*/
                                                    //bool isSelected = submittedEventsController.currentSessionIndex.value == index;
                                                    /*return*/ Container(
                                                  width: double.infinity,
                                                  padding:
                                                      const EdgeInsets.all(15),
                                                  margin: const EdgeInsets.only(
                                                      bottom: 15),
                                                  decoration: BoxDecoration(
                                                      color: /*isSelected ? pinkColor :*/
                                                          Colors.transparent,
                                                      border: Border.all(
                                                          color: pinkColor),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              5)),
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Row(
                                                        children: [
                                                          SizedBox(
                                                            width: 40.w,
                                                            child: CustomText(
                                                              text: sessionModel
                                                                      .sessionName ??
                                                                  "",
                                                              textColor:
                                                                  whiteColor,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              textSize: 13,
                                                            ),
                                                          ),
                                                          Image(
                                                            image: const AssetImage(
                                                                "assets/images/ic_star.png"),
                                                            height: 2.h,
                                                          ),
                                                          SizedBox(
                                                            width: 2.w,
                                                          ),
                                                          CustomText(
                                                            text:
                                                                "${sessionModel.positionsCount} Positions",
                                                            textColor: /*isSelected ? whiteColor :*/
                                                                pinkColor,
                                                            fontWeight:
                                                                FontWeight.w300,
                                                            textSize: 12,
                                                          )
                                                        ],
                                                      ),
                                                      SizedBox(
                                                        height: 1.h,
                                                      ),
                                                      CustomText(
                                                        text:
                                                            "Start from ${CustomWidgets.formattedStringDateTimeWithFormatIOS(sessionModel.sessionStart ?? "", "MM/dd/yyyy")} - Ends at ${CustomWidgets.formattedStringDateTimeWithFormatIOS(sessionModel.sessionEnd ?? "", "MM/dd/yyyy")}",
                                                        textColor: whiteColor,
                                                        fontWeight:
                                                            FontWeight.w300,
                                                        textSize: 10,
                                                      ),
                                                      SizedBox(
                                                        height: 1.5.h,
                                                      ),
                                                      Row(
                                                        children: [
                                                          InkWell(
                                                            onTap: () {
                                                              _showEditDialog(
                                                                  sessionModel,
                                                                  model
                                                                      .eventData
                                                                      ?.eventStart,
                                                                  model
                                                                      .eventData
                                                                      ?.eventEnd);
                                                            },
                                                            child: Image(
                                                              image: const AssetImage(
                                                                  "assets/images/ic_edit_admin.png"),
                                                              height: 4.25.h,
                                                            ),
                                                          ),
                                                          SizedBox(
                                                            width: 4.w,
                                                          ),
                                                          InkWell(
                                                            onTap: () {
                                                              _showDialogSessionDelete(
                                                                  sessionModel,
                                                                  index);
                                                            },
                                                            child: Image(
                                                              image: const AssetImage(
                                                                  "assets/images/ic_delete_admin.png"),
                                                              height: 4.2.h,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                /* }),*/
                                              );
                                            }),
                                        /*  submittedEventsController.specificPosition.isNotEmpty ? Row(
                                          children: [
                                            CustomText(
                                              text: "Positions",
                                              textColor: whiteColor,
                                              textSize: 15,
                                            ),
                                          ],
                                        ) : const SizedBox.shrink(),
                                        SizedBox(
                                          height: 1.h,
                                        ),
                                        Obx(() {
                                          final session = submittedEventsController.specificPosition;
                                          List<double> grandTotals = session.map((item) {
                                            double vatAmounts = (item.defaultRate ?? 0).toDouble() * 10;
                                            return vatAmounts;
                                          }).toList();
                                          double totalGrandTotal = grandTotals.reduce((a, b) => a + b);
                                          if (session.isEmpty) {
                                            return Container(
                                                decoration: BoxDecoration(
                                                    borderRadius:
                                                    BorderRadius.circular(10),
                                                    border:
                                                    Border.all(color: pinkColor)),
                                                padding: const EdgeInsets.symmetric(
                                                    vertical: 5),
                                                child: const Center(child: Text('No Positions Found',style: TextStyle(
                                                    color:
                                                    Colors.white))));
                                          }
                                          return SingleChildScrollView(
                                            scrollDirection: Axis.horizontal,
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.end,
                                              children: [
                                                Container(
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
                                                          label: Text('Position',
                                                              style: TextStyle(
                                                                  color:
                                                                  Colors.white))),
                                                      DataColumn(
                                                          label: Text('Date',
                                                              style: TextStyle(
                                                                  color:
                                                                  Colors.white))),
                                                      DataColumn(
                                                          label: Text('Time',
                                                              style: TextStyle(
                                                                  color:
                                                                  Colors.white))),
                                                      DataColumn(
                                                          label: Text('LP/WA',
                                                              style: TextStyle(
                                                                  color:
                                                                  Colors.white))),
                                                      DataColumn(
                                                          label: Text('Quantity',
                                                              style: TextStyle(
                                                                  color:
                                                                  Colors.white))),
                                                      DataColumn(
                                                          label: Text('Rate',
                                                              style: TextStyle(
                                                                  color:
                                                                  Colors.white))),
                                                      DataColumn(
                                                          label: Text('Estimate',
                                                              style: TextStyle(
                                                                  color:
                                                                  Colors.white))),
                                                    ],
                                                    rows:
                                                    submittedEventsController.specificPosition.asMap().entries.map((entry) {
                                                      //final int index = entry.key;
                                                      final model = entry.value;
                                                      double grandTotals = (model.defaultRate ?? 0).toDouble() * 10; //
                                                      return DataRow(
                                                        cells: [
                                                          DataCell(Text(
                                                              model.positionName ??
                                                                  '-',
                                                              style: const TextStyle(
                                                                  color: Colors
                                                                      .white))),
                                                          DataCell(Text(
                                                              model.startDate ??
                                                                  "",
                                                              style: const TextStyle(
                                                                  color: Colors
                                                                      .white))),
                                                          DataCell(
                                                            Row(
                                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                              children: [
                                                                Text(
                                                                  model.timeIn != null
                                                                      ? CustomWidgets.formattedStringDateTimeWithFormatIOS(
                                                                      model.timeIn ?? "",
                                                                      "hh:mm a"
                                                                  )
                                                                      : "-",
                                                                  style: const TextStyle(color: whiteColor),
                                                                ),
                                                                SizedBox(width: 1.w),
                                                                const  Text(
                                                                  "-",
                                                                  style: TextStyle(color: Colors.white),
                                                                ),
                                                                SizedBox(width: 1.w),
                                                                Text(
                                                                  model.timeOut != null
                                                                      ? CustomWidgets.formattedStringDateTimeWithFormatIOS(
                                                                      model.timeOut ?? "",
                                                                      "hh:mm a"
                                                                  )
                                                                      : "-",
                                                                  style: const TextStyle(color: Colors.white),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                          DataCell(Text(
                                                              model.selectOption == 'lunch provided' ? "LP" : "WA" ,
                                                              style: const TextStyle(
                                                                  color: Colors
                                                                      .white))),
                                                          DataCell(Text(
                                                              "${model.quantity ?? 0}",
                                                              textAlign: TextAlign.center,
                                                              style: const TextStyle(
                                                                  color: Colors
                                                                      .white)),),
                                                          DataCell(Text(
                                                              "\$${model.defaultRate ?? model.contractorRate}",
                                                              textAlign: TextAlign.center,
                                                              style: const TextStyle(
                                                                  color: Colors
                                                                      .white)),),
                                                          DataCell(Text(
                                                              "\$${grandTotals}",
                                                              textAlign: TextAlign.center,
                                                              style: const TextStyle(
                                                                  color: Colors
                                                                      .white)),),
                                                        ],
                                                      );
                                                    })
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
                                                ),
                                                SizedBox(
                                                  height: 1.h,
                                                ),
                                                Row(
                                                  children: [
                                                     Text(
                                                        "Total:",
                                                        textAlign: TextAlign.center,
                                                        style: TextStyle(
                                                            color: pinkColor,fontSize: 16.sp)),
                                                    SizedBox(
                                                      width: 1.w,
                                                    ),
                                                    Text(
                                                        "\$${totalGrandTotal.toStringAsFixed(2) }",
                                                        textAlign: TextAlign.center,
                                                        style:  TextStyle(
                                                            color: pinkColor,
                                                          fontSize: 16.sp
                                                        ))
                                                  ],
                                                )
                                              ],
                                            ),
                                          );
                                        }),
                                        SizedBox(
                                          height: 1.h,
                                        ),*/
                                      ],
                                    ),
                                  ),
                                  SingleChildScrollView(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        (model.eventData?.isEventEditedAfterEstimate ==
                                                    true &&
                                                model.eventData
                                                        ?.isNewEstimateRequest ==
                                                    false)
                                            ? Container(
                                                width: double.infinity,
                                                padding:
                                                    const EdgeInsets.all(4),
                                                margin: const EdgeInsets.only(
                                                    bottom: 4),
                                                decoration: BoxDecoration(
                                                  color: pinkColor,
                                                  border: Border.all(
                                                      color: pinkColor),
                                                  borderRadius:
                                                      BorderRadius.circular(5),
                                                ),
                                                child: RichText(
                                                  text: TextSpan(
                                                    children: [
                                                      TextSpan(
                                                        text:
                                                            'This event has been edited after generation of this estimate. You can request a fresh estimate from  ',
                                                        style: TextStyle(
                                                          color: whiteColor,
                                                          fontSize: 11.sp,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                        ),
                                                      ),
                                                      WidgetSpan(
                                                        alignment:
                                                            PlaceholderAlignment
                                                                .baseline,
                                                        baseline: TextBaseline
                                                            .alphabetic,
                                                        child: InkWell(
                                                          onTap: () async {
                                                            var map = {
                                                              "isNewEstimateRequest":
                                                                  true,
                                                            };
                                                            await DioClient()
                                                                .patch(
                                                                    "${ApiUrls.newEstimateRequest}/${submittedEventsController.eventId.value}",
                                                                    map)
                                                                .then((value) {
                                                              submittedEventsController
                                                                  .sessionsList
                                                                  .refresh();
                                                              submittedEventsController
                                                                  .hitGetActionRequiredDetailApi(
                                                                      sId);
                                                            });
                                                          },
                                                          child: CustomText(
                                                            text: "here",
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 11.sp,
                                                            underline: true,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              )
                                            : SizedBox.shrink(),
                                        model.eventData?.isNewEstimateRequest ==
                                                true
                                            ? Container(
                                                width: double.infinity,
                                                padding:
                                                    const EdgeInsets.all(4),
                                                margin: const EdgeInsets.only(
                                                    bottom: 4),
                                                decoration: BoxDecoration(
                                                  color: pinkColor,
                                                  border: Border.all(
                                                      color: pinkColor),
                                                  borderRadius:
                                                      BorderRadius.circular(5),
                                                ),
                                                child: CustomText(
                                                  text:
                                                      "Request for new estimate has been sent.",
                                                  textColor: whiteColor,
                                                  textSize: 7.sp,
                                                ),
                                              )
                                            : SizedBox.shrink(),
                                        SizedBox(
                                          height: 1.h,
                                        ),
                                        CustomText(
                                          text: "Event Information",
                                          textColor: whiteColor,
                                          textSize: 15,
                                        ),
                                        SizedBox(
                                          height: 0.5.h,
                                        ),
                                        Container(
                                          width: double.infinity,
                                          decoration: BoxDecoration(
                                              border:
                                                  Border.all(color: pinkColor),
                                              borderRadius:
                                                  BorderRadius.circular(5)),
                                          padding: const EdgeInsets.all(15),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              CustomText(
                                                text: "Event Name:",
                                                textColor: pinkColor,
                                                textSize: 11,
                                              ),
                                              CustomText(
                                                text: model
                                                        .eventData?.eventName ??
                                                    "",
                                                textColor: whiteColor,
                                                textSize: 12,
                                              ),
                                              SizedBox(
                                                height: 0.5.h,
                                              ),
                                              CustomText(
                                                text: "Venue Address: ",
                                                textColor: pinkColor,
                                                textSize: 11,
                                              ),
                                              CustomText(
                                                text: model.eventData
                                                        ?.eventVenue ??
                                                    "",
                                                textColor: whiteColor,
                                                textSize: 12,
                                              ),
                                              SizedBox(
                                                height: 0.5.h,
                                              ),
                                              Divider(
                                                color: pinkColor,
                                                height: 2.h,
                                              ),
                                              Row(
                                                children: [
                                                  Expanded(
                                                      child: Row(
                                                    children: [
                                                      CustomText(
                                                        text: "Start: ",
                                                        textColor: pinkColor,
                                                        textSize: 11,
                                                      ),
                                                      CustomText(
                                                        text: CustomWidgets
                                                            .formattedStringDateTimeWithFormatIOS(
                                                                model.eventData
                                                                        ?.eventStart ??
                                                                    "",
                                                                "MM/dd/yyyy"),
                                                        textColor: whiteColor,
                                                        textSize: 12,
                                                      ),
                                                    ],
                                                  )),
                                                  Expanded(
                                                      child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.end,
                                                    children: [
                                                      CustomText(
                                                        text: "Ends: ",
                                                        textColor: pinkColor,
                                                        textSize: 11,
                                                      ),
                                                      CustomText(
                                                        text: CustomWidgets
                                                            .formattedStringDateTimeWithFormatIOS(
                                                                model.eventData
                                                                        ?.eventEnd ??
                                                                    "",
                                                                "MM/dd/yyyy"),
                                                        textColor: whiteColor,
                                                        textSize: 12,
                                                      ),
                                                    ],
                                                  ))
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(
                                          height: 1.h,
                                        ),
                                        CustomText(
                                          text: "Contact Information",
                                          textColor: whiteColor,
                                          textSize: 15,
                                        ),
                                        SizedBox(
                                          height: 0.5.h,
                                        ),
                                        Container(
                                            width: double.infinity,
                                            decoration: BoxDecoration(
                                                border: Border.all(
                                                    color: pinkColor),
                                                borderRadius:
                                                    BorderRadius.circular(5)),
                                            padding: const EdgeInsets.all(15),
                                            child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                          child: Row(
                                                        children: [
                                                          CustomText(
                                                            text: "First Name:",
                                                            textColor:
                                                                pinkColor,
                                                            textSize: 11,
                                                          ),
                                                          CustomText(
                                                            text: model
                                                                    .contactInformationData
                                                                    ?.firstName ??
                                                                "N/A",
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 12,
                                                          ),
                                                        ],
                                                      )),
                                                      Expanded(
                                                          child: Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .start,
                                                        children: [
                                                          CustomText(
                                                            text: "Last Name: ",
                                                            textColor:
                                                                pinkColor,
                                                            textSize: 11,
                                                          ),
                                                          Expanded(
                                                            child: CustomText(
                                                              text: model
                                                                      .contactInformationData
                                                                      ?.lastName ??
                                                                  "N/A",
                                                              textColor:
                                                                  whiteColor,
                                                              textSize: 12,
                                                            ),
                                                          ),
                                                        ],
                                                      ))
                                                    ],
                                                  ),
                                                  SizedBox(
                                                    height: 1.h,
                                                  ),
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                          child: Row(
                                                        children: [
                                                          CustomText(
                                                            text: "Phone: ",
                                                            textColor:
                                                                pinkColor,
                                                            textSize: 11,
                                                          ),
                                                          CustomText(
                                                            text: model
                                                                    .contactInformationData
                                                                    ?.mobile ??
                                                                "N/A",
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 12,
                                                          ),
                                                        ],
                                                      )),
                                                      Expanded(
                                                          child: Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .start,
                                                        children: [
                                                          CustomText(
                                                            text: "Emails: ",
                                                            textColor:
                                                                pinkColor,
                                                            textSize: 11,
                                                          ),
                                                          Expanded(
                                                            child: CustomText(
                                                              text:
                                                                  // model
                                                                  //         .coordinatorData
                                                                  //         ?.email ??
                                                                  "N/A",
                                                              textColor:
                                                                  whiteColor,
                                                              textSize: 12,
                                                            ),
                                                          ),
                                                        ],
                                                      ))
                                                    ],
                                                  ),
                                                  SizedBox(
                                                    height: 1.h,
                                                  ),
                                                ])),
                                        SizedBox(
                                          height: 1.h,
                                        ),
                                        CustomText(
                                          text: "Sessions",
                                          textColor: whiteColor,
                                          textSize: 15,
                                        ),
                                        SizedBox(
                                          height: 1.h,
                                        ),
                                        ListView.builder(
                                          shrinkWrap: true,
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          itemCount: submittedEventsController
                                              .sessionsList.length,
                                          itemBuilder: (context, index) {
                                            SessionInfoModel sessionModel =
                                                submittedEventsController
                                                    .sessionsList[index];
                                            // double totalEstimate =
                                            //     sessionsEstimate.fold(
                                            //         0.0,
                                            //         (sum, session) =>
                                            //             sum +
                                            //             (session.estimateSession ??
                                            //                 0.0));
                                            // num vatPercentage = model
                                            //         .eventData?.tax?.taxValue ??
                                            //     0.0;
                                            // double vatAmount = (totalEstimate *
                                            //         vatPercentage) /
                                            //     100;
                                            // double grandTotal =
                                            //     totalEstimate + vatAmount;

                                            return InkWell(
                                              onTap: () {
                                                submittedEventsController
                                                        .sessionId.value =
                                                    sessionModel.sId ?? "";
                                                Get.toNamed(
                                                  Routes
                                                      .clientSessionInfoScreen,
                                                  arguments: {
                                                    'startDate': sessionModel
                                                        .sessionStart,
                                                    'endDate':
                                                        sessionModel.sessionEnd,
                                                    'number': 0,
                                                  },
                                                );
                                                /* Get.toNamed(
                                              Routes.clientSessionInfoScreen,
                                              arguments: grandTotal,
                                            );*/
                                              },
                                              child: Container(
                                                width: double.infinity,
                                                padding:
                                                    const EdgeInsets.all(15),
                                                margin: const EdgeInsets.only(
                                                    bottom: 15),
                                                decoration: BoxDecoration(
                                                  color: Colors
                                                      .transparent, // Adjust based on your logic
                                                  border: Border.all(
                                                      color: pinkColor),
                                                  borderRadius:
                                                      BorderRadius.circular(5),
                                                ),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        SizedBox(
                                                          width: 40.w,
                                                          child: CustomText(
                                                            text: sessionModel
                                                                    .sessionName ??
                                                                "",
                                                            textColor:
                                                                whiteColor,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            textSize: 13,
                                                          ),
                                                        ),
                                                        Image(
                                                          image: const AssetImage(
                                                              "assets/images/ic_star.png"),
                                                          height: 2.h,
                                                        ),
                                                        SizedBox(
                                                          width: 2.w,
                                                        ),
                                                        CustomText(
                                                          text:
                                                              "${sessionModel.positionsCount} Positions",
                                                          textColor: pinkColor,
                                                          fontWeight:
                                                              FontWeight.w300,
                                                          textSize: 12,
                                                        ),
                                                      ],
                                                    ),
                                                    SizedBox(height: 1.h),
                                                    CustomText(
                                                      text:
                                                          "Start from ${CustomWidgets.formattedStringDateTimeWithFormatIOS(sessionModel.sessionStart ?? "", "MM/dd/yyyy")} - Ends at ${CustomWidgets.formattedStringDateTimeWithFormatIOS(sessionModel.sessionEnd ?? "", "MM/dd/yyyy")}",
                                                      textColor: whiteColor,
                                                      fontWeight:
                                                          FontWeight.w300,
                                                      textSize: 10,
                                                    ),
                                                    SizedBox(height: 1.5.h),
                                                    /*  Text(
                                                  "\$${grandTotal.toStringAsFixed(2)}",
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    color: pinkColor,
                                                    fontSize: 16.sp,
                                                  ),
                                                ),*/
                                                  ],
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                        /* ListView.builder(
                                            shrinkWrap: true,
                                            physics:
                                                const NeverScrollableScrollPhysics(),
                                            itemCount: (model.sessionData ?? [])
                                                .length,
                                            itemBuilder: (context, index) {
                                              SessionData sessionModel =
                                                  (model.sessionData ??
                                                      [])[index];
                                              return InkWell(
                                                onTap: () {
                                                  submittedEventsController
                                                          .sessionId.value =
                                                      sessionModel.sId ?? "";
                                                  Get.toNamed(
                                                      Routes
                                                          .clientSessionInfoScreen,
                                                      arguments: grandTotal);
                                                },
                                                child: Container(
                                                  width: double.infinity,
                                                  padding:
                                                      const EdgeInsets.all(15),
                                                  margin: const EdgeInsets.only(
                                                      bottom: 15),
                                                  decoration: BoxDecoration(
                                                      border: Border.all(
                                                          color: pinkColor),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              5)),
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Row(
                                                        children: [
                                                          CustomText(
                                                            text: sessionModel
                                                                    .sessionName ??
                                                                "",
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 13,
                                                          ),
                                                          SizedBox(
                                                            width: 2.w,
                                                          ),
                                                          Image(
                                                            image: const AssetImage(
                                                                "assets/images/ic_star.png"),
                                                            height: 2.h,
                                                          ),
                                                          SizedBox(
                                                            width: 2.w,
                                                          ),
                                                          CustomText(
                                                            text:
                                                                "${sessionModel.positionsCount} Positions",
                                                            textColor:
                                                                pinkColor,
                                                            fontWeight:
                                                                FontWeight.w300,
                                                            textSize: 12,
                                                          ),
                                                        ],
                                                      ),
                                                      SizedBox(
                                                        height: 1.h,
                                                      ),
                                                      CustomText(
                                                        text:
                                                            "Start from ${sessionModel.sessionStart} - Ends at ${sessionModel.sessionEnd}",
                                                        textColor: whiteColor,
                                                        fontWeight:
                                                            FontWeight.w300,
                                                        textSize: 10,
                                                      ),
                                                      SizedBox(
                                                        height: 0.5.h,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              );
                                            }),*/
                                        Container(
                                            width: double.infinity,
                                            padding: const EdgeInsets.all(10),
                                            margin: const EdgeInsets.only(
                                                bottom: 15),
                                            decoration: BoxDecoration(
                                                color: whiteColor.withAlpha(30),
                                                borderRadius:
                                                    BorderRadius.circular(5)),
                                            child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        flex: 2,
                                                        child: CustomText(
                                                          text:
                                                              "Half day hours:",
                                                          textColor: whiteColor,
                                                          textAlign:
                                                              TextAlign.end,
                                                          textSize: 10,
                                                        ),
                                                      ),
                                                      SizedBox(
                                                        width: 1.w,
                                                      ),
                                                      Expanded(
                                                        child: CustomText(
                                                          text:
                                                              "${model.eventData?.terms?.halfDayHours ?? "N/A"} Hours",
                                                          textColor: whiteColor,
                                                          textAlign:
                                                              TextAlign.end,
                                                          textSize: 10,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        flex: 2,
                                                        child: CustomText(
                                                          text:
                                                              "Full day hours:",
                                                          textColor: whiteColor,
                                                          textAlign:
                                                              TextAlign.end,
                                                          textSize: 10,
                                                        ),
                                                      ),
                                                      SizedBox(
                                                        width: 1.w,
                                                      ),
                                                      Expanded(
                                                        child: CustomText(
                                                          text:
                                                              "${model.eventData?.terms?.fullDayHours ?? "N/A"} Hours",
                                                          textColor: whiteColor,
                                                          textAlign:
                                                              TextAlign.end,
                                                          textSize: 10,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        flex: 2,
                                                        child: CustomText(
                                                          text:
                                                              "Overtime hours (after full day):",
                                                          textColor: whiteColor,
                                                          textAlign:
                                                              TextAlign.end,
                                                          textSize: 10,
                                                        ),
                                                      ),
                                                      SizedBox(
                                                        width: 1.w,
                                                      ),
                                                      Expanded(
                                                        child: CustomText(
                                                          text:
                                                              "${model.eventData?.terms?.overTimeHours ?? "N/A"} Hours",
                                                          textColor: whiteColor,
                                                          textAlign:
                                                              TextAlign.end,
                                                          textSize: 10,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        flex: 2,
                                                        child: CustomText(
                                                          text:
                                                              "Note: Rest of the hours will be \ndouble time hours",
                                                          textColor: whiteColor,
                                                          textAlign:
                                                              TextAlign.end,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          textSize: 10,
                                                        ),
                                                      ),
                                                      SizedBox(
                                                        width: 1.w,
                                                      ),
                                                      Expanded(
                                                        child: CustomText(
                                                          text: "",
                                                          textColor: whiteColor,
                                                          textAlign:
                                                              TextAlign.end,
                                                          textSize: 10,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ])),
                                        Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.all(10),
                                          margin:
                                              const EdgeInsets.only(bottom: 15),
                                          decoration: BoxDecoration(
                                              color: whiteColor.withAlpha(30),
                                              borderRadius:
                                                  BorderRadius.circular(5)),
                                          child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                ListView.builder(
                                                  shrinkWrap: true,
                                                  physics:
                                                      const NeverScrollableScrollPhysics(),
                                                  itemCount:
                                                      submittedEventsController
                                                          .sessionsList.length,
                                                  itemBuilder:
                                                      (context, index) {
                                                    SessionInfoModel
                                                        sessionModel =
                                                        submittedEventsController
                                                                .sessionsList[
                                                            index];

                                                    double
                                                        sessionTotalEstimate =
                                                        sessionModel.position?.map(
                                                                (a) {
                                                              return a.positionData?.map(
                                                                  (e) {
                                                                double timeDiff = (e.timeIn !=
                                                                            null &&
                                                                        e.timeOut !=
                                                                            null)
                                                                    ? calculateTimeDiff(
                                                                        e.timeIn ??
                                                                            "",
                                                                        e.timeOut ??
                                                                            "")
                                                                    : 0;
                                                                double estimate = calcEstimate(
                                                                    model.eventData
                                                                            ?.terms ??
                                                                        Terms(),
                                                                    e.defaultRate,
                                                                    timeDiff);
                                                                return estimate;
                                                              }).fold(
                                                                  0.0,
                                                                  (previousValue,
                                                                          element) =>
                                                                      (previousValue) +
                                                                      element);
                                                            }).fold(
                                                                0.0,
                                                                (previousValue,
                                                                        element) =>
                                                                    (previousValue ??
                                                                        0) +
                                                                    (element ??
                                                                        0)) ??
                                                            0;
                                                    // setState(() {
                                                    totalEstimate +=
                                                        sessionTotalEstimate;
                                                    // });
                                                    return InkWell(
                                                      onTap: () {
                                                        submittedEventsController
                                                                .sessionId
                                                                .value =
                                                            sessionModel.sId ??
                                                                "";
                                                        Get.toNamed(
                                                          Routes
                                                              .clientSessionInfoScreen,
                                                          arguments: {
                                                            'startDate': model
                                                                .eventData
                                                                ?.eventStart,
                                                            'endDate': model
                                                                .eventData
                                                                ?.eventEnd,
                                                            'number': 0,
                                                          },
                                                        );
                                                        /* Get.toNamed(
                                                            Routes
                                                                .clientSessionInfoScreen,
                                                            arguments:
                                                                grandTotal);*/
                                                      },
                                                      child: Row(
                                                        children: [
                                                          Expanded(
                                                            flex: 2,
                                                            child: CustomText(
                                                              text: sessionModel
                                                                      .sessionName ??
                                                                  "N/A",
                                                              textColor:
                                                                  whiteColor,
                                                              textAlign:
                                                                  TextAlign.end,
                                                              textSize: 10,
                                                            ),
                                                          ),
                                                          SizedBox(
                                                            width: 1.w,
                                                          ),
                                                          Expanded(
                                                            child: CustomText(
                                                              text:
                                                                  "+ \$${sessionTotalEstimate.toStringAsFixed(2)}",
                                                              textColor:
                                                                  whiteColor,
                                                              textAlign:
                                                                  TextAlign.end,
                                                              textSize: 10,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    );
                                                  },
                                                ),
                                                SizedBox(
                                                  height: 1.h,
                                                ),
                                                Align(
                                                  alignment:
                                                      Alignment.centerRight,
                                                  child: SizedBox(
                                                      width: 30.w,
                                                      child: const Divider()),
                                                ),
                                                SizedBox(
                                                  height: 1.h,
                                                ),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      flex: 2,
                                                      child: CustomText(
                                                        text: "Total:",
                                                        textColor: whiteColor,
                                                        textAlign:
                                                            TextAlign.end,
                                                        textSize: 10,
                                                      ),
                                                    ),
                                                    SizedBox(
                                                      width: 1.w,
                                                    ),
                                                    Expanded(
                                                      child: CustomText(
                                                        text:
                                                            "+ \$${totalEstimate.toStringAsFixed(2)}",
                                                        textColor: whiteColor,
                                                        textAlign:
                                                            TextAlign.end,
                                                        textSize: 10,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      flex: 2,
                                                      child: CustomText(
                                                        text:
                                                            "$taxName ($vatPercentage%):",
                                                        textColor: whiteColor,
                                                        textAlign:
                                                            TextAlign.end,
                                                        textSize: 10,
                                                      ),
                                                    ),
                                                    SizedBox(
                                                      width: 1.w,
                                                    ),
                                                    Expanded(
                                                      child: CustomText(
                                                        text:
                                                            "+\$ ${vatAmount.toStringAsFixed(2)}",
                                                        textColor: whiteColor,
                                                        textAlign:
                                                            TextAlign.end,
                                                        textSize: 10,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                SizedBox(
                                                  height: 1.h,
                                                ),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      flex: 2,
                                                      child: CustomText(
                                                        text: "Grand Total:",
                                                        textColor: whiteColor,
                                                        textAlign:
                                                            TextAlign.end,
                                                        textSize: 15,
                                                      ),
                                                    ),
                                                    SizedBox(
                                                      width: 1.w,
                                                    ),
                                                    Expanded(
                                                      child: CustomText(
                                                        text:
                                                            "\$${grandTotal.toStringAsFixed(2)}",
                                                        textColor: pinkColor,
                                                        textAlign:
                                                            TextAlign.end,
                                                        textSize: 15,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ]),
                                        ),
                                        InkWell(
                                          onTap: (model.eventData
                                                          ?.clientApproved ==
                                                      false &&
                                                  model.eventData?.approved ==
                                                      false)
                                              ? () {
                                                  submittedEventsController
                                                      .hitApprovedApi();
                                                }
                                              : null,
                                          child: SizedBox(
                                            height: 5.5.h,
                                            child: Container(
                                              decoration: (model.eventData
                                                              ?.clientApproved ==
                                                          false &&
                                                      model.eventData
                                                              ?.approved ==
                                                          false)
                                                  ? const BoxDecoration(
                                                      image: DecorationImage(
                                                        image: AssetImage(
                                                            "assets/images/ic_gredient_btn.png"),
                                                        fit: BoxFit.fill,
                                                      ),
                                                    )
                                                  : BoxDecoration(
                                                      border: Border.all(
                                                        color: Colors.blue,
                                                        width:
                                                            2.0, // Border width
                                                      ),
                                                    ),
                                              child: Center(
                                                child: CustomText(
                                                  text: (model.eventData
                                                                  ?.clientApproved ==
                                                              false &&
                                                          model.eventData
                                                                  ?.approved ==
                                                              false)
                                                      ? "Approve"
                                                      : "Approved",
                                                  textColor: whiteColor,
                                                  textSize: 12,
                                                  fontWeight: FontWeight.w400,
                                                  textAlign: TextAlign.center,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          height: 2.h,
                                        ),
                                        InkWell(
                                          onTap: () {
                                            Get.toNamed(
                                              Routes.viewCommentsScreen,
                                              arguments: {
                                                'eventName':
                                                    model.eventData?.eventName,
                                                'startDate':
                                                    model.eventData?.eventStart,
                                                'endDate':
                                                    model.eventData?.eventEnd,
                                                'isViewComments': true,
                                              },
                                            );
                                          },
                                          child: SizedBox(
                                            height: 5.5.h,
                                            child: Container(
                                              decoration: BoxDecoration(
                                                border: Border.all(
                                                  color: whiteColor,
                                                  width: 2.0, // Border width
                                                ),
                                              ),
                                              child: Center(
                                                child: CustomText(
                                                  text: "Add Comments",
                                                  textColor: whiteColor,
                                                  textSize: 12,
                                                  fontWeight: FontWeight.w400,
                                                  textAlign: TextAlign.center,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  ConstrainedBox(
                                      constraints: BoxConstraints(
                                        minHeight:
                                            MediaQuery.of(context).size.height,
                                      ),
                                      child: IntrinsicHeight(
                                          child: Column(children: [
                                        Container(
                                          height: 5.5.h,
                                          decoration: BoxDecoration(
                                              border: Border.all(
                                                  color: pinkColor, width: 2),
                                              borderRadius:
                                                  BorderRadius.circular(5)),
                                          child: TabBar(
                                              indicatorSize:
                                                  TabBarIndicatorSize.tab,
                                              labelStyle: TextStyle(
                                                  fontSize:
                                                      isTab() ? 8.sp : 10.sp,
                                                  fontWeight: FontWeight.w500,
                                                  fontFamily: "Kanit"),
                                              dividerColor: Colors.transparent,
                                              indicator: const BoxDecoration(
                                                color: pinkColor,
                                              ),
                                              labelColor: whiteColor,
                                              unselectedLabelColor: whiteColor,
                                              controller: tabController1,
                                              onTap: (index) {
                                                if (index == 0) {
                                                  submittedEventsController
                                                      .hitGetScheduleApi();
                                                } else {
                                                  submittedEventsController
                                                      .hitGetContentApi();
                                                }
                                              },
                                              tabs: const [
                                                Tab(
                                                  text: 'Schedule/Run of Show',
                                                ),
                                                Tab(
                                                  text: 'Content',
                                                ),
                                              ]),
                                        ),
                                        SizedBox(
                                          height: 2.h,
                                        ),
                                        Expanded(
                                            child: TabBarView(
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          controller: tabController1,
                                          children: [
                                            Column(
                                              children: [
                                                Expanded(child: commonList()),
                                                Align(
                                                  alignment:
                                                      Alignment.bottomCenter,
                                                  child: CustomButton(
                                                    onTap: () async {
                                                      FilePickerResult? result =
                                                          await FilePicker
                                                              .platform
                                                              .pickFiles(
                                                        type: FileType.custom,
                                                        allowMultiple: false,
                                                        allowedExtensions: [
                                                          "xlsx",
                                                          "pdf",
                                                          "xls",
                                                          "doc",
                                                          "docx",
                                                          "txt",
                                                          "word",
                                                          "mp4",
                                                          "avi",
                                                          "mov",
                                                          "mp3",
                                                          "wav",
                                                          "aac",
                                                          "flac"
                                                        ],
                                                      );

                                                      if (result != null) {
                                                        File file = File(result
                                                                .files
                                                                .single
                                                                .path ??
                                                            "");

                                                        String fileType = file
                                                            .path
                                                            .split('.')
                                                            .last;

                                                        print(fileType);

                                                        if (fileType != "xlsx" &&
                                                            fileType != "pdf" &&
                                                            fileType != "xls" &&
                                                            fileType != "doc" &&
                                                            fileType !=
                                                                "docx" &&
                                                            fileType != "txt" &&
                                                            fileType !=
                                                                "word" &&
                                                            fileType != "mp4" &&
                                                            fileType != "avi" &&
                                                            fileType != "mov" &&
                                                            fileType != "mp3" &&
                                                            fileType != "wav" &&
                                                            fileType != "aac" &&
                                                            fileType !=
                                                                "flac") {
                                                          CustomWidgets
                                                              .errorSnackBar(
                                                                  content:
                                                                      "Please upload only excel, word, text, pdf, video, and audio files");
                                                          return;
                                                        }

                                                        Dio.FormData formData =
                                                            Dio.FormData
                                                                .fromMap({
                                                          "files":
                                                              Dio.MultipartFile
                                                                  .fromFileSync(
                                                            file.path,
                                                            filename: file.path
                                                                .split('/')
                                                                .last,
                                                          ),
                                                        });
                                                        CustomWidgets
                                                            .showLoader();
                                                        await DioClient()
                                                            .patchMultipartApi(
                                                                "${ApiUrls.uploadScheduleFiles}/${submittedEventsController.eventId.value}",
                                                                formData)
                                                            .then((value) {
                                                          Get.back();
                                                          if (value != null) {
                                                            var response =
                                                                SingleResponse<
                                                                    ContentModel>.fromJson(
                                                              value.data,
                                                              (json) =>
                                                                  ContentModel
                                                                      .fromJson(
                                                                          json),
                                                            );
                                                            if (response
                                                                    .success ??
                                                                false) {
                                                              submittedEventsController
                                                                  .hitGetScheduleApi();
                                                            } else {
                                                              CustomWidgets.errorSnackBar(
                                                                  content: response
                                                                      .message
                                                                      .toString());
                                                            }
                                                          }
                                                        });
                                                      }
                                                    },
                                                    color: greenColor,
                                                    title: 'Upload Document',
                                                  ),
                                                )
                                              ],
                                            ),
                                            Column(
                                              children: [
                                                Expanded(child: commonList1()),
                                                Align(
                                                  alignment:
                                                      Alignment.bottomCenter,
                                                  child: CustomButton(
                                                    onTap: () async {
                                                      FilePickerResult? result =
                                                          await FilePicker
                                                              .platform
                                                              .pickFiles(
                                                        type: FileType.custom,
                                                        allowMultiple: false,
                                                        allowedExtensions: [
                                                          "xlsx",
                                                          "pdf",
                                                          "xls",
                                                          "doc",
                                                          "docx",
                                                          "txt",
                                                          "word",
                                                          "mp4",
                                                          "avi",
                                                          "mov",
                                                          "mp3",
                                                          "wav",
                                                          "aac",
                                                          "flac"
                                                        ],
                                                      );

                                                      if (result != null) {
                                                        File file = File(result
                                                                .files
                                                                .single
                                                                .path ??
                                                            "");

                                                        String fileType = file
                                                            .path
                                                            .split('.')
                                                            .last;

                                                        print(fileType);

                                                        if (fileType != "xlsx" &&
                                                            fileType != "pdf" &&
                                                            fileType != "xls" &&
                                                            fileType != "doc" &&
                                                            fileType !=
                                                                "docx" &&
                                                            fileType != "txt" &&
                                                            fileType !=
                                                                "word" &&
                                                            fileType != "mp4" &&
                                                            fileType != "avi" &&
                                                            fileType != "mov" &&
                                                            fileType != "mp3" &&
                                                            fileType != "wav" &&
                                                            fileType != "aac" &&
                                                            fileType !=
                                                                "flac") {
                                                          CustomWidgets
                                                              .errorSnackBar(
                                                                  content:
                                                                      "Please upload only excel, word, text, pdf, video, and audio files");
                                                          return;
                                                        }

                                                        Dio.FormData formData =
                                                            Dio.FormData
                                                                .fromMap({
                                                          "files":
                                                              Dio.MultipartFile
                                                                  .fromFileSync(
                                                            file.path,
                                                            filename: file.path
                                                                .split('/')
                                                                .last,
                                                          ),
                                                        });
                                                        CustomWidgets
                                                            .showLoader();
                                                        await DioClient()
                                                            .patchMultipartApi(
                                                                "${ApiUrls.uploadContentFiles}/${submittedEventsController.eventId.value}",
                                                                formData)
                                                            .then((value) {
                                                          Get.back();
                                                          if (value != null) {
                                                            var response =
                                                                SingleResponse<
                                                                    ContentModel>.fromJson(
                                                              value.data,
                                                              (json) =>
                                                                  ContentModel
                                                                      .fromJson(
                                                                          json),
                                                            );
                                                            if (response
                                                                    .success ??
                                                                false) {
                                                              submittedEventsController
                                                                  .hitGetContentApi();
                                                            } else {
                                                              CustomWidgets.errorSnackBar(
                                                                  content: response
                                                                      .message
                                                                      .toString());
                                                            }
                                                          }
                                                        });
                                                      }
                                                    },
                                                    color: greenColor,
                                                    title: 'Upload Document',
                                                  ),
                                                )
                                              ],
                                            )
                                          ],
                                        )),
                                      ]))),
                                  Obx(() {
                                    return (submittedEventsController
                                            .eventLogsList.isEmpty)
                                        ? Center(
                                            child: CustomText(
                                              text: "No Logs Found",
                                              textColor: whiteColor,
                                            ),
                                          )
                                        : ListView.builder(
                                            shrinkWrap: true,
                                            itemCount: submittedEventsController
                                                .eventLogsList.length,
                                            itemBuilder: (context, index) {
                                              EventLogsModel model =
                                                  submittedEventsController
                                                      .eventLogsList[index];
                                              return Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 10,
                                                      vertical: 5),
                                                  margin: const EdgeInsets.only(
                                                      bottom: 10),
                                                  decoration: BoxDecoration(
                                                      color:
                                                          index
                                                                  .isEven
                                                              ? whiteColor
                                                                  .withAlpha(30)
                                                              : Colors
                                                                  .transparent,
                                                      border: Border.all(
                                                          color: whiteColor
                                                              .withAlpha(30),
                                                          width: 1.5),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              5)),
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      CustomText(
                                                        text: model.eventName ??
                                                            "",
                                                        textColor: whiteColor,
                                                        fontWeight:
                                                            FontWeight.w300,
                                                        textSize: 12,
                                                      ),
                                                      CustomText(
                                                        text:
                                                            model.description ??
                                                                "",
                                                        textColor: whiteColor,
                                                        fontWeight:
                                                            FontWeight.w300,
                                                        textSize: 10,
                                                      ),
                                                      SizedBox(
                                                        height: 1.h,
                                                      ),
                                                      Row(
                                                        children: [
                                                          CustomText(
                                                            text: model
                                                                    .actionByUserName ??
                                                                '',
                                                            textColor:
                                                                greenColor,
                                                            fontWeight:
                                                                FontWeight.w300,
                                                            textSize: 8,
                                                          ),
                                                          Expanded(
                                                            child: Row(
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .end,
                                                              children: [
                                                                CustomText(
                                                                  text:
                                                                      'Activity Time:  ',
                                                                  textColor:
                                                                      whiteColor
                                                                          .withAlpha(
                                                                              90),
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w300,
                                                                  textSize: 9,
                                                                ),
                                                                CustomText(
                                                                  text: model.activityTime !=
                                                                          null
                                                                      ? CustomWidgets.formattedStringDateTimeWithFormatIOSNotification(
                                                                          model.activityTime ??
                                                                              "",
                                                                          "hh:mm a MM/dd/yyyy")
                                                                      : '10:12 am jan 20, 2024',
                                                                  textAlign:
                                                                      TextAlign
                                                                          .end,
                                                                  textColor:
                                                                      whiteColor,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w300,
                                                                  textSize: 9,
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        ],
                                                      )
                                                    ],
                                                  ));
                                            });
                                  }),
                                ]))
                          ],
                        ),
                      );
              })
            ],
          ),
        ),
      ),
    );
  }

  double calcEstimate(Terms terms, dynamic appliedRate, double timeDiff) {
    double halfDay = terms.halfDayHours?.toDouble() ?? 0;
    double fullDay = terms.fullDayHours?.toDouble() ?? 0;
    double overTime = terms.overTimeHours?.toDouble() ?? 0;

    double estimate = 0;

    timeDiff = timeDiff / 60;

    if (timeDiff == 0) {
      timeDiff = fullDay.toDouble();
    }

    if (halfDay == 0 || fullDay == 0 || overTime == 0) {
      return 0;
    }

    if (timeDiff <= halfDay) {
      estimate = appliedRate * halfDay;
    } else if (timeDiff <= fullDay) {
      estimate = appliedRate * fullDay;
    } else if (timeDiff <= (fullDay + overTime)) {
      estimate = (appliedRate * fullDay) +
          ((timeDiff - fullDay) * (appliedRate * 1.5));
    } else {
      estimate = (appliedRate * fullDay) +
          overTime * (appliedRate * 1.5) +
          (timeDiff - fullDay - overTime) * (appliedRate * 2);
    }
    log('Estimate: $estimate');
    return estimate;
  }

  double calculateTimeDiff(String timeIn, String timeOut) {
    DateTime inTime = DateTime.tryParse(timeIn) ?? DateTime.now();
    DateTime outTime = DateTime.tryParse(timeOut) ?? DateTime.now();
    double timeDiff = outTime.difference(inTime).inMinutes.toDouble().abs();
    log('Time Diff: ${timeDiff / 60}');
    return timeDiff;
  }

  commonList() {
    return Obx(() => submittedEventsController.scheduleList.isNotEmpty
        ? ListView.builder(
            shrinkWrap: true,
            itemCount: submittedEventsController.scheduleList.length,
            itemBuilder: (context, index) {
              ContentModel contentModel =
                  submittedEventsController.scheduleList[index];
              String fileName = contentModel.fileName ?? "";

              return InkWell(
                onTap: () {
                  submittedEventsController.showDownloadDialog(contentModel);
                },
                onLongPress: () => _showDialog(contentModel, index, 1),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: index.isEven
                        ? whiteColor.withAlpha(30)
                        : Colors.transparent,
                    border:
                        Border.all(color: whiteColor.withAlpha(30), width: 1.5),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Row(
                    children: [
                      Image(
                        image: AssetImage(
                          fileName.contains(".doc") ||
                                  fileName.contains(".docx")
                              ? "assets/images/ic_doc.png"
                              : fileName.contains(".pdf")
                                  ? "assets/images/ic_pdf.png"
                                  : fileName.contains(".txt")
                                      ? "assets/images/ic_txt.png"
                                      : fileName.contains(".mp4") ||
                                              fileName.contains(".avi") ||
                                              fileName.contains(".mov")
                                          ? "assets/images/ic_video.png"
                                          : fileName.contains(".mp3") ||
                                                  fileName.contains(".wav") ||
                                                  fileName.contains(".aac") ||
                                                  fileName.contains(".flac")
                                              ? "assets/images/ic_audio.png"
                                              : "assets/images/ic_excel.png",
                        ),
                        height: 4.h,
                      ),
                      SizedBox(
                        width: 4.w,
                      ),
                      Expanded(
                        child: CustomText(
                          text: contentModel.fileName ?? '',
                          textAlign: TextAlign.start,
                          textColor: whiteColor,
                          fontWeight: FontWeight.w500,
                          textSize: 10,
                        ),
                      ),
                      Expanded(
                        child: CustomText(
                          text: contentModel.uploadDate != null
                              ? "Added: " +
                                  CustomWidgets
                                      .formattedStringDateTimeWithFormatIOS(
                                          contentModel.uploadDate ?? "",
                                          "dd MMM, yyyy")
                              : '',
                          textAlign: TextAlign.end,
                          textColor: whiteColor,
                          fontWeight: FontWeight.w500,
                          textSize: 10,
                        ),
                      )
                    ],
                  ),
                ),
              );
            },
          )
        : Center(
            child: CustomText(
              text: "No Files uploaded",
              textColor: whiteColor,
              fontWeight: FontWeight.w500,
              textSize: 12,
              textAlign: TextAlign.center,
            ),
          ));
  }

  commonList1() {
    return submittedEventsController.contentList.isNotEmpty
        ? ListView.builder(
            shrinkWrap: true,
            itemCount: submittedEventsController.contentList.length,
            itemBuilder: (context, index) {
              ContentModel contentModel =
                  submittedEventsController.contentList[index];
              String fileName = contentModel.fileName ?? "";
              return InkWell(
                onTap: () {
                  submittedEventsController.index.value = index;
                  // Get.toNamed(Routes.contentDetailScreen);
                },
                onLongPress: () => _showDialog(contentModel, index, 2),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                      color: index.isEven
                          ? whiteColor.withAlpha(30)
                          : Colors.transparent,
                      border: Border.all(
                          color: whiteColor.withAlpha(30), width: 1.5),
                      borderRadius: BorderRadius.circular(5)),
                  child: Row(
                    children: [
                      Image(
                        image: AssetImage(
                          fileName.contains(".doc") ||
                                  fileName.contains(".docx")
                              ? "assets/images/ic_doc.png"
                              : fileName.contains(".pdf")
                                  ? "assets/images/ic_pdf.png"
                                  : fileName.contains(".txt")
                                      ? "assets/images/ic_txt.png"
                                      : fileName.contains(".mp4") ||
                                              fileName.contains(".avi") ||
                                              fileName.contains(".mov")
                                          ? "assets/images/ic_video.png"
                                          : fileName.contains(".mp3") ||
                                                  fileName.contains(".wav") ||
                                                  fileName.contains(".aac") ||
                                                  fileName.contains(".flac")
                                              ? "assets/images/ic_audio.png"
                                              : "assets/images/ic_excel.png",
                        ),
                        height: 4.h,
                      ),
                      SizedBox(
                        width: 4.w,
                      ),
                      Expanded(
                        child: CustomText(
                          text: contentModel.fileName ?? '',
                          textAlign: TextAlign.start,
                          textColor: whiteColor,
                          fontWeight: FontWeight.w500,
                          textSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            })
        : Center(
            child: CustomText(
              text: "No Files uploaded",
              textColor: whiteColor,
              fontWeight: FontWeight.w500,
              textSize: 12,
              textAlign: TextAlign.center,
            ),
          );
  }

  void _showDialog(ContentModel contentModel, index, dialog) {
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          height: 24.h,
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              CustomText(
                text: "Delete",
                textColor: whiteColor,
              ),
              SizedBox(
                height: 2.h,
              ),
              CustomText(
                text: "Are you sure you want to delete this file?",
                textColor: whiteColor,
                textAlign: TextAlign.center,
                textSize: 12,
              ),
              SizedBox(
                height: 2.5.h,
              ),
              Row(
                children: [
                  Expanded(
                      child: CustomButton(
                          onTap: () {
                            dialog == 1
                                ? submittedEventsController
                                    .hitGetScheduleDeleteApi(
                                        contentId: contentModel.sId.toString())
                                : submittedEventsController.hitContentDeleteApi(
                                    contentId: contentModel.sId.toString());
                          },
                          color: redColor,
                          title: "Delete")),
                  SizedBox(
                    width: 4.w,
                  ),
                  Expanded(
                      child: CustomStrokeBtn(
                          onTap: () => Get.back(), title: "Cancel"))
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  void _showDialogSessionDelete(SessionInfoModel model, int index) {
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          height: 24.h,
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              CustomText(
                text: "Delete",
                textColor: whiteColor,
              ),
              SizedBox(
                height: 2.h,
              ),
              CustomText(
                text: "Are you sure you want to delete this position?",
                textColor: whiteColor,
                textAlign: TextAlign.center,
                textSize: 12,
              ),
              SizedBox(
                height: 2.5.h,
              ),
              Row(
                children: [
                  Expanded(
                      child: CustomButton(
                          onTap: () async {
                            Get.back();
                            _showPasswordDialog(model, index);
                          },
                          color: redColor,
                          title: "Delete")),
                  SizedBox(
                    width: 4.w,
                  ),
                  Expanded(
                      child: CustomStrokeBtn(
                          onTap: () {
                            Get.back();
                          },
                          title: "Cancel"))
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  void _showPasswordDialog(SessionInfoModel model, int index) {
    final passwordController = TextEditingController();
    var isPasswordOn = false.obs;
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: SingleChildScrollView(
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1),
            ),
            padding: const EdgeInsets.all(15),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomText(
                  text: "Please enter the password to confirm",
                  textColor: whiteColor,
                  textAlign: TextAlign.center,
                  textSize: 12,
                ),
                SizedBox(height: 2.5.h),
                Obx(() {
                  return CustomTextField(
                    controller: passwordController,
                    heading: "Password",
                    hintText: "Enter password here",
                    password: !isPasswordOn.value,
                    maxLines: 1,
                    textInputAction: TextInputAction.done,
                    surfixIconColor: whiteColor,
                    onTapSurfix: () {
                      isPasswordOn.value = !isPasswordOn.value;
                    },
                    suffixIcon: isPasswordOn.value
                        ? "assets/images/ic_password_off.png"
                        : "assets/images/ic_password_on.png",
                    prefixIcon: "assets/images/ic_password.png",
                  );
                }),
                SizedBox(height: 2.5.h),
                CustomButton(
                  onTap: () async {
                    Get.back();
                    CustomWidgets.showLoader();
                    await DioClient().patch(
                      "${ApiUrls.deleteSession}/${model.sId ?? ""}",
                      {"confirmationPassword": passwordController.text},
                    ).then((value) async {
                      Get.back();
                      if (value != null) {
                        if (value.statusCode == 200) {
                          // Add Delete Log
                          UserModel userModel =
                              Get.find<Storage>().restoreUserData();
                          await DioClient().put(
                              "${ApiUrls.addLog}/${submittedEventsController.eventId.value}",
                              {
                                "actionById": userModel.id,
                                "sessionId": model.sId,
                                "description":
                                    "${model.sessionName} session is deleted",
                              });
                          submittedEventsController.sessionsList
                              .removeAt(index);
                          submittedEventsController.sessionsList.refresh();
                          submittedEventsController.hitGetSessionsApi(
                            hideLoader: true,
                          );
                        }
                      }
                    });
                  },
                  color: pinkColor,
                  title: "Submit",
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showEditDialog(
      SessionInfoModel model, dynamic startDate, dynamic endDate) {
    sessionNameEditController.text = model.sessionName ?? "";
    sessionStartDateEditController.text =
        CustomWidgets.formattedStringDateTimeWithFormatIOS(
            model.sessionStart ?? "", "MM/dd/yyyy");
    sessionEndDateEditController.text =
        CustomWidgets.formattedStringDateTimeWithFormatIOS(
            model.sessionEnd ?? "", "MM/dd/yyyy");
    sessionPointOfContactEditController.text = model.sessionContactPoint ?? "";
    sessionContactPhoneEditController.text = model.mobile ?? "";
    sessionCheckInLocationEditController.text = model.sessionLocation ?? "";
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          height: 66.h,
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: const EdgeInsets.all(15),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: CustomText(
                    text: "Edit Session",
                    textColor: whiteColor,
                    textSize: 15,
                  ),
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: sessionNameEditController,
                  hintText: "Type here",
                  heading: "Session name",
                ),
                SizedBox(
                  height: 0.5.h,
                ),
                Row(
                  children: [
                    Expanded(
                        child: InkWell(
                      onTap: () {
                        _selectDateEditSession(
                            context, true, startDate, endDate);
                      },
                      child: CustomTextField(
                          enabled: false,
                          controller: sessionStartDateEditController,
                          heading: "Session Start",
                          hintText: "Select Date",
                          suffixIcon: "assets/images/ic_calender.png"),
                    )),
                    SizedBox(
                      width: 3.w,
                    ),
                    Expanded(
                        child: InkWell(
                      onTap: () {
                        _selectDateEditSession(
                            context, false, startDate, endDate);
                      },
                      child: CustomTextField(
                          enabled: false,
                          controller: sessionEndDateEditController,
                          heading: "Session End",
                          hintText: "Select Date",
                          suffixIcon: "assets/images/ic_calender.png"),
                    )),
                  ],
                ),
                SizedBox(
                  height: 0.5.h,
                ),
                CustomTextField(
                  controller: sessionPointOfContactEditController,
                  heading: "Session Point Of Contact",
                  hintText: "Type here",
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(
                  height: 0.5.h,
                ),
                CustomTextField(
                  controller: sessionContactPhoneEditController,
                  heading: "Contact Phone",
                  hintText: "Type here",
                  textInputAction: TextInputAction.next,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    PhoneNumberFormatter(),
                  ],
                  maxLength: 12,
                ),
                SizedBox(
                  height: 0.5.h,
                ),
                CustomTextField(
                  controller: sessionCheckInLocationEditController,
                  heading: "Session Check-In Location",
                  hintText: "Type here",
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(
                  height: 2.h,
                ),
                SizedBox(
                  height: 5.h,
                  child: Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          onTap: () {
                            hitUpdateSessionApi(model);
                          },
                          color: pinkColor,
                          title: 'Edit',
                        ),
                      ),
                      SizedBox(
                        width: 2.w,
                      ),
                      Expanded(
                          child: CustomStrokeBtn(
                        onTap: () {
                          Get.back();
                        },
                        title: 'Cancel',
                      ))
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  hitUpdateSessionApi(SessionInfoModel model) async {
    if (sessionNameEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter session name");
      return;
    }
    if (sessionStartDateEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select start date");
      return;
    }
    if (sessionEndDateEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select end date");
      return;
    }
    if (sessionPointOfContactEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(
          content: "Please enter session point of contact");
      return;
    }
    if (sessionContactPhoneEditController.text.isNotEmpty) {
      if (sessionContactPhoneEditController.text.length < 10) {
        CustomWidgets.errorSnackBar(
            content: "Please enter valid contact phone");
        return false;
      }
    }
    if (sessionCheckInLocationEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(
          content: "Please enter session check in location");
      return;
    }
    // get date in yyyy-mm-dd format
    String startDate = DateFormat("yyyy-MM-dd").format(DateFormat("MM/dd/yyyy")
        .parse(sessionStartDateEditController.text.trim()));
    String endDate = DateFormat("yyyy-MM-dd").format(DateFormat("MM/dd/yyyy")
        .parse(sessionEndDateEditController.text.trim()));

    var map = {
      "sessionName": sessionNameEditController.text.trim(),
      "sessionStart": startDate,
      "sessionEnd": endDate,
      "sessionContactPoint": sessionPointOfContactEditController.text.trim(),
      "mobile": sessionContactPhoneEditController.text.trim(),
      "sessionLocation": sessionCheckInLocationEditController.text.trim()
    };

    CustomWidgets.showLoader();
    await DioClient()
        .put("${ApiUrls.updateSessionData}/${model.sId ?? ""}", map)
        .then((value) async {
      Get.back();
      if (value != null) {
        var response = SingleResponse<SessionInfoModel>.fromJson(
          value.data,
          (json) => SessionInfoModel.fromJson(json),
        );
        if (response.success ?? false) {
          UserModel userModel = Get.find<Storage>().restoreUserData();
          Map previousValues = {};
          Map updatedValues = {};
          if (model.sessionName != sessionNameEditController.text.trim()) {
            previousValues["sessionName"] = model.sessionName;
            updatedValues["sessionName"] =
                sessionNameEditController.text.trim();
          }
          if (model.sessionStart != startDate) {
            previousValues["sessionStart"] = model.sessionStart;
            updatedValues["sessionStart"] = startDate;
          }
          if (model.sessionEnd != endDate) {
            previousValues["sessionEnd"] = model.sessionEnd;
            updatedValues["sessionEnd"] = endDate;
          }
          if (model.sessionContactPoint !=
              sessionPointOfContactEditController.text.trim()) {
            previousValues["sessionContactPoint"] = model.sessionContactPoint;
            updatedValues["sessionContactPoint"] =
                sessionPointOfContactEditController.text.trim();
          }
          if (model.mobile != sessionContactPhoneEditController.text.trim()) {
            previousValues["mobile"] = model.mobile;
            updatedValues["mobile"] =
                sessionContactPhoneEditController.text.trim();
          }
          if (model.sessionLocation !=
              sessionCheckInLocationEditController.text.trim()) {
            previousValues["sessionLocation"] = model.sessionLocation;
            updatedValues["sessionLocation"] =
                sessionCheckInLocationEditController.text.trim();
          }
          log("previousValues: $previousValues");
          log("updatedValues: $updatedValues");
          if (previousValues.isNotEmpty && updatedValues.isNotEmpty) {
            await DioClient()
                .put("${ApiUrls.addLog}/${response.data?.eventId ?? ""}", {
              "actionById": userModel.id,
              "description": "${response.data?.sessionName} session is edited",
              "previousValues": previousValues,
              "updatedValues": updatedValues,
            });
          }
          var map = {
            "isEventEditedAfterEstimate": true,
          };
          await DioClient()
              .patch(
                  "${ApiUrls.isEventEditedAfterEstimate}/${submittedEventsController.eventId.value}",
                  map)
              .then((value) {});
          Get.back();
          submittedEventsController.sessionsList.refresh();
          submittedEventsController.hitGetSessionsApi();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  DateTime selectedDateEditSession = DateTime.now();

  DateTime parseTime(String dateTime) {
    final DateFormat format = DateFormat("yyyy-MM-dd");
    return format.parse(dateTime);
  }

  Future<void> _selectDateEditSession(BuildContext context, bool fromDate,
      dynamic startDate, dynamic endDate) async {
    DateTime now = DateTime.now();

    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate:
            selectedDate == now ? now : parseTime(startDate.toString()),
        firstDate: selectedDate == now ? now : parseTime(startDate.toString()),
        lastDate: parseTime(endDate.toString()));
    if (picked != null && picked != selectedDateEditSession) {
      setState(() {
        selectedDateEditSession = picked;
        if (fromDate) {
          sessionStartDateEditController.text =
              CustomWidgets.formattedStringDateYy(
                  selectedDateEditSession.toIso8601String());
        } else {
          sessionEndDateEditController.text =
              CustomWidgets.formattedStringDateYy(
                  selectedDateEditSession.toIso8601String());
        }
      });
    }
  }

  void _showAddSessionDialog(dynamic startDate, dynamic endDate) {
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          height: 68.h,
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: const EdgeInsets.all(15),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 0.5.h,
                ),
                CustomText(
                  text: "Sessions",
                  fontWeight: FontWeight.w400,
                  textAlign: TextAlign.center,
                  textColor: whiteColor,
                  textSize: 14,
                ),
                SizedBox(
                  height: 1.5.h,
                ),
                CustomTextField(
                  controller: sessionNameController,
                  heading: "Session name",
                  hintText: "Type here...",
                  textInputType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(
                  height: 1.h,
                ),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          _selectDateSession(context, true, startDate, endDate);
                        },
                        child: CustomTextField(
                          heading: "Session Start  ",
                          controller: sessionStartDateController,
                          hintText: "Type here...",
                          suffixIcon: 'assets/images/ic_calender.png',
                          textInputType: TextInputType.text,
                          textInputAction: TextInputAction.next,
                          enabled: false,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 1.5.h,
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          _selectDateSession(
                              context, false, startDate, endDate);
                        },
                        child: CustomTextField(
                          heading: "Session End ",
                          controller: sessionEndDateController,
                          hintText: "Type here...",
                          suffixIcon: 'assets/images/ic_calender.png',
                          textInputType: TextInputType.text,
                          textInputAction: TextInputAction.next,
                          enabled: false,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: sessionPointOfContact,
                  heading: "Session Point Of Contact",
                  hintText: "Type here...",
                  textInputType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                  maxLines: 1,
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: sessionContactPhoneController,
                  heading: "Contact Phone",
                  hintText: "Optional",
                  textInputType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  maxLength: 12,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    PhoneNumberFormatter(),
                  ],
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: sessionCheckInLocation,
                  heading: "Session Check-In Location",
                  hintText: "Type here...",
                  textInputType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(
                  height: 2.h,
                ),
                Row(
                  children: [
                    Expanded(
                        child: CustomButton(
                            onTap: () {
                              hitCreateSessionApi();
                            },
                            color: pinkColor,
                            title: "Add Session")),
                    SizedBox(
                      width: 4.w,
                    ),
                    Expanded(
                        child: CustomStrokeBtn(
                            onTap: () {
                              Get.back();
                            },
                            title: "Cancel"))
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  DateTime selectedDate = DateTime.now();
  DateTime endDate = DateTime.now();

  DateTime selectedDateSession = DateTime.now();
  DateTime selectedDateSessionEnd = DateTime.now();

  Future<void> _selectDateSession(BuildContext context, bool fromDate,
      dynamic startDate, dynamic endDate) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: parseTime(startDate.toString()),
        firstDate: parseTime(startDate.toString()),
        lastDate: parseTime(endDate.toString()));
    if (picked != null) {
      setState(() {
        if (fromDate) {
          selectedDateSession = picked;
          sessionStartDateController.text = CustomWidgets.formattedStringDateYy(
              selectedDateSession.toIso8601String());
        } else {
          selectedDateSessionEnd = picked;
          sessionEndDateController.text = CustomWidgets.formattedStringDateYy(
              selectedDateSessionEnd.toIso8601String());
        }
      });
    }
  }

  hitCreateSessionApi() async {
    if (sessionNameController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter session name");
      return;
    }
    if (sessionStartDateController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select start date");
      return;
    }
    if (sessionEndDateController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select end date");
      return;
    }
    if (sessionPointOfContact.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(
          content: "Please enter session point of contact");
      return;
    }
    if (sessionContactPhoneController.text.trim().isNotEmpty) {
      if (sessionContactPhoneController.text.length < 10) {
        CustomWidgets.errorSnackBar(
            content: "Please enter valid contact phone");
        return false;
      }
    }
    if (sessionCheckInLocation.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(
          content: "Please enter session check in location");
      return;
    }

    String startDate = DateFormat('yyyy-MM-dd').format(
        DateFormat('MM/dd/yyyy').parse(sessionStartDateController.text.trim()));
    String endDate = DateFormat('yyyy-MM-dd').format(
        DateFormat('MM/dd/yyyy').parse(sessionEndDateController.text.trim()));

    var map = {
      "sessionName": sessionNameController.text.trim(),
      "sessionStart": startDate,
      "sessionEnd": endDate,
      "sessionContactPoint": sessionPointOfContact.text.trim(),
      "mobile": sessionContactPhoneController.text.trim(),
      "sessionLocation": sessionCheckInLocation.text.trim(),
      "eventId": submittedEventsController.eventId.value,
    };

    CustomWidgets.showLoader();
    await DioClient().post(ApiUrls.addSession, map).then((value) async {
      Get.back();
      if (value != null) {
        var response = SingleResponse<SessionInfoModel>.fromJson(
          value.data,
          (json) => SessionInfoModel.fromJson(json),
        );
        if (response.success ?? false) {
          UserModel userModel = Get.find<Storage>().restoreUserData();
          await DioClient().put(
              "${ApiUrls.addLog}/${submittedEventsController.eventId.value}", {
            "actionById": userModel.id,
            "sessionId": response.data?.sId,
            "description": "${response.data?.sessionName} session is added",
          });
          sessionNameController.text = "";
          sessionStartDateController.text = "";
          sessionEndDateController.text = "";
          sessionPointOfContact.text = "";
          sessionContactPhoneController.text = "";
          sessionCheckInLocation.text = "";
          Get.back();
          submittedEventsController.sessionsList.refresh();
          submittedEventsController.hitGetSessionsApi();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }
}
