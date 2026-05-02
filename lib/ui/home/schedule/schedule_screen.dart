import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/model/schedule_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/home/notesOneToOne/controller/notes_controller.dart';
import 'package:showphaze/ui/home/scan_qr/qr_scanner_screen.dart';
import 'package:showphaze/ui/home/schedule/controller/schedule_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_notes_widget.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:showphaze/ui/admin/onboarding_links/controller/onboarding_links_controller.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  final scheduleController = Get.put(ScheduleController());
  final onboardingLinksController = Get.put(OnboardingLinksController());
  UserModel? userModel;

  @override
  void initState() {
    tabController = TabController(length: 3, vsync: this);
    tabController.addListener(() {});
    userModel = Get.find<Storage>().restoreUserData();

    scheduleController.hitGetScheduleApi(0);
    scheduleController.updateUserProfile();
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
  final notesController = Get.find<NotesController>();

  void _previousMonth() {
    scheduleController.selectedDate.value = DateTime(
        scheduleController.selectedDate.value.year,
        scheduleController.selectedDate.value.month - 1);
    if (!scheduleController.isLoading.value) {
      scheduleController.hitGetScheduleApi(tabController.index);
    }
  }

  void launchSupportEmail() async {
    // final hasCompany = companyName != null && companyName.trim().isNotEmpty;
    // final String companyPart = hasCompany ? ', $companyName' : '';

//     final String subject = Uri.encodeComponent(
//       'Following Up on My Profile Review at ShowPhaze – $clientName$companyPart',
//     );

//     final String body = Uri.encodeComponent(
//       '''Dear ShowPhaze Team,

// I am writing to follow up on the status of my profile review.

// Client Name: $clientName${hasCompany ? '\nCompany Name: $companyName' : ''}

// Please let me know if you need anything further from my end.

// Thank you,
// $clientName''',
//     );

    final Uri emailUri = Uri.parse('mailto:payroll@showphaze.com');

    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri, mode: LaunchMode.externalApplication);
    } else {
      // Optional: show a message to the user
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
        '${DateFormat('dd').format(startOfWeek)} - ${DateFormat('dd').format(endOfWeek)}';
    return scheduleController.weekDates.value;
  }

  void _onYearChanged(dynamic year) {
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
    bool isMobile = MediaQueryData.fromView(WidgetsBinding.instance.window)
            .size
            .shortestSide <
        600;
    return Obx(() {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Column(
          children: [
            Container(
              height: 5.5.h,
              decoration: BoxDecoration(
                  border: Border.all(color: whiteColor, width: 2),
                  borderRadius: BorderRadius.circular(5)),
              child: Row(
                children: [
                  // if (userModel?.isApproved ?? false)
                  if (userModel?.contractorType == "1099" ||
                      userModel?.contractorType == "V.C.")
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          userModel = Get.find<Storage>().restoreUserData();
                          if (userModel?.isADPCompleted ?? false) {
                            await onboardingLinksController
                                .fetchContractorTypeLinks(hideLoader: false);
                            bool linkFound = onboardingLinksController
                                .contractorTypeLinks
                                .any((element) =>
                                    element.contractorType.toLowerCase() ==
                                    userModel?.contractorType?.toLowerCase());

                            if (linkFound) {
                              Get.toNamed(Routes.gustoWebViewScreen);
                            } else {
                              CustomWidgets.alertSnackBar(const Column(
                                children: [
                                  CustomText(
                                    text:
                                        "No link found for this contractor type.",
                                    textColor: blackColor,
                                    textSize: 16,
                                    fontWeight: FontWeight.w500,
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ));
                            }
                          } else {
                            CustomWidgets.alertSnackBar(Column(
                              children: [
                                const CustomText(
                                  text: "WorkMarket Onboarding Incomplete",
                                  textColor: blackColor,
                                  textSize: 16,
                                  fontWeight: FontWeight.w500,
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(
                                  height: 2.h,
                                ),
                                const CustomText(
                                  text:
                                      "If you haven’t completed your WorkMarket onboarding yet, please do so to continue using the platform.",
                                  textColor: blackColor,
                                  textSize: 14,
                                  fontWeight: FontWeight.w400,
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ));
                          }
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: const [
                            Expanded(
                              child: CustomText(
                                text: 'WorkMarket Onboarding',
                                textSize: 10,
                                fontWeight: FontWeight.w600,
                                textColor: whiteColor,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  // if (userModel?.isApproved ?? false)
                  if (notesController.newAssigneeNotesCount.value > 0)
                    Expanded(
                      child: InkWell(
                        onTap: () => Get.toNamed(Routes.notesScreen),
                        child: Container(
                          height: double.infinity,
                          decoration: const BoxDecoration(
                            border: Border.symmetric(
                              vertical: BorderSide(color: whiteColor, width: 2),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const CustomText(
                                text: 'Notes',
                                textSize: 10,
                                fontWeight: FontWeight.w600,
                                textColor: whiteColor,
                              ),
                              SizedBox(
                                width: 2.w,
                              ),
                              CommonNotesWidget(
                                size: 3.h,
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
                  if (notesController.newAssigneeNotesCount.value == 0)
                    const VerticalDivider(
                      color: whiteColor,
                      width: 2,
                    ),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        // showScannerDetailDialog();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const QRScannerScreen()),
                        );
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const CustomText(
                            text: 'Check-in',
                            textSize: 10,
                            fontWeight: FontWeight.w600,
                            textColor: whiteColor,
                          ),
                          SizedBox(
                            width: 2.w,
                          ),
                          Image.asset(
                            'assets/images/qr-code.png',
                            height: 2.5.h,
                            color: whiteColor,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 1.5.h,
            ),
            Row(
              children: [
                Expanded(
                  child: Center(
                    child: CustomText(
                      text: "Schedule".toUpperCase(),
                      textColor: greenColor,
                      fontWeight: FontWeight.w500,
                      textSize: 20,
                    ),
                  ),
                ),
                // Row(
                //   children: [
                //     GestureDetector(
                //       onTap: () {
                //         // showScannerDetailDialog();
                //         Navigator.push(
                //           context,
                //           MaterialPageRoute(
                //               builder: (context) => QRScannerScreen()),
                //         );
                //       },
                //       child: Image.asset(
                //         'assets/images/qr-code.png',
                //         height: 3.h,
                //         color: whiteColor,
                //       ),
                //     ),
                //     SizedBox(
                //       width: 2.w,
                //     ),
                //     CommonNotesWidget(),
                //   ],
                // ),
              ],
            ),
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
                                  mainAxisAlignment: MainAxisAlignment.center,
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
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<int>(
                                        iconEnabledColor: Colors.transparent,
                                        isExpanded: true,
                                        isDense: true,
                                        dropdownColor: Colors.white,
                                        borderRadius: BorderRadius.circular(10),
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
                                    ) /*CustomDropdown(
                                        selectedItem: scheduleController
                                            .selectedDate.value.year,
                                        items: years,
                                        onChanged: _onYearChanged,
                                      )*/
                                    ,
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
                        child: RefreshIndicator(
                          backgroundColor: pinkColor,
                          color: whiteColor,
                          onRefresh: () async {
                            await scheduleController
                                .hitGetScheduleApi(tabController.index);
                          },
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
                                                  border: Border.all(
                                                      color: pinkColor),
                                                  borderRadius:
                                                      const BorderRadius.only(
                                                          topLeft:
                                                              Radius.circular(
                                                                  6))),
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
                                                  border: Border.all(
                                                      color: pinkColor)),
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
                                                  border: Border.all(
                                                      color: pinkColor)),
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
                                                  border: Border.all(
                                                      color: pinkColor)),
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
                                                  border: Border.all(
                                                      color: pinkColor)),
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
                                                  border: Border.all(
                                                      color: pinkColor)),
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
                                                  border: Border.all(
                                                      color: pinkColor),
                                                  borderRadius:
                                                      const BorderRadius.only(
                                                          topRight:
                                                              Radius.circular(
                                                                  6))),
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
                                      _buildCalendar(isMobile),
                                    ],
                                  ),
                                ),
                                SizedBox(
                                  height: 4.h,
                                ),
                              ],
                            ),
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
                              mainAxisAlignment: MainAxisAlignment.center,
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
                                      text: getWeekRange(scheduleController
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
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        iconEnabledColor: Colors.transparent,
                                        isExpanded: true,
                                        isDense: true,
                                        dropdownColor: Colors.white,
                                        borderRadius: BorderRadius.circular(10),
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
                                        borderRadius: BorderRadius.circular(10),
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
                      Expanded(
                        child: RefreshIndicator(
                          backgroundColor: pinkColor,
                          color: whiteColor,
                          onRefresh: () async {
                            await scheduleController
                                .hitGetScheduleApi(tabController.index);
                          },
                          child: ListView.builder(
                              shrinkWrap: true,
                              itemCount: scheduleController
                                  .weekDaysListWithData.length,
                              itemBuilder: (context, index) {
                                Map<String, dynamic> map = scheduleController
                                    .weekDaysListWithData[index];

                                return InkWell(
                                  onTap: () {
                                    scheduleController.dailyList2.clear();
                                    scheduleController.selectedDate2.value =
                                        DateTime.parse(map["startDate"]);
                                    Get.toNamed(Routes.scheduleListScreen);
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
                                            const CustomText(
                                              text: 'Event Registered:',
                                              textAlign: TextAlign.end,
                                              textColor: whiteColor,
                                              fontWeight: FontWeight.w300,
                                              textSize: 10,
                                            ),
                                            CustomText(
                                              text: (map["eventCount"] ?? 0)
                                                  .toString(),
                                              textAlign: TextAlign.end,
                                              textColor: greenColor,
                                              fontWeight: FontWeight.w600,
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
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        iconEnabledColor: Colors.transparent,
                                        isExpanded: true,
                                        isDense: true,
                                        dropdownColor: Colors.white,
                                        borderRadius: BorderRadius.circular(10),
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
                                        borderRadius: BorderRadius.circular(10),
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
                      Expanded(
                        child: RefreshIndicator(
                          backgroundColor: pinkColor,
                          color: whiteColor,
                          onRefresh: () async {
                            await scheduleController
                                .hitGetScheduleApi(tabController.index);
                          },
                          child: ListView.builder(
                              shrinkWrap: true,
                              itemCount: scheduleController.dailyList.length,
                              itemBuilder: (context, index) {
                                EventData eventData =
                                    scheduleController.dailyList[index];
                                return InkWell(
                                  onTap: () {
                                    scheduleController.sessionId.value =
                                        eventData.sessionId ?? "";
                                    scheduleController.eventId.value =
                                        eventData.eventId ?? "";
                                    scheduleController.positionId.value =
                                        eventData.id ?? "";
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
                                          text:
                                              "${eventData.eventName ?? ""}\n${eventData.startTime != null ? CustomWidgets.formattedStringDateTimeWithFormatIOS(eventData.startTime ?? "", "hha") : ""} - ${eventData.endTime != null ? CustomWidgets.formattedStringDateTimeWithFormatIOS(eventData.endTime ?? "", "hha") : ""}",
                                          textColor: whiteColor,
                                          fontWeight: FontWeight.w500,
                                          textSize: 10,
                                        )),
                                        Expanded(
                                            child: CustomText(
                                          text:
                                              "${eventData.positionName ?? ""}${eventData.positionOrder != null && eventData.positionOrder != 0 ? " -${eventData.positionOrder}" : ""}",
                                          textColor: whiteColor,
                                          fontWeight: FontWeight.w500,
                                          textAlign: TextAlign.center,
                                          textSize: 10,
                                        )),
                                        Expanded(
                                            child: CustomText(
                                          text: eventData.eventVenue ?? '',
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
                      ),
                    ],
                  )
                ]))
          ],
        ),
      );
    });
  }

  Widget _buildCalendar(bool isMobile) {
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

      for (String date in scheduleController.monthDates) {
        if ((day <= 9 ? ("0$day") : day.toString()) == date) {
          showEye = true;
        }
      }

      dayWidgets.add(
        Container(
          height: 4.h,
          decoration: BoxDecoration(
            border: Border.all(color: pinkColor),
          ),
          child: SingleChildScrollView(
            child: Column(
              children: [
                CustomText(
                  text: day.toString(),
                  textColor: whiteColor,
                  textSize: 13,
                  textAlign: TextAlign.center,
                ),
                SizedBox(
                  height: 2.h,
                ),
                showEye
                    ? InkWell(
                        onTap: () {
                          scheduleController.dailyList2.clear();
                          scheduleController.selectedDate2.value = DateTime(
                              scheduleController.selectedDate.value.year,
                              scheduleController.selectedDate.value.month,
                              // scheduleController.selectedDate2.value.year,
                              // scheduleController.selectedDate2.value.month,
                              day);
                          Get.toNamed(Routes.scheduleListScreen);
                        },
                        child: Image(
                          image: const AssetImage(
                              "assets/images/ic_green_eye.png"),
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
        ),
      );
    }

    return SizedBox(
      height: isTab() ? 72.h : 66.h,
      child: GridView.count(
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 7,
        childAspectRatio: isTab() ? 1 / 1 : (1 / 1.85),
        children: dayWidgets,
      ),
    );
  }
}
