import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:showphaze/ui/home/notification/controller/notification_controller.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:sizer/sizer.dart';
import 'package:swipe_refresh/swipe_refresh.dart';

import '../../../network/model/notification_model.dart';
import '../../../widgets/colors.dart';
import '../../../widgets/custom_text.dart';
import '../../../widgets/custom_widgets.dart';

class AdminNotificationScreen extends StatefulWidget {
  const AdminNotificationScreen({super.key});

  @override
  State<AdminNotificationScreen> createState() =>
      _AdminNotificationScreenState();
}

class _AdminNotificationScreenState extends State<AdminNotificationScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  final notificationController = Get.put(NotificationController());

  @override
  void initState() {
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {});
    super.initState();
  }

  final dateFromController = TextEditingController();
  final dateToController = TextEditingController();

  DateTime selectedDate = DateTime.now();

  Future<void> _selectDate(BuildContext context, bool fromDate) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime(2015, 8),
        lastDate: DateTime(3000));
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        if (fromDate) {
          dateFromController.text =
              CustomWidgets.formattedStringDate(selectedDate.toIso8601String());
        } else {
          dateToController.text =
              CustomWidgets.formattedStringDate(selectedDate.toIso8601String());
        }
      });
    }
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
            image: const AssetImage(
              "assets/images/ic_loginbg.png",
            ),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.7),
              BlendMode.darken,
            ),
          ),
        ),
        child: Obx(() {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Column(
              children: [
                CommonToolBar(),
                SizedBox(
                  height: 1.5.h,
                ),
                Center(
                    child: CustomText(
                  text: "Notifications".toUpperCase(),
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
                          text: 'All Notifications',
                        ),
                        Tab(
                          text: 'Unread',
                        ),
                      ]),
                ),
                Expanded(
                    child: TabBarView(
                        physics: const NeverScrollableScrollPhysics(),
                        controller: tabController,
                        children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            height: 2.h,
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: InkWell(
                                  onTap: () {
                                    _selectDate(context, true);
                                  },
                                  child: CustomTextField(
                                    controller: dateFromController,
                                    enabled: false,
                                    hintText: "Select Date",
                                    heading: "Date From",
                                    suffixIcon: "assets/images/ic_calender.png",
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 3.w,
                              ),
                              Expanded(
                                child: InkWell(
                                  onTap: () {
                                    _selectDate(context, false);
                                  },
                                  child: CustomTextField(
                                    controller: dateToController,
                                    enabled: false,
                                    hintText: "Select Date",
                                    heading: "Date To",
                                    suffixIcon: "assets/images/ic_calender.png",
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(
                            height: 2.h,
                          ),
                          commonListView(
                              notificationController.notificationList.value)
                        ],
                      ),
                      Column(
                        children: [
                          SizedBox(
                            height: 2.h,
                          ),
                          commonListView(
                              notificationController.notificationList.value)
                        ],
                      )
                    ]))
              ],
            ),
          );
        }),
      ),
    );
  }

  Future<void> _refresh() async {
    notificationController.hitGetNotificationsApi();
  }

  commonListView(List<dynamic> list) {
    return Expanded(
      child: ListView.builder(
          shrinkWrap: true,
          itemCount: 4,
          itemBuilder: (context, index) {
            return Column(
              children: [
                index == 0
                    ? CustomText(
                        text: "May 12, 2024",
                        textAlign: TextAlign.end,
                        textColor: whiteColor,
                        fontWeight: FontWeight.w300,
                        textSize: 9,
                      )
                    : Container(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                  margin: const EdgeInsets.only(top: 10),
                  decoration: BoxDecoration(
                      color: whiteColor.withAlpha(30),
                      border: Border.all(
                          color: whiteColor.withAlpha(30), width: 1.5),
                      borderRadius: BorderRadius.circular(5)),
                  child: Row(
                    children: [
                      Image(
                        image: AssetImage("assets/images/ic_calender.png"),
                        height: 4.5.h,
                      ),
                      SizedBox(
                        width: 3.w,
                      ),
                      Expanded(
                          child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            text: "Notification Title",
                            textColor: whiteColor,
                            fontWeight: FontWeight.w500,
                            textSize: 10,
                          ),
                          CustomText(
                            text:
                                "Lorem ipsum dolor sit amet, consectetur adipiscing elit. arcu.",
                            textColor: whiteColor,
                            fontWeight: FontWeight.w300,
                            textSize: 10,
                          ),
                          CustomText(
                            text: "May 12, 2024 - 10:00 AM",
                            textAlign: TextAlign.end,
                            textColor: whiteColor,
                            fontWeight: FontWeight.w300,
                            textSize: 9,
                          ),
                        ],
                      ))
                    ],
                  ),
                ),
              ],
            );
          }),
    );
  }
}
