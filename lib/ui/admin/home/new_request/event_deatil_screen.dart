import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/admin_user.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/event_logs_model.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/new_request_event_model.dart';
import 'package:showphaze/network/model/session_info_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/users/controller/user_admin_controller.dart';
import 'package:showphaze/ui/client_side/home/controller/submitted_event_controller.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_dropdown.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/phone_formatter.dart';
import 'package:sizer/sizer.dart';

import '../../../../widgets/colors.dart';
import '../../../../widgets/custom_button.dart';
import '../../../../widgets/custom_storke_btn.dart';
import '../../../../widgets/custom_text_field.dart';

class EventDetailScreen extends StatefulWidget {
  const EventDetailScreen({super.key});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabController;
  SubmittedEventsController submittedEventsController =
      Get.put(SubmittedEventsController());
  SubmitUserAdmin submittedUserAdminController = Get.put(SubmitUserAdmin());
  NewRequestDetailModel event = NewRequestDetailModel();
  Events eventData = Events();
  UserData selectedCoordinator = UserData();
  @override
  void initState() {
    eventData = Get.arguments as Events;
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      setState(() {});
    });
    submittedEventsController.hitGetActionRequiredDetailApi(eventData.sId ?? 0);
    submittedUserAdminController.hitGetAllCoordinatorsApi();
    submittedEventsController.hitGetRequestLogsApi(eventData.sId);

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
              Expanded(
                child: Column(
                  children: [
                    Container(
                      height: 5.5.h,
                      decoration: BoxDecoration(
                          border: Border.all(color: pinkColor, width: 2),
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
                              text: 'Event Log ',
                            ),
                          ]),
                    ),
                    SizedBox(
                      height: 2.h,
                    ),
                    Expanded(
                        child: TabBarView(
                            physics: const NeverScrollableScrollPhysics(),
                            controller: tabController,
                            children: [
                          pageEventDetail(),
                          pageEventLogs()
                          // ListView.builder(
                          //     shrinkWrap: true,
                          //     itemCount: 8,
                          //     itemBuilder: (context, index) {
                          //       return InkWell(
                          //         onTap: () {
                          //           // Get.toNamed(Routes.reportIssueScreen);
                          //         },
                          //         child: Container(
                          //           padding: const EdgeInsets.symmetric(
                          //               horizontal: 15, vertical: 15),
                          //           margin: const EdgeInsets.only(bottom: 10),
                          //           decoration: BoxDecoration(
                          //               color: index.isEven
                          //                   ? whiteColor.withAlpha(30)
                          //                   : Colors.transparent,
                          //               border: Border.all(
                          //                   color: whiteColor.withAlpha(30),
                          //                   width: 1.5),
                          //               borderRadius: BorderRadius.circular(5)),
                          //           child: Column(
                          //             crossAxisAlignment:
                          //                 CrossAxisAlignment.start,
                          //             children: [
                          //               CustomText(
                          //                 text: 'Log Title Here',
                          //                 textColor: whiteColor,
                          //                 fontWeight: FontWeight.w300,
                          //                 textSize: 10,
                          //               ),
                          //               CustomText(
                          //                 text:
                          //                     "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Phasellus sed libero sit amet urna hendrerit sollicitudin.",
                          //                 textColor: whiteColor,
                          //                 fontWeight: FontWeight.w300,
                          //                 textSize: 9,
                          //               ),
                          //               SizedBox(
                          //                 height: 1.h,
                          //               ),
                          //               Row(
                          //                 children: [
                          //                   CustomText(
                          //                     text: 'Muhammad Asad',
                          //                     textColor: greenColor,
                          //                     fontWeight: FontWeight.w300,
                          //                     textSize: 8,
                          //                   ),
                          //                   Expanded(
                          //                     child: Row(
                          //                       crossAxisAlignment:
                          //                           CrossAxisAlignment.start,
                          //                       mainAxisAlignment:
                          //                           MainAxisAlignment.end,
                          //                       children: [
                          //                         CustomText(
                          //                           text: 'Activity Time:  ',
                          //                           textColor: whiteColor
                          //                               .withAlpha(90),
                          //                           fontWeight: FontWeight.w300,
                          //                           textSize: 9,
                          //                         ),
                          //                         CustomText(
                          //                           text:
                          //                               '10:12 am jan 20, 2024',
                          //                           textAlign: TextAlign.end,
                          //                           textColor: whiteColor,
                          //                           fontWeight: FontWeight.w300,
                          //                           textSize: 9,
                          //                         ),
                          //                       ],
                          //                     ),
                          //                   ),
                          //                 ],
                          //               )
                          //             ],
                          //           ),
                          //         ),
                          //       );
                          //     }),
                        ]))
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  pageEventLogs() {
    return Obx(() {
      return (submittedEventsController.requestLogsList.isEmpty)
          ? Center(
              child: CustomText(
                text: "No Logs Found",
                textColor: whiteColor,
              ),
            )
          : ListView.builder(
              shrinkWrap: true,
              itemCount: submittedEventsController.requestLogsList.length,
              itemBuilder: (context, index) {
                EventLogsModel model =
                    submittedEventsController.requestLogsList[index];
                return Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                        color: index.isEven
                            ? whiteColor.withAlpha(30)
                            : Colors.transparent,
                        border: Border.all(
                            color: whiteColor.withAlpha(30), width: 1.5),
                        borderRadius: BorderRadius.circular(5)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          text: model.eventName ?? "",
                          textColor: whiteColor,
                          fontWeight: FontWeight.w300,
                          textSize: 12,
                        ),
                        CustomText(
                          text: model.description ?? "",
                          textColor: whiteColor,
                          fontWeight: FontWeight.w300,
                          textSize: 10,
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        Row(
                          children: [
                            CustomText(
                              text: model.actionByUserName ?? '',
                              textColor: greenColor,
                              fontWeight: FontWeight.w300,
                              textSize: 8,
                            ),
                            Expanded(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  CustomText(
                                    text: 'Activity Time:  ',
                                    textColor: whiteColor.withAlpha(90),
                                    fontWeight: FontWeight.w300,
                                    textSize: 9,
                                  ),
                                  CustomText(
                                    text: model.activityTime != null
                                        ? CustomWidgets
                                            .formattedStringDateTimeWithFormatIOSNotification(
                                                model.activityTime ?? "",
                                                "hh:mm a MM/dd/yyyy")
                                        : '10:12 am jan 20, 2024',
                                    textAlign: TextAlign.end,
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w300,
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
    });
  }

  pageEventDetail() {
    return Obx(() {
      event = submittedEventsController.newRequestDetailModel.value;
      EventData eventData = event.eventData ?? EventData();
      ContactInformationData contactInformationData =
          event.contactInformationData ?? ContactInformationData();
      List<SessionData> sessionData = event.sessionData ?? [];
      List<UserData> getAllAdminCoordinatorsList =
          submittedUserAdminController.getAllAdminCoordinatorsList;
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CoordinatorDropdownButton(
                selectedItems: event.coordinatorData ?? [], // Add this line
                heading: "Assign Coordinator",
                items: getAllAdminCoordinatorsList
                    .map((e) => CoordinatorData(
                          fullName: e.fullName,
                          sId: e.sId,
                        ))
                    .toList(),
                onDeleted: (value) {
                  setState(() {});
                  WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
                    CustomWidgets.showLoader();
                  });
                  DioClient()
                      .patch("${ApiUrls.removeCoordinator}/${eventData.sId}", {
                    "coordinatorId": value,
                  }).then((value) {
                    Get.back();
                    if (value != null) {
                      var response =
                          SingleResponse<NewRequestDetailModel>.fromJson(
                        value.data,
                        (json) => NewRequestDetailModel.fromJson(json),
                      );
                      if (response.success ?? false) {
                        // CustomWidgets.successSnackBar(
                        //     content: response.message.toString());
                        submittedEventsController
                            .hitGetActionRequiredDetailApi(eventData.sId ?? 0);
                      } else {
                        CustomWidgets.errorSnackBar(
                            content: response.message.toString());
                      }
                    }
                  });
                },
                onChanged: (value) {
                  selectedCoordinator = getAllAdminCoordinatorsList
                      .firstWhere((element) => element.sId == value);
                  log("Selected Coordinator: ${selectedCoordinator.fullName}");
                  setState(() {});
                  WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
                    CustomWidgets.showLoader();
                  });
                  DioClient()
                      .patch("${ApiUrls.assignCoordinator}/${eventData.sId}", {
                    "assignCoordinatorId": selectedCoordinator.sId,
                  }).then((value) {
                    Get.back();
                    if (value != null) {
                      var response =
                          SingleResponse<NewRequestDetailModel>.fromJson(
                        value.data,
                        (json) => NewRequestDetailModel.fromJson(json),
                      );
                      if (response.success ?? false) {
                        // CustomWidgets.successSnackBar(
                        //     content: response.message.toString());
                        submittedEventsController
                            .hitGetActionRequiredDetailApi(eventData.sId ?? 0);
                      } else {
                        CustomWidgets.errorSnackBar(
                            content: response.message.toString());
                      }
                    }
                  });
                }),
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
                  border: Border.all(color: pinkColor),
                  borderRadius: BorderRadius.circular(5)),
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    text: "Event Name:",
                    textColor: pinkColor,
                    textSize: 11,
                  ),
                  CustomText(
                    text: eventData.eventName ?? "",
                    textColor: whiteColor,
                    textSize: 12,
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  Row(
                    children: [
                      Expanded(
                          child: Row(
                        children: [
                          CustomText(
                            text: "Date Start: ",
                            textColor: pinkColor,
                            textSize: 11,
                          ),
                          CustomText(
                            text: CustomWidgets.formattedStringDates(
                                eventData.eventStart ?? ""),
                            textColor: whiteColor,
                            textSize: 12,
                          ),
                        ],
                      )),
                      Expanded(
                          child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          CustomText(
                            text: "Date Ends: ",
                            textColor: pinkColor,
                            textSize: 11,
                          ),
                          CustomText(
                            text: CustomWidgets.formattedStringDates(
                                eventData.eventEnd ?? ""),
                            textColor: whiteColor,
                            textSize: 12,
                          ),
                        ],
                      ))
                    ],
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  CustomText(
                    text: "Venue Address: ",
                    textColor: pinkColor,
                    textSize: 11,
                  ),
                  CustomText(
                    text:
                        "${eventData.eventVenue}, ${eventData.location ?? ""}",
                    textColor: whiteColor,
                    textSize: 12,
                  ),
                  SizedBox(
                    height: 0.5.h,
                  )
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
                  border: Border.all(color: pinkColor),
                  borderRadius: BorderRadius.circular(5)),
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomText(
                        text: "Full Name: ",
                        textColor: pinkColor,
                        textSize: 11,
                      ),
                      Expanded(
                        child: CustomText(
                          text:
                              "${contactInformationData.firstName ?? ""} ${contactInformationData.lastName ?? ""}",
                          textColor: whiteColor,
                          textSize: 12,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  Row(
                    children: [
                      CustomText(
                        text: "Phone: ",
                        textColor: pinkColor,
                        textSize: 11,
                      ),
                      Expanded(
                        child: CustomText(
                          text: CustomWidgets.formatMobileNumber(
                              contactInformationData.mobile ?? ""),
                          textColor: whiteColor,
                          textSize: 12,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  Row(
                    children: [
                      CustomText(
                        text: "Email: ",
                        textColor: pinkColor,
                        textSize: 11,
                      ),
                      Expanded(
                        child: CustomText(
                          text: contactInformationData.email ?? "",
                          textColor: whiteColor,
                          textSize: 12,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomText(
                        text: "Company Name: ",
                        textColor: pinkColor,
                        textSize: 12,
                      ),
                      CustomText(
                        text: contactInformationData.company ?? "",
                        textColor: whiteColor,
                        textSize: 12,
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 1.h,
            ),
            Center(
              child: CustomText(
                text: "Sessions",
                textColor: whiteColor,
                textSize: 15,
              ),
            ),
            SizedBox(
              height: 0.5.h,
            ),
            ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: sessionData.length,
                itemBuilder: (context, index) {
                  SessionData session = sessionData[index];
                  return InkWell(
                    onTap: () {
                      Get.toNamed(
                        Routes.adminPositionScreen,
                        arguments: {
                          'startDate': session.sessionStart,
                          'endDate': session.sessionEnd,
                          "id": session.sId,
                        },
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(15),
                      margin: const EdgeInsets.only(bottom: 15),
                      decoration: BoxDecoration(
                          border: Border.all(color: pinkColor),
                          borderRadius: BorderRadius.circular(5)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CustomText(
                                text: session.sessionName ?? "",
                                textColor: whiteColor,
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
                                    "${session.positionsCount ?? ""} Positions",
                                textColor: pinkColor,
                                fontWeight: FontWeight.w300,
                                textSize: 12,
                              ),
                            ],
                          ),
                          SizedBox(
                            height: 1.h,
                          ),
                          CustomText(
                            text:
                                "Start from ${CustomWidgets.formattedStringDateMonYyyy(session.sessionStart ?? '')} - Ends at ${CustomWidgets.formattedStringDateMonYyyy(session.sessionEnd ?? '')}",
                            textColor: whiteColor,
                            fontWeight: FontWeight.w300,
                            textSize: 10,
                          ),
                          SizedBox(
                            height: 1.5.h,
                          ),
                          Row(
                            children: [
                              InkWell(
                                onTap: () {
                                  _showEditDialog(session, session.sessionStart,
                                      session.sessionEnd);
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
                                  _showDialog();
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
                  );
                })
          ],
        ),
      );
    });
  }

  void _showDialog() {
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
                          onTap: () {}, color: redColor, title: "Delete")),
                  SizedBox(
                    width: 4.w,
                  ),
                  Expanded(
                      child: CustomStrokeBtn(onTap: () {}, title: "Cancel"))
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  TextEditingController sessionNameEditController = TextEditingController();
  TextEditingController sessionStartDateEditController =
      TextEditingController();
  TextEditingController sessionEndDateEditController = TextEditingController();
  TextEditingController sessionPointOfContactEditController =
      TextEditingController();
  TextEditingController sessionContactPhoneEditController =
      TextEditingController();
  TextEditingController sessionCheckInLocationEditController =
      TextEditingController();

  void _showEditDialog(SessionData model, startDate, endDates) {
    sessionNameEditController.text = model.sessionName ?? "";
    sessionStartDateEditController.text =
        CustomWidgets.formattedStringDateYy(model.sessionStart ?? "");
    sessionEndDateEditController.text =
        CustomWidgets.formattedStringDateYy(model.sessionEnd ?? "");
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
                            context, true, startDate, endDates);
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
                            context, false, startDate, endDates);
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
                  maxLength: 12,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    PhoneNumberFormatter(),
                  ],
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

  hitUpdateSessionApi(SessionData model) async {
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
    if (sessionContactPhoneEditController.text.trim().isNotEmpty) {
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

    String startDate = DateFormat('yyyy-MM-dd').format(DateFormat('MM/dd/yyyy')
        .parse(sessionStartDateEditController.text.trim()));
    String endDate = DateFormat('yyyy-MM-dd').format(DateFormat('MM/dd/yyyy')
        .parse(sessionEndDateEditController.text.trim()));

    var map = {
      "sessionName": sessionNameEditController.text.trim(),
      "sessionStart": startDate.replaceAll("/", "-"),
      "sessionEnd": endDate.replaceAll("/", "-"),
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
    Future<void> _selectDateEditSession(
        BuildContext context, bool fromDate, startDate, endDates) async {
      final DateTime? picked = await showDatePicker(
          context: context,
          initialDate: parseDateTime(startDate.toString()),
          firstDate: parseDateTime(startDate.toString()),
          lastDate: parseDateTime(endDates.toString()));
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

  parseDateTime(String? dateTimeString) {
    if (dateTimeString == null || dateTimeString.isEmpty) {
      return null; // Return null if the input is null or empty
    }

    try {
      return DateTime.parse(dateTimeString);
    } catch (e) {
      // Handle parsing errors, e.g., log the error or return null
      log('Error parsing date: $e');
      return null;
    }
  }

  Widget coordinatorsChips(final List<CoordinatorData> coordinators) {
    return Wrap(
      spacing: 8.0,
      runSpacing: 4.0,
      children: coordinators
          .map((role) => Chip(
                label: Text(
                  role.fullName ?? "",
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
                backgroundColor: pinkColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                      50), // Adjust to make the chip cylindrical
                ),
              ))
          .toList(),
    );
  }
}

class CoordinatorDropdownButton extends StatelessWidget {
  final List<CoordinatorData> items;
  final List<CoordinatorData>? selectedItems;
  final String? heading;
  final ValueChanged<String?> onChanged;
  final ValueChanged<String?> onDeleted;

  const CoordinatorDropdownButton({
    super.key,
    required this.items,
    this.selectedItems,
    required this.onChanged,
    required this.onDeleted,
    this.heading,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Visibility(
          visible: (heading ?? "").isNotEmpty,
          child: Text(
            heading ?? "",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w300,
              fontSize: 12.sp,
            ),
          ),
        ),
        SizedBox(height: (heading ?? "").isNotEmpty ? .5.h : 0),
        Stack(
          children: [
            Container(
              height: 6.h,
              width: MediaQuery.of(context).orientation == Orientation.portrait
                  ? MediaQuery.of(context).size.width
                  : MediaQuery.of(context).size.width * 0.8,
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                border: Border.all(color: whiteColor, width: 0.8),
                borderRadius: BorderRadius.circular(5),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton(
                  selectedItemBuilder: (context) {
                    return selectedItems?.map((CoordinatorData value) {
                          return Chip(
                            label: Text(
                              value.fullName ?? "",
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 12),
                            ),
                            backgroundColor: pinkColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                  50), // Adjust to make the chip cylindrical
                            ),
                          );
                        }).toList() ??
                        [];
                  },
                  hint: (selectedItems?.isEmpty ?? true)
                      ? Text(
                          "Select Coordinator",
                          style: TextStyle(
                            fontSize: isTab() ? 8.sp : 12.sp,
                            fontWeight: FontWeight.w500,
                            color: lightWhiteColor,
                          ),
                        )
                      : null,
                  icon: const Icon(Icons.keyboard_arrow_down,
                      color: Colors.transparent),
                  iconEnabledColor: Colors.transparent,
                  isExpanded: true,
                  isDense: true,
                  dropdownColor: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  items: items.map((CoordinatorData value) {
                    return DropdownMenuItem<String>(
                      value: value.sId,
                      child: Text(
                        value.fullName ?? "",
                        style: TextStyle(
                          fontSize: isTab() ? 8.sp : 11.sp,
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: onChanged,
                ),
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              left: 2.w,
              child: Wrap(
                spacing: 8.0,
                runSpacing: 4.0,
                children: selectedItems
                        ?.map(
                          (role) => GestureDetector(
                            onTap: () {
                              selectedItems?.remove(role);
                              onDeleted(role.sId);
                            },
                            child: Chip(
                              label: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    role.fullName ?? "",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(
                                    width: 4,
                                  ),
                                  const Icon(
                                    Icons.close,
                                    color: whiteColor,
                                    size: 15,
                                  ),
                                ],
                              ),
                              backgroundColor: pinkColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                    50), // Adjust to make the chip cylindrical
                              ),
                            ),
                          ),
                        )
                        .toList() ??
                    [],
              ),
            ),
            Positioned.fill(
              child: Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: EdgeInsets.only(right: 10),
                  child: GestureDetector(
                    onTap: () {},
                    child: const Icon(
                      Icons.keyboard_arrow_down_sharp,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            )
          ],
        ),
      ],
    );
  }
}
