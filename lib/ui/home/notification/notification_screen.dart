import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:showphaze/ui/home/notification/controller/notification_controller.dart';
import 'package:showphaze/widgets/common_heading.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:sizer/sizer.dart';
import '../../../widgets/colors.dart';
import '../../../widgets/custom_text.dart';
import '../../../widgets/custom_widgets.dart';

class NotificationScreen extends StatefulWidget {
  final bool isClient;
  const NotificationScreen({
    super.key,
    this.isClient = false,
  });

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  final notificationController = Get.put(NotificationController());

  @override
  void initState() {
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      if (tabController.index == 1) {
        notificationController.hitUpdateNotificationStatusApi();
      }
    });
    notificationController.hitGetNotificationsApi();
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
          notificationController.startDate.value =
              CustomWidgets.formattedStringDate(selectedDate.toIso8601String());
          dateFromController.text = notificationController.startDate.value;
        } else {
          notificationController.endDate.value =
              CustomWidgets.formattedStringDate(selectedDate.toIso8601String());
          dateToController.text = notificationController.endDate.value;
        }
        notificationController.hitGetNotificationsApi();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isMobile = MediaQueryData.fromWindow(WidgetsBinding.instance.window)
            .size
            .shortestSide <
        600;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          if (widget.isClient) SizedBox(height: 4.h),
          if (widget.isClient) CommonHeading(),
          Expanded(
            child: Obx(() {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Column(
                  children: [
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
                                        suffixIcon:
                                            "assets/images/ic_calender.png",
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
                                        suffixIcon:
                                            "assets/images/ic_calender.png",
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              commonListView(
                                  notificationController.notificationList.value)
                            ],
                          ),
                          Column(
                            children: [
                              commonListView(notificationController
                                  .unreadNotificationList.value)
                            ],
                          )
                        ]))
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  commonListView(List<dynamic> list) {
    return Expanded(
      child: RefreshIndicator(
          backgroundColor: pinkColor,
          color: whiteColor,
          onRefresh: () async {
            notificationController.hitGetNotificationsApi();
          },
          child: ListView.builder(
              shrinkWrap: true,
              itemCount: list.length,
              itemBuilder: (context, index) {
                final notificationModel = list[index];
                return Column(
                  children: [
                    notificationModel is String
                        ? Column(
                            children: [
                              SizedBox(
                                height: 2.h,
                              ),
                              CustomText(
                                text: notificationModel.toString().isNotEmpty
                                    ? CustomWidgets
                                        .formattedStringDateTimeWithFormatIOS(
                                            notificationModel, "MM/dd/yyyy")
                                    : "",
                                textAlign: TextAlign.end,
                                textColor: whiteColor,
                                fontWeight: FontWeight.w300,
                                textSize: 9,
                              ),
                            ],
                          )
                        : Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 15, vertical: 15),
                            margin: const EdgeInsets.only(top: 10),
                            decoration: BoxDecoration(
                                color: (notificationModel.read ?? false)
                                    ? whiteColor.withAlpha(30)
                                    : greenColor.withAlpha(80),
                                border: Border.all(
                                    color: whiteColor.withAlpha(30),
                                    width: 1.5),
                                borderRadius: BorderRadius.circular(5)),
                            child: Row(
                              children: [
                                Image(
                                  image: const AssetImage(
                                      "assets/images/ic_calender.png"),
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
                                      text:
                                          notificationModel.notificationTitle ??
                                              "",
                                      textColor: whiteColor,
                                      fontWeight: FontWeight.w500,
                                      textSize: 10,
                                    ),
                                    CustomText(
                                      text: notificationModel
                                              .notificationDescription ??
                                          '',
                                      textColor: whiteColor,
                                      fontWeight: FontWeight.w300,
                                      textSize: 10,
                                    ),
                                    CustomText(
                                      text: notificationModel.createdAt != null
                                          ? CustomWidgets
                                              .formattedStringDateTimeWithFormatIOSNotification(
                                                  notificationModel.createdAt ??
                                                      "",
                                                  "MM/dd/yyyy - hh:mm a")
                                          : '',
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
              })),
    );
  }
}
