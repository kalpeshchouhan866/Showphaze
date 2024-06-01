import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/widgets/common_heading.dart';
import 'package:showphaze/widgets/custom_button.dart';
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

  @override
  void initState() {
    tabController = TabController(length: 3, vsync: this);
    tabController.addListener(() {
      setState(() {});
    });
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
                        indicatorSize: TabBarIndicatorSize.tab,
                        labelStyle: TextStyle(
                            fontSize: 9.5.sp,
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
                              hintText: "Type here to search an event...",
                              prefixIcon: "assets/images/ic_search.png",
                            ),
                            SizedBox(
                              height: 1.h,
                            ),
                            Expanded(child: commonList(0)),
                            CustomStrokeBtn(
                                onTap: () {}, title: "Create Event"),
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
                              hintText: "Type here to search an event...",
                              prefixIcon: "assets/images/ic_search.png",
                            ),
                            SizedBox(
                              height: 1.h,
                            ),
                            Expanded(
                              child: ListView.builder(
                                  shrinkWrap: true,
                                  itemCount: 6,
                                  itemBuilder: (context, index) {
                                    return InkWell(
                                      onTap: () {
                                        Get.toNamed(
                                            Routes.actionRequireDetailScreen);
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
                                        child: Column(
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                    child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    CustomText(
                                                      text: "Event Name Here",
                                                      textColor: whiteColor,
                                                      fontWeight:
                                                          FontWeight.w300,
                                                      textSize: 12,
                                                    ),
                                                    CustomText(
                                                      text: "Venue Name Here",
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
                                                          textColor: whiteColor,
                                                          fontWeight:
                                                              FontWeight.w300,
                                                          textSize: 8,
                                                        ),
                                                        CustomText(
                                                          text: "End Date:",
                                                          textColor: whiteColor,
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
                                                          MainAxisAlignment.end,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .end,
                                                      children: [
                                                        CustomText(
                                                          text: "Jan 12, 2024",
                                                          textColor: whiteColor,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          textSize: 9,
                                                        ),
                                                        CustomText(
                                                          text: "Jan 12, 2024",
                                                          textColor: whiteColor,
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
                                            SizedBox(height: 1.h,),
                                            Row(
                                              children: [
                                                Image(
                                                  image: AssetImage(
                                                      "assets/images/ic_info.png"),
                                                  height: 3.h,
                                                ),
                                                CustomText(
                                                  text: "   Review & Approve Estimate",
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
                                  }),
                            )
                          ],
                        ),
                            Column(
                              children: [
                                SizedBox(
                                  height: 1.h,
                                ),
                                CustomTextField(
                                  controller: TextEditingController(),
                                  hintText: "Type here to search an event...",
                                  prefixIcon: "assets/images/ic_search.png",
                                ),
                                SizedBox(
                                  height: 1.h,
                                ),
                                Expanded(
                                  child: ListView.builder(
                                      shrinkWrap: true,
                                      itemCount: 5,
                                      itemBuilder: (context, index) {
                                        return InkWell(
                                          onTap: () {
                                            Get.toNamed(
                                                Routes.clientEventDetailScreen);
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
                                            child: Column(
                                              children: [
                                                Row(
                                                  children: [
                                                    Expanded(
                                                        child: Column(
                                                          crossAxisAlignment:
                                                          CrossAxisAlignment.start,
                                                          children: [
                                                            CustomText(
                                                              text: "Event Name Here",
                                                              textColor: whiteColor,
                                                              fontWeight:
                                                              FontWeight.w300,
                                                              textSize: 12,
                                                            ),
                                                            CustomText(
                                                              text: "Venue Name Here",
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
                                                              CrossAxisAlignment
                                                                  .end,
                                                              children: [
                                                                CustomText(
                                                                  text: "Jan 12, 2024",
                                                                  textColor: whiteColor,
                                                                  fontWeight:
                                                                  FontWeight.w500,
                                                                  textSize: 10,
                                                                ),
                                                                CustomText(
                                                                  text: "Jan 12, 2024",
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
                                                SizedBox(height: 1.h,),
                                              ],
                                            ),
                                          ),
                                        );
                                      }),
                                )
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
}
