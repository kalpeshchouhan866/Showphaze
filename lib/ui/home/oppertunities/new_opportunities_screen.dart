import 'dart:developer';
import 'package:flutter/gestures.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/model/pre_book_contractor_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/home/controller/opportunity_controller.dart';
import 'package:showphaze/ui/home/notesOneToOne/controller/notes_controller.dart';
import 'package:showphaze/ui/home/scan_qr/qr_scanner_screen.dart';
import 'package:showphaze/ui/home/schedule/widgets/opportunities_view_dialog.dart';
import 'package:showphaze/helper/mandatory_fields_helper.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_notes_widget.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../ui/onboarding_contractor/controller/onboarding_controller.dart';
import '../../admin/onboarding_links/controller/onboarding_links_controller.dart';

import '../../../services/deep_link_service.dart';

class NewOpportunitiesScreen extends StatefulWidget {
  const NewOpportunitiesScreen({super.key});

  @override
  State<NewOpportunitiesScreen> createState() => _NewOpportunitiesScreenState();
}

class _NewOpportunitiesScreenState extends State<NewOpportunitiesScreen>
    with TickerProviderStateMixin {
  late TabController tabController;
  late TabController tabController2;

  // final scheduleController = Get.put(ScheduleController());
  final opportunityController = Get.put(OpportunityController());
  UserModel? userModel;
  final notesController = Get.find<NotesController>();
  final onboardingController = Get.put(OnboardingController());
  final onboardingLinksController = Get.put(OnboardingLinksController());

  @override
  void initState() {
    // print("newopportunityscreen");
    userModel = Get.find<Storage>().restoreUserData();
    if (userModel != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        onboardingController.userModel.value = userModel!;
      });
    }
    tabController = TabController(length: 3, vsync: this);
    tabController2 = TabController(length: 3, vsync: this);
    tabController.addListener(() {});

    // IMPORTANT: Check deep link flag BEFORE making API calls
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      // Clear lists first
      opportunityController.combinedEventsList.clear();
      opportunityController.newOpportunitiesList.clear();

      // Only load data if NOT coming from deep link
      print("newop ${!DeepLinkService().isFromDeepLink}");
      if (!DeepLinkService().isFromDeepLink) {
        log('📊 NewOpportunitiesScreen: Loading data (not from deep link)');

        Future.delayed(const Duration(milliseconds: 300), () {
          Future.wait<void>([
            opportunityController.updateUserProfile().then((value) {
              if (mounted) {
                setState(() {
                  userModel = Get.find<Storage>().restoreUserData();
                });
              } else {
                userModel = Get.find<Storage>().restoreUserData();
              }
              if (userModel != null) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  onboardingController.userModel.value = userModel!;
                });
              }
            }),
            opportunityController.getPendingAppliedOpportunitiesApi(
                showLoader: false),
            opportunityController.hitOpportunitiesScheduleApi(
                showLoader: false),
            opportunityController.getSpecificPreBookContractorApi(
                showLoader: false)
          ]);
        });
      } else {
        log('🔗 NewOpportunitiesScreen: Skipping API calls - coming from deep link');
        // Just update user model
        opportunityController.updateUserProfile().then((value) {
          if (mounted) {
            setState(() {
              userModel = Get.find<Storage>().restoreUserData();
            });
          } else {
            userModel = Get.find<Storage>().restoreUserData();
          }
          if (userModel != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              onboardingController.userModel.value = userModel!;
            });
          }
        });
      }
    });

    super.initState();
  }

  @override
  void dispose() {
    // Notify deep link service that home screen is no longer ready
    // DeepLinkService().setHomeScreenNotReady();
    tabController.dispose();
    tabController2.dispose();
    super.dispose();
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

  void _previousMonth() {
    // Subtract one month from the selected date
    final currentDate = opportunityController.selectedDate.value;
    final previousMonthDate = DateTime(
      currentDate.year,
      currentDate.month - 1,
      1,
    );
    opportunityController.selectedDate.value = previousMonthDate;
  }

  void _nextMonth() {
    // Add one month to the selected date
    final currentDate = opportunityController.selectedDate.value;
    final nextMonthDate = DateTime(
      currentDate.year,
      currentDate.month + 1,
      1,
    );
    opportunityController.selectedDate.value = nextMonthDate;
  }

  void _previousWeek() {
    opportunityController.selectedDate.value = opportunityController
        .selectedDate.value
        .subtract(const Duration(days: 7));
    getWeekRange(opportunityController.selectedDate.value);
    // if (!scheduleController.isLoading.value) {
    //   scheduleController.hitGetScheduleApi(tabController.index);
    // }
  }

  void _nextWeek() {
    opportunityController.selectedDate.value =
        opportunityController.selectedDate.value.add(const Duration(days: 7));
    getWeekRange(opportunityController.selectedDate.value);
    // if (!scheduleController.isLoading.value) {
    //   scheduleController.hitGetScheduleApi(tabController.index);
    // }
  }

  void _previousDate() {
    opportunityController.selectedDate.value = opportunityController
        .selectedDate.value
        .subtract(const Duration(days: 1));
    // if (!scheduleController.isLoading.value) {
    //   scheduleController.hitGetScheduleApi(tabController.index);
    // }
  }

  void _nextDate() {
    opportunityController.selectedDate.value =
        opportunityController.selectedDate.value.add(const Duration(days: 1));
    // if (!scheduleController.isLoading.value) {
    //   scheduleController.hitGetScheduleApi(tabController.index);
    // }
  }

  String getDateRange(DateTime date) {
    return DateFormat('dd').format(date);
  }

  void _onMonthChanged(String? month) {
    if (month != null) {
      int monthIndex = months.indexOf(month) + 1;
      opportunityController.selectedDate.value = DateTime(
          opportunityController.selectedDate.value.year,
          monthIndex,
          opportunityController.selectedDate.value.day);
    }
    // if (!scheduleController.isLoading.value) {
    //   scheduleController.hitGetScheduleApi(tabController.index);
    // }
  }

  String getWeekRange(DateTime date) {
    DateTime startOfWeek = date.subtract(Duration(days: date.weekday - 1));
    DateTime endOfWeek = startOfWeek.add(const Duration(days: 6));

    // Check if endOfWeek is in the next month
    if (endOfWeek.month != startOfWeek.month) {
      // Set endOfWeek to the last day of the current month
      endOfWeek = DateTime(startOfWeek.year, startOfWeek.month + 1, 0);
    }
    opportunityController.weekDates.value =
        '${DateFormat('dd').format(startOfWeek)} - ${DateFormat('dd').format(endOfWeek)}';
    return opportunityController.weekDates.value;
  }

  void _onYearChanged(dynamic year) {
    if (year != null) {
      opportunityController.selectedDate.value =
          DateTime(year, opportunityController.selectedDate.value.month);
    }
  }

  void launchSupportEmail() async {
    // Define clientName and companyName from userModel or set default values
    final String clientName = userModel?.name ?? 'Your Name';
    final String companyName = userModel?.companyName ?? '';

    final hasCompany = companyName.isNotEmpty;
    final String companyPart = hasCompany ? ', $companyName' : '';

    final String subject = Uri.encodeComponent(
      'Following Up on My Profile Review at ShowPhaze – $clientName$companyPart',
    );

    final String body = Uri.encodeComponent(
      '''Dear ShowPhaze Team,

I am writing to follow up on the status of my profile review.

Client Name: $clientName${hasCompany ? '\nCompany Name: $companyName' : ''}

Please let me know if you need anything further from my end.

Thank you,
$clientName''',
    );

    final Uri emailUri =
        Uri.parse('mailto:payroll@showphaze.com?subject=$subject&body=$body');

    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri, mode: LaunchMode.externalApplication);
    } else {
      // Optional: show a message to the user
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Column(
        children: [
          _buildTopActionRow(context),
          SizedBox(height: 1.5.h),
          _buildSectionHeader(),
          SizedBox(height: 1.5.h),
          Obx(() {
            // if (opportunityController.isProfileLoading.value) {
            //   return SizedBox.shrink();
            // }
            return buildMandatoryFieldsWarning(
                onboardingController.userModel.value);
          }),
          SizedBox(height: 1.5.h),
          _buildTabSelectionBar(),
          SizedBox(height: 2.h),
          Expanded(child: _buildTabContentViews()),
        ],
      ),
    );
  }

  Widget _buildTopActionRow(BuildContext context) {
    return Container(
      height: 5.5.h,
      decoration: BoxDecoration(
          border: Border.all(color: whiteColor, width: 2),
          borderRadius: BorderRadius.circular(5)),
      child: Row(
        children: [
          if (userModel?.contractorType == "1099" ||
              userModel?.contractorType == "V.C.")
            Expanded(
              child: InkWell(
                onTap: () async {
                  userModel = Get.find<Storage>().restoreUserData();
                  if (userModel?.isADPCompleted ?? false) {
                    await onboardingLinksController.fetchContractorTypeLinks(
                        hideLoader: false);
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
                            text: "No link found for this contractor type.",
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
          Obx(() {
            if (notesController.newAssigneeNotesCount.value > 0) {
              return Expanded(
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
              );
            } else {
              return const VerticalDivider(
                color: whiteColor,
                width: 2,
              );
            }
          }),
          Expanded(
            child: InkWell(
              onTap: () {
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
    );
  }

  Widget _buildSectionHeader() {
    return Row(
      children: [
        Expanded(
          child: Center(
            child: CustomText(
              text: "Opportunities".toUpperCase(),
              textColor: greenColor,
              fontWeight: FontWeight.w500,
              textSize: 20,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTabSelectionBar() {
    return Container(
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
            Tab(text: 'Monthly'),
            Tab(text: 'Weekly'),
            Tab(text: 'Daily'),
          ]),
    );
  }

  Widget _buildTabContentViews() {
    return TabBarView(
      physics: const NeverScrollableScrollPhysics(),
      controller: tabController,
      children: [
        _buildMonthlyTab(),
        _buildWeeklyTab(),
        _buildDailyTab(),
      ],
    );
  }

  Widget _buildMonthlyTab() {
    bool isMobile = MediaQueryData.fromView(WidgetsBinding.instance.window)
            .size
            .shortestSide <
        600;
    return Column(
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
                      SizedBox(width: 1.h),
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
                          child: Obx(() => CustomText(
                                text: months[opportunityController
                                        .selectedDate.value.month -
                                    1],
                                textSize: 12,
                                textColor: whiteColor,
                              )),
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
              SizedBox(width: 2.h),
              Container(
                width: 0.3.w,
                height: double.infinity,
                color: whiteColor,
              ),
              SizedBox(width: 2.h),
              Expanded(
                child: Stack(
                  children: [
                    Container(
                      height: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Obx(() => DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              iconEnabledColor: Colors.transparent,
                              isExpanded: true,
                              isDense: true,
                              dropdownColor: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              hint: Text(
                                opportunityController.selectedDate.value.year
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
                          )),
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
        SizedBox(height: 2.h),
        Expanded(
          child: RefreshIndicator(
            backgroundColor: pinkColor,
            color: whiteColor,
            onRefresh: () async {
              await Future.wait<void>([
                opportunityController.getPendingAppliedOpportunitiesApi(),
                opportunityController.hitOpportunitiesScheduleApi()
              ]);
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
                            "Mon",
                            "Tue",
                            "Wed",
                            "Thu",
                            "Fri",
                            "Sat",
                            "Sun"
                          ].asMap().entries.map((entry) {
                            final index = entry.key;
                            final day = entry.value;
                            return Expanded(
                              child: Container(
                                height: 5.h,
                                decoration: BoxDecoration(
                                  border: Border.all(color: pinkColor),
                                  borderRadius: index == 0
                                      ? const BorderRadius.only(
                                          topLeft: Radius.circular(6))
                                      : index == 6
                                          ? const BorderRadius.only(
                                              topRight: Radius.circular(6))
                                          : null,
                                ),
                                child: Center(
                                  child: CustomText(
                                    text: day.toUpperCase(),
                                    textColor: greenColor,
                                    textSize: 13,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        Obx(() => _buildCalendar(isMobile)),
                      ],
                    ),
                  ),
                  SizedBox(height: 4.h),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWeeklyTab() {
    return Column(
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
                  SizedBox(width: 1.h),
                  InkWell(
                    onTap: _previousWeek,
                    child: Image(
                      image:
                          const AssetImage("assets/images/ic_arrow_left.png"),
                      height: 3.5.h,
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Obx(() => CustomText(
                            text: getWeekRange(
                                opportunityController.selectedDate.value),
                            textSize: 12,
                            textColor: whiteColor,
                          )),
                    ),
                  ),
                  InkWell(
                    onTap: _nextWeek,
                    child: Image(
                      image:
                          const AssetImage("assets/images/ic_arrow_right.png"),
                      height: 3.5.h,
                    ),
                  ),
                ],
              )),
              SizedBox(width: 1.h),
              Container(
                width: 0.3.w,
                height: double.infinity,
                color: whiteColor,
              ),
              SizedBox(width: 1.h),
              SizedBox(
                width: 30.w,
                child: Stack(
                  children: [
                    Container(
                      height: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Obx(() => DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              iconEnabledColor: Colors.transparent,
                              isExpanded: true,
                              isDense: true,
                              dropdownColor: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              hint: Text(
                                months[opportunityController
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
                          )),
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
              SizedBox(width: 1.h),
              SizedBox(
                width: 22.w,
                child: Stack(
                  children: [
                    Container(
                      height: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Obx(() => DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              iconEnabledColor: Colors.transparent,
                              isExpanded: true,
                              isDense: true,
                              dropdownColor: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              hint: Text(
                                opportunityController.selectedDate.value.year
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
                          )),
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
              await Future.wait<void>([
                opportunityController.getPendingAppliedOpportunitiesApi(),
                opportunityController.hitOpportunitiesScheduleApi()
              ]);
            },
            child: Obx(() => ListView.builder(
                shrinkWrap: true,
                itemCount: opportunityController.weekDaysListWithData.length,
                itemBuilder: (context, index) {
                  Map<String, dynamic> map =
                      opportunityController.weekDaysListWithData[index];
                  Booking? booking = _getBookingForDate(map["startDate"]);

                  return InkWell(
                    onTap: () {
                      showOpportunitiesViewAlert(context, map["events"],
                          selectedDate: map["startDate"], booking: booking);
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
                              color: whiteColor.withAlpha(30), width: 1.5),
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
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const CustomText(
                                text: 'Event Registered:',
                                textAlign: TextAlign.end,
                                textColor: whiteColor,
                                fontWeight: FontWeight.w300,
                                textSize: 10,
                              ),
                              CustomText(
                                text: (map["eventCount"] ?? 0).toString(),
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
                })),
          ),
        ),
      ],
    );
  }

  Widget _buildDailyTab() {
    return Column(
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
                  SizedBox(width: 1.h),
                  InkWell(
                    onTap: _previousDate,
                    child: Image(
                      image:
                          const AssetImage("assets/images/ic_arrow_left.png"),
                      height: 3.5.h,
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Obx(() => CustomText(
                            text: getDateRange(
                                opportunityController.selectedDate.value),
                            textSize: 12,
                            textColor: whiteColor,
                          )),
                    ),
                  ),
                  InkWell(
                    onTap: _nextDate,
                    child: Image(
                      image:
                          const AssetImage("assets/images/ic_arrow_right.png"),
                      height: 3.5.h,
                    ),
                  ),
                ],
              )),
              SizedBox(width: 1.h),
              Container(
                width: 0.3.w,
                height: double.infinity,
                color: whiteColor,
              ),
              SizedBox(width: 1.h),
              SizedBox(
                width: 30.w,
                child: Stack(
                  children: [
                    Container(
                      height: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Obx(() => DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              iconEnabledColor: Colors.transparent,
                              isExpanded: true,
                              isDense: true,
                              dropdownColor: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              hint: Text(
                                months[opportunityController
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
                          )),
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
              SizedBox(width: 1.h),
              SizedBox(
                width: 22.w,
                child: Stack(
                  children: [
                    Container(
                      height: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Obx(() => DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              iconEnabledColor: Colors.transparent,
                              isExpanded: true,
                              isDense: true,
                              dropdownColor: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              hint: Text(
                                opportunityController.selectedDate.value.year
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
                          )),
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
              await Future.wait<void>([
                opportunityController.getPendingAppliedOpportunitiesApi(),
                opportunityController.hitOpportunitiesScheduleApi()
              ]);
            },
            child: Obx(() {
              final dailyEvents = opportunityController.dailyList;

              if (dailyEvents.isEmpty) {
                return const Center(
                  child: CustomText(
                    text: "No events available for the selected date.",
                    textColor: whiteColor,
                    fontWeight: FontWeight.w400,
                    textSize: 12,
                  ),
                );
              }

              List<Map<String, dynamic>> events = [];
              for (var dayData in dailyEvents) {
                if (dayData['events'] != null) {
                  events.addAll(dayData['events']);
                }
              }

              if (events.isEmpty) {
                return const Center(
                  child: CustomText(
                    text: "No events available for the selected date.",
                    textColor: whiteColor,
                    fontWeight: FontWeight.w400,
                    textSize: 12,
                  ),
                );
              }

              return ListView.builder(
                shrinkWrap: true,
                itemCount: events.length,
                itemBuilder: (context, index) {
                  Map<String, dynamic> eventData = events[index];
                  Booking? booking = _getBookingForDate(
                      opportunityController.selectedDate.value.toString());

                  return InkWell(
                    onTap: () {
                      showOpportunitiesViewAlert(context, [eventData],
                          selectedDate: opportunityController.selectedDate.value
                              .toString(),
                          booking: booking);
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
                            color: whiteColor.withAlpha(30), width: 1.5),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: CustomText(
                              text: "${eventData['eventName'] ?? ""}",
                              textColor: whiteColor,
                              fontWeight: FontWeight.w500,
                              textSize: 10,
                            ),
                          ),
                          Expanded(
                            child: CustomText(
                              text:
                                  eventData['eventLocation']?['location'] ?? '',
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
                },
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildCalendar(bool isMobile) {
    opportunityController.combinedEventsList.clear();

    final DateTime now = opportunityController.selectedDate.value;
    final int daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final int startingWeekday = firstDayOfMonth.weekday;

    opportunityController.combinedEventsList.addAll(
      opportunityController.scheduleList.map((event) {
        final dateToUse = event.timeIn ?? event.startDate;
        return {
          'eventName': event.eventName ?? '',
          'eventTimezone': event.eventTimeZone ?? '',
          'positionName': event.positionName != null
              ? [event.positionName]
              : [], // Ensure it's a list
          'positionOrder':
              event.positionOrder != null ? [event.positionOrder] : [],
          'startDates': [
            // Parse timeIn if available, else use startDate directly
            dateToUse != null
                ? (event.timeIn != null
                    ? DateFormat('yyyy-MM-dd')
                        .format(DateTime.parse(event.timeIn!))
                    : event.startDate)
                : ''
          ],
          'positionDate': dateToUse != null ? [dateToUse] : [],
          'timeIn': event.startTime != null ? [event.startTime] : [],
          'color': 'schedule',
          'from': "schedule",
          'eventId': event.eventId,
          'sessionId': event.sessionId,
          'eventLocation': {
            "location": event.location,
            "venue": event.eventVenue,
          },
          "positionId": event.id
        };
      }).toList(),
    );

    opportunityController.combinedEventsList.addAll(
      opportunityController.newOpportunitiesList.map((event) {
        return {
          'eventName': event.eventName ?? '',
          'eventTimezone': event.eventTimezone ?? '',
          'startDates': event.positions
                  ?.map((position) {
                    final dateToUse = position.timeIn ?? position.startDate;
                    if (dateToUse != null) {
                      try {
                        if (position.timeIn != null) {
                          final DateTime timeInDate =
                              DateTime.parse(position.timeIn!);
                          return DateFormat('yyyy-MM-dd').format(timeInDate);
                        }
                      } catch (e) {
                        return position.startDate;
                      }
                      return position.startDate;
                    }
                  })
                  .where((date) => date != null)
                  .toList() ??
              [],
          'positionName': event.positions
                  ?.map((position) => position.positionName?.trim())
                  .where((position) => position != null && position.isNotEmpty)
                  .toList() ??
              [],
          'positionOrder': event.positions
                  ?.map((position) => position.positionOrder)
                  .toList() ??
              [],
          'positionDate': event.positions
                  ?.map((position) => position.startDate ?? '')
                  .toList() ??
              [],
          'status': event.positions
                  ?.map((position) => position.response ?? '')
                  .toList() ??
              [],
          'timeIn': event.positions
                  ?.map((position) => position.timeIn ?? '')
                  .toList() ??
              [],
          'color': event.opportunityStatus,
          'from': "opportunities",
          'eventId': event.eventId,
          'sessionId': event.sessionId,
          'eventLocation': {
            "location": event.location,
            "venue": event.venue,
            "venueAddressLine1": event.venueAddressLine1,
            "venueCity": event.venueCity,
            "venueState": event.venueState,
            "venueZipCode": event.venueZipCode
          },
          'lat': event.lat,
          'long': event.long,
        };
      }).toList(),
    );

    List<Widget> dayWidgets = [];
    final DateTime selectedDate = opportunityController.selectedDate.value;
    final List<Map<String, dynamic>> events =
        opportunityController.combinedEventsList;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      opportunityController.weekDaysListWithData.value =
          opportunityController.generateWeeklyData(selectedDate, events);
      opportunityController.dailyList.value =
          opportunityController.generateDailyData(selectedDate, events);
    });

    // Add empty containers for days before the start of the month
    for (int i = 0; i < startingWeekday - 1; i++) {
      dayWidgets.add(Container());
    }

    // Generate the calendar
    for (int day = 1; day <= daysInMonth; day++) {
      final String formattedDate =
          "${now.year}-${now.month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}";
      String? getHoldDownShiftStatus() {
        try {
          final date = DateTime.parse(formattedDate);
          final formattedApiDate = DateFormat('yyyy-MM-dd').format(date);

          final booking =
              opportunityController.specificPreBookContractorList.firstWhere(
            (element) {
              if (element.date == null) return false;
              final elementDate = DateFormat('yyyy-MM-dd')
                  .format(DateTime.parse(element.date!));
              return elementDate == formattedApiDate;
            },
            orElse: () => Booking(),
          );

          return booking.holdDownShift;
        } catch (e) {
          return null;
        }
      }

      Booking? booking = _getBookingForDate(formattedDate);

      // Find positions matching the current date
      List<Map<String, dynamic>> positionsOnDate = opportunityController
          .combinedEventsList
          .map((event) {
            // Check if startDates exists and is a list
            if (event['startDates'] == null || event['startDates'] is! List) {
              return null;
            }
            List<String> startDates = List<String>.from(event['startDates']);
            // Find indices where the date matches
            List<int> matchingIndices = [];
            for (int i = 0; i < startDates.length; i++) {
              if (startDates[i] == formattedDate) {
                matchingIndices.add(i);
              }
            }
            if (matchingIndices.isEmpty) {
              return null;
            }
            // Create a new event with filtered lists
            Map<String, dynamic> filteredEvent = {};
            event.forEach((key, value) {
              if (value is List) {
                // For list fields, keep only matching indices
                List filteredList = [];
                for (int index in matchingIndices) {
                  if (index < value.length) {
                    filteredList.add(value[index]);
                  }
                }
                filteredEvent[key] = filteredList;
              } else {
                // For non-list fields, copy as-is
                filteredEvent[key] = value;
              }
            });
            return filteredEvent;
          })
          .where((event) => event != null)
          .cast<Map<String, dynamic>>()
          .toList();

      dayWidgets.add(
        Container(
          height: 4.h,
          decoration: BoxDecoration(
            color: _getContainerColor(getHoldDownShiftStatus()),
            border: Border.all(color: pinkColor),
          ),
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: Column(
              children: [
                // Display the day number
                CustomText(
                  text: day.toString(),
                  textColor: _getTextColor(getHoldDownShiftStatus()),
                  textSize: 13,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 2.h),

                // Display positions if available, otherwise an empty space
                (positionsOnDate.isNotEmpty || booking?.date != null)
                    ? InkWell(
                        onTap: () {
                          showOpportunitiesViewAlert(
                            context,
                            positionsOnDate,
                            booking: booking,
                            selectedDate: formattedDate,
                          );
                        },
                        child: Image(
                          image: const AssetImage(
                              "assets/images/ic_green_eye.png"),
                          height: 2.5.h,
                        ),
                      )
                    : GestureDetector(
                        onTap: () {
                          showAddHoldDownAlert(context,
                              selectedDate: formattedDate);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: Colors.transparent,
                          ),
                          child: Icon(Icons.add,
                              color: Colors.transparent, size: 3.h),
                        ),
                      ),

                SizedBox(height: 1.5.h),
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

  Booking? _getBookingForDate(String formattedDate) {
    try {
      final date = DateTime.parse(formattedDate);
      final formattedApiDate = DateFormat('yyyy-MM-dd').format(date);

      return opportunityController.specificPreBookContractorList.firstWhere(
        (element) {
          if (element.date == null) return false;
          final elementDate =
              DateFormat('yyyy-MM-dd').format(DateTime.parse(element.date!));
          return elementDate == formattedApiDate;
        },
        orElse: () => Booking(),
      );
    } catch (e) {
      return null;
    }
  }

  Color _getContainerColor(String? status) {
    if (status == "holdDown") return darkRedColor;
    if (status == "preBook") return oliveGreenColor;
    return Colors.transparent; // default color
  }

  Color _getTextColor(String? status) {
    if (status != null) {
      return Colors.white; // white text for colored containers
    }
    return whiteColor; // your existing text color
  }
}
