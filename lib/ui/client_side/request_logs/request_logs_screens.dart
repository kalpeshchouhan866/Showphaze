import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/event_logs_model.dart';
import 'package:showphaze/ui/client_side/home/controller/submitted_event_controller.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/common_heading.dart';
import 'package:showphaze/widgets/custom_model_event_dropdown.dart';
import 'package:sizer/sizer.dart';

import '../../../widgets/colors.dart';
import '../../../widgets/custom_text.dart';
import '../../../widgets/custom_widgets.dart';

class RequestLogsScreen extends StatefulWidget {
  const RequestLogsScreen({super.key});

  @override
  State<RequestLogsScreen> createState() => _RequestLogsScreenState();
}

class _RequestLogsScreenState extends State<RequestLogsScreen> {
  final submittedEventsController = Get.put(SubmittedEventsController());
  OnboardingController onboardingController = Get.put(OnboardingController());

  bool isSelectEvent = false;
  @override
  void initState() {
    Future.wait<void>([
      submittedEventsController.hitGetEventDropDownLogsApi(),
      onboardingController.updateUserProfile()
    ]).then((value) {
      setState(() {});
    }).catchError((onError) {
      log("Error: $onError");
    });
    submittedEventsController.requestLogsList.clear();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.transparent,
        appBar: CustomWidgets.noAppBar(),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: RefreshIndicator(
            backgroundColor: pinkColor,
            color: whiteColor,
            onRefresh: () async {
              if (submittedEventsController.selectedId.value.isNotEmpty) {
                await submittedEventsController.hitGetRequestLogsApi(
                    submittedEventsController.selectedId.value);
              } else {
                await submittedEventsController.hitGetEventDropDownLogsApi();
              }
            },
            child: Column(
              children: [
                CommonHeading(),
                SizedBox(
                  height: 1.h,
                ),
                CustomSearchableEventDropdown(
                  items: submittedEventsController.allEventsOfClient,
                  onChanged: (value) {
                    setState(() {
                      isSelectEvent = true;
                    });
                    submittedEventsController.allEventsOfClientData.value =
                        value;
                    submittedEventsController.selectedId.value = value.sId!;
                    // clear the list
                    submittedEventsController.requestLogsList.clear();
                    submittedEventsController.hitGetRequestLogsApi(value.sId);
                  },
                ),
                /*CustomDropdownButton(
                  items: [],
                  onChanged: (value) {},
                  selectedValue: "Event Name (Venue)",
                ),*/
                SizedBox(
                  height: 2.h,
                ),
                // CustomTextField(
                //   controller: TextEditingController(),
                //   hintText: "Type here to search any log...",
                //   prefixIcon: "assets/images/ic_search.png",
                // ),
                // SizedBox(
                //   height: 1.h,
                // ),
                Expanded(
                  child: Obx(() {
                    return (submittedEventsController.requestLogsList.isEmpty)
                        ? Center(
                            child: CustomText(
                              text: isSelectEvent
                                  ? "No Logs found for this Event"
                                  : "Please Select Event",
                              textColor: whiteColor,
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            itemCount: submittedEventsController
                                .requestLogsList.length,
                            itemBuilder: (context, index) {
                              EventLogsModel model = submittedEventsController
                                  .requestLogsList[index];
                              return Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 5),
                                  margin: const EdgeInsets.only(bottom: 10),
                                  decoration: BoxDecoration(
                                      color: index.isEven
                                          ? whiteColor.withAlpha(30)
                                          : Colors.transparent,
                                      border: Border.all(
                                          color: whiteColor.withAlpha(30),
                                          width: 1.5),
                                      borderRadius: BorderRadius.circular(5)),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                          Expanded(
                                            child: Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                CustomText(
                                                  text: 'Activity Time:  ',
                                                  textColor:
                                                      whiteColor.withAlpha(90),
                                                  fontWeight: FontWeight.w300,
                                                  textSize: 9,
                                                ),
                                                CustomText(
                                                  text: model.activityTime !=
                                                          null
                                                      ? CustomWidgets
                                                          .utcToTimezoneWithDate(
                                                              model.activityTime ??
                                                                  "",
                                                              model.eventTimeZone ?? 
                                                                  "")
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
                  }),
                )
              ],
            ),
          ),
        ));
  }
}
