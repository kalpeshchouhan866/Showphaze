import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/ui/home/notification/controller/notification_controller.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:sizer/sizer.dart';
import '../../../storage/get_storage.dart';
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
  final userModel = Get.find<Storage>().restoreUserData();
  final ScrollController scrollController = ScrollController();
  
  @override
  void initState() {
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      if (tabController.index == 1) {
        if (userModel.userRole == "FreelanceEC") {
          // For freelance, unread tab shows same data filtered
        } else {
          notificationController.hitUpdateNotificationStatusApi();
          notificationController.hitGetNotificationCountApi();
        }
      }
    });
    
    if (userModel.userRole == "FreelanceEC") {
      notificationController.hitGetFreelanceEcNotificationsApi();
      notificationController.hitGetFreelanceEcNotificationCountApi();
      
      // Add scroll listener for pagination
      scrollController.addListener(() {
        if (scrollController.position.pixels >= 
            scrollController.position.maxScrollExtent - 100) {
          notificationController.loadMoreFreelanceNotifications();
        }
      });
    } else {
      notificationController.hitGetNotificationsApi();
      notificationController.hitGetNotificationCountApi();
    }

    // Initialize notifications system
    notificationController.initializeNotifications();

    super.initState();
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  final dateFromController = TextEditingController();
  final dateToController = TextEditingController();

  DateTime? selectedFromDate;
  DateTime? selectedToDate;

  DateTime selectedDate = DateTime.now();

  Future<void> _selectDate(BuildContext context, bool fromDate) async {
    DateTime initialDate = DateTime.now();
    if (!fromDate && selectedFromDate != null) {
      initialDate = selectedFromDate!;
    } else if (fromDate && selectedToDate != null) {
      initialDate = selectedToDate!;
    }
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: initialDate,
        firstDate: fromDate
            ? DateTime(2015, 8)
            : (selectedFromDate ?? DateTime(2015, 8)),
        lastDate: DateTime(3000));
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        if (fromDate) {
          selectedFromDate = picked;
          notificationController.startDate.value =
              CustomWidgets.formattedStringDate(selectedDate.toIso8601String());
          dateFromController.text = notificationController.startDate.value;
        } else {
          selectedToDate = picked;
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
    bool isMobile = MediaQueryData.fromView(WidgetsBinding.instance.window)
            .size
            .shortestSide <
        600;
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: CustomBackgroundContainer(
        child: Column(
          children: [
            // if (widget.isClient) SizedBox(height: 4.h),
            // if (widget.isClient) CommonHeading(),
            Expanded(
              child: Obx(() {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Column(
                    children: [
                      CommonToolBar(),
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
                                // Date filters only for non-freelance users
                                if (userModel.userRole != "FreelanceEC")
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
                                  userModel.userRole == "FreelanceEC"
                                      ? notificationController.freelanceNotificationList.value
                                      : notificationController.notificationList.value,
                                  false
                                )
                              ],
                            ),
                            Column(
                              children: [
                                commonListView(
                                  userModel.userRole == "FreelanceEC"
                                      ? notificationController.freelanceNotificationList
                                          .where((n) => n is! String && !(n['read'] ?? false))
                                          .toList()
                                      : notificationController.unreadNotificationList.value,
                                  true
                                )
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
      ),
    );
  }

  commonListView(List<dynamic> list, bool isUnreadTab) {
    return Expanded(
      child: RefreshIndicator(
          backgroundColor: pinkColor,
          color: whiteColor,
          onRefresh: () async {
            if (userModel.userRole == "FreelanceEC") {
              await notificationController.refreshFreelanceNotifications();
              await notificationController.hitGetFreelanceEcNotificationCountApi();
            } else {
              await notificationController.hitGetNotificationsApi();
              await notificationController.hitGetNotificationCountApi();
            }
          },
          child: list.isEmpty
              ? Center(
                  child: CustomText(
                    text: "No notifications",
                    textColor: whiteColor,
                  ),
                )
              : ListView.builder(
                  controller: !isUnreadTab && userModel.userRole == "FreelanceEC" 
                      ? scrollController 
                      : null,
                  shrinkWrap: true,
                  itemCount: list.length + 
                      (notificationController.isLoadingMore.value && 
                       userModel.userRole == "FreelanceEC" && 
                       !isUnreadTab ? 1 : 0),
                  itemBuilder: (context, index) {
                    // Show loading indicator
                    if (index == list.length) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16.0),
                          child: CircularProgressIndicator(
                            color: whiteColor,
                            strokeWidth: 2,
                          ),
                        ),
                      );
                    }
                    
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
                                    text: notificationModel
                                            .toString()
                                            .isNotEmpty
                                        ? CustomWidgets
                                            .formattedStringDateTimeWithFormatIOS(
                                                notificationModel,
                                                "E MM/dd/yyyy")
                                        : "",
                                    textAlign: TextAlign.end,
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w300,
                                    textSize: 9,
                                  ),
                                ],
                              )
                            : InkWell(
                                onTap: () {
                                  // Handle notification tap
                                  if (userModel.userRole == "FreelanceEC") {
                                    // Handle freelance notification tap
                                  } else if (notificationModel.category == 'chat' &&
                                      notificationModel.chatId != null) {
                                    // Navigate to chat screen
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 15, vertical: 15),
                                  margin: const EdgeInsets.only(top: 10),
                                  decoration: BoxDecoration(
                                      color: userModel.userRole == "FreelanceEC"
                                          ? (notificationModel['read'] ?? false)
                                              ? whiteColor.withAlpha(30)
                                              : greenColor.withAlpha(80)
                                          : (notificationModel.read ?? false)
                                              ? whiteColor.withAlpha(30)
                                              : greenColor.withAlpha(80),
                                      border: Border.all(
                                          color: whiteColor.withAlpha(30),
                                          width: 1.5),
                                      borderRadius: BorderRadius.circular(5)),
                                  child: Row(
                                    children: [
                                      Image(
                                        image: userModel.userRole == "FreelanceEC"
                                            ? const AssetImage("assets/images/ic_calender.png")
                                            : notificationModel.category == 'chat'
                                                ? const AssetImage("assets/images/ic_chat.png")
                                                : const AssetImage("assets/images/ic_calender.png"),
                                        height: 4.5.h,
                                      ),
                                      SizedBox(
                                        width: 3.w,
                                      ),
                                      Expanded(
                                          child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          CustomText(
                                            text: userModel.userRole == "FreelanceEC"
                                                ? notificationModel['notificationTitle'] ?? ""
                                                : notificationModel.notificationTitle ?? "",
                                            textColor: whiteColor,
                                            fontWeight: FontWeight.w500,
                                            textSize: 10,
                                          ),
                                          CustomText(
                                            text: userModel.userRole == "FreelanceEC"
                                                ? notificationModel['notificationDescription'] ?? ''
                                                : notificationModel.notificationDescription ?? '',
                                            textColor: whiteColor,
                                            fontWeight: FontWeight.w300,
                                            textSize: 10,
                                          ),
                                          CustomText(
                                            text: userModel.userRole == "FreelanceEC"
                                                ? (notificationModel['sentDate'] != null
                                                    ? CustomWidgets
                                                        .formattedStringDateTimeWithFormatIOSNotification(
                                                            notificationModel['sentDate'] ?? "",
                                                            "MM/dd/yyyy - hh:mm a")
                                                    : '')
                                                : (notificationModel.createdAt != null
                                                    ? CustomWidgets
                                                        .formattedStringDateTimeWithFormatIOSNotification(
                                                            notificationModel.createdAt ?? "",
                                                            "MM/dd/yyyy - hh:mm a")
                                                    : ''),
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
                              ),
                      ],
                    );
                  })),
    );
  }
}