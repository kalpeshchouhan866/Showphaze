import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/event_logs_model.dart';
import 'package:showphaze/network/model/schedule_detail_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/home/schedule/controller/schedule_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../widgets/custom_storke_btn.dart';
import '../../../widgets/custom_text_field.dart';

class ScheduleDetailScreen extends StatefulWidget {
  const ScheduleDetailScreen({super.key});

  @override
  State<ScheduleDetailScreen> createState() => _ScheduleDetailScreenState();
}

class _ScheduleDetailScreenState extends State<ScheduleDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  ScheduleController scheduleController = Get.put(ScheduleController());

  @override
  void initState() {
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      // scheduleController.hitGetScheduleApi(tabController.index);
    });
    scheduleController.hitGetScheduleDetailApi();
    scheduleController.hitGetEventLogsApi();
    super.initState();
  }

  late GoogleMapController mapController;

  final Set<Marker> _markers = {};

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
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
          child: Obx(() {
            ScheduleDetailModel model =
                scheduleController.scheduleDetailModel.value;

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Column(
                children: [
                  CommonToolBar(),
                  SizedBox(
                    height: 1.5.h,
                  ),
                  Expanded(
                      child: scheduleController.isLoading.value
                          ? CustomWidgets.showScreenLoader()
                          : Column(
                              children: [
                                Container(
                                  height: 5.5.h,
                                  decoration: BoxDecoration(
                                      border: Border.all(
                                          color: pinkColor, width: 2),
                                      borderRadius: BorderRadius.circular(5)),
                                  child: TabBar(
                                      indicatorSize: TabBarIndicatorSize.tab,
                                      labelStyle: TextStyle(
                                          fontSize: isTab() ? 8.sp : 12.sp,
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
                                          text: 'Event Details',
                                        ),
                                        Tab(
                                          text: 'Event Logs',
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
                                          children: [
                                            Container(
                                              width: double.infinity,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 15,
                                                      vertical: 15),
                                              margin: const EdgeInsets.only(
                                                  bottom: 10),
                                              decoration: BoxDecoration(
                                                  border: Border.all(
                                                      color: whiteColor
                                                          .withAlpha(30),
                                                      width: 1.5),
                                                  borderRadius:
                                                      BorderRadius.circular(5)),
                                              child: Column(
                                                children: [
                                                  Center(
                                                    child: Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .center,
                                                      children: [
                                                        CustomText(
                                                          text:
                                                              "${model.positionName ?? ""} ",
                                                          textColor: whiteColor,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                        Flexible(
                                                          child: CustomText(
                                                            text:
                                                                "(${model.eventName ?? ""})",
                                                            textColor:
                                                                greenColor,
                                                            textAlign: TextAlign
                                                                .center,
                                                            fontWeight:
                                                                FontWeight.w300,
                                                            textSize: 12,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  CustomText(
                                                    text:
                                                        "Client: ${model.clientName ?? ""}",
                                                    textColor: whiteColor,
                                                    fontWeight: FontWeight.w400,
                                                    textSize: 11,
                                                  ),
                                                  CustomText(
                                                    text:
                                                        "Coordinator : ${model.coordinatorName ?? ""}",
                                                    textColor: whiteColor,
                                                    fontWeight: FontWeight.w400,
                                                    textSize: 11,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            SizedBox(
                                              height: 2.h,
                                            ),
                                            Container(
                                              decoration: BoxDecoration(
                                                  border: Border.all(
                                                      color: pinkColor),
                                                  borderRadius:
                                                      BorderRadius.circular(6)),
                                              padding: const EdgeInsets.all(15),
                                              child: Column(
                                                children: [
                                                  CustomText(
                                                    text:
                                                        ("${model.startDate != null ? CustomWidgets.formattedStringDateTimeWithFormatIOS(model.startDate ?? "", "MM/dd/yyyy") : ""} ${model.timeIn != null ? CustomWidgets.formattedStringDateTimeWithFormatIOSNotification(model.timeIn ?? "", "hh:mm a") : ""} - ${model.timeOut != null ? CustomWidgets.formattedStringDateTimeWithFormatIOSNotification(model.timeOut ?? "", "hh:mm a") : ""}"),
                                                    textAlign: TextAlign.end,
                                                    textColor: whiteColor,
                                                    fontWeight: FontWeight.w400,
                                                    textSize: 12,
                                                  ),
                                                  Divider(
                                                    color: pinkColor,
                                                    height: 3.h,
                                                  ),
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        flex: 2,
                                                        child: Row(
                                                          children: [
                                                            CustomText(
                                                              text:
                                                                  "Complexity: ",
                                                              textColor:
                                                                  pinkColor,
                                                              textSize: 11,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                            ),
                                                            CustomText(
                                                              text: model
                                                                      .complexity ??
                                                                  "",
                                                              textColor:
                                                                  whiteColor,
                                                              textSize: 11,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .end,
                                                        children: [
                                                          CustomText(
                                                            text: "Attire: ",
                                                            textColor:
                                                                pinkColor,
                                                            textSize: 11,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                          CustomText(
                                                            text:
                                                                model.attire ??
                                                                    "",
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 11,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                  Divider(
                                                    color: pinkColor,
                                                    height: 3.h,
                                                  ),
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.end,
                                                    children: [
                                                      CustomText(
                                                        text: "Info: ",
                                                        textColor: pinkColor,
                                                        textSize: 11,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                      Expanded(
                                                        child: CustomText(
                                                          text:
                                                              model.info ?? "",
                                                          textColor: whiteColor,
                                                          textSize: 11,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Divider(
                                                    color: pinkColor,
                                                    height: 3.h,
                                                  ),
                                                  Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      CustomText(
                                                        text: "Comments: ",
                                                        textColor: pinkColor,
                                                        textSize: 11,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                      Expanded(
                                                        child: CustomText(
                                                          text:
                                                              model.comments ??
                                                                  "",
                                                          textColor: whiteColor,
                                                          textSize: 11,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Divider(
                                                    color: pinkColor,
                                                    height: 3.h,
                                                  ),
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: Row(
                                                          children: [
                                                            CustomText(
                                                              text:
                                                                  "Actual Start: ",
                                                              textColor:
                                                                  greenColor,
                                                              textSize: 11,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                            ),
                                                            CustomText(
                                                              text: model.actualStart !=
                                                                      null
                                                                  ? CustomWidgets
                                                                      .formattedStringDateTimeWithFormatIOSNotification(
                                                                          model.actualStart ??
                                                                              "",
                                                                          "hh:mm a")
                                                                  : "",
                                                              textColor:
                                                                  whiteColor,
                                                              textSize: 11,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      Expanded(
                                                        child: Row(
                                                          children: [
                                                            CustomText(
                                                              text:
                                                                  "Actual End: ",
                                                              textColor:
                                                                  greenColor,
                                                              textSize: 11,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                            ),
                                                            CustomText(
                                                              text: model.actualEnd !=
                                                                      null
                                                                  ? CustomWidgets
                                                                      .formattedStringDateTimeWithFormatIOSNotification(
                                                                          model.actualEnd ??
                                                                              "",
                                                                          "hh:mm a")
                                                                  : "",
                                                              textColor:
                                                                  whiteColor,
                                                              textSize: 11,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Divider(
                                                    color: pinkColor,
                                                    height: 3.h,
                                                  ),
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: Row(
                                                          children: [
                                                            CustomText(
                                                              text: "OT: ",
                                                              textColor:
                                                                  pinkColor,
                                                              textSize: 11,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                            ),
                                                            CustomText(
                                                              text: model.oT ??
                                                                  "",
                                                              textColor:
                                                                  whiteColor,
                                                              textSize: 11,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      Expanded(
                                                        child: Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .end,
                                                          children: [
                                                            CustomText(
                                                              text: "DT: ",
                                                              textColor:
                                                                  pinkColor,
                                                              textSize: 11,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                            ),
                                                            CustomText(
                                                              text: model.dT ??
                                                                  "",
                                                              textColor:
                                                                  whiteColor,
                                                              textSize: 11,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      Expanded(
                                                        flex: 2,
                                                        child: Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .end,
                                                          children: [
                                                            CustomText(
                                                              text:
                                                                  "Meal Penalty: ",
                                                              textColor:
                                                                  pinkColor,
                                                              textSize: 11,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                            ),
                                                            CustomText(
                                                              text: model
                                                                      .mealPenalty ??
                                                                  "",
                                                              textColor:
                                                                  whiteColor,
                                                              textSize: 11,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Divider(
                                                    color: pinkColor,
                                                    height: 3.h,
                                                  ),
                                                  // Row(
                                                  //   children: [
                                                  //     Expanded(
                                                  //       child: Row(
                                                  //         children: [
                                                  //           CustomText(
                                                  //             text: "1st Break: ",
                                                  //             textColor:
                                                  //                 pinkColor,
                                                  //             textSize: 11,
                                                  //             fontWeight:
                                                  //                 FontWeight.w400,
                                                  //           ),
                                                  //           CustomText(
                                                  //             text: "10:00 am",
                                                  //             textColor:
                                                  //                 whiteColor,
                                                  //             textSize: 11,
                                                  //             fontWeight:
                                                  //                 FontWeight.w400,
                                                  //           ),
                                                  //         ],
                                                  //       ),
                                                  //     ),
                                                  //     Expanded(
                                                  //       child: Row(
                                                  //         children: [
                                                  //           CustomText(
                                                  //             text: "In: ",
                                                  //             textColor:
                                                  //                 pinkColor,
                                                  //             textSize: 11,
                                                  //             fontWeight:
                                                  //                 FontWeight.w400,
                                                  //           ),
                                                  //           CustomText(
                                                  //             text: "10:30 am",
                                                  //             textColor:
                                                  //                 whiteColor,
                                                  //             textSize: 11,
                                                  //             fontWeight:
                                                  //                 FontWeight.w400,
                                                  //           ),
                                                  //         ],
                                                  //       ),
                                                  //     ),
                                                  //   ],
                                                  // ),
                                                  // Divider(
                                                  //   color: pinkColor,
                                                  //   height: 3.h,
                                                  // ),
                                                  // Row(
                                                  //   children: [
                                                  //     Expanded(
                                                  //       child: Row(
                                                  //         children: [
                                                  //           CustomText(
                                                  //             text: "2st Break: ",
                                                  //             textColor:
                                                  //                 pinkColor,
                                                  //             textSize: 11,
                                                  //             fontWeight:
                                                  //                 FontWeight.w400,
                                                  //           ),
                                                  //           CustomText(
                                                  //             text: "10:00 am",
                                                  //             textColor:
                                                  //                 whiteColor,
                                                  //             textSize: 11,
                                                  //             fontWeight:
                                                  //                 FontWeight.w400,
                                                  //           ),
                                                  //         ],
                                                  //       ),
                                                  //     ),
                                                  //     Expanded(
                                                  //       child: Row(
                                                  //         children: [
                                                  //           CustomText(
                                                  //             text: "In: ",
                                                  //             textColor:
                                                  //                 pinkColor,
                                                  //             textSize: 11,
                                                  //             fontWeight:
                                                  //                 FontWeight.w400,
                                                  //           ),
                                                  //           CustomText(
                                                  //             text: "10:30 am",
                                                  //             textColor:
                                                  //                 whiteColor,
                                                  //             textSize: 11,
                                                  //             fontWeight:
                                                  //                 FontWeight.w400,
                                                  //           ),
                                                  //         ],
                                                  //       ),
                                                  //     ),
                                                  //   ],
                                                  // ),
                                                  // Divider(
                                                  //   color: pinkColor,
                                                  //   height: 3.h,
                                                  // ),
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: Row(
                                                          children: [
                                                            CustomText(
                                                              text: "Notes: ",
                                                              textColor:
                                                                  greenColor,
                                                              textSize: 11,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                            ),
                                                            CustomText(
                                                              text:
                                                                  model.notes ??
                                                                      "",
                                                              textColor:
                                                                  whiteColor,
                                                              textSize: 11,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                            SizedBox(
                                              height: 2.h,
                                            ),
                                            Container(
                                              width: double.infinity,
                                              padding: const EdgeInsets.all(15),
                                              decoration: BoxDecoration(
                                                color: pinkColor.withAlpha(100),
                                                borderRadius:
                                                    BorderRadius.circular(5),
                                              ),
                                              child: Row(
                                                children: [
                                                  Expanded(
                                                    child: Column(
                                                      children: [
                                                        CustomText(
                                                          text: model
                                                                  .eventLocation ??
                                                              '',
                                                          textColor: whiteColor,
                                                          textAlign:
                                                              TextAlign.center,
                                                          fontWeight:
                                                              FontWeight.w300,
                                                          textSize: 9,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  SizedBox(
                                                    width: 2.w,
                                                  ),
                                                  Expanded(
                                                      child: ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            6),
                                                    child: SizedBox(
                                                        height: 12.h,
                                                        child: GestureDetector(
                                                          onTap: () {
                                                            MapUtils.openMap(
                                                                model.lat ??
                                                                    "37.7749",
                                                                model.long ??
                                                                    "-122.4194");
                                                          },
                                                          child: /*GoogleMap(
                                                            zoomControlsEnabled:
                                                            false,
                                                            scrollGesturesEnabled:
                                                            false,
                                                            markers: {
                                                              Marker(
                                                                markerId:
                                                                const MarkerId(
                                                                    'initial_marker'),
                                                                position: LatLng(
                                                                    double.parse(model
                                                                        .lat ??
                                                                        "37.7749"),
                                                                    double.parse(model
                                                                        .long ??
                                                                        "-122.4194")),
                                                                infoWindow:
                                                                InfoWindow(
                                                                  title: model
                                                                      .eventLocation ??
                                                                      "",
                                                                  snippet: '',
                                                                ),
                                                              )
                                                            },
                                                             onMapCreated:
                                                          _onMapCreated,
                                                            initialCameraPosition:
                                                            CameraPosition(
                                                              target: LatLng(
                                                                  double.parse(model
                                                                      .lat ??
                                                                      "37.7749"),
                                                                  double.parse(model
                                                                      .long ??
                                                                      "-122.4194")),
                                                              zoom: 14.0,
                                                            ),
                                                          )*/
                                                              Center(
                                                            child: Container(
                                                              height: 120,
                                                              width:
                                                                  300, // Adjust width as needed
                                                              color:
                                                                  Colors.white,
                                                              child: Stack(
                                                                children: [
                                                                  Positioned(
                                                                    bottom: 8,
                                                                    left: 8,
                                                                    child:
                                                                        RichText(
                                                                      text:
                                                                          const TextSpan(
                                                                        style: TextStyle(
                                                                            fontSize:
                                                                                20,
                                                                            fontWeight:
                                                                                FontWeight.bold),
                                                                        children: [
                                                                          TextSpan(
                                                                              text: 'G',
                                                                              style: TextStyle(color: Colors.blue)),
                                                                          TextSpan(
                                                                              text: 'o',
                                                                              style: TextStyle(color: Colors.red)),
                                                                          TextSpan(
                                                                              text: 'o',
                                                                              style: TextStyle(color: Colors.yellow)),
                                                                          TextSpan(
                                                                              text: 'g',
                                                                              style: TextStyle(color: Colors.blue)),
                                                                          TextSpan(
                                                                              text: 'l',
                                                                              style: TextStyle(color: Colors.green)),
                                                                          TextSpan(
                                                                              text: 'e',
                                                                              style: TextStyle(color: Colors.red)),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                        )),
                                                  ))
                                                ],
                                              ),
                                            ),
                                            SizedBox(
                                              height: 2.h,
                                            ),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomButton(
                                                      onTap: () {
                                                        scheduleController
                                                            .hitSowDetailApi();
                                                      },
                                                      color: nameColor,
                                                      title: "View SOW"),
                                                ),
                                                SizedBox(width: 2.w),
                                                Expanded(
                                                  child: CustomButton(
                                                      onTap: () {
                                                        _showDialog();
                                                      },
                                                      color: redColor,
                                                      title: "Report Issue"),
                                                ),
                                              ],
                                            ),
                                            SizedBox(
                                              height: 1.h,
                                            ),
                                            CustomButton(
                                                onTap: () {
                                                  scheduleController
                                                      .hitPoDetailApi();
                                                },
                                                color: nameColor,
                                                title: "View PO")
                                          ],
                                        ),
                                      ),
                                      ListView.builder(
                                          shrinkWrap: true,
                                          itemCount: scheduleController
                                              .eventLogsList.length,
                                          itemBuilder: (context, index) {
                                            EventLogsModel model =
                                                scheduleController
                                                    .eventLogsList[index];

                                            return InkWell(
                                              onTap: () {
                                                // Get.toNamed(
                                                //     Routes.reportIssueScreen);
                                              },
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 15,
                                                        vertical: 8),
                                                margin: const EdgeInsets.only(
                                                    bottom: 10),
                                                decoration: BoxDecoration(
                                                    color: index.isEven
                                                        ? whiteColor
                                                            .withAlpha(30)
                                                        : Colors.transparent,
                                                    border: Border.all(
                                                        color: whiteColor
                                                            .withAlpha(30),
                                                        width: 1.5),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            5)),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    CustomText(
                                                      text: model.description ??
                                                          '',
                                                      textColor: whiteColor,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                      textSize: 10,
                                                    ),
                                                    const SizedBox(height: 2),
                                                    CustomText(
                                                      text:
                                                          '${model.description ?? ''} by ${model.actionByUserName ?? ''}',
                                                      textColor: whiteColor,
                                                      fontWeight:
                                                          FontWeight.w300,
                                                      textSize: 9,
                                                    ),
                                                    SizedBox(
                                                      height: 1.h,
                                                    ),
                                                    Row(
                                                      children: [
                                                        /* CustomText(
                                                          text:
                                                              model.userName ??
                                                                  '',
                                                          textColor: greenColor,
                                                          fontWeight:
                                                              FontWeight.w300,
                                                          textSize: 8,
                                                        ),*/
                                                        CustomText(
                                                          text: model
                                                                  .actionByUserName ??
                                                              '',
                                                          textColor: greenColor,
                                                          fontWeight:
                                                              FontWeight.w300,
                                                          textSize: 10,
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
                                                                    : 'N/A',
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
                                                ),
                                              ),
                                            );
                                          })
                                    ]))
                              ],
                            ))
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  void _showDialog() {
    TextEditingController controller = TextEditingController();

    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          height: 38.h,
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              CustomText(
                text: "Report An Issue",
                textColor: whiteColor,
              ),
              SizedBox(
                height: 2.h,
              ),
              CustomTextField(
                controller: controller,
                heading: "Please enter your issue:",
                hintText: "Please report your issue here...",
                maxLines: 4,
              ),
              SizedBox(
                height: 2.5.h,
              ),
              Row(
                children: [
                  Expanded(
                      child: CustomButton(
                          onTap: () async {
                            if (controller.text.toString().isEmpty) {
                              return;
                            }
                            UserModel userModel =
                                Get.find<Storage>().restoreUserData();
                            var map = {
                              "contractorId": userModel.id ?? "",
                              "contractorMessage": controller.text.trim()
                            };
                            CustomWidgets.showLoader();
                            await DioClient()
                                .put(
                                    "${ApiUrls.addIssues}?sessionId=${scheduleController.sessionId.value}&Id=${scheduleController.positionId.value}",
                                    map)
                                .then((value) {
                              Get.back();
                              if (value != null) {
                                if (value.statusCode == 200) {
                                  Get.back();
                                  CustomWidgets.successSnackBar(
                                      content: "Issue Reported");
                                }
                              }
                            });
                          },
                          color: redColor,
                          title: "Report Issue")),
                  SizedBox(
                    width: 2.w,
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
}

class MapUtils {
  static Future<void> openMap(String latitude, String longitude) async {
    if (latitude == "37.7749" || longitude == "-122.4194") {
      CustomWidgets.successSnackBar(content: "Location coordinates not found.");
      return;
    }
    String googleMapsUrl =
        "https://www.google.com/maps/search/?api=1&query=$latitude,$longitude";

    if (await canLaunch(googleMapsUrl)) {
      await launch(googleMapsUrl);
    } else {
      throw 'Could not open the map.';
    }
  }
}
