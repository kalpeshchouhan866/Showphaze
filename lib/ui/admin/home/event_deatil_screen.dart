import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_dropdown.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../../widgets/colors.dart';
import '../../../widgets/custom_text_field.dart';

class EventDetailScreen extends StatefulWidget {
  const EventDetailScreen({super.key});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  @override
  void initState() {
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      setState(() {});
    });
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
                              fontSize: 12.sp,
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
                          Container(),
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

  pageEventDetail() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomDropdownButton(
              selectedValue: "Search Coordinator",
              heading: "Assign Coordinator",
              items: ["Assign Coordinator1", "Assign Coordinator2"],
              onChanged: (value) {}),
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
            padding: EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  text: "Event Name:",
                  textColor: pinkColor,
                  textSize: 11,
                ),
                CustomText(
                  text: "Something",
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
                  text: "Some Location 12,  Name Here, City, State.",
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
                          text: "12-12-2023",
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
                          text: "12-12-2023",
                          textColor: whiteColor,
                          textSize: 12,
                        ),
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
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
                border: Border.all(color: pinkColor),
                borderRadius: BorderRadius.circular(5)),
            padding: EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: CustomText(
                        text: "Full Name:",
                        textColor: pinkColor,
                        textSize: 11,
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          CustomText(
                            text: "Full Name: ",
                            textColor: pinkColor,
                            textSize: 11,
                          ),
                          CustomText(
                            text: "1234562023",
                            textColor: whiteColor,
                            textSize: 12,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: CustomText(
                        text: "Something",
                        textColor: whiteColor,
                        textSize: 12,
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          CustomText(
                            text: "Email: ",
                            textColor: pinkColor,
                            textSize: 11,
                          ),
                          CustomText(
                            text: "abc@abc.com",
                            textColor: whiteColor,
                            textSize: 12,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 0.5.h,
                ),
                Row(
                  children: [
                    Expanded(
                      child: CustomText(
                        text: "Location: ",
                        textColor: pinkColor,
                        textSize: 11,
                      ),
                    ),
                    Expanded(
                      child: CustomText(
                        text: "Company Name: ",
                        textColor: pinkColor,
                        textSize: 11,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: CustomText(
                        text: "Some Location 12,  Name Here, City, State.",
                        textColor: whiteColor,
                        textSize: 12,
                      ),
                    ),
                    Expanded(
                      child: CustomText(
                        text: "Company Name Private Limited",
                        textColor: whiteColor,
                        textSize: 12,
                      ),
                    ),
                  ],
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
              physics: NeverScrollableScrollPhysics(),
              itemCount: 3,
              itemBuilder: (context, index) {
                return Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(15),
                  margin: EdgeInsets.only(bottom: 15),
                  decoration: BoxDecoration(
                      border: Border.all(color: pinkColor),
                      borderRadius: BorderRadius.circular(5)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CustomText(
                            text: "Meeting Room 1",
                            textColor: whiteColor,
                            textSize: 13,
                          ),
                          SizedBox(
                            width: 2.w,
                          ),
                          Image(
                            image: AssetImage("assets/images/ic_star.png"),
                            height: 2.h,
                          ),
                          SizedBox(
                            width: 2.w,
                          ),
                          CustomText(
                            text: "12 Positions",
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
                        text: "Start from 12 Jan, 2023 - Ends at 15 Jan, 2023",
                        textColor: whiteColor,
                        fontWeight: FontWeight.w300,
                        textSize: 10,
                      ),
                      SizedBox(
                        height: 1.5.h,
                      ),
                      Row(
                        children: [
                          Image(
                            image:
                                AssetImage("assets/images/ic_edit_admin.png"),
                            height: 4.25.h,
                          ),
                          SizedBox(
                            width: 4.w,
                          ),
                          Image(
                            image:
                                AssetImage("assets/images/ic_delete_admin.png"),
                            height: 4.2.h,
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              })
        ],
      ),
    );
  }
}
