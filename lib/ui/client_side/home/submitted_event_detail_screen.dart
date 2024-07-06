import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/ui/client_side/home/controller/submitted_event_controller.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_dropdown.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../../../widgets/colors.dart';
import '../../../../widgets/custom_button.dart';
import '../../../../widgets/custom_storke_btn.dart';
import '../../../../widgets/custom_text_field.dart';
import '../../../network/model/event_logs_model.dart';

class SubmittedEventDetailScreen extends StatefulWidget {
  const SubmittedEventDetailScreen({super.key});

  @override
  State<SubmittedEventDetailScreen> createState() =>
      _SubmittedEventDetailScreenState();
}

class _SubmittedEventDetailScreenState extends State<SubmittedEventDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabController;
  final submittedEventsController = Get.put(SubmittedEventsController());

  @override
  void initState() {
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      setState(() {});
    });
    submittedEventsController.hitGetNewRequestDetailApi();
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
                                      text: 'Event Information',
                                    ),
                                    Tab(
                                      text: 'Event logs',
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
                                                        text: model.eventData
                                                                ?.eventStart ??
                                                            "",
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
                                                        text: model.eventData
                                                                ?.eventEnd ??
                                                            "",
                                                        textColor: whiteColor,
                                                        textSize: 12,

                                                      ),
                                                      // Row(
                                                      //   children: [
                                                      //     InkWell(
                                                      //       onTap: () {
                                                      //         _showEditDialog();
                                                      //       },
                                                      //       child: Image(
                                                      //         image: AssetImage(
                                                      //             "assets/images/ic_edit_admin.png"),
                                                      //         height: 4.25.h,
                                                      //       ),
                                                      //     ),
                                                      //     SizedBox(
                                                      //       width: 4.w,
                                                      //     ),
                                                      //     InkWell(
                                                      //       onTap: () {
                                                      //         _showDialog();
                                                      //       },
                                                      //       child: Image(
                                                      //         image: AssetImage(
                                                      //             "assets/images/ic_delete_admin.png"),
                                                      //         height: 4.2.h,
                                                      //       ),
                                                      //     ),
                                                      //   ],
                                                      // ),
                                                    ],
                                                  ))
                                                ],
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
                                        // Obx(() {
                                        //   return submittedEventsController
                                        //               .sessionIndex.value ==
                                        //           1
                                        //       ? Column(
                                        //           children: [
                                        //             Container(
                                        //               width: double.infinity,
                                        //               padding: const EdgeInsets.all(15),
                                        //               decoration: BoxDecoration(
                                        //                   border: Border.all(
                                        //                       color: const Color(
                                        //                           0xffD175B6)),
                                        //                   borderRadius:
                                        //                       BorderRadius.circular(5)),
                                        //               child: Column(
                                        //                 crossAxisAlignment:
                                        //                     CrossAxisAlignment.start,
                                        //                 children: [
                                        //                   SizedBox(
                                        //                     height: 0.5.h,
                                        //                   ),
                                        //                   Stack(
                                        //                     children: [
                                        //                       Center(
                                        //                         child: CustomText(
                                        //                           text: "Sessions",
                                        //                           fontWeight:
                                        //                               FontWeight.w400,
                                        //                           textAlign:
                                        //                               TextAlign.center,
                                        //                           textColor: whiteColor,
                                        //                           textSize: 14,
                                        //                         ),
                                        //                       ),
                                        //                       InkWell(
                                        //                         onTap: () {
                                        //                           submittedEventsController
                                        //                               .sessionIndex
                                        //                               .value = 0;
                                        //                         },
                                        //                         child: Image(
                                        //                           image: const AssetImage(
                                        //                               "assets/images/ic_back.png"),
                                        //                           height: 4.h,
                                        //                         ),
                                        //                       ),
                                        //                     ],
                                        //                   ),
                                        //                   SizedBox(
                                        //                     height: 1.5.h,
                                        //                   ),
                                        //                   ListView.builder(
                                        //                       shrinkWrap: true,
                                        //                       physics:
                                        //                           const NeverScrollableScrollPhysics(),
                                        //                       itemCount: 3,
                                        //                       itemBuilder:
                                        //                           (context, index) {
                                        //                         return Container(
                                        //                           width:
                                        //                               double.infinity,
                                        //                           padding:
                                        //                               const EdgeInsets
                                        //                                   .all(15),
                                        //                           margin:
                                        //                               const EdgeInsets
                                        //                                   .only(
                                        //                                   bottom: 15),
                                        //                           decoration: BoxDecoration(
                                        //                               border: Border.all(
                                        //                                   color:
                                        //                                       pinkColor),
                                        //                               borderRadius:
                                        //                                   BorderRadius
                                        //                                       .circular(
                                        //                                           5)),
                                        //                           child: Column(
                                        //                             crossAxisAlignment:
                                        //                                 CrossAxisAlignment
                                        //                                     .start,
                                        //                             children: [
                                        //                               Row(
                                        //                                 children: [
                                        //                                   CustomText(
                                        //                                     text:
                                        //                                         "Meeting Room 1",
                                        //                                     textColor:
                                        //                                         whiteColor,
                                        //                                     textSize:
                                        //                                         13,
                                        //                                   ),
                                        //                                   SizedBox(
                                        //                                     width: 2.w,
                                        //                                   ),
                                        //                                   Image(
                                        //                                     image: const AssetImage(
                                        //                                         "assets/images/ic_star.png"),
                                        //                                     height: 2.h,
                                        //                                   ),
                                        //                                   SizedBox(
                                        //                                     width: 2.w,
                                        //                                   ),
                                        //                                   CustomText(
                                        //                                     text:
                                        //                                         "12 Positions",
                                        //                                     textColor:
                                        //                                         pinkColor,
                                        //                                     fontWeight:
                                        //                                         FontWeight
                                        //                                             .w300,
                                        //                                     textSize:
                                        //                                         12,
                                        //                                   ),
                                        //                                 ],
                                        //                               ),
                                        //                               SizedBox(
                                        //                                 height: 1.h,
                                        //                               ),
                                        //                               CustomText(
                                        //                                 text:
                                        //                                     "Start from 12 Jan, 2023 - Ends at 15 Jan, 2023",
                                        //                                 textColor:
                                        //                                     whiteColor,
                                        //                                 fontWeight:
                                        //                                     FontWeight
                                        //                                         .w300,
                                        //                                 textSize: 10,
                                        //                               ),
                                        //                               SizedBox(
                                        //                                 height: 1.5.h,
                                        //                               ),
                                        //                               Row(
                                        //                                 children: [
                                        //                                   Image(
                                        //                                     image: const AssetImage(
                                        //                                         "assets/images/ic_edit_admin.png"),
                                        //                                     height:
                                        //                                         4.25.h,
                                        //                                   ),
                                        //                                   SizedBox(
                                        //                                     width: 4.w,
                                        //                                   ),
                                        //                                   Image(
                                        //                                     image: const AssetImage(
                                        //                                         "assets/images/ic_delete_admin.png"),
                                        //                                     height:
                                        //                                         4.2.h,
                                        //                                   ),
                                        //                                 ],
                                        //                               ),
                                        //                             ],
                                        //                           ),
                                        //                         );
                                        //                       }),
                                        //                   SizedBox(
                                        //                     height: 1.5.h,
                                        //                   ),
                                        //                   Center(
                                        //                     child: SizedBox(
                                        //                       width: 50.w,
                                        //                       child: CustomButton(
                                        //                         onTap: () {
                                        //                           submittedEventsController
                                        //                               .sessionIndex
                                        //                               .value = 2;
                                        //                         },
                                        //                         color: pinkColor,
                                        //                         title:
                                        //                             'Add New Session',
                                        //                         textColor: whiteColor,
                                        //                       ),
                                        //                     ),
                                        //                   ),
                                        //                 ],
                                        //               ),
                                        //             ),
                                        //             SizedBox(
                                        //               height: 4.h,
                                        //             ),
                                        //           ],
                                        //         )
                                        //       : submittedEventsController
                                        //                   .sessionIndex.value ==
                                        //               3
                                        //           ? Column(
                                        //               children: [
                                        //                 Container(
                                        //                   width: double.infinity,
                                        //                   padding:
                                        //                       const EdgeInsets.all(15),
                                        //                   decoration: BoxDecoration(
                                        //                       border: Border.all(
                                        //                           color: const Color(
                                        //                               0xffD175B6)),
                                        //                       borderRadius:
                                        //                           BorderRadius.circular(
                                        //                               5)),
                                        //                   child: Column(
                                        //                     crossAxisAlignment:
                                        //                         CrossAxisAlignment
                                        //                             .start,
                                        //                     children: [
                                        //                       SizedBox(
                                        //                         height: 0.5.h,
                                        //                       ),
                                        //                       Stack(
                                        //                         children: [
                                        //                           Row(
                                        //                             mainAxisAlignment:
                                        //                                 MainAxisAlignment
                                        //                                     .center,
                                        //                             children: [
                                        //                               Center(
                                        //                                 child:
                                        //                                     CustomText(
                                        //                                   text:
                                        //                                       "Sessions Name",
                                        //                                   fontWeight:
                                        //                                       FontWeight
                                        //                                           .w400,
                                        //                                   textAlign:
                                        //                                       TextAlign
                                        //                                           .center,
                                        //                                   textColor:
                                        //                                       whiteColor,
                                        //                                   textSize: 14,
                                        //                                 ),
                                        //                               ),
                                        //                             ],
                                        //                           ),
                                        //                           InkWell(
                                        //                             onTap: () {
                                        //                               submittedEventsController
                                        //                                   .sessionIndex
                                        //                                   .value = 2;
                                        //                             },
                                        //                             child: Image(
                                        //                               image: const AssetImage(
                                        //                                   "assets/images/ic_back.png"),
                                        //                               height: 4.h,
                                        //                             ),
                                        //                           ),
                                        //                         ],
                                        //                       ),
                                        //                       SizedBox(
                                        //                         height: 1.5.h,
                                        //                       ),
                                        //                       CustomText(
                                        //                         text: "Positions",
                                        //                         fontWeight:
                                        //                             FontWeight.w400,
                                        //                         textAlign:
                                        //                             TextAlign.center,
                                        //                         textColor: whiteColor,
                                        //                         textSize: 14,
                                        //                       ),
                                        //                       SizedBox(
                                        //                         height: 0.5.h,
                                        //                       ),
                                        //                       ListView.builder(
                                        //                           physics:
                                        //                               const NeverScrollableScrollPhysics(),
                                        //                           shrinkWrap: true,
                                        //                           itemCount: 3,
                                        //                           itemBuilder:
                                        //                               (context, index) {
                                        //                             return Container(
                                        //                               width: double
                                        //                                   .infinity,
                                        //                               padding:
                                        //                                   const EdgeInsets
                                        //                                       .all(10),
                                        //                               margin:
                                        //                                   const EdgeInsets
                                        //                                       .only(
                                        //                                       bottom:
                                        //                                           8),
                                        //                               decoration: BoxDecoration(
                                        //                                   border: Border
                                        //                                       .all(
                                        //                                           color:
                                        //                                               whiteColor),
                                        //                                   borderRadius:
                                        //                                       BorderRadius
                                        //                                           .circular(
                                        //                                               5)),
                                        //                               child: Column(
                                        //                                 children: [
                                        //                                   Row(
                                        //                                     children: [
                                        //                                       Expanded(
                                        //                                           child:
                                        //                                               Column(
                                        //                                         crossAxisAlignment:
                                        //                                             CrossAxisAlignment.start,
                                        //                                         children: [
                                        //                                           CustomText(
                                        //                                             text:
                                        //                                                 "Position Name",
                                        //                                             textColor:
                                        //                                                 whiteColor,
                                        //                                             textSize:
                                        //                                                 10,
                                        //                                           ),
                                        //                                           CustomText(
                                        //                                             text:
                                        //                                                 "Jan 14, 2024 12:00 pm - 2:30 pm",
                                        //                                             textColor:
                                        //                                                 whiteColor,
                                        //                                             textSize:
                                        //                                                 8,
                                        //                                           )
                                        //                                         ],
                                        //                                       )),
                                        //                                       Expanded(
                                        //                                           child:
                                        //                                               Row(
                                        //                                         mainAxisAlignment:
                                        //                                             MainAxisAlignment.end,
                                        //                                         children: [
                                        //                                           Column(
                                        //                                             children: [
                                        //                                               Row(
                                        //                                                 children: [
                                        //                                                   CustomText(
                                        //                                                     text: "Info: ",
                                        //                                                     textColor: whiteColor.withAlpha(90),
                                        //                                                     textSize: 8,
                                        //                                                   ),
                                        //                                                   CustomText(
                                        //                                                     text: "LP default",
                                        //                                                     textColor: whiteColor,
                                        //                                                     textSize: 8,
                                        //                                                   )
                                        //                                                 ],
                                        //                                               ),
                                        //                                               Row(
                                        //                                                 children: [
                                        //                                                   CustomText(
                                        //                                                     text: "Quantity: ",
                                        //                                                     textColor: whiteColor.withAlpha(90),
                                        //                                                     textSize: 8,
                                        //                                                   ),
                                        //                                                   CustomText(
                                        //                                                     text: "20 Seats",
                                        //                                                     textColor: whiteColor,
                                        //                                                     textSize: 8,
                                        //                                                   )
                                        //                                                 ],
                                        //                                               ),
                                        //                                             ],
                                        //                                           ),
                                        //                                           SizedBox(
                                        //                                             width:
                                        //                                                 2.w,
                                        //                                           ),
                                        //                                           Image(
                                        //                                             image:
                                        //                                                 const AssetImage('assets/images/ic_arrow_down.png'),
                                        //                                             height:
                                        //                                                 3.h,
                                        //                                           )
                                        //                                         ],
                                        //                                       )),
                                        //                                     ],
                                        //                                   ),
                                        //                                   index != 0
                                        //                                       ? Container()
                                        //                                       : Column(
                                        //                                           children: [
                                        //                                             Divider(
                                        //                                               color: pinkColor,
                                        //                                               height: 2.h,
                                        //                                             ),
                                        //                                             Row(
                                        //                                               children: [
                                        //                                                 Expanded(
                                        //                                                   child: Row(
                                        //                                                     children: [
                                        //                                                       CustomText(
                                        //                                                         text: "Date Start: ",
                                        //                                                         textColor: pinkColor,
                                        //                                                         textSize: 10,
                                        //                                                         fontWeight: FontWeight.w400,
                                        //                                                       ),
                                        //                                                       CustomText(
                                        //                                                         text: "Jan 14, 2024",
                                        //                                                         textColor: whiteColor,
                                        //                                                         textSize: 10,
                                        //                                                         fontWeight: FontWeight.w400,
                                        //                                                       ),
                                        //                                                     ],
                                        //                                                   ),
                                        //                                                 ),
                                        //                                                 Expanded(
                                        //                                                   child: Row(
                                        //                                                     mainAxisAlignment: MainAxisAlignment.end,
                                        //                                                     children: [
                                        //                                                       Image(
                                        //                                                         image: const AssetImage("assets/images/ic_edit_admin.png"),
                                        //                                                         height: 3.h,
                                        //                                                       ),
                                        //                                                       SizedBox(
                                        //                                                         width: 2.w,
                                        //                                                       ),
                                        //                                                       Image(
                                        //                                                         image: const AssetImage("assets/images/ic_delete_admin.png"),
                                        //                                                         height: 3.h,
                                        //                                                       ),
                                        //                                                     ],
                                        //                                                   ),
                                        //                                                 ),
                                        //                                               ],
                                        //                                             ),
                                        //                                             Divider(
                                        //                                               color: pinkColor,
                                        //                                               height: 2.h,
                                        //                                             ),
                                        //                                             Row(
                                        //                                               children: [
                                        //                                                 Expanded(
                                        //                                                   child: Row(
                                        //                                                     children: [
                                        //                                                       CustomText(
                                        //                                                         text: "Time In: ",
                                        //                                                         textColor: pinkColor,
                                        //                                                         textSize: 10,
                                        //                                                         fontWeight: FontWeight.w400,
                                        //                                                       ),
                                        //                                                       CustomText(
                                        //                                                         text: "12:00 PM",
                                        //                                                         textColor: whiteColor,
                                        //                                                         textSize: 10,
                                        //                                                         fontWeight: FontWeight.w400,
                                        //                                                       ),
                                        //                                                     ],
                                        //                                                   ),
                                        //                                                 ),
                                        //                                                 Expanded(
                                        //                                                   child: Row(
                                        //                                                     children: [
                                        //                                                       CustomText(
                                        //                                                         text: "Time Out: ",
                                        //                                                         textColor: pinkColor,
                                        //                                                         textSize: 10,
                                        //                                                         fontWeight: FontWeight.w400,
                                        //                                                       ),
                                        //                                                       CustomText(
                                        //                                                         text: "12:00 PM",
                                        //                                                         textColor: whiteColor,
                                        //                                                         textSize: 10,
                                        //                                                         fontWeight: FontWeight.w400,
                                        //                                                       ),
                                        //                                                     ],
                                        //                                                   ),
                                        //                                                 ),
                                        //                                               ],
                                        //                                             ),
                                        //                                             Divider(
                                        //                                               color: pinkColor,
                                        //                                               height: 2.h,
                                        //                                             ),
                                        //                                             Row(
                                        //                                               children: [
                                        //                                                 Expanded(
                                        //                                                   child: Row(
                                        //                                                     children: [
                                        //                                                       CustomText(
                                        //                                                         text: "Complexity: ",
                                        //                                                         textColor: pinkColor,
                                        //                                                         textSize: 10,
                                        //                                                         fontWeight: FontWeight.w400,
                                        //                                                       ),
                                        //                                                       CustomText(
                                        //                                                         text: "Medium",
                                        //                                                         textColor: whiteColor,
                                        //                                                         textSize: 10,
                                        //                                                         fontWeight: FontWeight.w400,
                                        //                                                       ),
                                        //                                                     ],
                                        //                                                   ),
                                        //                                                 ),
                                        //                                                 Expanded(
                                        //                                                   child: Row(
                                        //                                                     children: [
                                        //                                                       CustomText(
                                        //                                                         text: "Attire: ",
                                        //                                                         textColor: pinkColor,
                                        //                                                         textSize: 10,
                                        //                                                         fontWeight: FontWeight.w400,
                                        //                                                       ),
                                        //                                                       CustomText(
                                        //                                                         text: "Black",
                                        //                                                         textColor: whiteColor,
                                        //                                                         textSize: 10,
                                        //                                                         fontWeight: FontWeight.w400,
                                        //                                                       ),
                                        //                                                     ],
                                        //                                                   ),
                                        //                                                 ),
                                        //                                               ],
                                        //                                             ),
                                        //                                             Divider(
                                        //                                               color: pinkColor,
                                        //                                               height: 2.h,
                                        //                                             ),
                                        //                                             Row(
                                        //                                               children: [
                                        //                                                 CustomText(
                                        //                                                   text: "Info: ",
                                        //                                                   textColor: pinkColor,
                                        //                                                   textSize: 10,
                                        //                                                   fontWeight: FontWeight.w400,
                                        //                                                 ),
                                        //                                                 CustomText(
                                        //                                                   text: "Launch Provided",
                                        //                                                   textColor: whiteColor,
                                        //                                                   textSize: 10,
                                        //                                                   fontWeight: FontWeight.w400,
                                        //                                                 ),
                                        //                                               ],
                                        //                                             ),
                                        //                                             Divider(
                                        //                                               color: pinkColor,
                                        //                                               height: 2.h,
                                        //                                             ),
                                        //                                             Row(
                                        //                                               crossAxisAlignment: CrossAxisAlignment.start,
                                        //                                               children: [
                                        //                                                 CustomText(
                                        //                                                   text: "Comment: ",
                                        //                                                   textColor: pinkColor,
                                        //                                                   textSize: 10,
                                        //                                                   fontWeight: FontWeight.w400,
                                        //                                                 ),
                                        //                                                 Expanded(
                                        //                                                   child: CustomText(
                                        //                                                     text: "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Phasellus sed libero sit amet urna hendrerit sollicitudin.",
                                        //                                                     textColor: whiteColor,
                                        //                                                     textSize: 10,
                                        //                                                     fontWeight: FontWeight.w400,
                                        //                                                   ),
                                        //                                                 ),
                                        //                                               ],
                                        //                                             ),
                                        //                                           ],
                                        //                                         )
                                        //                                 ],
                                        //                               ),
                                        //                             );
                                        //                           })
                                        //                     ],
                                        //                   ),
                                        //                 ),
                                        //                 SizedBox(
                                        //                   height: 3.h,
                                        //                 ),
                                        //               ],
                                        //             )
                                        //           : Container();
                                        // }),
                                        InkWell(
                                          onTap: () {},
                                          child: Container(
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
                                                    CustomText(
                                                      text: "First Name:",
                                                      textColor: pinkColor,
                                                      textSize: 11,
                                                    ),
                                                    CustomText(
                                                      text: model
                                                              .contactInformationData
                                                              ?.firstName ??
                                                          "",
                                                      textColor: whiteColor,
                                                      textSize: 12,
                                                    ),
                                                    SizedBox(
                                                      height: 0.5.h,
                                                    ),
                                                    CustomText(
                                                      text: "Last Name:",
                                                      textColor: pinkColor,
                                                      textSize: 11,
                                                    ),
                                                    CustomText(
                                                      text: model
                                                              .contactInformationData
                                                              ?.lastName ??
                                                          "",
                                                      textColor: whiteColor,
                                                      textSize: 12,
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
                                                                  "",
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
                                                              text: "Email: ",
                                                              textColor:
                                                                  pinkColor,
                                                              textSize: 11,
                                                            ),
                                                            Expanded(
                                                              child: CustomText(
                                                                text: model
                                                                        .contactInformationData
                                                                        ?.email ??
                                                                    "",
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
                                                    CustomText(
                                                      text: "Company Name: ",
                                                      textColor: pinkColor,
                                                      textSize: 11,
                                                    ),
                                                    CustomText(
                                                      text: model
                                                              .contactInformationData
                                                              ?.company ??
                                                          "",
                                                      textColor: whiteColor,
                                                      textSize: 12,
                                                    ),
                                                  ])),
                                        ),
                                        SizedBox(
                                          height: 2.h,
                                        ),
                                        Row(
                                          children: [
                                            CustomText(
                                              text: "Sessions",
                                              textColor: whiteColor,
                                              textSize: 15,
                                            ),
                                            const Spacer(),
                                            // InkWell(
                                            //   onTap: () {
                                            //     _showAddSessionDialog();
                                            //   },
                                            //   child: Container(
                                            //     height: 5.h,
                                            //     width: 5.h,
                                            //     margin: const EdgeInsets.only(
                                            //         bottom: 5),
                                            //     decoration: BoxDecoration(
                                            //       gradient:
                                            //           const LinearGradient(
                                            //               colors: [
                                            //                 Color(0xFFFF00FF),
                                            //                 Color(0xFF8F00FF),
                                            //               ],
                                            //               begin:
                                            //                   FractionalOffset(
                                            //                       0.0, 0.0),
                                            //               end: FractionalOffset(
                                            //                   1.0, 0.0),
                                            //               stops: [0.0, 1.0],
                                            //               tileMode:
                                            //                   TileMode.clamp),
                                            //       borderRadius:
                                            //           BorderRadius.circular(5),
                                            //       border: Border.all(
                                            //           color: whiteColor),
                                            //     ),
                                            //     child: const Center(
                                            //       child: Icon(
                                            //         Icons.add,
                                            //         color: whiteColor,
                                            //         size: 25,
                                            //       ),
                                            //     ),
                                            //   ),
                                            // )
                                          ],
                                        ),
                                        SizedBox(
                                          height: 1.h,
                                        ),
                                        ListView.builder(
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
                                                  // submittedEventsController
                                                  //     .sessionId.value = model.sessionData?.first.sId ?? "";
                                                  // Get.toNamed(Routes
                                                  //     .clientSessionInfoScreen);
                                                },
                                                child: Container(
                                                  width: double.infinity,
                                                  padding: const EdgeInsets.all(15),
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
                                                        height: 1.5.h,
                                                      ),
                                                      // Row(
                                                      //   children: [
                                                      //     InkWell(
                                                      //       onTap: () {
                                                      //         _showEditDialog();
                                                      //       },
                                                      //       child: Image(
                                                      //         image: AssetImage(
                                                      //             "assets/images/ic_edit_admin.png"),
                                                      //         height: 4.25.h,
                                                      //       ),
                                                      //     ),
                                                      //     SizedBox(
                                                      //       width: 4.w,
                                                      //     ),
                                                      //     InkWell(
                                                      //       onTap: () {
                                                      //         _showDialog();
                                                      //       },
                                                      //       child: Image(
                                                      //         image: AssetImage(
                                                      //             "assets/images/ic_delete_admin.png"),
                                                      //         height: 4.2.h,
                                                      //       ),
                                                      //     ),
                                                      //   ],
                                                      // ),
                                                    ],
                                                  ),
                                                ),
                                              );
                                            })
                                      ],
                                    ),
                                  ),
                                  Obx(() {
                                    return (submittedEventsController
                                            .eventLogsList.isEmpty)
                                        ? Center(
                                            child: CustomText(
                                              text: "No Data",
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
                                                  padding: const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 5),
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
                                                                    .userName ??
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
                                                                      ? CustomWidgets.formattedStringDateTimeWithFormatIOS(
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

  void _showEditDialog() {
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
                  controller: TextEditingController(),
                  hintText: "Type here",
                  heading: "Session name",
                ),
                SizedBox(
                  height: 0.5.h,
                ),
                Row(
                  children: [
                    Expanded(
                        child: CustomTextField(
                            controller: TextEditingController(),
                            heading: "Session Start",
                            hintText: "Select Date",
                            suffixIcon: "assets/images/ic_calender.png")),
                    SizedBox(
                      width: 3.w,
                    ),
                    Expanded(
                        child: CustomTextField(
                            controller: TextEditingController(),
                            heading: "Session End",
                            hintText: "Select Date",
                            suffixIcon: "assets/images/ic_calender.png")),
                  ],
                ),
                SizedBox(
                  height: 0.5.h,
                ),
                CustomTextField(
                  controller: TextEditingController(),
                  heading: "Session Point Of Contact",
                  hintText: "Type here",
                  textInputAction: TextInputAction.next,
                  maxLength: 10,
                ),
                SizedBox(
                  height: 0.5.h,
                ),
                CustomTextField(
                  controller: TextEditingController(),
                  heading: "Contact Phone",
                  hintText: "Type here",
                  textInputAction: TextInputAction.next,
                  maxLength: 10,
                ),
                SizedBox(
                  height: 0.5.h,
                ),
                CustomTextField(
                  controller: TextEditingController(),
                  heading: "Session Check-In Location",
                  hintText: "Type here",
                  textInputAction: TextInputAction.next,
                  maxLength: 10,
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
                          onTap: () {},
                          color: pinkColor,
                          title: 'Edit',
                        ),
                      ),
                      SizedBox(
                        width: 2.w,
                      ),
                      Expanded(
                          child: CustomStrokeBtn(
                        onTap: () {},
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

  void _showAddSessionDialog() {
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
                  controller: TextEditingController(),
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
                      child: CustomTextField(
                        heading: "Event Start  ",
                        controller: TextEditingController(),
                        hintText: "Type here...",
                        suffixIcon: 'assets/images/ic_calender.png',
                        textInputType: TextInputType.text,
                        textInputAction: TextInputAction.next,
                      ),
                    ),
                    SizedBox(
                      width: 1.5.h,
                    ),
                    Expanded(
                      child: CustomTextField(
                        heading: "Event End ",
                        controller: TextEditingController(),
                        hintText: "Type here...",
                        suffixIcon: 'assets/images/ic_calender.png',
                        textInputType: TextInputType.text,
                        textInputAction: TextInputAction.next,
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: TextEditingController(),
                  heading: "Session Point Of Contact",
                  hintText: "Type here...",
                  textInputType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  maxLines: 1,
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: TextEditingController(),
                  heading: "Contact Phone",
                  hintText: "Optional",
                  textInputType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  maxLength: 10,
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: TextEditingController(),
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
                            onTap: () {},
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
}
