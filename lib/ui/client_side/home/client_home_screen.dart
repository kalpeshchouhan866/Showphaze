import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/event_estimate_model.dart';
import 'package:showphaze/network/model/new_request_event_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/ui/client_side/edit_event/action_request_edit_event.dart';
import 'package:showphaze/ui/client_side/edit_event/edit_event.dart';
import 'package:showphaze/ui/client_side/edit_event/event_edit_event.dart';
import 'package:showphaze/ui/client_side/home/controller/submitted_event_controller.dart';
import 'package:showphaze/ui/create_event/build_your_event_screen_loggedin.dart';
import 'package:showphaze/widgets/common_heading.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import 'package:super_tooltip/super_tooltip.dart';
import '../../../widgets/colors.dart';
import '../../../widgets/custom_text.dart';

class ClientHomeScreen extends StatefulWidget {
  int? tabIndex;
  ClientHomeScreen({super.key, this.tabIndex});

  @override
  State<ClientHomeScreen> createState() => _ClientHomeScreenState();
}

class _ClientHomeScreenState extends State<ClientHomeScreen>
    with TickerProviderStateMixin {
  // Map to store controllers for each item
  final Map<int, SuperTooltipController> _controllers = {};
  late TabController tabController;
  final submittedEventsController = Get.put(SubmittedEventsController());

  /// Event Contact Controller.
  final nameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final numberController = TextEditingController();
  final companyController = TextEditingController();

  /// Event Edit Controller
  final eventNameController = TextEditingController();
  final startDateController = TextEditingController();
  final endDateController = TextEditingController();
  final venueController = TextEditingController();
  final poNumberController = TextEditingController();
  final venueAddress1Controller = TextEditingController();
  final venueAddress2Controller = TextEditingController();
  final venueCityController = TextEditingController();
  final venueStateController = TextEditingController();
  final venueZipCodeController = TextEditingController();

  bool? isCreateEvent = false;

  @override
  void initState() {
    tabController = TabController(length: 3, vsync: this);
    tabController.addListener(() {
      setState(() {});
    });
    log('tabIndex: ${widget.tabIndex}');
    submittedEventsController.hitGetNewRequestApi();
    if (widget.tabIndex != null) {
      tabController.index = widget.tabIndex ?? 0;
      if (widget.tabIndex == 0) {
        submittedEventsController.hitGetNewRequestApi();
      }
      if (widget.tabIndex == 1) {
        submittedEventsController.hitGetActionRequiredApi();
      }
      if (widget.tabIndex == 2) {
        submittedEventsController.hitGetEventsApi();
      }
    } else {
      submittedEventsController.hitGetNewRequestApi();
    }

    isCreateEvent = Get.arguments?["isFromBuildEvent"] ?? false;
    log("isCreateEvent: $isCreateEvent");
    super.initState();
  }

  @override
  void dispose() {
    // Dispose all controllers when the widget is disposed
    _controllers.forEach((_, controller) => controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return (isCreateEvent ?? false)
        ? BuildYourEventScreenLoggedin(onBackTap: () {
            setState(() {
              isCreateEvent = false;
            });
          })
        : Scaffold(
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
                                  submittedEventsController
                                      .hitGetNewRequestApi();
                                }
                                if (index == 1) {
                                  submittedEventsController
                                      .hitGetActionRequiredApi();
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
                                Tab(
                                  text: 'Event',
                                ),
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
                                            .newRequestSearchEnable
                                            .value = true;
                                        submittedEventsController
                                            .hitGetNewRequestSearchApi(
                                                value ?? "");
                                      } else {
                                        submittedEventsController
                                            .newRequestSearchEnable
                                            .value = false;
                                      }
                                      return null;
                                    },
                                    onChanged: (value) {
                                      if ((value ?? "").isNotEmpty) {
                                      } else {
                                        submittedEventsController
                                            .newRequestSearchEnable
                                            .value = false;
                                      }
                                      return null;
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
                                              submittedEventsController.eventId
                                                  .value = model.sId ?? "";
                                              Get.toNamed(Routes
                                                  .submittedEventDetailScreen);
                                            },
                                            onLongPress: () {
                                              submittedEventsController.eventId
                                                  .value = model.sId ?? "";
                                              _showDialogNewRequest(
                                                  model, index, 1);
                                            },
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 10),
                                              margin: const EdgeInsets.only(
                                                  bottom: 10),
                                              decoration: BoxDecoration(
                                                  color: index.isOdd
                                                      ? whiteColor.withAlpha(30)
                                                      : Colors.transparent,
                                                  border: Border.all(
                                                      color: whiteColor
                                                          .withAlpha(30),
                                                      width: 1.5),
                                                  borderRadius:
                                                      BorderRadius.circular(5)),
                                              child: Row(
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
                                                            FontWeight.w400,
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
                                                            textSize: 9,
                                                          ),
                                                          CustomText(
                                                            text: "End Date:",
                                                            textColor:
                                                                whiteColor,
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
                                                              "MM/dd/yyyy",
                                                            ),
                                                            textColor:
                                                                whiteColor,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            textSize: 10,
                                                          ),
                                                          CustomText(
                                                            text: CustomWidgets
                                                                .formattedStringDateTimeWithFormatIOS(
                                                              model.eventEnd ??
                                                                  "",
                                                              "MM/dd/yyyy",
                                                            ),
                                                            textColor:
                                                                whiteColor,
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
                                  CustomStrokeBtn(
                                      onTap: () {
                                        setState(() {
                                          isCreateEvent = true;
                                        });
                                      },
                                      title: "Create Event"),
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
                                            .actionRequiredSearchEnable
                                            .value = true;
                                        submittedEventsController
                                            .hitGetActionRequiredSearchApi(
                                                value ?? "");
                                      } else {
                                        submittedEventsController
                                            .actionRequiredSearchEnable
                                            .value = false;
                                      }
                                      return null;
                                    },
                                    onChanged: (value) {
                                      if ((value ?? "").isNotEmpty) {
                                      } else {
                                        submittedEventsController
                                            .actionRequiredSearchEnable
                                            .value = false;
                                      }
                                      return null;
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
                                                  .actionRequiredSearchEnable
                                                  .value
                                              ? submittedEventsController
                                                  .actionRequiredSearchList
                                              : submittedEventsController
                                                  .actionRequiredList;
                                      return ListView.builder(
                                          shrinkWrap: true,
                                          itemCount: actionRequiredList.length,
                                          itemBuilder: (context, index) {
                                            // Get or create the controller for the current index
                                            if (!_controllers
                                                .containsKey(index)) {
                                              _controllers[index] =
                                                  SuperTooltipController();
                                            }
                                            final SuperTooltipController
                                                _controller =
                                                _controllers[index]!;
                                            EventsEstimate model =
                                                actionRequiredList[index];
                                            return InkWell(
                                              onTap: () {
                                                submittedEventsController
                                                    .eventId
                                                    .value = model.sId ?? "";

                                                Get.toNamed(
                                                    Routes
                                                        .actionRequireDetailScreen,
                                                    arguments: model.sId ?? "");
                                              },
                                              onLongPress: () {
                                                submittedEventsController
                                                    .eventId
                                                    .value = model.sId ?? "";
                                                _showDialogActionRequest(
                                                    model, index, 1);
                                              },
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: 10),
                                                margin: const EdgeInsets.only(
                                                    bottom: 10),
                                                decoration: BoxDecoration(
                                                    color: index.isOdd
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
                                                              text: model
                                                                      .eventName ??
                                                                  "",
                                                              textColor:
                                                                  whiteColor,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w300,
                                                              textSize: 12,
                                                            ),
                                                            CustomText(
                                                              text:
                                                                  model.venue ??
                                                                      "",
                                                              textColor:
                                                                  whiteColor,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w300,
                                                              textSize: 10,
                                                            ),
                                                          ],
                                                        )),
                                                        Expanded(
                                                            child: Row(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .end,
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .end,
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
                                                                  text:
                                                                      "Start Date:",
                                                                  textColor:
                                                                      whiteColor,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w300,
                                                                  textSize: 8,
                                                                ),
                                                                CustomText(
                                                                  text:
                                                                      "End Date:",
                                                                  textColor:
                                                                      whiteColor,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w300,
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
                                                                    "MM/dd/yyyy",
                                                                  ),
                                                                  textColor:
                                                                      whiteColor,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                  textSize: 10,
                                                                ),
                                                                CustomText(
                                                                  text: CustomWidgets
                                                                      .formattedStringDateTimeWithFormatIOS(
                                                                    model.eventEnd ??
                                                                        "",
                                                                    "MM/dd/yyyy",
                                                                  ),
                                                                  textColor:
                                                                      whiteColor,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                  textSize: 10,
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
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        /*GestureDetector(
                                                        onTap: () async {
                                                          // Hide all other tooltips
                                                          _controllers.forEach((key, controller) {
                                                            if (key != index && controller.isVisible) {
                                                              controller.hideTooltip();
                                                            }
                                                          });
                                                          // Show or hide the tooltip for the current item
                                                          if (_controller.isVisible) {
                                                            _controller.hideTooltip();
                                                          } else {
                                                            _controller.showTooltip();
                                                          }
                                                        },
                                                        child: SuperTooltip(
                                                          showBarrier: true,
                                                          controller: _controller,
                                                          popupDirection: TooltipDirection.down,
                                                          backgroundColor: const Color(0xff2f2d2f),
                                                          left: 30,
                                                          right: 30,
                                                          arrowTipDistance: 15.0,
                                                          arrowBaseWidth: 20.0,
                                                          arrowLength: 20.0,
                                                          borderWidth: 2.0,
                                                          constraints: const BoxConstraints(
                                                            minHeight: 0.0,
                                                            maxHeight: 100,
                                                            minWidth: 0.0,
                                                            maxWidth: 100,
                                                          ),
                                                          touchThroughAreaShape: ClipAreaShape.rectangle,
                                                          touchThroughAreaCornerRadius: 30,
                                                          barrierColor: const Color.fromARGB(26, 47, 45, 47),
                                                          content: const Text(
                                                            "Review & Approve Estimate \nLorem ipsum dolor sit amet, consetetur sadipscing elitr,",
                                                            softWrap: true,
                                                            style: TextStyle(
                                                              color: Colors
                                                                  .white,
                                                            ),
                                                          ),
                                                          child: const Image(
                                                            image: AssetImage(
                                                                "assets/images/ic_info.png"),
                                                            height: 24.0, // Adjust according to your design
                                                          ),
                                                        ),
                                                      ),*/
                                                        CustomText(
                                                          text:
                                                              "Review & Approve Estimate",
                                                          textColor: whiteColor,
                                                          fontWeight:
                                                              FontWeight.w400,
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
                                  ),
                                  CustomStrokeBtn(
                                      onTap: () {
                                        setState(() {
                                          isCreateEvent = true;
                                        });
                                      },
                                      title: "Create Event"),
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
                                            .eventsSearchEnable.value = true;
                                        submittedEventsController
                                            .hitGetEventsSearchApi(value ?? "");
                                      } else {
                                        submittedEventsController
                                            .eventsSearchEnable.value = false;
                                      }
                                      return null;
                                    },
                                    onChanged: (value) {
                                      if ((value ?? "").isNotEmpty) {
                                      } else {
                                        submittedEventsController
                                            .eventsSearchEnable.value = false;
                                      }
                                      return null;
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
                                      List<EventsEstimate> eventsList =
                                          submittedEventsController
                                                  .eventsSearchEnable.value
                                              ? submittedEventsController
                                                  .eventsSearchList
                                              : submittedEventsController
                                                  .eventsList;
                                      return ListView.builder(
                                          shrinkWrap: true,
                                          itemCount: eventsList.length,
                                          itemBuilder: (context, index) {
                                            EventsEstimate model =
                                                submittedEventsController
                                                    .eventsList[index];
                                            return InkWell(
                                              onTap: () {
                                                submittedEventsController
                                                    .eventId
                                                    .value = model.sId ?? "";
                                                Get.toNamed(
                                                    Routes
                                                        .clientEventDetailScreen,
                                                    arguments: model.sId);
                                              },
                                              onLongPress: () {
                                                submittedEventsController
                                                    .eventId
                                                    .value = model.sId ?? "";
                                                _showDialogEvent(
                                                    model, index, 3);
                                              },
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: 10),
                                                margin: const EdgeInsets.only(
                                                    bottom: 10),
                                                decoration: BoxDecoration(
                                                    color: index.isOdd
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
                                                              text: model
                                                                      .eventName ??
                                                                  "",
                                                              textColor:
                                                                  whiteColor,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w300,
                                                              textSize: 12,
                                                            ),
                                                            CustomText(
                                                              text:
                                                                  model.venue ??
                                                                      "",
                                                              textColor:
                                                                  whiteColor,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w300,
                                                              textSize: 10,
                                                            ),
                                                          ],
                                                        )),
                                                        Expanded(
                                                            child: Row(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .end,
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .end,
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
                                                                  text:
                                                                      "Start Date:",
                                                                  textColor:
                                                                      whiteColor,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w300,
                                                                  textSize: 9,
                                                                ),
                                                                CustomText(
                                                                  text:
                                                                      "End Date:",
                                                                  textColor:
                                                                      whiteColor,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w300,
                                                                  textSize: 9,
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
                                                                      FontWeight
                                                                          .w500,
                                                                  textSize: 10,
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
                                                                      FontWeight
                                                                          .w500,
                                                                  textSize: 10,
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
                                                  ],
                                                ),
                                              ),
                                            );
                                          });
                                    }),
                                  ),
                                  CustomStrokeBtn(
                                      onTap: () {
                                        setState(() {
                                          isCreateEvent = true;
                                        });
                                      },
                                      title: "Create Event"),
                                  SizedBox(
                                    height: 1.h,
                                  ),
                                ],
                              )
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

  void _showDialogNewRequest(Events eventModel, int index, dynamic dialog) {
    showDialog(
      context: Get.context!,
      builder: (_) => EventDialogNewRequest(
          eventModel: eventModel, index: index, dialog: dialog),
    );
  }

  void _showDialogActionRequest(
      EventsEstimate eventModel, int index, dynamic dialog) {
    showDialog(
      context: Get.context!,
      builder: (_) => DialogEventActionRequired(
          eventModel: eventModel, index: index, dialog: dialog),
    );
  }

  void _showDialogEvent(EventsEstimate eventModel, int index, dynamic dialog) {
    showDialog(
      context: Get.context!,
      builder: (_) => EventDialogEvent(
          eventModel: eventModel, index: index, dialog: dialog),
    );
  }
}
