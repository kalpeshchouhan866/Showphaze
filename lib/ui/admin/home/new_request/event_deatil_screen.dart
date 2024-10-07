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
import 'package:showphaze/ui/admin/widget/new_request_event_detail_tab.dart';
import 'package:showphaze/ui/admin/widget/new_request_resource_tab.dart';
import 'package:showphaze/ui/client_side/home/controller/submitted_event_controller.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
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
    with TickerProviderStateMixin {
  late TabController tabController, tabController1;
  SubmittedEventsController submittedEventsController =
      Get.put(SubmittedEventsController());

  SubmitUserAdmin submittedUserAdminController = Get.put(SubmitUserAdmin());
  NewRequestDetailModel event = NewRequestDetailModel();
  Events eventData = Events();
  

  
  UserData selectedCoordinator = UserData();
  @override
  void initState() {
    eventData = Get.arguments as Events;
    tabController = TabController(length: 3, vsync: this);
    tabController.addListener(() {
      setState(() {});
    });
    tabController1 = TabController(length: 2, vsync: this);
    tabController1.addListener(() {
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
                              text: 'Resources',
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
                              NewRequestResourceTab(tabController1: tabController1,submittedEventsController: submittedEventsController, eventData: eventData,),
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
      return NewRequestEventDetailTab(getAllAdminCoordinatorsList: getAllAdminCoordinatorsList, event: event, eventData: eventData, contactInformationData: contactInformationData, sessionData: sessionData, submittedEventsController: submittedEventsController, selectedCoordinator: selectedCoordinator);
    });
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
                  padding: const EdgeInsets.only(right: 10),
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
