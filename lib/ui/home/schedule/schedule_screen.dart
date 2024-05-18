import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen>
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

  List<String> weeklyList = [
    "Monday",
    "Tuesday",
    "Wednesday",
    "Thursday",
    "Friday",
    "Saturday",
    "Sunday",
  ];

  List<String> weeklyListShortName = [
    "Mon",
    "Tues",
    "Wed",
    "Thu",
    "Fri",
    "Sat",
    "Sun",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Column(
          children: [
            Center(
                child: CustomText(
              text: "Schedule".toUpperCase(),
              textColor: greenColor,
              fontWeight: FontWeight.w500,
              textSize: 20,
            )),
            SizedBox(
              height: 1.5.h,
            ),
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
                      text: 'Monthly',
                    ),
                    Tab(
                      text: 'Weekly',
                    ),
                    Tab(
                      text: 'Daily',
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
                  SingleChildScrollView(
                    child: Container(
                      decoration: BoxDecoration(
                          border: Border.all(color: pinkColor),
                          borderRadius: BorderRadius.circular(15)),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  height: 5.h,
                                  decoration: BoxDecoration(
                                      border: Border.all(color: pinkColor),
                                      borderRadius: BorderRadius.only(
                                          topLeft: Radius.circular(15))),
                                  child: Center(
                                    child: CustomText(
                                      text: "Mon".toUpperCase(),
                                      textColor: greenColor,
                                      textSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Container(
                                  height: 5.h,
                                  decoration: BoxDecoration(
                                      border: Border.all(color: pinkColor)),
                                  child: Center(
                                    child: CustomText(
                                      text: "Tue".toUpperCase(),
                                      textColor: greenColor,
                                      textSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Container(
                                  height: 5.h,
                                  decoration: BoxDecoration(
                                      border: Border.all(color: pinkColor)),
                                  child: Center(
                                    child: CustomText(
                                      text: "Wed".toUpperCase(),
                                      textColor: greenColor,
                                      textSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Container(
                                  height: 5.h,
                                  decoration: BoxDecoration(
                                      border: Border.all(color: pinkColor)),
                                  child: Center(
                                    child: CustomText(
                                      text: "Thu".toUpperCase(),
                                      textColor: greenColor,
                                      textSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Container(
                                  height: 5.h,
                                  decoration: BoxDecoration(
                                      border: Border.all(color: pinkColor)),
                                  child: Center(
                                    child: CustomText(
                                      text: "Fri".toUpperCase(),
                                      textColor: greenColor,
                                      textSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Container(
                                  height: 5.h,
                                  decoration: BoxDecoration(
                                      border: Border.all(color: pinkColor)),
                                  child: Center(
                                    child: CustomText(
                                      text: "Sat".toUpperCase(),
                                      textColor: greenColor,
                                      textSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Container(
                                  height: 5.h,
                                  decoration: BoxDecoration(
                                      border: Border.all(color: pinkColor),
                                      borderRadius: BorderRadius.only(
                                          topRight: Radius.circular(15))),
                                  child: Center(
                                    child: CustomText(
                                      text: "Sun".toUpperCase(),
                                      textColor: greenColor,
                                      textSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          _buildCalendar(),
                        ],
                      ),
                    ),
                  ),
                  ListView.builder(
                      shrinkWrap: true,
                      itemCount: weeklyList.length,
                      itemBuilder: (context, index) {
                        String title = weeklyList[index];
                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 15, vertical: 15),
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                              color: index.isEven
                                  ? whiteColor.withAlpha(30)
                                  : Colors.transparent,
                              border: Border.all(
                                  color: whiteColor.withAlpha(30), width: 1.5),
                              borderRadius: BorderRadius.circular(5)),
                          child: Row(
                            children: [
                              Expanded(
                                  child: CustomText(
                                text: title,
                                textColor: whiteColor,
                                fontWeight: FontWeight.w500,
                                textSize: 10,
                              )),
                              Expanded(
                                  child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  CustomText(
                                    text: 'Event Registered:',
                                    textAlign: TextAlign.end,
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w300,
                                    textSize: 10,
                                  ),
                                  CustomText(
                                    text: '01',
                                    textAlign: TextAlign.end,
                                    textColor: greenColor,
                                    fontWeight: FontWeight.w600,
                                    textSize: 14,
                                  ),
                                ],
                              ))
                            ],
                          ),
                        );
                      }),
                  Column(
                    children: [
                      CustomText(
                        text: 'Monday, 12 May, 2024',
                        textAlign: TextAlign.end,
                        underline: true,
                        textColor: whiteColor,
                        fontWeight: FontWeight.w600,
                        textSize: 14,
                      ),
                      SizedBox(
                        height: 1.5.h,
                      ),
                      Expanded(
                        child: ListView.builder(
                            shrinkWrap: true,
                            itemCount: 8,
                            itemBuilder: (context, index) {
                              return InkWell(
                                onTap: () {
                                  Get.toNamed(Routes.scheduleDetailScreen);
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 15, vertical: 15),
                                  margin: const EdgeInsets.only(bottom: 10),
                                  decoration: BoxDecoration(
                                      color: index.isEven
                                          ? whiteColor.withAlpha(30)
                                          : Colors.transparent,
                                      border: Border.all(
                                          color: whiteColor.withAlpha(30),
                                          width: 1.5),
                                      borderRadius: BorderRadius.circular(5)),
                                  child: Row(
                                    children: [
                                      Expanded(
                                          child: CustomText(
                                        text: "Time\n10am - 12pm",
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w500,
                                        textSize: 10,
                                      )),
                                      Expanded(
                                          child: CustomText(
                                        text: "Event Name",
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w500,
                                        textSize: 10,
                                      )),
                                      Expanded(
                                          child: CustomText(
                                        text: 'Louisville, KY\nChurchill Downs',
                                        textAlign: TextAlign.end,
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w300,
                                        textSize: 10,
                                      )),
                                    ],
                                  ),
                                ),
                              );
                            }),
                      ),
                    ],
                  )
                ]))
          ],
        ),
      ),
    );
  }

  Widget _buildCalendar() {
    final DateTime now = DateTime.now();
    final int daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final int startingWeekday = firstDayOfMonth.weekday;

    List<Widget> dayWidgets = [];
    for (int i = 0; i < startingWeekday - 1; i++) {
      dayWidgets.add(Container());
    }

    for (int day = 1; day <= daysInMonth; day++) {
      dayWidgets.add(
        Container(
          height: 6.h,
          decoration: BoxDecoration(
            border: Border.all(color: pinkColor),
          ),
          child: Column(
            children: [
              CustomText(
                text: day.toString(),
                textColor: whiteColor,
                textSize: 13,
              ),
              Expanded(child: Container()),
              Image(
                image: const AssetImage("assets/images/ic_green_eye.png"),
                height: 2.5.h,
              ),
              SizedBox(
                height: 1.5.h,
              )
            ],
          ),
        ),
      );
    }

    return SizedBox(
      height: 59.h,
      child: GridView.count(
        physics: NeverScrollableScrollPhysics(),
        crossAxisCount: 7,
        childAspectRatio: 1 / 1.89,
        children: dayWidgets,
      ),
    );
  }

  commonList() {
    return ListView.builder(
        shrinkWrap: true,
        itemCount: 8,
        itemBuilder: (context, index) {
          return InkWell(
            onTap: () {
              Get.toNamed(Routes.opportunitiesDetailScreen);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                  color: index.isEven
                      ? whiteColor.withAlpha(30)
                      : Colors.transparent,
                  border:
                      Border.all(color: whiteColor.withAlpha(30), width: 1.5),
                  borderRadius: BorderRadius.circular(5)),
              child: Row(
                children: [
                  Expanded(
                      child: CustomText(
                    text: '4.29.24 - 5.5.24',
                    textColor: whiteColor,
                    fontWeight: FontWeight.w300,
                    textSize: 10,
                  )),
                  Expanded(
                      child: CustomText(
                    text: 'Kentucky Derby Lighting Assist',
                    textAlign: TextAlign.center,
                    textColor: whiteColor,
                    fontWeight: FontWeight.w300,
                    textSize: 10,
                  )),
                  Expanded(
                      child: CustomText(
                    text: 'Louisville, KY Churchill Downs',
                    textAlign: TextAlign.end,
                    textColor: whiteColor,
                    fontWeight: FontWeight.w300,
                    textSize: 10,
                  ))
                ],
              ),
            ),
          );
        });
  }
}
