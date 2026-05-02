import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/ui/home/schedule/controller/schedule_controller.dart';
import 'package:sizer/sizer.dart';

import '../../../network/model/schedule_model.dart';
import '../../../routes/Routes.dart';
import '../../../widgets/colors.dart';
import '../../../widgets/common_toolbar.dart';
import '../../../widgets/custom_text.dart';
import '../../../widgets/custom_widgets.dart';
import 'package:showphaze/widgets/custom_background_container.dart';

class ScheduleListScreen extends StatefulWidget {
  const ScheduleListScreen({super.key});

  @override
  State<ScheduleListScreen> createState() => _ScheduleListScreenState();
}

class _ScheduleListScreenState extends State<ScheduleListScreen> {
  final scheduleController = Get.put(ScheduleController());

  @override
  void initState() {
    super.initState();
    scheduleController.hitGetScheduleApiForList();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    scheduleController.updateUserProfile();
    super.dispose();
  }

  void _previousDate() {
    scheduleController.selectedDate2.value = scheduleController
        .selectedDate2.value
        .subtract(const Duration(days: 1));
    scheduleController.hitGetScheduleApiForList();
  }

  void _nextDate() {
    scheduleController.selectedDate2.value =
        scheduleController.selectedDate2.value.add(const Duration(days: 1));
    scheduleController.hitGetScheduleApiForList();
  }

  String getDateRange(DateTime date) {
    return DateFormat('dd').format(date);
  }

  final List<int> years =
      List.generate(31, (index) => DateTime.now().year - 10 + index);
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

  void _onMonthChanged(String? month) {
    if (month != null) {
      int monthIndex = months.indexOf(month) + 1;
      scheduleController.selectedDate2.value = DateTime(
          scheduleController.selectedDate2.value.year,
          monthIndex,
          scheduleController.selectedDate2.value.day);
    }
    scheduleController.hitGetScheduleApiForList();
  }

  void _onYearChanged(int? year) {
    if (year != null) {
      scheduleController.selectedDate2.value =
          DateTime(year, scheduleController.selectedDate2.value.month);
    }
    scheduleController.hitGetScheduleApiForList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: CustomBackgroundContainer(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            child: Column(
              children: [
                CommonToolBar(),
                SizedBox(
                  height: 2.h,
                ),
                Obx(() {
                  return Expanded(
                    child: Column(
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
                                mainAxisAlignment: MainAxisAlignment.center,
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
                                        text: getDateRange(scheduleController
                                            .selectedDate2.value),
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
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: DropdownButtonHideUnderline(
                                        child: DropdownButton<String>(
                                          iconEnabledColor: Colors.transparent,
                                          isExpanded: true,
                                          isDense: true,
                                          dropdownColor: Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          hint: Text(
                                            months[scheduleController
                                                    .selectedDate2.value.month -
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
                                          padding: EdgeInsets.only(right: 15),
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
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: DropdownButtonHideUnderline(
                                        child: DropdownButton<int>(
                                          iconEnabledColor: Colors.transparent,
                                          isExpanded: true,
                                          isDense: true,
                                          dropdownColor: Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          hint: Text(
                                            scheduleController
                                                .selectedDate2.value.year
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
                                          padding: EdgeInsets.only(right: 15),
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
                              itemCount: scheduleController.dailyList2.length,
                              itemBuilder: (context, index) {
                                EventData eventData =
                                    scheduleController.dailyList2[index];
                                return InkWell(
                                  onTap: () {
                                    scheduleController.sessionId.value =
                                        eventData.sessionId ?? "";
                                    scheduleController.eventId.value =
                                        eventData.eventId ?? "";
                                    scheduleController.positionId.value =
                                        eventData.id ?? "";
                                    Get.toNamed(Routes.scheduleDetailScreen,
                                        arguments: {
                                          "showNotes": eventData.positionName
                                              ?.contains("Crew")
                                        });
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
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              CustomText(
                                                text: eventData.eventName ?? "",
                                                textColor: whiteColor,
                                                fontWeight: FontWeight.w500,
                                                textSize: 10,
                                              ),
                                              eventData.startTime == "TBD" ||
                                                      eventData.endTime == 'TBD'
                                                  ? CustomText(
                                                      text:
                                                          "TBD: ${eventData.numberOfHours ?? ""} Hours",
                                                      textColor: whiteColor,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      textSize: 10,
                                                    )
                                                  : CustomText(
                                                      text:
                                                          "${eventData.startTime != null ? CustomWidgets.utcToTimezone(eventData.startTime ?? "", eventData.eventTimeZone ?? "") : ""} - ${eventData.endTime != null ? CustomWidgets.utcToTimezone(eventData.endTime ?? "", eventData.eventTimeZone ?? "") : ""}",
                                                      textColor: whiteColor,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      textSize: 10,
                                                    ),
                                            ],
                                          ),
                                        ),
                                        Expanded(
                                          child: CustomText(
                                            text:
                                                "${eventData.positionName ?? ""}${eventData.positionOrder != null && eventData.positionOrder != 0 ? " -${eventData.positionOrder}" : ""}",
                                            textColor: whiteColor,
                                            fontWeight: FontWeight.w500,
                                            textAlign: TextAlign.center,
                                            textSize: 10,
                                          ),
                                        ),
                                        Expanded(
                                          child: CustomText(
                                            text: eventData.eventVenue ?? '',
                                            textAlign: TextAlign.end,
                                            textColor: whiteColor,
                                            fontWeight: FontWeight.w300,
                                            textSize: 10,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
