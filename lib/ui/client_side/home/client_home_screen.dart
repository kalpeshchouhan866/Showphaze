import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/event_estimate_model.dart';
import 'package:showphaze/network/model/new_request_event_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/ui/client_side/home/controller/submitted_event_controller.dart';
import 'package:showphaze/widgets/common_heading.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import '../../../widgets/colors.dart';
import '../../../widgets/custom_text.dart';

class ClientHomeScreen extends StatefulWidget {
  const ClientHomeScreen({super.key});

  @override
  State<ClientHomeScreen> createState() => _ClientHomeScreenState();
}

class _ClientHomeScreenState extends State<ClientHomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabController;
  final submittedEventsController = Get.put(SubmittedEventsController());

  @override
  void initState() {
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      setState(() {});
    });
    submittedEventsController.hitGetNewRequestApi();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          CommonHeading(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Column(
                children: [
                  Container(
                    height: 5.5.h,
                    decoration: BoxDecoration(
                        border: Border.all(color: pinkColor, width: 2),
                        borderRadius: BorderRadius.circular(5)),
                    child: TabBar(
                        onTap: (index) {
                          if (index == 0) {
                            submittedEventsController.hitGetNewRequestApi();
                          }
                          if (index == 1) {
                            submittedEventsController.hitGetActionRequiredApi();
                          }
                          if (index == 2) {
                            submittedEventsController.hitGetEventsApi();
                          }
                        },
                        indicatorSize: TabBarIndicatorSize.tab,
                        labelStyle: TextStyle(
                            fontSize: isTab() ? 8.sp : 9.5.sp,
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
                            text: 'New Requests',
                          ),
                          Tab(
                            text: 'Action Required',
                          ),
                          // Tab(
                          //   text: 'Event',
                          // ),
                        ]),
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  Expanded(
                      child: TabBarView(
                          physics: const NeverScrollableScrollPhysics(),
                          controller: tabController,
                          children: [
                        Column(
                          children: [
                            SizedBox(
                              height: 1.h,
                            ),
                            CustomTextField(
                              controller: TextEditingController(),
                              onSumbit: (value) {
                                if ((value ?? "").isNotEmpty) {
                                  submittedEventsController
                                      .newRequestSearchEnable.value = true;
                                  submittedEventsController
                                      .hitGetNewRequestSearchApi(value ?? "");
                                } else {
                                  submittedEventsController
                                      .newRequestSearchEnable.value = false;
                                }
                              },
                              onChanged: (value) {
                                if ((value ?? "").isNotEmpty) {
                                } else {
                                  submittedEventsController
                                      .newRequestSearchEnable.value = false;
                                }
                              },
                              textInputAction: TextInputAction.search,
                              hintText: "Type here to search an event...",
                              prefixIcon: "assets/images/ic_search.png",
                            ),
                            SizedBox(
                              height: 1.h,
                            ),
                            Expanded(child: Obx(() {
                              List<Events> newRequestList =
                                  submittedEventsController
                                          .newRequestSearchEnable.value
                                      ? submittedEventsController
                                          .newRequestSearchList
                                      : submittedEventsController
                                          .newRequestList;
                              return ListView.builder(
                                  shrinkWrap: true,
                                  itemCount: newRequestList.length,
                                  itemBuilder: (context, index) {
                                    Events model = newRequestList[index];
                                    return InkWell(
                                      onTap: () {
                                        submittedEventsController
                                            .eventId.value = model.sId ?? "";
                                        Get.toNamed(
                                            Routes.submittedEventDetailScreen);
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 10),
                                        margin:
                                            const EdgeInsets.only(bottom: 10),
                                        decoration: BoxDecoration(
                                            color: index.isOdd
                                                ? whiteColor.withAlpha(30)
                                                : Colors.transparent,
                                            border: Border.all(
                                                color: whiteColor.withAlpha(30),
                                                width: 1.5),
                                            borderRadius:
                                                BorderRadius.circular(5)),
                                        child: Row(
                                          children: [
                                            Expanded(
                                                child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                CustomText(
                                                  text: model.eventName ?? "",
                                                  textColor: whiteColor,
                                                  fontWeight: FontWeight.w400,
                                                  textSize: 12,
                                                ),
                                                CustomText(
                                                  text: model.venue ?? "",
                                                  textColor: whiteColor,
                                                  fontWeight: FontWeight.w300,
                                                  textSize: 10,
                                                ),
                                              ],
                                            )),
                                            Expanded(
                                                child: Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.end,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.end,
                                              children: [
                                                Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    CustomText(
                                                      text: "Start Date:",
                                                      textColor: whiteColor,
                                                      fontWeight:
                                                          FontWeight.w300,
                                                      textSize: 9,
                                                    ),
                                                    CustomText(
                                                      text: "End Date:",
                                                      textColor: whiteColor,
                                                      fontWeight:
                                                          FontWeight.w300,
                                                      textSize: 9,
                                                    ),
                                                  ],
                                                ),
                                                SizedBox(
                                                  width: 2.w,
                                                ),
                                                Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.end,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.end,
                                                  children: [
                                                    CustomText(
                                                      text: CustomWidgets
                                                          .formattedStringDateTimeWithFormatIOS(
                                                              model.eventStart ??
                                                                  "",
                                                              "MM/dd/yyyy"),
                                                      textColor: whiteColor,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      textSize: 10,
                                                    ),
                                                    CustomText(
                                                      text: CustomWidgets
                                                          .formattedStringDateTimeWithFormatIOS(
                                                              model.eventEnd ??
                                                                  "",
                                                              "MM/dd/yyyy"),
                                                      textColor: whiteColor,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      textSize: 10,
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ))
                                          ],
                                        ),
                                      ),
                                    );
                                  });
                            })),
                           /* CustomStrokeBtn(
                                onTap: () => Get.toNamed(Routes.buildYourEventScreen, arguments: true), title: "Create Event"),*/
                            SizedBox(
                              height: 1.h,
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            SizedBox(
                              height: 1.h,
                            ),
                            CustomTextField(
                              controller: TextEditingController(),
                              onSumbit: (value) {
                                if ((value ?? "").isNotEmpty) {
                                  submittedEventsController
                                      .actionRequiredSearchEnable.value = true;
                                  submittedEventsController
                                      .hitGetActionRequiredSearchApi(
                                          value ?? "");
                                } else {
                                  submittedEventsController
                                      .actionRequiredSearchEnable.value = false;
                                }
                              },
                              onChanged: (value) {
                                if ((value ?? "").isNotEmpty) {
                                } else {
                                  submittedEventsController
                                      .actionRequiredSearchEnable.value = false;
                                }
                              },
                              textInputAction: TextInputAction.search,
                              hintText: "Type here to search an event...",
                              prefixIcon: "assets/images/ic_search.png",
                            ),
                            SizedBox(
                              height: 1.h,
                            ),
                            Expanded(
                              child: Obx(() {
                                List<EventsEstimate> actionRequiredList =
                                    submittedEventsController
                                            .actionRequiredSearchEnable.value
                                        ? submittedEventsController
                                            .actionRequiredSearchList
                                        : submittedEventsController
                                            .actionRequiredList;
                                return ListView.builder(
                                    shrinkWrap: true,
                                    itemCount: actionRequiredList.length,
                                    itemBuilder: (context, index) {
                                      EventsEstimate model =
                                          actionRequiredList[index];
                                      return InkWell(
                                        onTap: () {
                                          submittedEventsController
                                              .eventId.value = model.sId ?? "";

                                          Get.toNamed(
                                              Routes.actionRequireDetailScreen,
                                              arguments: model.sId ?? "");
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 10),
                                          margin:
                                              const EdgeInsets.only(bottom: 10),
                                          decoration: BoxDecoration(
                                              color: index.isOdd
                                                  ? whiteColor.withAlpha(30)
                                                  : Colors.transparent,
                                              border: Border.all(
                                                  color:
                                                      whiteColor.withAlpha(30),
                                                  width: 1.5),
                                              borderRadius:
                                                  BorderRadius.circular(5)),
                                          child: Column(
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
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
                                                        text: model.venue ?? "",
                                                        textColor: whiteColor,
                                                        fontWeight:
                                                            FontWeight.w300,
                                                        textSize: 10,
                                                      ),
                                                    ],
                                                  )),
                                                  Expanded(
                                                      child: Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment.end,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.end,
                                                    children: [
                                                      Column(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .start,
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          CustomText(
                                                            text: "Start Date:",
                                                            textColor:
                                                                whiteColor,
                                                            fontWeight:
                                                                FontWeight.w300,
                                                            textSize: 8,
                                                          ),
                                                          CustomText(
                                                            text: "End Date:",
                                                            textColor:
                                                                whiteColor,
                                                            fontWeight:
                                                                FontWeight.w300,
                                                            textSize: 8,
                                                          ),
                                                        ],
                                                      ),
                                                      SizedBox(
                                                        width: 2.w,
                                                      ),
                                                      Column(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .end,
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .end,
                                                        children: [
                                                          CustomText(
                                                            text: CustomWidgets
                                                                .formattedStringDateTimeWithFormatIOS(
                                                                    model.eventStart ??
                                                                        "",
                                                                    "MM/dd/yyyy"),
                                                            textColor:
                                                                whiteColor,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            textSize: 9,
                                                          ),
                                                          CustomText(
                                                            text: CustomWidgets
                                                                .formattedStringDateTimeWithFormatIOS(
                                                                    model.eventEnd ??
                                                                        "",
                                                                    "MM/dd/yyyy"),
                                                            textColor:
                                                                whiteColor,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            textSize: 9,
                                                          ),
                                                        ],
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
                                                  Image(
                                                    image: AssetImage(
                                                        "assets/images/ic_info.png"),
                                                    height: 3.h,
                                                  ),
                                                  CustomText(
                                                    text:
                                                        "   Review & Approve Estimate",
                                                    textColor: whiteColor,
                                                    fontWeight: FontWeight.w400,
                                                    textSize: 11,
                                                  ),
                                                ],
                                              )
                                            ],
                                          ),
                                        ),
                                      );
                                    });
                              }),
                            )
                          ],
                        ),
                        // Column(
                        //   children: [
                        //     SizedBox(
                        //       height: 1.h,
                        //     ),
                        //     CustomTextField(
                        //       controller: TextEditingController(),
                        //       onSumbit: (value) {
                        //         if ((value ?? "").isNotEmpty) {
                        //           submittedEventsController
                        //               .eventsSearchEnable.value = true;
                        //           submittedEventsController
                        //               .hitGetEventsSearchApi(value ?? "");
                        //         } else {
                        //           submittedEventsController
                        //               .eventsSearchEnable.value = false;
                        //         }
                        //       },
                        //       onChanged: (value) {
                        //         if ((value ?? "").isNotEmpty) {
                        //         } else {
                        //           submittedEventsController
                        //               .eventsSearchEnable.value = false;
                        //         }
                        //       },
                        //       textInputAction: TextInputAction.search,
                        //       hintText: "Type here to search an event...",
                        //       prefixIcon: "assets/images/ic_search.png",
                        //     ),
                        //     SizedBox(
                        //       height: 1.h,
                        //     ),
                        //     Expanded(
                        //       child: Obx(() {
                        //         List<EventsEstimate> eventsList =
                        //             submittedEventsController
                        //                     .eventsSearchEnable.value
                        //                 ? submittedEventsController
                        //                     .eventsSearchList
                        //                 : submittedEventsController.eventsList;
                        //         return ListView.builder(
                        //             shrinkWrap: true,
                        //             itemCount: eventsList.length,
                        //             itemBuilder: (context, index) {
                        //               EventsEstimate model =
                        //                   submittedEventsController
                        //                       .eventsList[index];
                        //               return InkWell(
                        //                 onTap: () {
                        //                   submittedEventsController
                        //                       .eventId.value = model.sId ?? "";
                        //                   Get.toNamed(
                        //                       Routes.clientEventDetailScreen);
                        //                 },
                        //                 child: Container(
                        //                   padding: const EdgeInsets.symmetric(
                        //                       horizontal: 10, vertical: 10),
                        //                   margin:
                        //                       const EdgeInsets.only(bottom: 10),
                        //                   decoration: BoxDecoration(
                        //                       color: index.isOdd
                        //                           ? whiteColor.withAlpha(30)
                        //                           : Colors.transparent,
                        //                       border: Border.all(
                        //                           color:
                        //                               whiteColor.withAlpha(30),
                        //                           width: 1.5),
                        //                       borderRadius:
                        //                           BorderRadius.circular(5)),
                        //                   child: Column(
                        //                     children: [
                        //                       Row(
                        //                         children: [
                        //                           Expanded(
                        //                               child: Column(
                        //                             crossAxisAlignment:
                        //                                 CrossAxisAlignment
                        //                                     .start,
                        //                             children: [
                        //                               CustomText(
                        //                                 text: model.eventName ??
                        //                                     "",
                        //                                 textColor: whiteColor,
                        //                                 fontWeight:
                        //                                     FontWeight.w300,
                        //                                 textSize: 12,
                        //                               ),
                        //                               CustomText(
                        //                                 text: model.venue ?? "",
                        //                                 textColor: whiteColor,
                        //                                 fontWeight:
                        //                                     FontWeight.w300,
                        //                                 textSize: 10,
                        //                               ),
                        //                             ],
                        //                           )),
                        //                           Expanded(
                        //                               child: Row(
                        //                             crossAxisAlignment:
                        //                                 CrossAxisAlignment.end,
                        //                             mainAxisAlignment:
                        //                                 MainAxisAlignment.end,
                        //                             children: [
                        //                               Column(
                        //                                 mainAxisAlignment:
                        //                                     MainAxisAlignment
                        //                                         .start,
                        //                                 crossAxisAlignment:
                        //                                     CrossAxisAlignment
                        //                                         .start,
                        //                                 children: [
                        //                                   CustomText(
                        //                                     text: "Start Date:",
                        //                                     textColor:
                        //                                         whiteColor,
                        //                                     fontWeight:
                        //                                         FontWeight.w300,
                        //                                     textSize: 9,
                        //                                   ),
                        //                                   CustomText(
                        //                                     text: "End Date:",
                        //                                     textColor:
                        //                                         whiteColor,
                        //                                     fontWeight:
                        //                                         FontWeight.w300,
                        //                                     textSize: 9,
                        //                                   ),
                        //                                 ],
                        //                               ),
                        //                               SizedBox(
                        //                                 width: 2.w,
                        //                               ),
                        //                               Column(
                        //                                 mainAxisAlignment:
                        //                                     MainAxisAlignment
                        //                                         .end,
                        //                                 crossAxisAlignment:
                        //                                     CrossAxisAlignment
                        //                                         .end,
                        //                                 children: [
                        //                                   CustomText(
                        //                                     text: CustomWidgets
                        //                                         .formattedStringDateTimeWithFormatIOS(
                        //                                             model.eventStart ??
                        //                                                 "",
                        //                                             "MM/dd/yyyy"),
                        //                                     textColor:
                        //                                         whiteColor,
                        //                                     fontWeight:
                        //                                         FontWeight.w500,
                        //                                     textSize: 10,
                        //                                   ),
                        //                                   CustomText(
                        //                                     text: CustomWidgets
                        //                                         .formattedStringDateTimeWithFormatIOS(
                        //                                             model.eventEnd ??
                        //                                                 "",
                        //                                             "MM/dd/yyyy"),
                        //                                     textColor:
                        //                                         whiteColor,
                        //                                     fontWeight:
                        //                                         FontWeight.w500,
                        //                                     textSize: 10,
                        //                                   ),
                        //                                 ],
                        //                               ),
                        //                             ],
                        //                           ))
                        //                         ],
                        //                       ),
                        //                       SizedBox(
                        //                         height: 1.h,
                        //                       ),
                        //                     ],
                        //                   ),
                        //                 ),
                        //               );
                        //             });
                        //       }),
                        //     )
                        //   ],
                        // )
                      ]))
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  commonList(int tabIndex) {
    return ListView.builder(
        shrinkWrap: true,
        itemCount: 6,
        itemBuilder: (context, index) {
          return InkWell(
            onTap: () {
              Get.toNamed(Routes.submittedEventDetailScreen);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                  color: index.isOdd
                      ? whiteColor.withAlpha(30)
                      : Colors.transparent,
                  border:
                      Border.all(color: whiteColor.withAlpha(30), width: 1.5),
                  borderRadius: BorderRadius.circular(5)),
              child: Row(
                children: [
                  Expanded(
                      child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomText(
                        text: "Event Name Here",
                        textColor: whiteColor,
                        fontWeight: FontWeight.w400,
                        textSize: 12,
                      ),
                      CustomText(
                        text: "Venue Name Here",
                        textColor: whiteColor,
                        fontWeight: FontWeight.w300,
                        textSize: 10,
                      ),
                    ],
                  )),
                  Expanded(
                      child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            text: "Start Date:",
                            textColor: whiteColor,
                            fontWeight: FontWeight.w300,
                            textSize: 9,
                          ),
                          CustomText(
                            text: "End Date:",
                            textColor: whiteColor,
                            fontWeight: FontWeight.w300,
                            textSize: 9,
                          ),
                        ],
                      ),
                      SizedBox(
                        width: 2.w,
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          CustomText(
                            text: "Jan 12, 2024",
                            textColor: whiteColor,
                            fontWeight: FontWeight.w500,
                            textSize: 10,
                          ),
                          CustomText(
                            text: "Jan 12, 2024",
                            textColor: whiteColor,
                            fontWeight: FontWeight.w500,
                            textSize: 10,
                          ),
                        ],
                      ),
                    ],
                  ))
                ],
              ),
            ),
          );
        });
  }
}
