import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/model/schedule_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/ui/home/schedule/controller/schedule_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_dropdown.dart';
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

  final scheduleController = Get.put(ScheduleController());

  @override
  void initState() {
    tabController = TabController(length: 3, vsync: this);
    tabController.addListener(() {});
    scheduleController.hitGetScheduleApi(0);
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

  final List<int> years =
  List.generate(31, (index) =>
  DateTime
      .now()
      .year - 10 + index);
  final List<String> months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December'
  ];

  void _previousMonth() {
    scheduleController.selectedDate.value = DateTime(
        scheduleController.selectedDate.value.year,
        scheduleController.selectedDate.value.month - 1);
    if (!scheduleController.isLoading.value) {
      scheduleController.hitGetScheduleApi(tabController.index);
    }
  }

  void _nextMonth() {
    scheduleController.selectedDate.value = DateTime(
        scheduleController.selectedDate.value.year,
        scheduleController.selectedDate.value.month + 1);
    if (!scheduleController.isLoading.value) {
      scheduleController.hitGetScheduleApi(tabController.index);
    }
  }

  void _previousWeek() {
    scheduleController.selectedDate.value =
        scheduleController.selectedDate.value.subtract(const Duration(days: 7));
    getWeekRange(scheduleController.selectedDate.value);
    if (!scheduleController.isLoading.value) {
      scheduleController.hitGetScheduleApi(tabController.index);
    }
  }

  void _nextWeek() {
    scheduleController.selectedDate.value =
        scheduleController.selectedDate.value.add(const Duration(days: 7));
    getWeekRange(scheduleController.selectedDate.value);
    if (!scheduleController.isLoading.value) {
      scheduleController.hitGetScheduleApi(tabController.index);
    }
  }

  void _previousDate() {
    scheduleController.selectedDate.value =
        scheduleController.selectedDate.value.subtract(const Duration(days: 1));
    if (!scheduleController.isLoading.value) {
      scheduleController.hitGetScheduleApi(tabController.index);
    }
  }

  void _nextDate() {
    scheduleController.selectedDate.value =
        scheduleController.selectedDate.value.add(const Duration(days: 1));
    if (!scheduleController.isLoading.value) {
      scheduleController.hitGetScheduleApi(tabController.index);
    }
  }

  String getDateRange(DateTime date) {
    return DateFormat('dd').format(date);
  }

  void _onMonthChanged(String? month) {
    if (month != null) {
      int monthIndex = months.indexOf(month) + 1;
      scheduleController.selectedDate.value = DateTime(
          scheduleController.selectedDate.value.year,
          monthIndex,
          scheduleController.selectedDate.value.day);
    }
    if (!scheduleController.isLoading.value) {
      scheduleController.hitGetScheduleApi(tabController.index);
    }
  }

  String getWeekRange(DateTime date) {
    DateTime startOfWeek = date.subtract(Duration(days: date.weekday - 1));
    DateTime endOfWeek = startOfWeek.add(const Duration(days: 6));

    // Check if endOfWeek is in the next month
    if (endOfWeek.month != startOfWeek.month) {
      // Set endOfWeek to the last day of the current month
      endOfWeek = DateTime(startOfWeek.year, startOfWeek.month + 1, 0);
    }
    scheduleController.weekDates.value =
    '${DateFormat('dd').format(startOfWeek)} - ${DateFormat('dd').format(
        endOfWeek)}';
    return scheduleController.weekDates.value;
  }

  void _onYearChanged(int? year) {
    if (year != null) {
      scheduleController.selectedDate.value =
          DateTime(year, scheduleController.selectedDate.value.month);
    }
    if (!scheduleController.isLoading.value) {
      scheduleController.hitGetScheduleApi(tabController.index);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: Obx(() {
        return Padding(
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
                    onTap: (index) {
                      scheduleController.hitGetScheduleApi(index);
                    },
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
                        Column(
                          children: [
                            Container(
                              height: 6.h,
                              decoration: BoxDecoration(
                                  border: Border.all(color: whiteColor),
                                  borderRadius: BorderRadius.circular(6)),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Expanded(
                                      flex: 2,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment
                                            .center,
                                        children: [
                                          SizedBox(
                                            width: 1.h,
                                          ),
                                          InkWell(
                                            onTap: _previousMonth,
                                            child: Image(
                                              image: const AssetImage(
                                                  "assets/images/ic_arrow_left.png"),
                                              height: 3.5.h,
                                            ),
                                          ),
                                          Expanded(
                                            child: Center(
                                              child: CustomText(
                                                text: months[scheduleController
                                                    .selectedDate.value.month -
                                                    1],
                                                textSize: 12,
                                                textColor: whiteColor,
                                              ),
                                            ),
                                          ),
                                          InkWell(
                                            onTap: _nextMonth,
                                            child: Image(
                                              image: const AssetImage(
                                                  "assets/images/ic_arrow_right.png"),
                                              height: 3.5.h,
                                            ),
                                          ),
                                        ],
                                      )),
                                  SizedBox(
                                    width: 2.h,
                                  ),
                                  Container(
                                    width: 0.3.w,
                                    height: double.infinity,
                                    color: whiteColor,
                                  ),
                                  SizedBox(
                                    width: 2.h,
                                  ),
                                  Expanded(
                                    child: Stack(
                                      children: [
                                        Container(
                                          height: double.infinity,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                                5),
                                          ),
                                          child: DropdownButtonHideUnderline(
                                            child: DropdownButton<int>(
                                              iconEnabledColor: Colors
                                                  .transparent,
                                              isExpanded: true,
                                              isDense: true,
                                              dropdownColor: Colors.white,
                                              borderRadius:
                                              BorderRadius.circular(10),
                                              hint: Text(
                                                scheduleController
                                                    .selectedDate.value.year
                                                    .toString(),
                                                style: TextStyle(
                                                  fontSize: 12.sp,
                                                  fontWeight: FontWeight.w400,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              items: years.map((int value) {
                                                return DropdownMenuItem<int>(
                                                  value: value,
                                                  child: Text(
                                                    value.toString(),
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                );
                                              }).toList(),
                                              onChanged: _onYearChanged,
                                            ),
                                          ),
                                        ),
                                        const Positioned.fill(
                                          child: Align(
                                            alignment: Alignment.centerRight,
                                            child: Padding(
                                              padding: EdgeInsets.only(
                                                  right: 15),
                                              child: Icon(
                                                Icons.keyboard_arrow_down_sharp,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              height: 2.h,
                            ),
                            Expanded(
                              child: SingleChildScrollView(
                                child: Column(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                          border: Border.all(color: pinkColor),
                                          borderRadius: BorderRadius.circular(6)),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Container(
                                                  height: 5.h,
                                                  decoration: BoxDecoration(
                                                      border:
                                                      Border.all(color: pinkColor),
                                                      borderRadius:
                                                      const BorderRadius.only(
                                                          topLeft:
                                                          Radius.circular(6))),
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
                                                      border:
                                                      Border.all(color: pinkColor)),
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
                                                      border:
                                                      Border.all(color: pinkColor)),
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
                                                      border:
                                                      Border.all(color: pinkColor)),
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
                                                      border:
                                                      Border.all(color: pinkColor)),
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
                                                      border:
                                                      Border.all(color: pinkColor)),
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
                                                      border:
                                                      Border.all(color: pinkColor),
                                                      borderRadius:
                                                      const BorderRadius.only(
                                                          topRight:
                                                          Radius.circular(6))),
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
                                    SizedBox(height: 4.h,),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            Container(
                              height: 6.h,
                              decoration: BoxDecoration(
                                  border: Border.all(color: whiteColor),
                                  borderRadius: BorderRadius.circular(6)),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Expanded(
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment
                                            .center,
                                        children: [
                                          SizedBox(
                                            width: 1.h,
                                          ),
                                          InkWell(
                                            onTap: _previousWeek,
                                            child: Image(
                                              image: const AssetImage(
                                                  "assets/images/ic_arrow_left.png"),
                                              height: 3.5.h,
                                            ),
                                          ),
                                          Expanded(
                                            child: Center(
                                              child: CustomText(
                                                text: getWeekRange(
                                                    scheduleController
                                                        .selectedDate.value),
                                                textSize: 12,
                                                textColor: whiteColor,
                                              ),
                                            ),
                                          ),
                                          InkWell(
                                            onTap: _nextWeek,
                                            child: Image(
                                              image: const AssetImage(
                                                  "assets/images/ic_arrow_right.png"),
                                              height: 3.5.h,
                                            ),
                                          ),
                                        ],
                                      )),
                                  SizedBox(
                                    width: 1.h,
                                  ),
                                  Container(
                                    width: 0.3.w,
                                    height: double.infinity,
                                    color: whiteColor,
                                  ),
                                  SizedBox(
                                    width: 1.h,
                                  ),
                                  SizedBox(
                                    width: 30.w,
                                    child: Stack(
                                      children: [
                                        Container(
                                          height: double.infinity,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                                5),
                                          ),
                                          child: DropdownButtonHideUnderline(
                                            child: DropdownButton<String>(
                                              iconEnabledColor: Colors
                                                  .transparent,
                                              isExpanded: true,
                                              isDense: true,
                                              dropdownColor: Colors.white,
                                              borderRadius:
                                              BorderRadius.circular(10),
                                              hint: Text(
                                                months[scheduleController
                                                    .selectedDate.value.month -
                                                    1],
                                                style: TextStyle(
                                                  fontSize: 12.sp,
                                                  fontWeight: FontWeight.w400,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              items: months.map((String value) {
                                                return DropdownMenuItem<String>(
                                                  value: value,
                                                  child: Text(
                                                    value.toString(),
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                );
                                              }).toList(),
                                              onChanged: _onMonthChanged,
                                            ),
                                          ),
                                        ),
                                        const Positioned.fill(
                                          child: Align(
                                            alignment: Alignment.centerRight,
                                            child: Padding(
                                              padding: EdgeInsets.only(
                                                  right: 15),
                                              child: Icon(
                                                Icons.keyboard_arrow_down_sharp,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                  Container(
                                    width: 0.3.w,
                                    height: double.infinity,
                                    color: whiteColor,
                                  ),
                                  SizedBox(
                                    width: 1.h,
                                  ),
                                  SizedBox(
                                    width: 22.w,
                                    child: Stack(
                                      children: [
                                        Container(
                                          height: double.infinity,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                                5),
                                          ),
                                          child: DropdownButtonHideUnderline(
                                            child: DropdownButton<int>(
                                              iconEnabledColor: Colors
                                                  .transparent,
                                              isExpanded: true,
                                              isDense: true,
                                              dropdownColor: Colors.white,
                                              borderRadius:
                                              BorderRadius.circular(10),
                                              hint: Text(
                                                scheduleController
                                                    .selectedDate.value.year
                                                    .toString(),
                                                style: TextStyle(
                                                  fontSize: 12.sp,
                                                  fontWeight: FontWeight.w400,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              items: years.map((int value) {
                                                return DropdownMenuItem<int>(
                                                  value: value,
                                                  child: Text(
                                                    value.toString(),
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                );
                                              }).toList(),
                                              onChanged: _onYearChanged,
                                            ),
                                          ),
                                        ),
                                        const Positioned.fill(
                                          child: Align(
                                            alignment: Alignment.centerRight,
                                            child: Padding(
                                              padding: EdgeInsets.only(
                                                  right: 15),
                                              child: Icon(
                                                Icons.keyboard_arrow_down_sharp,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              height: 2.h,
                            ),
                            Expanded(
                              child: ListView.builder(
                                  shrinkWrap: true,
                                  itemCount: scheduleController
                                      .weekDaysListWithData.length,
                                  itemBuilder: (context, index) {
                                    Map<String,
                                        dynamic> map = scheduleController
                                        .weekDaysListWithData[index];

                                    return InkWell(
                                      onTap: () {

                                          scheduleController.dailyList2.clear();
                                          scheduleController.selectedDate2
                                              .value =
                                              DateTime.parse(map["startDate"]);
                                          Get.toNamed(
                                              Routes.scheduleListScreen);
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 15, vertical: 15),
                                        margin: const EdgeInsets.only(
                                            bottom: 10),
                                        decoration: BoxDecoration(
                                            color: index.isEven
                                                ? whiteColor.withAlpha(30)
                                                : Colors.transparent,
                                            border: Border.all(
                                                color: whiteColor.withAlpha(30),
                                                width: 1.5),
                                            borderRadius: BorderRadius.circular(
                                                5)),
                                        child: Row(
                                          children: [
                                            Expanded(
                                                child: CustomText(
                                                  text: map["dayName"] ?? '',
                                                  textColor: whiteColor,
                                                  fontWeight: FontWeight.w500,
                                                  textSize: 10,
                                                )),
                                            Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                  CrossAxisAlignment.end,
                                                  children: [
                                                    CustomText(
                                                      text: 'Event Registered:',
                                                      textAlign: TextAlign.end,
                                                      textColor: whiteColor,
                                                      fontWeight: FontWeight
                                                          .w300,
                                                      textSize: 10,
                                                    ),
                                                    CustomText(
                                                      text: (map["eventCount"] ??
                                                          0).toString(),
                                                      textAlign: TextAlign.end,
                                                      textColor: greenColor,
                                                      fontWeight: FontWeight
                                                          .w600,
                                                      textSize: 14,
                                                    ),
                                                  ],
                                                ))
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
                            Container(
                              height: 6.h,
                              decoration: BoxDecoration(
                                  border: Border.all(color: whiteColor),
                                  borderRadius: BorderRadius.circular(6)),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Expanded(
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment
                                            .center,
                                        children: [
                                          SizedBox(
                                            width: 1.h,
                                          ),
                                          InkWell(
                                            onTap: _previousDate,
                                            child: Image(
                                              image: const AssetImage(
                                                  "assets/images/ic_arrow_left.png"),
                                              height: 3.5.h,
                                            ),
                                          ),
                                          Expanded(
                                            child: Center(
                                              child: CustomText(
                                                text: getDateRange(
                                                    scheduleController
                                                        .selectedDate.value),
                                                textSize: 12,
                                                textColor: whiteColor,
                                              ),
                                            ),
                                          ),
                                          InkWell(
                                            onTap: _nextDate,
                                            child: Image(
                                              image: const AssetImage(
                                                  "assets/images/ic_arrow_right.png"),
                                              height: 3.5.h,
                                            ),
                                          ),
                                        ],
                                      )),
                                  SizedBox(
                                    width: 1.h,
                                  ),
                                  Container(
                                    width: 0.3.w,
                                    height: double.infinity,
                                    color: whiteColor,
                                  ),
                                  SizedBox(
                                    width: 1.h,
                                  ),
                                  SizedBox(
                                    width: 30.w,
                                    child: Stack(
                                      children: [
                                        Container(
                                          height: double.infinity,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                                5),
                                          ),
                                          child: DropdownButtonHideUnderline(
                                            child: DropdownButton<String>(
                                              iconEnabledColor: Colors
                                                  .transparent,
                                              isExpanded: true,
                                              isDense: true,
                                              dropdownColor: Colors.white,
                                              borderRadius:
                                              BorderRadius.circular(10),
                                              hint: Text(
                                                months[scheduleController
                                                    .selectedDate.value.month -
                                                    1],
                                                style: TextStyle(
                                                  fontSize: 12.sp,
                                                  fontWeight: FontWeight.w400,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              items: months.map((String value) {
                                                return DropdownMenuItem<String>(
                                                  value: value,
                                                  child: Text(
                                                    value.toString(),
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                );
                                              }).toList(),
                                              onChanged: _onMonthChanged,
                                            ),
                                          ),
                                        ),
                                        const Positioned.fill(
                                          child: Align(
                                            alignment: Alignment.centerRight,
                                            child: Padding(
                                              padding: EdgeInsets.only(
                                                  right: 15),
                                              child: Icon(
                                                Icons.keyboard_arrow_down_sharp,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                  Container(
                                    width: 0.3.w,
                                    height: double.infinity,
                                    color: whiteColor,
                                  ),
                                  SizedBox(
                                    width: 1.h,
                                  ),
                                  SizedBox(
                                    width: 22.w,
                                    child: Stack(
                                      children: [
                                        Container(
                                          height: double.infinity,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                                5),
                                          ),
                                          child: DropdownButtonHideUnderline(
                                            child: DropdownButton<int>(
                                              iconEnabledColor: Colors
                                                  .transparent,
                                              isExpanded: true,
                                              isDense: true,
                                              dropdownColor: Colors.white,
                                              borderRadius:
                                              BorderRadius.circular(10),
                                              hint: Text(
                                                scheduleController
                                                    .selectedDate.value.year
                                                    .toString(),
                                                style: TextStyle(
                                                  fontSize: 12.sp,
                                                  fontWeight: FontWeight.w400,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              items: years.map((int value) {
                                                return DropdownMenuItem<int>(
                                                  value: value,
                                                  child: Text(
                                                    value.toString(),
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                );
                                              }).toList(),
                                              onChanged: _onYearChanged,
                                            ),
                                          ),
                                        ),
                                        const Positioned.fill(
                                          child: Align(
                                            alignment: Alignment.centerRight,
                                            child: Padding(
                                              padding: EdgeInsets.only(
                                                  right: 15),
                                              child: Icon(
                                                Icons.keyboard_arrow_down_sharp,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              height: 2.h,
                            ),
                            Expanded(
                              child: ListView.builder(
                                  shrinkWrap: true,
                                  itemCount: scheduleController.dailyList
                                      .length,
                                  itemBuilder: (context, index) {
                                    EventData eventData =
                                    scheduleController.dailyList[index];
                                    return InkWell(
                                      onTap: () {
                                        scheduleController.sessionId.value = eventData.sessionId??"";
                                        scheduleController.positionId.value = eventData.id??"";
                                        Get.toNamed(
                                            Routes.scheduleDetailScreen);
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 15, vertical: 15),
                                        margin: const EdgeInsets.only(
                                            bottom: 10),
                                        decoration: BoxDecoration(
                                            color: index.isEven
                                                ? whiteColor.withAlpha(30)
                                                : Colors.transparent,
                                            border: Border.all(
                                                color: whiteColor.withAlpha(30),
                                                width: 1.5),
                                            borderRadius: BorderRadius.circular(
                                                5)),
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
                                                  text: eventData.eventName ??
                                                      "",
                                                  textColor: whiteColor,
                                                  fontWeight: FontWeight.w500,
                                                  textAlign: TextAlign.center,
                                                  textSize: 10,
                                                )),
                                            Expanded(
                                                child: CustomText(
                                                  text: eventData.sessionName ??
                                                      '',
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
        );
      }),
    );
  }

  Widget _buildCalendar() {
    final DateTime now = scheduleController.selectedDate.value;
    final int daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final int startingWeekday = firstDayOfMonth.weekday;

    List<Widget> dayWidgets = [];
    for (int i = 0; i < startingWeekday - 1; i++) {
      dayWidgets.add(Container());
    }

    for (int day = 1; day <= daysInMonth; day++) {
      bool showEye = false;

      for (String date in scheduleController.monthDates.value) {
        if (day.toString() == date) {
          showEye = true;
        }
      }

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
              showEye
                  ? InkWell(
                onTap: () {
                  scheduleController.dailyList2.clear();
                  scheduleController.selectedDate2.value = DateTime(
                      scheduleController.selectedDate2.value.year,
                      scheduleController.selectedDate2.value.month,
                      day);
                  Get.toNamed(Routes.scheduleListScreen);
                },
                child: Image(
                  image:
                  const AssetImage("assets/images/ic_green_eye.png"),
                  height: 2.5.h,
                ),
              )
                  : SizedBox(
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
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 7,
        childAspectRatio: 1 / 1.89,
        children: dayWidgets,
      ),
    );
  }
}
