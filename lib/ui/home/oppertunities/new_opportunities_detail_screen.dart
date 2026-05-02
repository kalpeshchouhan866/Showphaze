import 'package:flutter/material.dart';
import 'package:showphaze/ui/home/controller/opportunity_controller.dart';
import 'package:showphaze/ui/home/oppertunities/opportunities_detail_screen.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import 'package:get/get.dart';

class NewOpportunitiesDetailScreen extends StatefulWidget {
  const NewOpportunitiesDetailScreen({super.key});

  @override
  State<NewOpportunitiesDetailScreen> createState() =>
      _NewOpportunitiesDetailScreenState();
}

class _NewOpportunitiesDetailScreenState
    extends State<NewOpportunitiesDetailScreen> {
  final opportunityController = Get.put(OpportunityController());
  Map<String, dynamic> arguments = Get.arguments;

  String? eventId;
  String? sessionId;
  String? eventName;
  Map<String, String?>? eventLocation;
  String? lat;
  String? long;
  int? expandedIndex;
  @override
  void initState() {
    eventId = arguments['eventId'] as String?;
    sessionId = arguments['sessionId'] as String?;
    eventName = arguments['eventName'] as String?;
    eventLocation = arguments['eventLocation'] as Map<String, String?>?;
    lat = arguments['lat'] as String?;
    long = arguments['long'] as String?;
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      opportunityController.getOpportunitiesDetailApi(
          eventId: eventId ?? "", sessionId: sessionId ?? "");
    });
    super.initState();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    opportunityController.updateUserProfile();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: CustomWidgets.noAppBar(),
        backgroundColor: blackColor,
        body: CustomBackgroundContainer(
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              children: [
                CommonToolBar(),
                SizedBox(
                  height: 2.h,
                ),
                Obx(() {
                  opportunityController.isAllOpportunityApplied.value =
                      opportunityController.opportunitiesDetailList
                          .every((data) {
                    return data.contractors!.every((opportunity) {
                      return opportunity.response?.applied == true ||
                          opportunity.response?.declined == true;
                    });
                  });

                  return Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 15, vertical: 15),
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                                border: Border.all(
                                    color: whiteColor.withAlpha(30),
                                    width: 1.5),
                                borderRadius: BorderRadius.circular(5)),
                            child: Column(
                              children: [
                                CustomText(
                                  text: "Event Name: $eventName",
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.w400,
                                ),
                                CustomText(
                                  text: opportunityController
                                          .opportunitiesDetailList.isNotEmpty
                                      ? "Session: ${opportunityController.opportunitiesDetailList.first.sessionName ?? ""}"
                                      : "Session: ",
                                  textColor: whiteColor,
                                  textSize: 12,
                                  fontWeight: FontWeight.w400,
                                ),
                                CustomText(
                                  text:
                                      "Coordinators: ${opportunityController.opportunitiesDetailList.map((e) {
                                            return e.coordinator
                                                ?.map((data) =>
                                                    "${data.fullName} - (${CustomWidgets.formatMobileNumber(data.mobile)})")
                                                .toSet()
                                                .join(', ');
                                          }).toSet().join(' | ')}",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: 2.h,
                          ),
                          ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: opportunityController
                                  .opportunitiesDetailList.length,
                              itemBuilder: (BuildContext context, int index) {
                                final opportunitiesModel = opportunityController
                                    .opportunitiesDetailList[index];
                                final response = opportunitiesModel
                                    .contractors?.first.response;
                                String? contResponse;
                                Color contResponseColor = dimGray;
                                Color contResponseTextColor = whiteColor;
                                if (response?.applied ?? false) {
                                  contResponse = "Applied";
                                  contResponseTextColor = greenColor;
                                  contResponseColor = dimGray;
                                } else if (response?.declined ?? false) {
                                  contResponse = "Declined";
                                  contResponseTextColor = whiteColor;
                                  contResponseColor = redColor;
                                } else {
                                  contResponse = "Not Responded";
                                  contResponseColor = dimGray;
                                  contResponseTextColor = whiteColor;
                                }
                                final isExpanded = expandedIndex == index;

                                return Column(
                                  children: [
                                    InkWell(
                                      onTap: () {
                                        setState(() {
                                          expandedIndex =
                                              isExpanded ? null : index;
                                        });
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                            color: darkGreen,
                                            border: Border.all(
                                                color: whiteColor, width: 0.5),
                                            borderRadius:
                                                BorderRadius.circular(8)),
                                        child: ListTile(
                                          dense: true,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  horizontal: 12),
                                          title: CustomText(
                                            text: opportunitiesModel
                                                    .position?.positionName ??
                                                "",
                                            textColor: whiteColor,
                                            textSize: 11,
                                            fontWeight: FontWeight.w400,
                                          ),
                                          subtitle: Row(
                                            children: [
                                              CustomText(
                                                text: CustomWidgets
                                                    .formattedStringDateYy(
                                                        opportunitiesModel
                                                                .position
                                                                ?.startDate ??
                                                            ""),
                                                textColor: whiteColor,
                                                textSize: 9,
                                                fontWeight: FontWeight.w400,
                                              ),
                                              SizedBox(
                                                width: 1.5.w,
                                              ),
                                              Expanded(
                                                child: CustomText(
                                                  text: opportunitiesModel
                                                              .position
                                                              ?.timeIn ==
                                                          "TBD"
                                                      ? "TBD"
                                                      : CustomWidgets
                                                          .utcToTimezone(
                                                              opportunitiesModel
                                                                      .position
                                                                      ?.timeIn ??
                                                                  "",
                                                              opportunitiesModel
                                                                      .eventTimeZone ??
                                                                  ""),
                                                  textColor: whiteColor,
                                                  textSize: 9,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ),
                                            ],
                                          ),
                                          trailing: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 12,
                                                        vertical: 4),
                                                decoration: BoxDecoration(
                                                    color: contResponseColor,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8)),
                                                child: CustomText(
                                                  text: contResponse,
                                                  textColor:
                                                      contResponseTextColor,
                                                  textSize: 12,
                                                ),
                                              ),
                                              SizedBox(
                                                width: 1.w,
                                              ),
                                              Icon(
                                                isExpanded
                                                    ? Icons
                                                        .keyboard_arrow_up_rounded
                                                    : Icons
                                                        .keyboard_arrow_down_rounded,
                                                color: whiteColor,
                                              )
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    Visibility(
                                      visible: isExpanded,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          border: Border.all(color: pinkColor),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        padding: const EdgeInsets.all(12),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            if (opportunitiesModel
                                                    .adminMessage !=
                                                null)
                                              _buildRow(
                                                label: "Admin Message: ",
                                                value: opportunitiesModel
                                                        .adminMessage ??
                                                    "",
                                                labelColor: pinkColor,
                                              ),
                                            SizedBox(
                                              height: 1.h,
                                            ),
                                            Container(
                                              decoration: BoxDecoration(
                                                border: Border.all(
                                                    color: pinkColor),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              padding: const EdgeInsets.all(12),
                                              child: Column(
                                                children: [
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: _buildRow(
                                                          label: "Date Start: ",
                                                          value: CustomWidgets
                                                              .formattedStringDate(
                                                                  opportunitiesModel
                                                                          .position
                                                                          ?.startDate ??
                                                                      ""),
                                                          labelColor: pinkColor,
                                                        ),
                                                      ),
                                                      if (opportunitiesModel
                                                              .position
                                                              ?.overNightShift !=
                                                          null)
                                                        Expanded(
                                                          child: _buildRow(
                                                            label:
                                                                "Overnight Shift: ",
                                                            value: opportunitiesModel
                                                                        .position
                                                                        ?.overNightShift ==
                                                                    true
                                                                ? "Yes"
                                                                : "No",
                                                            labelColor:
                                                                pinkColor,
                                                          ),
                                                        ),
                                                    ],
                                                  ),
                                                  Divider(
                                                      color: pinkColor,
                                                      height: 3.h),
                                                  opportunitiesModel.position
                                                                  ?.timeIn ==
                                                              'TBD' ||
                                                          opportunitiesModel
                                                                  .position
                                                                  ?.timeOut ==
                                                              'TBD'
                                                      ? _buildRow(
                                                          label: "TBD: ",
                                                          value:
                                                              "${opportunitiesModel.position?.numberOfHours} Hours",
                                                          labelColor: pinkColor,
                                                        )
                                                      : Row(
                                                          children: [
                                                            Expanded(
                                                              child: _buildRow(
                                                                label:
                                                                    "Time In: ",
                                                                value: CustomWidgets
                                                                    .utcToTimezone(
                                                                  opportunitiesModel
                                                                          .position
                                                                          ?.timeIn ??
                                                                      "",
                                                                  opportunitiesModel
                                                                          .eventTimeZone ??
                                                                      "",
                                                                ),
                                                                labelColor:
                                                                    pinkColor,
                                                              ),
                                                            ),
                                                            Expanded(
                                                              child: _buildRow(
                                                                label:
                                                                    "Time End: ",
                                                                value: CustomWidgets
                                                                    .utcToTimezone(
                                                                  opportunitiesModel
                                                                          .position
                                                                          ?.timeOut ??
                                                                      "",
                                                                  opportunitiesModel
                                                                          .eventTimeZone ??
                                                                      "",
                                                                ),
                                                                labelColor:
                                                                    pinkColor,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                  Divider(
                                                      color: pinkColor,
                                                      height: 3.h),
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: _buildRow(
                                                          label: "Complexity: ",
                                                          value: opportunitiesModel
                                                                  .position
                                                                  ?.complexity ??
                                                              "",
                                                          labelColor: pinkColor,
                                                        ),
                                                      ),
                                                      Expanded(
                                                        child: _buildRow(
                                                          label: "Attire: ",
                                                          value:
                                                              opportunitiesModel
                                                                      .position
                                                                      ?.attire ??
                                                                  "",
                                                          labelColor: pinkColor,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Divider(
                                                      color: pinkColor,
                                                      height: 3.h),
                                                  _buildRow(
                                                    label: "Meal Option: ",
                                                    value: opportunitiesModel
                                                            .position
                                                            ?.lunchOption ??
                                                        "",
                                                    labelColor: pinkColor,
                                                  ),
                                                  Divider(
                                                      color: pinkColor,
                                                      height: 3.h),
                                                  _buildRow(
                                                    label: "Comments: ",
                                                    value: opportunitiesModel
                                                            .position
                                                            ?.comments ??
                                                        "",
                                                    labelColor: pinkColor,
                                                    isMultiline: true,
                                                  ),
                                                ],

                                                //
                                              ),
                                            ),
                                            SizedBox(
                                              height: 1.5.h,
                                            ),
                                            if (!opportunitiesModel.contractors!
                                                    .first.response!.applied! &&
                                                !opportunitiesModel.contractors!
                                                    .first.response!.declined!)
                                              Row(
                                                children: [
                                                  Expanded(
                                                      child: CustomButton(
                                                          onTap: () {
                                                            opportunityController.hitUpdateOpportunityResponseApi(
                                                                isApproved:
                                                                    true,
                                                                positionId:
                                                                    opportunitiesModel
                                                                            .positionId ??
                                                                        "",
                                                                sessionId:
                                                                    sessionId ??
                                                                        "",
                                                                opportunityId:
                                                                    opportunitiesModel
                                                                            .opportunityId ??
                                                                        "",
                                                                eventId:
                                                                    eventId ??
                                                                        "");
                                                          },
                                                          color: pinkColor,
                                                          title: "Accept")),
                                                  SizedBox(
                                                    width: 3.w,
                                                  ),
                                                  Expanded(
                                                      child: CustomButton(
                                                          onTap: () {
                                                            opportunityController.hitUpdateOpportunityResponseApi(
                                                                isApproved:
                                                                    false,
                                                                positionId:
                                                                    opportunitiesModel
                                                                            .positionId ??
                                                                        "",
                                                                sessionId:
                                                                    sessionId ??
                                                                        "",
                                                                opportunityId:
                                                                    opportunitiesModel
                                                                            .opportunityId ??
                                                                        "",
                                                                eventId:
                                                                    eventId ??
                                                                        "");
                                                          },
                                                          color: nameColor,
                                                          title: "Decline")),
                                                  // Expanded(child: CustomStrokeBtn(onTap: (){}, title: "Decline"))
                                                ],
                                              )
                                          ],
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      height: 2.h,
                                    )
                                  ],
                                );
                              }),

                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: pinkColor.withAlpha(100),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    children: [
                                      CustomText(
                                        text:
                                            "${eventLocation?["location"]},\n${eventLocation?["venue"]}, ${eventLocation?["venueAddressLine1"]}, ${eventLocation?["venueCity"]}, ${eventLocation?["venueState"]}, ${eventLocation?["venueZipCode"]}" ??
                                                '',
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w300,
                                        textSize: 11,
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(
                                  width: 2.w,
                                ),
                                Expanded(
                                    child: lat != null
                                        ? GestureDetector(
                                            onTap: () {
                                              MapUtils.openMap(lat ?? "37.7749",
                                                  long ?? "-122.4194");
                                            },
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              child: SizedBox(
                                                height: 16.h,
                                                child: /*GoogleMap(
                                      zoomControlsEnabled: false,
                                      scrollGesturesEnabled: false,
                                      markers: {Marker(
                                        markerId: const MarkerId('initial_marker'),
                                        position: LatLng(double.parse(opportunitiesModel.lat ?? "37.7749"),
                                            double.parse(opportunitiesModel.long ?? "-122.4194")),
                                        infoWindow: InfoWindow(
                                          title: opportunitiesModel.location ?? "",
                                          snippet: '',
                                        ),
                                      )},
                                      onMapCreated: _onMapCreated,
                                      initialCameraPosition: CameraPosition(
                                        target: LatLng(double.parse(opportunitiesModel.lat ?? "37.7749"),
                                            double.parse(opportunitiesModel.long ?? "-122.4194")),
                                        zoom: 14.0,
                                      ),
                                    )*/
                                                    Center(
                                                  child: Container(
                                                    height: 120,
                                                    width:
                                                        300, // Adjust width as needed
                                                    color: Colors.white,
                                                    child: Stack(
                                                      children: [
                                                        Positioned(
                                                          bottom: 8,
                                                          left: 8,
                                                          child: RichText(
                                                            text:
                                                                const TextSpan(
                                                              style: TextStyle(
                                                                  fontSize: 20,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold),
                                                              children: [
                                                                TextSpan(
                                                                    text: 'G',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .blue)),
                                                                TextSpan(
                                                                    text: 'o',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .red)),
                                                                TextSpan(
                                                                    text: 'o',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .yellow)),
                                                                TextSpan(
                                                                    text: 'g',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .blue)),
                                                                TextSpan(
                                                                    text: 'l',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .green)),
                                                                TextSpan(
                                                                    text: 'e',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .red)),
                                                              ],
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          )
                                        : Container()),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: 2.h,
                          ),
                          if (!opportunityController
                              .isAllOpportunityApplied.value)
                            Row(
                              children: [
                                Expanded(
                                    child: CustomButton(
                                        onTap: () {
                                          opportunityController
                                              .hitUpdateMulOpportunitiesResponseAPI(
                                                  isApproved: true,
                                                  eventId: eventId ?? "",
                                                  sessionId: sessionId ?? "");
                                        },
                                        color: pinkColor,
                                        title: "Accept All")),
                                SizedBox(
                                  width: 3.w,
                                ),
                                Expanded(
                                    child: CustomButton(
                                        onTap: () {
                                          final map = opportunityController
                                              .opportunitiesDetailList
                                              .map((e) {
                                            return {
                                              "id": e.positionId ?? "",
                                              "sessionId": sessionId ?? "",
                                            };
                                          }).toList();

                                          opportunityController
                                              .hitDeclineOpportunityMulPosition(
                                                  eventId: eventId ?? "",
                                                  sessionId: sessionId ?? "",
                                                  map: {
                                                "positionIds": map,
                                              });
                                        },
                                        color: nameColor,
                                        title: "Decline All")),
                                // Expanded(child: CustomStrokeBtn(onTap: (){}, title: "Decline"))
                              ],
                            ),
                          SizedBox(
                            height: 2.h,
                          ),
                          // (opportunitiesModel.applied ?? false) ||
                          //     (opportunitiesModel.declined ?? false)
                          //     ? Container()
                          //     : Container(
                          //   width: double.infinity,
                          //   padding: const EdgeInsets.all(15),
                          //   decoration: BoxDecoration(
                          //     color: whiteColor,
                          //     borderRadius: BorderRadius.circular(5),
                          //   ),
                          //   child: Column(
                          //     children: [
                          //       CustomText(
                          //         text: 'Accept Opportunity',
                          //         textColor: pinkColor,
                          //       ),
                          //       SizedBox(
                          //         height: 2.h,
                          //       ),
                          //       Row(
                          //         children: [
                          //           Expanded(
                          //               child: SizedBox(
                          //                 height: 4.5.h,
                          //                 child: CustomButton(
                          //                   onTap: () async {
                          //                     if (opportunitiesModel
                          //                         .contractorType ==
                          //                         "w2") {
                          //                       final timeDiff = CustomWidgets
                          //                           .calculateTimeDifference(
                          //                           opportunitiesModel
                          //                               .timeIn!,
                          //                           opportunitiesModel
                          //                               .timeOut!,
                          //                           opportunitiesModel
                          //                               .eventTimeZone!);
                          //
                          //                       if (timeDiff > 16) {
                          //                         showDialog(
                          //                           context: Get.context!,
                          //                           builder: (_) => AlertDialog(
                          //                             contentPadding:
                          //                             EdgeInsets.zero,
                          //                             insetPadding:
                          //                             EdgeInsets.zero,
                          //                             backgroundColor:
                          //                             Colors.black,
                          //                             content: Container(
                          //                               width: double.infinity,
                          //                               height: 28.h,
                          //                               margin: const EdgeInsets
                          //                                   .all(15),
                          //                               decoration:
                          //                               BoxDecoration(
                          //                                 color: blackColor,
                          //                                 borderRadius:
                          //                                 BorderRadius
                          //                                     .circular(6),
                          //                                 border: Border.all(
                          //                                     color: pinkColor,
                          //                                     width: 1),
                          //                               ),
                          //                               padding:
                          //                               const EdgeInsets
                          //                                   .all(15),
                          //                               child: Column(
                          //                                 children: [
                          //                                   CustomText(
                          //                                     text: "Alert",
                          //                                     textColor:
                          //                                     whiteColor,
                          //                                   ),
                          //                                   SizedBox(
                          //                                     height: 2.h,
                          //                                   ),
                          //                                   CustomText(
                          //                                     text:
                          //                                     "You can't accept this opportunity, because work hours are more than 16 hours.",
                          //                                     textColor:
                          //                                     whiteColor,
                          //                                     textAlign:
                          //                                     TextAlign
                          //                                         .center,
                          //                                     textSize: 12,
                          //                                   ),
                          //                                   SizedBox(
                          //                                     height: 2.5.h,
                          //                                   ),
                          //                                   Row(
                          //                                     children: [
                          //                                       Expanded(
                          //                                         child:
                          //                                         Padding(
                          //                                           padding: EdgeInsets.symmetric(
                          //                                               horizontal: isTab()
                          //                                                   ? 10.w
                          //                                                   : 15.w),
                          //                                           child:
                          //                                           CustomStrokeBtn(
                          //                                             onTap:
                          //                                                 () {
                          //                                               Get.back();
                          //                                             },
                          //                                             title:
                          //                                             "Close",
                          //                                           ),
                          //                                         ),
                          //                                       )
                          //                                     ],
                          //                                   )
                          //                                 ],
                          //                               ),
                          //                             ),
                          //                           ),
                          //                         );
                          //                       } else {
                          //                         hitChangeStatusApi(true);
                          //                       }
                          //                     } else {
                          //                       hitChangeStatusApi(true);
                          //                     }
                          //                   },
                          //                   color: pinkColor,
                          //                   title: 'ACCEPT',
                          //                 ),
                          //               )),
                          //           SizedBox(
                          //             width: 2.w,
                          //           ),
                          //           Expanded(
                          //               child: SizedBox(
                          //                 height: 4.5.h,
                          //                 child: CustomButton(
                          //                   onTap: () {
                          //                     hitChangeStatusApi(false);
                          //                   },
                          //                   color: nameColor,
                          //                   title: 'DENY',
                          //                 ),
                          //               ))
                          //         ],
                          //       )
                          //     ],
                          //   ),
                          // )
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ));
  }

  Widget _buildRow({
    required String label,
    required String value,
    required Color labelColor,
    bool isMultiline = false,
  }) {
    return Row(
      crossAxisAlignment:
          isMultiline ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        CustomText(
          text: label,
          textColor: labelColor,
          textSize: 11,
          fontWeight: FontWeight.w400,
        ),
        Expanded(
          child: CustomText(
            text: value,
            textColor: whiteColor,
            textSize: 11,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
