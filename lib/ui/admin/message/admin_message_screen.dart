import 'package:flutter/material.dart';
import 'package:showphaze/widgets/common_heading.dart';
import '../../../widgets/custom_widgets.dart';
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

class AdminMessageScreen extends StatefulWidget {
  const AdminMessageScreen({super.key});

  @override
  State<AdminMessageScreen> createState() => _AdminMessageScreenState();
}

class _AdminMessageScreenState extends State<AdminMessageScreen>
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
                CommonHeading(),
                CustomText(
                  text: "Messages",
                  textColor: whiteColor,
                  textSize: 16,
                ),
                SizedBox(
                  height: 1.h,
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
                                text: 'Event Chat',
                              ),
                              Tab(
                                text: 'Client',
                              ),
                              Tab(
                                text: 'Contractor',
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
                            Column(
                              children: [
                                CustomTextField(
                                    controller: TextEditingController(),
                                    hintText: 'Type here to search event...',
                                    prefixIcon: "assets/images/ic_search.png"),
                                SizedBox(
                                  height: 1.5.h,
                                ),
                                Expanded(
                                  child: ListView.builder(
                                      shrinkWrap: true,
                                      itemCount: 8,
                                      scrollDirection: Axis.vertical,
                                      itemBuilder: (context, index) {
                                        return InkWell(
                                          onTap: () {
                                            Get.toNamed(
                                                Routes.adminEventChatScreen);
                                          },
                                          child: Container(
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 10),
                                            margin: EdgeInsets.only(bottom: 10),
                                            decoration: BoxDecoration(
                                                color:
                                                    blackColor.withOpacity(0.6),
                                                border: Border.all(
                                                    color: pinkColor, width: 1),
                                                borderRadius:
                                                    BorderRadius.circular(5)),
                                            child: Row(
                                              children: [
                                                Image(
                                                  image: AssetImage(
                                                      "assets/images/ic_placeholder.png"),
                                                  height: 3.h,
                                                ),
                                                SizedBox(
                                                  width: 4.w,
                                                ),
                                                Expanded(
                                                    child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                      children: [
                                                        CustomText(
                                                          text: 'Event Name   ',
                                                          textColor: greenColor,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          textSize: 12,
                                                        ),
                                                        CustomText(
                                                          text:
                                                              '(12 May, 2024 - 12 May, 2024)',
                                                          textColor: pinkColor,
                                                          fontWeight:
                                                              FontWeight.w300,
                                                          textSize: 8,
                                                        ),
                                                      ],
                                                    ),
                                                    CustomText(
                                                      text:
                                                          'Coordinator Name: Name Here',
                                                      textColor: whiteColor,
                                                      fontWeight:
                                                          FontWeight.w300,
                                                      textSize: 10,
                                                    ),
                                                    CustomText(
                                                      text:
                                                          'Asad, Mohit and 20 more...',
                                                      textColor: whiteColor,
                                                      fontWeight:
                                                          FontWeight.w300,
                                                      textSize: 8,
                                                    ),
                                                  ],
                                                )),
                                              ],
                                            ),
                                          ),
                                        );
                                      }),
                                ),
                              ],
                            ),
                            Column(
                              children: [
                                CustomTextField(
                                    controller: TextEditingController(),
                                    hintText: 'Type here to search event...',
                                    prefixIcon: "assets/images/ic_search.png"),
                                SizedBox(
                                  height: 1.5.h,
                                ),
                                Expanded(
                                  child: ListView.builder(
                                      shrinkWrap: true,
                                      itemCount: 8,
                                      scrollDirection: Axis.vertical,
                                      itemBuilder: (context, index) {
                                        return InkWell(
                                          onTap: () {
                                            Get.toNamed(
                                                Routes.adminClientChatScreen);
                                          },
                                          child: Container(
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 10),
                                            margin: EdgeInsets.only(bottom: 10),
                                            decoration: BoxDecoration(
                                                color:
                                                    blackColor.withOpacity(0.6),
                                                border: Border.all(
                                                    color: pinkColor, width: 1),
                                                borderRadius:
                                                    BorderRadius.circular(5)),
                                            child: Row(
                                              children: [
                                                Image(
                                                  image: AssetImage(
                                                      "assets/images/ic_user_placeholder.png"),
                                                  height: 5.5.h,
                                                ),
                                                SizedBox(
                                                  width: 4.w,
                                                ),
                                                Expanded(
                                                    child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    CustomText(
                                                      text: 'Client Name',
                                                      textColor: greenColor,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      textSize: 12,
                                                    ),
                                                    CustomText(
                                                      text:
                                                          'Lorem ipsum dolor sit amet, consectetur adipiscing elit.',
                                                      textColor: whiteColor,
                                                      fontWeight:
                                                          FontWeight.w300,
                                                      textSize: 10,
                                                    ),
                                                    CustomText(
                                                      text:
                                                          '12 May, 2024 10:00 am',
                                                      textColor: whiteColor,
                                                      fontWeight:
                                                          FontWeight.w300,
                                                      textSize: 8,
                                                    ),
                                                  ],
                                                )),
                                              ],
                                            ),
                                          ),
                                        );
                                      }),
                                ),
                              ],
                            ),
                            Column(
                              children: [
                                CustomTextField(
                                    controller: TextEditingController(),
                                    hintText: 'Type here to search event...',
                                    prefixIcon: "assets/images/ic_search.png"),
                                SizedBox(
                                  height: 1.5.h,
                                ),
                                Expanded(
                                  child: ListView.builder(
                                      shrinkWrap: true,
                                      itemCount: 8,
                                      scrollDirection: Axis.vertical,
                                      itemBuilder: (context, index) {
                                        return InkWell(
                                          onTap: () {
                                            Get.toNamed(
                                                Routes.adminContractorChatScreen);
                                          },
                                          child: Container(
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 10),
                                            margin: EdgeInsets.only(bottom: 10),
                                            decoration: BoxDecoration(
                                                color:
                                                    blackColor.withOpacity(0.6),
                                                border: Border.all(
                                                    color: pinkColor, width: 1),
                                                borderRadius:
                                                    BorderRadius.circular(5)),
                                            child: Row(
                                              children: [
                                                Image(
                                                  image: AssetImage(
                                                      "assets/images/ic_user_placeholder.png"),
                                                  height: 5.5.h,
                                                ),
                                                SizedBox(
                                                  width: 4.w,
                                                ),
                                                Expanded(
                                                    child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    CustomText(
                                                      text: 'Contractors Name',
                                                      textColor: greenColor,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      textSize: 12,
                                                    ),
                                                    CustomText(
                                                      text:
                                                          'Lorem ipsum dolor sit amet, consectetur adipiscing elit.',
                                                      textColor: whiteColor,
                                                      fontWeight:
                                                          FontWeight.w300,
                                                      textSize: 10,
                                                    ),
                                                    CustomText(
                                                      text:
                                                          '12 May, 2024 10:00 am',
                                                      textColor: whiteColor,
                                                      fontWeight:
                                                          FontWeight.w300,
                                                      textSize: 8,
                                                    ),
                                                  ],
                                                )),
                                              ],
                                            ),
                                          ),
                                        );
                                      }),
                                ),
                              ],
                            ),
                          ]))
                    ],
                  ),
                )
              ],
            ),
          ),
        ));
  }
}
