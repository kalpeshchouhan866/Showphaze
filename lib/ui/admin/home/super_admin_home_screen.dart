import 'dart:async';
import 'dart:developer';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/approved_events_model.dart';
import 'package:showphaze/network/model/event_estimate_model.dart';
import 'package:showphaze/network/model/new_request_event_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/routes/constants_keys.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/controllers/admin_events_controller.dart';
import 'package:showphaze/ui/admin/home/widgets/combined_filter_widget.dart';
import 'package:showphaze/ui/admin/widget/approve_edit_event.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/admin/widget/delete_event_dialoge.dart';
import 'package:showphaze/ui/admin/widget/three_dots_button.dart';
import 'package:showphaze/ui/client_side/edit_event/event_edit_event.dart';
import 'package:showphaze/ui/home/notesOneToOne/controller/notes_controller.dart';
import 'package:showphaze/ui/home/notesOneToOne/controller/notes_message_controller.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/common_notes_widget.dart';
import 'package:showphaze/widgets/custom_calendar.dart';
import 'package:sizer/sizer.dart';

import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/widgets/common_heading.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

import '../../../widgets/colors.dart';
import '../../../widgets/custom_text.dart';
import '../../client_side/edit_event/edit_event.dart';

class SuperAdminHomeScreen extends StatefulWidget {
  const SuperAdminHomeScreen({super.key});

  @override
  State<SuperAdminHomeScreen> createState() => _SuperAdminHomeScreenState();
}

class _SuperAdminHomeScreenState extends State<SuperAdminHomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabController;
  // final adminEventsController = Get.put(SubmittedEventsController());
  final adminEventsController = Get.put(AdminEventsController());
  final onboardingController = Get.put(OnboardingController());
  final notesController = Get.find<NotesController>();

  final notesMessageController = Get.put(NotesMessageController());

  // OPTIMIZATION: Search debouncing to reduce API calls
  Timer? _searchDebouncer;
  final Duration _debounceDuration = const Duration(milliseconds: 800);

  // OPTIMIZATION: Tab-specific loading states for lazy loading
  final Map<int, bool> _tabDataLoaded = {0: false, 1: false, 2: false};
  final Map<int, bool> _tabLoading = {0: false, 1: false, 2: false};

  bool? isCreateEvent = false;
  bool? isFromGenEvent = false;
  UserModel? userModel;
  String? status;

  @override
  void initState() {
    userModel = Get.find<Storage>().restoreUserData() ?? UserModel();

    if (userModel!.userRole == "coordinator") {
      tabController = TabController(length: 2, vsync: this);
    } else {
      tabController = TabController(length: 3, vsync: this);
    }

    // OPTIMIZATION: Add tab change listener for lazy loading
    tabController.addListener(_handleTabChange);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      adminEventsController.clearAllFilters();
    });

    if (userModel!.userRole == "coordinator") {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Initialize tab loading states for coordinator
        _tabDataLoaded[0] = false;
        _tabDataLoaded[1] = false;
        _tabLoading[0] = false;
        _tabLoading[1] = false;

        // Load coordinator data for initial tab
        _loadTabData(tabController.index);
      });
    } else if (userModel!.userRole != "coordinator") {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (isFromGenEvent == false) {
          _initializeEssentialData();
        }
      });
    }

    isCreateEvent = Get.arguments?["isFromBuildEvent"] ?? false;
    isFromGenEvent = Get.arguments?["isFromGenEvent"] ?? false;
    if (isFromGenEvent == true) {
      tabController.animateTo(1);
    }
    log("isCreateEvent: $isCreateEvent");
    super.initState();
  }

  @override
  void dispose() {
    // OPTIMIZATION: Cleanup timers and listeners
    _searchDebouncer?.cancel();
    tabController.removeListener(_handleTabChange);

    tabController.dispose();
    super.dispose();
  }

  // OPTIMIZATION: Handle tab changes for lazy loading
  void _handleTabChange() {
    if (!tabController.indexIsChanging) {
      final currentTab = tabController.index;

      // Reset pagination state when switching tabs (for coordinator)
      if (userModel!.userRole == "coordinator") {
        adminEventsController.page.value = 1;
        adminEventsController.isLoadingMore.value = false;

        // Clear search if switching away from approved events tab
        if (currentTab != 1) {
          adminEventsController.searchController.value.clear();
        }
      }

      if (!_tabDataLoaded[currentTab]! && !_tabLoading[currentTab]!) {
        _loadTabData(currentTab);
      }
    }
  }

  // OPTIMIZATION: Load only essential data first, defer non-essential data
  Future<void> _initializeEssentialData() async {
    bool isLoggedOut =
        Get.find<Storage>().getValue(ConstantKeys.userLogOut) ?? false;
    if (isLoggedOut) {
      log("User is logged out, skipping initializeData");
      return;
    }

    try {
      // Load critical data first
      await Future.wait<void>([
        onboardingController.updateUserProfile(),
        notesController.hitGetAllNotesApi(isLimitUse: false).then((_) {
          notesController.getUnreadNotesCount();
          notesController.getNewAssigneeNotesCount();
        }),
      ], eagerError: true);

      // Load current tab data only if widget is still mounted
      if (!mounted) {
        log("Widget disposed during initialization, skipping tab data load");
        return;
      }

      final currentTab = tabController.index;
      await _loadTabData(currentTab);
    } catch (error) {
      log("Error initializing essential data: $error");
      FirebaseCrashlytics.instance.recordError(error, null);
    }
  }

  // OPTIMIZATION: Lazy load tab-specific data only when needed
  Future<void> _loadTabData(int tabIndex) async {
    if (_tabLoading[tabIndex]! || _tabDataLoaded[tabIndex]!) return;

    setState(() {
      _tabLoading[tabIndex] = true;
    });

    try {
      if (userModel!.userRole == "coordinator") {
        // Coordinator specific loading
        if (tabIndex == 0) {
          // New Requests tab for coordinator
          await adminEventsController.hitGetNewEventsOfCoordinatorApi(
              isShowLoader: false);
        } else if (tabIndex == 1) {
          // Approved Events tab for coordinator
          adminEventsController.page.value = 1;
          await adminEventsController.hitGetApprovedEventsOfCoordinatorApi(
              coordinatorId: userModel?.id, isShowLoader: false);
        }
      } else {
        // Super admin loading
        switch (tabIndex) {
          case 0: // New Requests
            await adminEventsController.hitNewRequestsSuperAdminApi();
            break;
          case 1: // Estimate
            await adminEventsController.hitGetActionRequiredApi();
            break;
          case 2: // Approved Events
            await adminEventsController.hitGetApprovedEventsApi();
            break;
        }
      }

      setState(() {
        _tabDataLoaded[tabIndex] = true;
        _tabLoading[tabIndex] = false;
      });

      // Check if more data might be available after initial load
      _checkIfMoreDataAvailable(tabIndex);
    } catch (error) {
      setState(() {
        _tabLoading[tabIndex] = false;
      });
      log("Error loading tab $tabIndex data: $error");
      FirebaseCrashlytics.instance.recordError(error, null);
    }
  }

  void _checkIfMoreDataAvailable(int tabIndex) {
    List<dynamic> currentList = [];

    switch (tabIndex) {
      case 0:
        currentList = adminEventsController.isAdminSearchEnable.value
            ? adminEventsController.allSearchEventModel
            : adminEventsController.newRequestList;
        break;
      case 1:
        currentList = adminEventsController.isAdminSearchEnable.value
            ? adminEventsController.allSearchEventModel
            : adminEventsController.actionRequiredList;
        break;
      case 2:
        if (userModel!.userRole == "coordinator") {
          currentList =
              adminEventsController.searchController.value.text.isEmpty
                  ? adminEventsController.approvedEventModel
                  : adminEventsController.approvedSearchEventModel;
        } else {
          currentList = adminEventsController.isAdminSearchEnable.value
              ? adminEventsController.allSearchEventModel
              : adminEventsController.approvedEventModel;
        }
        break;
    }

    // If we have a full page of data (typically 10-20 items), there might be more
    // This assumes your API returns a standard page size
    if (currentList.length >= 10) {
      // Force trigger the pagination check after a short delay
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          // Simulate that we might need to show "load more" indicator
          // This will be properly handled by your existing scroll listener
          setState(() {
            // This ensures the UI knows there might be more data
          });
        }
      });
    }
  }

  // OPTIMIZATION: Smart refresh - only refresh current tab data
  Future<void> _refreshCurrentTab() async {
    final currentTab = tabController.index;
    setState(() {
      _tabDataLoaded[currentTab] = false;
    });
    adminEventsController.page.value = 1;
    adminEventsController.isLoadingMore.value = false; // Add this line

    if (userModel!.userRole == "coordinator") {
      if (currentTab == 1) {
        // Approved events tab for coordinator
        if (adminEventsController.searchController.value.text.isNotEmpty) {
          await adminEventsController.hitGetApprovedEventsOfCoordinatorApi(
              coordinatorId: userModel?.id,
              eventName:
                  adminEventsController.searchController.value.text.trim(),
              isShowLoader: false);
        } else {
          await adminEventsController.hitGetApprovedEventsOfCoordinatorApi(
              coordinatorId: userModel?.id, isShowLoader: false);
        }
        setState(() {
          _tabDataLoaded[currentTab] = true;
          _tabLoading[currentTab] = false;
        });
      } else {
        await _loadTabData(currentTab);
      }
    } else {
      await _loadTabData(currentTab);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          CommonHeading(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Column(
                children: [
                  Container(
                    height: 5.5.h,
                    decoration: BoxDecoration(
                        border: Border.all(color: pinkColor, width: 2),
                        borderRadius: BorderRadius.circular(5)),
                    child: Row(
                      children: [
                        Expanded(
                          child: TabBar(
                              indicatorSize: TabBarIndicatorSize.tab,
                              labelStyle: TextStyle(
                                  fontSize: isTab() ? 8.sp : 10.sp,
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
                                // OPTIMIZATION: Reset pagination and search on tab switch
                                adminEventsController.page.value =
                                    1; // Reset pagination
                                adminEventsController.isAdminSearchEnable
                                    .value = false; // Clear search state
                                adminEventsController.searchController.value
                                    .clear();
                                // Load tab data if not already loaded
                                if (!_tabDataLoaded[index]!) {
                                  _loadTabData(index);
                                }
                              },
                              tabs: [
                                // if (userModel!.userRole != "coordinator")
                                const FittedBox(
                                  child: Tab(
                                    text: 'New Requests',
                                  ),
                                ),
                                if (userModel!.userRole != "coordinator")
                                  const FittedBox(
                                    child: Tab(
                                      text: 'Estimate',
                                    ),
                                  ),
                                const FittedBox(
                                  child: Tab(
                                    text: 'Approved Events',
                                  ),
                                ),
                              ]),
                        ),
                        if (userModel!.userRole != "coordinator")
                          GestureDetector(
                            onTapDown: (tapDownDetails) {
                              final offset = tapDownDetails.globalPosition;
                              showMenu(
                                  context: context,
                                  position: RelativeRect.fromLTRB(offset.dx,
                                      offset.dy, offset.dx, offset.dy),
                                  items: [
                                    PopupMenuItem(
                                      onTap: () {
                                        Get.toNamed(
                                            Routes.adminSaveDraftScreen);
                                      },
                                      child: CustomText(
                                        text: "Saved Drafts",
                                        fontWeight: FontWeight.w500,
                                        textSize: isTab() ? 3.sp : 8.sp,
                                        textColor: pinkColor,
                                      ),
                                    ),
                                    PopupMenuItem(
                                      onTap: () {
                                        Get.toNamed(Routes
                                            .adminPreBookContractorsScreen);
                                      },
                                      child: CustomText(
                                        text: "Pre Book Contractors",
                                        fontWeight: FontWeight.w500,
                                        textSize: isTab() ? 3.sp : 8.sp,
                                        textColor: pinkColor,
                                      ),
                                    ),
                                  ]);
                            },
                            child: Container(
                              // margin: const EdgeInsets.symmetric(horizontal: 8),
                              height: 5.h,
                              width: 8.5.w,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFFF00FF),
                                      Color(0xFF8F00FF),
                                    ],
                                    begin: FractionalOffset(0.0, 0.0),
                                    end: FractionalOffset(1.0, 0.0),
                                    stops: [0.0, 1.0],
                                    tileMode: TileMode.clamp),
                                // borderRadius: BorderRadius.circular(5),
                                border: Border.all(color: whiteColor),
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.more_vert,
                                  color: blackColor,
                                  size: isTab() ? 30 : 20,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  Expanded(
                      child: TabBarView(
                          physics: const NeverScrollableScrollPhysics(),
                          controller: tabController,
                          children: [
                        // if (userModel!.userRole != "coordinator")
                        Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Center(
                                    child: Obx(() => InkWell(
                                          onTap: () {
                                            // FirebaseCrashlytics.instance
                                            //     .crash();
                                            log("object");
                                            throw Exception();
                                          },
                                          child: CustomText(
                                            text: adminEventsController
                                                    .isAdminSearchEnable.value
                                                ? "Search results for: ${adminEventsController.searchController.value.text}"
                                                : "New Requests",
                                            textColor: whiteColor,
                                            textSize: adminEventsController
                                                    .isAdminSearchEnable.value
                                                ? 12
                                                : 16,
                                          ),
                                        )),
                                  ),
                                ),
                                CommonNotesWidget(),
                                SizedBox(
                                  width: 2.w,
                                ),
                              ],
                            ),
                            SizedBox(
                              height: 1.h,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: CustomTextField(
                                    onClick: () {
                                      Get.toNamed(Routes.adminEventSearchScreen,
                                          arguments: {
                                            'sourceTab': FilterPage.newRequests
                                          });
                                    },
                                    readOnly: true,
                                    controller: TextEditingController(),
                                    hintText: "Search here",
                                    prefixIcon: "assets/images/ic_search.png",
                                    maxLines: 1,
                                    suffixIcons: CombinedFilterWidget(
                                      page: FilterPage.newRequests,
                                      onCalendarFilterApplied: () {
                                        adminEventsController
                                            .hitNewRequestsSuperAdminApi(
                                          startDate: adminEventsController
                                                  .startDateController
                                                  .text
                                                  .isEmpty
                                              ? ""
                                              : DateFormat('yyyy-MM-dd').format(
                                                  DateFormat('MM/dd/yyyy').parse(
                                                      adminEventsController
                                                          .startDateController
                                                          .text)),
                                          endDate: adminEventsController
                                                  .endDateController
                                                  .text
                                                  .isEmpty
                                              ? ""
                                              : DateFormat('yyyy-MM-dd').format(
                                                  DateFormat('MM/dd/yyyy')
                                                      .parse(
                                                          adminEventsController
                                                              .endDateController
                                                              .text)),
                                        );
                                      },
                                      onCalendarFilterCleared: () {
                                        adminEventsController
                                            .hitNewRequestsSuperAdminApi();
                                      },
                                    ),
                                    // onChanged: (value) {
                                    //   setState(() {});
                                    //   return null;
                                    // },
                                    // onChanged: (value) {
                                    //   if ((value ?? "").isNotEmpty) {
                                    //   } else {
                                    //     adminEventsController.isAdminSearchEnable.value = false;
                                    //   }
                                    //   return null;
                                    // },
                                    // onSumbit: (value) {
                                    //   if ((value ?? "").isNotEmpty) {
                                    //     adminEventsController.isAdminSearchEnable.value = true;
                                    //
                                    //     adminEventsController
                                    //         .hitGetAllEventsAdminApi(
                                    //         eventName:
                                    //         adminEventsController
                                    //             .searchController
                                    //             .value
                                    //             .text
                                    //             .trim());
                                    //   } else {
                                    //     adminEventsController.isAdminSearchEnable.value = false;
                                    //   }
                                    //   return null;
                                    //   // isAdminSearchEnable
                                    //   if(value!.isNotEmpty) {
                                    //     adminEventsController
                                    //         .hitGetAllEventsAdminApi(
                                    //         eventName:
                                    //         adminEventsController
                                    //             .searchController
                                    //             .value
                                    //             .text
                                    //             .trim())
                                    //         .then((value) {
                                    //       setState(() {});
                                    //     });
                                    //   }
                                    //   return null;
                                    // },
                                  ),
                                ),
                                SizedBox(
                                  width: 2.w,
                                ),
                                InkWell(
                                  onTap: () {
                                    // setState(() {
                                    //   isCreateEvent = true;
                                    // });
                                    Get.toNamed(Routes.adminNewEventScreen);
                                    // Navigator.push(context, MaterialPageRoute(builder: (context) => const BuildYourEventScreen()));
                                  },
                                  child: Container(
                                    height:
                                        48, // Fixed height in logical pixels
                                    width: 48,
                                    // margin: const EdgeInsets.only(bottom: 5),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                          colors: [
                                            Color(0xFFFF00FF),
                                            Color(0xFF8F00FF),
                                          ],
                                          begin: FractionalOffset(0.0, 0.0),
                                          end: FractionalOffset(1.0, 0.0),
                                          stops: [0.0, 1.0],
                                          tileMode: TileMode.clamp),
                                      borderRadius: BorderRadius.circular(5),
                                      border: Border.all(color: whiteColor),
                                    ),
                                    child: const Center(
                                      child: Icon(
                                        Icons.add,
                                        color: whiteColor,
                                        size: 25,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 1.5.w,
                                ),
                                // InkWell(
                                //   onTapDown: (tapDownDetails) {
                                //     _showSessionCalenderFilterOption(
                                //       tapDownDetails.globalPosition,
                                //       () {
                                //         adminEventsController
                                //             .hitNewRequestsSuperAdminApi(
                                //           startDate: adminEventsController
                                //                   .startDateController
                                //                   .text
                                //                   .isEmpty
                                //               ? ""
                                //               : DateFormat('yyyy-MM-dd').format(
                                //                   DateFormat('MM/dd/yyyy').parse(
                                //                       adminEventsController
                                //                           .startDateController
                                //                           .text)),
                                //           endDate: adminEventsController
                                //                   .endDateController
                                //                   .text
                                //                   .isEmpty
                                //               ? ""
                                //               : DateFormat('yyyy-MM-dd').format(
                                //                   DateFormat('MM/dd/yyyy').parse(
                                //                       adminEventsController
                                //                           .endDateController
                                //                           .text)),
                                //         );
                                //       },
                                //       () {
                                //         adminEventsController
                                //             .hitNewRequestsSuperAdminApi();
                                //       },
                                //     );
                                //   },
                                //   child: Container(
                                //     height: 5.5.h,
                                //     width: 5.5.h,
                                //     decoration: BoxDecoration(
                                //       gradient: const LinearGradient(
                                //           colors: [
                                //             Color(0xFFFF00FF),
                                //             Color(0xFF8F00FF),
                                //           ],
                                //           begin: FractionalOffset(0.0, 0.0),
                                //           end: FractionalOffset(1.0, 0.0),
                                //           stops: [0.0, 1.0],
                                //           tileMode: TileMode.clamp),
                                //       borderRadius: BorderRadius.circular(5),
                                //       border: Border.all(color: whiteColor),
                                //     ),
                                //     child: Center(
                                //       child: Icon(
                                //         Icons.calendar_month_rounded,
                                //         color: whiteColor,
                                //         size: isTab() ? 3.4.h : 25,
                                //       ),
                                //     ),
                                //   ),
                                // ),
                                // SizedBox(
                                //   width: 1.5.w,
                                // ),
                                // if (userModel!.userRole != "coordinator")
                                //   CombinedFilterWidget(
                                //     page: FilterPage.newRequests,
                                //     onCalendarFilterApplied: () {
                                //       adminEventsController
                                //           .hitNewRequestsSuperAdminApi(
                                //         startDate: adminEventsController
                                //                 .startDateController
                                //                 .text
                                //                 .isEmpty
                                //             ? ""
                                //             : DateFormat('yyyy-MM-dd').format(
                                //                 DateFormat('MM/dd/yyyy').parse(
                                //                     adminEventsController
                                //                         .startDateController
                                //                         .text)),
                                //         endDate: adminEventsController
                                //                 .endDateController.text.isEmpty
                                //             ? ""
                                //             : DateFormat('yyyy-MM-dd').format(
                                //                 DateFormat('MM/dd/yyyy').parse(
                                //                     adminEventsController
                                //                         .endDateController
                                //                         .text)),
                                //       );
                                //     },
                                //     onCalendarFilterCleared: () {
                                //       adminEventsController
                                //           .hitNewRequestsSuperAdminApi();
                                //     },
                                //   ),
                              ],
                            ),
                            SizedBox(
                              height: 1.h,
                            ),
                            Expanded(child: _buildTabContent(0)),
                          ],
                        ),
                        if (userModel!.userRole != "coordinator")
                          Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Center(
                                      child: Obx(() => CustomText(
                                            text: adminEventsController
                                                    .isAdminSearchEnable.value
                                                ? "Search results for: ${adminEventsController.searchController.value.text}"
                                                : "Estimate",
                                            textColor: whiteColor,
                                            textSize: adminEventsController
                                                    .isAdminSearchEnable.value
                                                ? 12
                                                : 16,
                                          )),
                                    ),
                                  ),
                                  CommonNotesWidget(),
                                  SizedBox(
                                    width: 2.w,
                                  ),
                                ],
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: CustomTextField(
                                      readOnly: true,
                                      onClick: () {
                                        Get.toNamed(
                                            Routes.adminEventSearchScreen,
                                            arguments: {
                                              'sourceTab': FilterPage.estimate
                                            });
                                      },
                                      maxLines: 1,
                                      controller: TextEditingController(),
                                      hintText: "Search here",
                                      prefixIcon: "assets/images/ic_search.png",
                                      // onChanged: (value) {
                                      //   if ((value ?? "").isNotEmpty) {
                                      //   } else {
                                      //     adminEventsController.isAdminSearchEnable.value = false;
                                      //   }
                                      //   return null;
                                      // },
                                      // onSumbit: (value) {
                                      //   if ((value ?? "").isNotEmpty) {
                                      //     adminEventsController.isAdminSearchEnable.value = true;
                                      //
                                      //     adminEventsController
                                      //         .hitGetAllEventsAdminApi(
                                      //         eventName:
                                      //         adminEventsController
                                      //             .searchController
                                      //             .value
                                      //             .text
                                      //             .trim());
                                      //   } else {
                                      //     adminEventsController.isAdminSearchEnable.value = false;
                                      //   }
                                      //   return null;
                                      // },
                                      suffixIcons: CombinedFilterWidget(
                                        page: FilterPage.estimate,
                                        onCalendarFilterApplied: () {
                                          adminEventsController
                                              .hitGetActionRequiredApi(
                                            startDate: adminEventsController
                                                    .startDateController
                                                    .text
                                                    .isEmpty
                                                ? ""
                                                : DateFormat('yyyy-MM-dd')
                                                    .format(DateFormat(
                                                            'MM/dd/yyyy')
                                                        .parse(adminEventsController
                                                            .startDateController
                                                            .text)),
                                            endDate: adminEventsController
                                                    .endDateController
                                                    .text
                                                    .isEmpty
                                                ? ""
                                                : DateFormat('yyyy-MM-dd')
                                                    .format(DateFormat(
                                                            'MM/dd/yyyy')
                                                        .parse(
                                                            adminEventsController
                                                                .endDateController
                                                                .text)),
                                          );
                                        },
                                        onCalendarFilterCleared: () {
                                          adminEventsController
                                              .hitGetActionRequiredApi();
                                        },
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 2.w,
                                  ),
                                  InkWell(
                                    onTap: () {
                                      // setState(() {
                                      //   isCreateEvent = true;
                                      // });
                                      Get.toNamed(Routes.adminNewEventScreen);
                                    },
                                    child: Container(
                                      height:
                                          48, // Fixed height in logical pixels
                                      width: 48,
                                      // margin: const EdgeInsets.only(bottom: 5),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                            colors: [
                                              Color(0xFFFF00FF),
                                              Color(0xFF8F00FF),
                                            ],
                                            begin: FractionalOffset(0.0, 0.0),
                                            end: FractionalOffset(1.0, 0.0),
                                            stops: [0.0, 1.0],
                                            tileMode: TileMode.clamp),
                                        borderRadius: BorderRadius.circular(5),
                                        border: Border.all(color: whiteColor),
                                      ),
                                      child: const Center(
                                        child: Icon(
                                          Icons.add,
                                          color: whiteColor,
                                          size: 25,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 1.5.w,
                                  ),
                                  // InkWell(
                                  //   onTapDown: (tapDownDetails) {
                                  //     _showSessionCalenderFilterOption(
                                  //       tapDownDetails.globalPosition,
                                  //       () {
                                  //         adminEventsController
                                  //             .hitGetActionRequiredApi(
                                  //           startDate: adminEventsController
                                  //                   .startDateController
                                  //                   .text
                                  //                   .isEmpty
                                  //               ? ""
                                  //               : DateFormat('yyyy-MM-dd').format(
                                  //                   DateFormat('MM/dd/yyyy').parse(
                                  //                       adminEventsController
                                  //                           .startDateController
                                  //                           .text)),
                                  //           endDate: adminEventsController
                                  //                   .endDateController
                                  //                   .text
                                  //                   .isEmpty
                                  //               ? ""
                                  //               : DateFormat('yyyy-MM-dd').format(
                                  //                   DateFormat('MM/dd/yyyy').parse(
                                  //                       adminEventsController
                                  //                           .endDateController
                                  //                           .text)),
                                  //         );
                                  //       },
                                  //       () {
                                  //         adminEventsController
                                  //             .hitGetActionRequiredApi();
                                  //       },
                                  //     );
                                  //   },
                                  //   child: Container(
                                  //     height: 5.5.h,
                                  //     width: 5.5.h,
                                  //     // padding: const EdgeInsets.all(1),
                                  //     decoration: BoxDecoration(
                                  //       gradient: const LinearGradient(
                                  //           colors: [
                                  //             Color(0xFFFF00FF),
                                  //             Color(0xFF8F00FF),
                                  //           ],
                                  //           begin: FractionalOffset(0.0, 0.0),
                                  //           end: FractionalOffset(1.0, 0.0),
                                  //           stops: [0.0, 1.0],
                                  //           tileMode: TileMode.clamp),
                                  //       borderRadius: BorderRadius.circular(5),
                                  //       border: Border.all(color: whiteColor),
                                  //     ),
                                  //     child: Center(
                                  //       child: Icon(
                                  //         Icons.calendar_month_rounded,
                                  //         color: whiteColor,
                                  //         size: isTab() ? 3.4.h : 25,
                                  //       ),
                                  //     ),
                                  //   ),
                                  // ),
                                  // SizedBox(
                                  //   width: 1.5.w,
                                  // ),
                                  // if (userModel!.userRole != "coordinator")
                                  //   CombinedFilterWidget(
                                  //     page: FilterPage.estimate,
                                  //     onCalendarFilterApplied: () {
                                  //       adminEventsController
                                  //           .hitGetActionRequiredApi(
                                  //         startDate: adminEventsController
                                  //                 .startDateController
                                  //                 .text
                                  //                 .isEmpty
                                  //             ? ""
                                  //             : DateFormat('yyyy-MM-dd').format(
                                  //                 DateFormat('MM/dd/yyyy').parse(
                                  //                     adminEventsController
                                  //                         .startDateController
                                  //                         .text)),
                                  //         endDate: adminEventsController
                                  //                 .endDateController
                                  //                 .text
                                  //                 .isEmpty
                                  //             ? ""
                                  //             : DateFormat('yyyy-MM-dd').format(
                                  //                 DateFormat('MM/dd/yyyy').parse(
                                  //                     adminEventsController
                                  //                         .endDateController
                                  //                         .text)),
                                  //       );
                                  //     },
                                  //     onCalendarFilterCleared: () {
                                  //       adminEventsController
                                  //           .hitGetActionRequiredApi();
                                  //     },
                                  //   ),
                                  SizedBox(
                                    width: 0.4.w,
                                  ),
                                ],
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              Expanded(child: _buildTabContent(1))
                            ],
                          ),
                        Column(
                          children: [
                            Row(
                              children: [
                                const Expanded(
                                  child: Center(
                                    child: CustomText(
                                      text: "Events",
                                      textColor: whiteColor,
                                    ),
                                  ),
                                ),
                                CommonNotesWidget(),
                                SizedBox(
                                  width: 2.w,
                                ),
                              ],
                            ),
                            SizedBox(
                              height: 1.h,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: CustomTextField(
                                    onClick: () => Get.toNamed(
                                        Routes.adminEventSearchScreen,
                                        arguments: {
                                          'sourceTab': FilterPage.approvedEvents
                                        }),
                                    readOnly: false,
                                    controller: adminEventsController
                                        .searchController.value,
                                    hintText: "Search here",
                                    prefixIcon: "assets/images/ic_search.png",
                                    maxLines: 1,
                                    onChanged: (value) {
                                      if (userModel?.userRole ==
                                          "coordinator") {
                                        setState(() {});
                                        return null;
                                      } else {
                                        // OPTIMIZATION: Cancel previous search timer
                                        _searchDebouncer?.cancel();
                                        _searchDebouncer =
                                            Timer(_debounceDuration, () {
                                          if ((value ?? "").isNotEmpty) {
                                            adminEventsController
                                                .isAdminSearchEnable
                                                .value = true;
                                            adminEventsController
                                                .hitGetAllEventsAdminApi(
                                                    eventName: value!.trim());
                                          } else {
                                            adminEventsController
                                                .isAdminSearchEnable
                                                .value = false;
                                            _refreshCurrentTab();
                                          }
                                        });
                                        return null;
                                      }
                                    },
                                    onSumbit: (value) {
                                      if (userModel?.userRole ==
                                          "coordinator") {
                                        adminEventsController.page.value = 1;
                                        if (value != null && value.isNotEmpty) {
                                          setState(() {
                                            _tabLoading[tabController.index] =
                                                true;
                                          });
                                          adminEventsController
                                              .hitGetApprovedEventsOfCoordinatorApi(
                                                  coordinatorId: userModel?.id,
                                                  eventName: value.trim(),
                                                  isShowLoader: false)
                                              .then((_) {
                                            setState(() {
                                              _tabLoading[tabController.index] =
                                                  false;
                                              _tabDataLoaded[
                                                  tabController.index] = true;
                                            });
                                          });
                                        } else {
                                          // Clear search and refresh
                                          setState(() {
                                            _tabLoading[tabController.index] =
                                                true;
                                          });
                                          adminEventsController
                                              .hitGetApprovedEventsOfCoordinatorApi(
                                                  coordinatorId: userModel?.id,
                                                  isShowLoader: false)
                                              .then((_) {
                                            setState(() {
                                              _tabLoading[tabController.index] =
                                                  false;
                                              _tabDataLoaded[
                                                  tabController.index] = true;
                                            });
                                          });
                                        }
                                        return null;
                                      } else {
                                        // ...existing code for admin...
                                      }
                                      return null;
                                    },
                                    suffixIcons: CombinedFilterWidget(
                                      page: FilterPage.approvedEvents,
                                      onCalendarFilterApplied: () {
                                        adminEventsController
                                            .hitGetApprovedEventsApi(
                                          startDate: adminEventsController
                                                  .startDateController
                                                  .text
                                                  .isEmpty
                                              ? ""
                                              : DateFormat('yyyy-MM-dd').format(
                                                  DateFormat('MM/dd/yyyy').parse(
                                                      adminEventsController
                                                          .startDateController
                                                          .text)),
                                          endDate: adminEventsController
                                                  .endDateController
                                                  .text
                                                  .isEmpty
                                              ? ""
                                              : DateFormat('yyyy-MM-dd').format(
                                                  DateFormat('MM/dd/yyyy')
                                                      .parse(
                                                          adminEventsController
                                                              .endDateController
                                                              .text)),
                                        );
                                      },
                                      onCalendarFilterCleared: () {
                                        adminEventsController
                                            .hitGetApprovedEventsApi();
                                      },
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 2.w,
                                ),
                                InkWell(
                                  onTap: () {
                                    // setState(() {
                                    //   isCreateEvent = true;
                                    // });
                                    Get.toNamed(Routes.adminNewEventScreen);
                                  },
                                  child: Container(
                                    height:
                                        48, // Fixed height in logical pixels
                                    width: 48,
                                    // margin: const EdgeInsets.only(bottom: 5),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                          colors: [
                                            Color(0xFFFF00FF),
                                            Color(0xFF8F00FF),
                                          ],
                                          begin: FractionalOffset(0.0, 0.0),
                                          end: FractionalOffset(1.0, 0.0),
                                          stops: [0.0, 1.0],
                                          tileMode: TileMode.clamp),
                                      borderRadius: BorderRadius.circular(5),
                                      border: Border.all(color: whiteColor),
                                    ),
                                    child: const Center(
                                      child: Icon(
                                        Icons.add,
                                        color: whiteColor,
                                        size: 25,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 1.5.w,
                                ),
                                // InkWell(
                                //   onTapDown: (tapDownDetails) {
                                //     _showSessionCalenderFilterOption(
                                //       tapDownDetails.globalPosition,
                                //       () {
                                //         adminEventsController
                                //             .hitGetApprovedEventsApi(
                                //           startDate: adminEventsController
                                //                   .startDateController
                                //                   .text
                                //                   .isEmpty
                                //               ? ""
                                //               : DateFormat('yyyy-MM-dd').format(
                                //                   DateFormat('MM/dd/yyyy').parse(
                                //                       adminEventsController
                                //                           .startDateController
                                //                           .text)),
                                //           endDate: adminEventsController
                                //                   .endDateController
                                //                   .text
                                //                   .isEmpty
                                //               ? ""
                                //               : DateFormat('yyyy-MM-dd').format(
                                //                   DateFormat('MM/dd/yyyy').parse(
                                //                       adminEventsController
                                //                           .endDateController
                                //                           .text)),
                                //         );
                                //       },
                                //       () {
                                //         adminEventsController
                                //             .hitGetApprovedEventsApi();
                                //       },
                                //     );
                                //   },
                                //   child: Container(
                                //     height: 5.5.h,
                                //     width: 5.5.h,
                                //     // padding: const EdgeInsets.all(1),
                                //     decoration: BoxDecoration(
                                //       gradient: const LinearGradient(
                                //           colors: [
                                //             Color(0xFFFF00FF),
                                //             Color(0xFF8F00FF),
                                //           ],
                                //           begin: FractionalOffset(0.0, 0.0),
                                //           end: FractionalOffset(1.0, 0.0),
                                //           stops: [0.0, 1.0],
                                //           tileMode: TileMode.clamp),
                                //       borderRadius: BorderRadius.circular(5),
                                //       border: Border.all(color: whiteColor),
                                //     ),
                                //     child: Center(
                                //       child: Icon(
                                //         Icons.calendar_month_rounded,
                                //         color: whiteColor,
                                //         size: isTab() ? 3.4.h : 25,
                                //       ),
                                //     ),
                                //   ),
                                // ),
                                // SizedBox(
                                //   width: 1.5.w,
                                // ),
                                // if (userModel!.userRole != "coordinator")
                                //   CombinedFilterWidget(
                                //     page: FilterPage.approvedEvents,
                                //     onCalendarFilterApplied: () {
                                //       adminEventsController
                                //           .hitGetApprovedEventsApi(
                                //         startDate: adminEventsController
                                //                 .startDateController
                                //                 .text
                                //                 .isEmpty
                                //             ? ""
                                //             : DateFormat('yyyy-MM-dd').format(
                                //                 DateFormat('MM/dd/yyyy').parse(
                                //                     adminEventsController
                                //                         .startDateController
                                //                         .text)),
                                //         endDate: adminEventsController
                                //                 .endDateController.text.isEmpty
                                //             ? ""
                                //             : DateFormat('yyyy-MM-dd').format(
                                //                 DateFormat('MM/dd/yyyy').parse(
                                //                     adminEventsController
                                //                         .endDateController
                                //                         .text)),
                                //       );
                                //     },
                                //     onCalendarFilterCleared: () {
                                //       adminEventsController
                                //           .hitGetApprovedEventsApi();
                                //     },
                                //   ),
                                SizedBox(
                                  width: 0.4.w,
                                ),
                              ],
                            ),
                            SizedBox(
                              height: 1.h,
                            ),
                            Expanded(
                                child: _buildTabContent(
                                    userModel?.userRole == "coordinator"
                                        ? 1
                                        : 2)),
                          ],
                        ),
                      ]))
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // OPTIMIZATION: Centralized tab content with loading states
  Widget _buildTabContent(int tabIndex) {
    if (_tabLoading[tabIndex]! || !_tabDataLoaded[tabIndex]!) {
      return const Center(
        child: Material(
          color: Colors.transparent,
          child: ClipRRect(
            borderRadius: BorderRadius.all(Radius.circular(10)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CupertinoActivityIndicator(
                  color: whiteColor,
                  radius: 15,
                ),
                SizedBox(height: 15),
                CustomText(
                  text: "Please wait...",
                  textSize: 12,
                  textAlign: TextAlign.center,
                  fontWeight: FontWeight.w500,
                  textColor: Colors.white,
                ),
              ],
            ),
          ),
        ),
      );
    }

    switch (tabIndex) {
      case 0:
        return commonList(0);
      case 1:
        return userModel?.userRole == "coordinator"
            ? approvedEventTabList()
            : estimateTabList();
      case 2:
        return approvedEventTabList();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget estimateTabList() {
    return Obx(() {
      List<dynamic> list = [];
      list = adminEventsController.isAdminSearchEnable.value
          ? adminEventsController.allSearchEventModel
          : adminEventsController.actionRequiredList;

      return RefreshIndicator(
        color: whiteColor,
        backgroundColor: pinkColor,
        onRefresh: () => _refreshCurrentTab(),
        child: ListView.builder(
            controller: adminEventsController.estimateScroll,
            shrinkWrap: true,
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: list.length +
                (adminEventsController.isLoadingMore.value ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == list.length) {
                // Show loading indicator at the end of the list
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: CupertinoActivityIndicator(
                      color: whiteColor,
                      radius: 12,
                    ),
                  ),
                );
              }

              dynamic estimate = list[index];

              if (estimate.submitted &&
                  !estimate.isDeleted &&
                  !estimate.approved &&
                  !estimate.isEstimateGenerated) {
                status = "New Request";
              } else if (estimate.submitted &&
                  !estimate.isDeleted &&
                  !estimate.isRejected &&
                  estimate.isEstimateGenerated &&
                  !estimate.approved) {
                status = "Estimate";
              } else if (estimate.submitted &&
                  !estimate.isDeleted &&
                  !estimate.isRejected &&
                  estimate.isEstimateGenerated &&
                  estimate.clientApproved &&
                  estimate.approved) {
                status = "Approved";
              }
              final String companyName =
                  adminEventsController.searchController.value.text.isNotEmpty
                      ? estimate.clientDetail?.company
                      : estimate.clientDetail['companyName'];
              final String firstName =
                  adminEventsController.searchController.value.text.isNotEmpty
                      ? estimate.clientDetail?.firstName?.trim() ?? ""
                      : estimate.clientDetail['firstName']?.trim() ?? "";
              final String lastName =
                  adminEventsController.searchController.value.text.isNotEmpty
                      ? estimate.clientDetail?.lastName?.trim() ?? ""
                      : estimate.clientDetail['lastName']?.trim() ?? "";
              final String fullName = "$firstName $lastName".trim();
              if (companyName.isEmpty && fullName.isEmpty) {
                return const SizedBox.shrink();
              }
              return InkWell(
                onTap: () {
                  if (adminEventsController
                      .searchController.value.text.isNotEmpty) {
                    if (estimate.submitted &&
                        !estimate.isDeleted &&
                        !estimate.approved &&
                        !estimate.isEstimateGenerated) {
                      Get.toNamed(Routes.eventDetailScreen,
                          arguments: estimate);
                    } else if (estimate.submitted &&
                        !estimate.isDeleted &&
                        !estimate.isRejected &&
                        estimate.isEstimateGenerated &&
                        !estimate.approved) {
                      Get.toNamed(Routes.estimateDetailScreen, arguments: {
                        "isFromGenEvent": false,
                        "data": estimate
                      });
                    } else if (estimate.submitted &&
                        !estimate.isDeleted &&
                        !estimate.isRejected &&
                        estimate.isEstimateGenerated &&
                        estimate.clientApproved &&
                        estimate.approved) {
                      Get.toNamed(Routes.approvedEventDetailScreen,
                          arguments: {'event': estimate.sId, 'data': estimate});
                    }
                  } else {
                    Get.toNamed(Routes.estimateDetailScreen,
                        arguments: {"isFromGenEvent": false, "data": estimate});
                  }
                },
                // onLongPress: () {
                //   adminEventsController.eventId
                //       .value = estimate.sId ?? "";
                //   _showDialogEstimate(
                //       estimate, index, 1);

                // },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                      color: estimate.eventEditedByClient
                          ? mustardYellowColor
                          : index.isEven
                              ? whiteColor.withAlpha(30)
                              : Colors.transparent,
                      border: Border.all(
                          color: whiteColor.withAlpha(30), width: 1.5),
                      borderRadius: BorderRadius.circular(5)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (adminEventsController
                          .searchController.value.text.isNotEmpty)
                        CustomText(
                          text: "Status: $status",
                          textColor: pinkColor,
                          textSize: 9,
                        ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                              flex: 40,
                              child: CustomText(
                                // start date - end date
                                text:
                                    "${CustomWidgets.formattedStringDates(estimate.eventStart ?? '')}\n${CustomWidgets.formattedStringDates(estimate.eventEnd ?? '')}",
                                textColor: whiteColor,
                                fontWeight: FontWeight.w300,
                                textSize: 9,
                                maxlines: 2,
                              )),
                          Expanded(
                              flex: 38,
                              child: CustomText(
                                text: estimate.eventName ?? "N/A",
                                textAlign: TextAlign.center,
                                textColor: whiteColor,
                                fontWeight: FontWeight.w300,
                                textSize: 9,
                              )),
                          Expanded(
                            flex: 38,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                InkWell(
                                  onTapDown: (TapDownDetails details) {
                                    final RenderBox overlay =
                                        Overlay.of(context)
                                            .context
                                            .findRenderObject() as RenderBox;
                                    String? companyName;
                                    if (adminEventsController.searchController
                                        .value.text.isNotEmpty) {
                                      companyName =
                                          estimate.clientDetail?.companyName;
                                    } else {
                                      companyName =
                                          estimate.clientDetail['companyName'];
                                    }
                                    showMenu(
                                        color: blackColor,
                                        position: RelativeRect.fromRect(
                                          details.globalPosition &
                                              const Size(40,
                                                  40), // position of the tap
                                          Offset.zero &
                                              overlay
                                                  .size, // area of the screen
                                        ),
                                        context: context,
                                        items: [
                                          PopupMenuItem(
                                              height: 0,
                                              child: Row(
                                                children: [
                                                  const CustomText(
                                                    text: "Name: ",
                                                    textColor: pinkColor,
                                                    textSize: 10,
                                                  ),
                                                  CustomText(
                                                    text:
                                                        "${adminEventsController.searchController.value.text.isNotEmpty ? estimate.clientDetail?.firstName : estimate.clientDetail['firstName']} ${adminEventsController.searchController.value.text.isNotEmpty ? estimate.clientDetail?.lastName : estimate.clientDetail['lastName']}",
                                                    textColor: whiteColor,
                                                    fontWeight: FontWeight.w300,
                                                    textSize: 10,
                                                  )
                                                ],
                                              )),
                                          PopupMenuItem(
                                              height: 0,
                                              child: Row(
                                                children: [
                                                  const CustomText(
                                                    text: "Email: ",
                                                    textColor: pinkColor,
                                                    textSize: 10,
                                                  ),
                                                  CustomText(
                                                    text:
                                                        "${adminEventsController.searchController.value.text.isNotEmpty ? estimate.clientDetail?.email : estimate.clientDetail['email']}",
                                                    textColor: whiteColor,
                                                    fontWeight: FontWeight.w300,
                                                    textSize: 10,
                                                  )
                                                ],
                                              )),
                                          PopupMenuItem(
                                              height: 0,
                                              child: Row(
                                                children: [
                                                  const CustomText(
                                                    text: "Mobile: ",
                                                    textColor: pinkColor,
                                                    textSize: 10,
                                                  ),
                                                  CustomText(
                                                    text: adminEventsController
                                                            .searchController
                                                            .value
                                                            .text
                                                            .isNotEmpty
                                                        ? CustomWidgets
                                                            .formatMobileNumber(
                                                                estimate
                                                                    .clientDetail
                                                                    ?.email)
                                                        : CustomWidgets
                                                            .formatMobileNumber(
                                                                estimate.clientDetail[
                                                                    'mobile']),
                                                    textColor: whiteColor,
                                                    fontWeight: FontWeight.w300,
                                                    textSize: 10,
                                                  )
                                                ],
                                              )),
                                          if (companyName != null &&
                                              companyName
                                                  .toString()
                                                  .trim()
                                                  .isNotEmpty)
                                            PopupMenuItem(
                                                height: 0,
                                                child: Row(
                                                  children: [
                                                    const CustomText(
                                                      text: "Company: ",
                                                      textColor: pinkColor,
                                                      textSize: 10,
                                                    ),
                                                    CustomText(
                                                      text:
                                                          "${adminEventsController.searchController.value.text.isNotEmpty ? estimate.clientDetail?.company : estimate.clientDetail['companyName']}",
                                                      textColor: whiteColor,
                                                      fontWeight:
                                                          FontWeight.w300,
                                                      textSize: 10,
                                                    )
                                                  ],
                                                )),
                                        ]);
                                  },
                                  child: CustomText(
                                    text:
                                        "Client: ${companyName.isNotEmpty ? companyName : fullName}",
                                    textAlign: TextAlign.end,
                                    maxlines: 1,
                                    textColor: whiteColor,
                                    underline: true,
                                    fontWeight: FontWeight.w300,
                                    textSize: 9,
                                  ),
                                ),
                                // CustomText(
                                //   text:
                                //       "Client:${adminEventsController.searchController.value.text.isNotEmpty ? estimate.clientDetail?.firstName : estimate.clientDetail['firstName']} ${adminEventsController.searchController.value.text.isNotEmpty ? estimate.clientDetail?.lastName : estimate.clientDetail['lastName']}",
                                //   textAlign: TextAlign.end,
                                //   textColor: whiteColor,
                                //   fontWeight: FontWeight.w300,
                                //   textSize: 8,
                                //   maxlines: 3,
                                //   overflow: TextOverflow.ellipsis,
                                // ),
                                // clientDetailWidget(estimate),
                                CustomText(
                                  text:
                                      "Estimate: ${estimate.grandTotalEstimate?.toStringAsFixed(2) ?? ""}",
                                  textAlign: TextAlign.end,
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.w300,
                                  textSize: 9,
                                  maxlines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                CustomText(
                                  text:
                                      "Profit: ${estimate.estimatedProfit?.toStringAsFixed(2) ?? ""}",
                                  textAlign: TextAlign.end,
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.w300,
                                  textSize: 9,
                                  maxlines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: 2.w,
                          ),
                          ThreeDotsButton(onTapDown: (tapDownDetails) {
                            showThreeOptionsDialog(
                                tapDownDetails.globalPosition,
                                estimate,
                                index,
                                false,
                                false);
                          })
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
      );
    });
  }

  Widget approvedEventTabList() {
    return Obx(() {
      List<dynamic> list = [];
      if (userModel!.userRole == "coordinator") {
        list = adminEventsController.searchController.value.text.isEmpty
            ? adminEventsController.approvedEventModel
            : adminEventsController.approvedSearchEventModel;
      } else {
        list = adminEventsController.isAdminSearchEnable.value
            ? adminEventsController.allSearchEventModel
            : adminEventsController.approvedEventModel;
      }

      // For empty list and still loading, show appropriate message
      if (list.isEmpty &&
          !_tabLoading[2]! &&
          !adminEventsController.isLoadingMore.value) {
        return RefreshIndicator(
          backgroundColor: pinkColor,
          color: whiteColor,
          onRefresh: () => _refreshCurrentTab(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: const [
              SizedBox(height: 200),
              Center(
                  child: Text("No approved events found",
                      style: TextStyle(color: Colors.white))),
            ],
          ),
        );
      }

      return RefreshIndicator(
        backgroundColor: pinkColor,
        color: whiteColor,
        onRefresh: () => _refreshCurrentTab(),
        child: ListView.builder(
            controller: adminEventsController.approvedEventsScroll,
            shrinkWrap: true,
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: list.length +
                (adminEventsController.isLoadingMore.value ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == list.length) {
                // Show loading indicator at the end of the list
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: CupertinoActivityIndicator(
                      color: whiteColor,
                      radius: 12,
                    ),
                  ),
                );
              }

              dynamic event = list[index];
              if (event.submitted &&
                  !event.isDeleted &&
                  !event.approved &&
                  !event.isEstimateGenerated) {
                status = "New Request";
              } else if (event.submitted &&
                  !event.isDeleted &&
                  !event.isRejected &&
                  event.isEstimateGenerated &&
                  !event.approved) {
                status = "Estimate";
              } else if (event.submitted &&
                  !event.isDeleted &&
                  !event.isRejected &&
                  event.isEstimateGenerated &&
                  event.clientApproved &&
                  event.approved) {
                status = "Events";
              }
              return InkWell(
                onTap: () {
                  if (adminEventsController
                      .searchController.value.text.isNotEmpty) {
                    if (event.submitted &&
                        !event.isDeleted &&
                        !event.approved &&
                        !event.isEstimateGenerated) {
                      Get.toNamed(Routes.eventDetailScreen, arguments: event);
                    } else if (event.submitted &&
                        !event.isDeleted &&
                        !event.isRejected &&
                        event.isEstimateGenerated &&
                        !event.approved) {
                      Get.toNamed(Routes.estimateDetailScreen,
                          arguments: {"isFromGenEvent": false, "data": event});
                    } else if (event.submitted &&
                        !event.isDeleted &&
                        !event.isRejected &&
                        event.isEstimateGenerated &&
                        event.clientApproved &&
                        event.approved) {
                      Get.toNamed(Routes.approvedEventDetailScreen,
                          arguments: {'event': event.sId, 'data': event});
                    }
                  } else {
                    Get.toNamed(Routes.approvedEventDetailScreen,
                        arguments: {'event': event.sId, 'data': event});
                  }
                },
                // onLongPress: () {
                //   adminEventsController.eventId.value = event.sId ?? "";
                //   // _showDialogNewRequest(
                //   //     event, index, 1);
                // },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                      color: event.eventEditedByClient
                          ? mustardYellowColor
                          : index.isEven
                              ? whiteColor.withAlpha(30)
                              : Colors.transparent,
                      border: Border.all(
                          color: whiteColor.withAlpha(30), width: 1.5),
                      borderRadius: BorderRadius.circular(5)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (adminEventsController
                          .searchController.value.text.isNotEmpty)
                        CustomText(
                          text: "Status: $status",
                          textColor: pinkColor,
                          textSize: 9,
                        ),
                      Row(
                        children: [
                          Expanded(
                              flex: 40,
                              child: CustomText(
                                // start date - end date
                                text:
                                    "${CustomWidgets.formattedStringDates(event.eventStart ?? '')}\n${CustomWidgets.formattedStringDates(event.eventEnd ?? '')}",
                                textColor: whiteColor,
                                fontWeight: FontWeight.w300,
                                textSize: 9,
                                maxlines: 2,
                              )),
                          Expanded(
                              flex: 38,
                              child: CustomText(
                                text: event.eventName ?? "N/A",
                                textAlign: TextAlign.center,
                                textColor: whiteColor,
                                fontWeight: FontWeight.w300,
                                textSize: 9,
                              )),
                          Expanded(
                            flex: 38,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                if (userModel!.userRole != "coordinator")
                                  clientDetailWidget(event),
                                // CustomText(
                                //   text:
                                //       "Client: ${event.clientDetail?.firstName} ${event.clientDetail?.lastName}",
                                //   textAlign: TextAlign.end,
                                //   maxlines: 1,
                                //   textColor: whiteColor,
                                //   fontWeight: FontWeight.w300,
                                //   textSize: 9,
                                // ),
                                if (userModel!.userRole == "coordinator")
                                  CustomText(
                                    text: CustomWidgets.formatEventAddress(
                                      venue: event.venue ?? "",
                                      venueCity: event.venueCity ?? "",
                                      venueState: event.venueState ?? "",
                                      // venueZipCode: event.venueZipCode ?? "",
                                    ),
                                    textAlign: TextAlign.end,
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w300,
                                    textSize: 9,
                                    maxlines: 3,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                if (userModel!.userRole != "coordinator")
                                  CustomText(
                                    text: CustomWidgets.formatEventAddress(
                                      venue: event.venue ?? "",
                                      venueAddressLine1:
                                          event.venueAddressLine1 ?? "",
                                      venueAddressLine2:
                                          event.venueAddressLine2 ?? "",
                                      venueCity: event.venueCity ?? "",
                                      venueState: event.venueState ?? "",
                                      venueZipCode: event.venueZipCode ?? "",
                                    ),
                                    textAlign: TextAlign.end,
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w300,
                                    textSize: 9,
                                    maxlines: 3,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: 2.w,
                          ),
                          // if (userModel!.userRole != "coordinator")
                          ThreeDotsButton(onTapDown: (tapDownDetails) {
                            showThreeOptionsDialog(
                                tapDownDetails.globalPosition,
                                event,
                                index,
                                false,
                                true);
                          })
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
      );
    });
  }

  Widget commonList(int tabIndex) {
    return Obx(
      () {
        List<dynamic> list = [];
        list = adminEventsController.isAdminSearchEnable.value
            ? adminEventsController.allSearchEventModel
            : adminEventsController.newRequestList;

        return RefreshIndicator(
          backgroundColor: pinkColor,
          color: whiteColor,
          onRefresh: () => _refreshCurrentTab(),
          child: list.isEmpty && !adminEventsController.isLoadingMore.value
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    SizedBox(height: 200),
                    Center(
                        child: CustomText(
                      text: "No events found",
                      textSize: 10,
                      textColor: whiteColor,
                    )),
                  ],
                )
              : ListView.builder(
                  controller: adminEventsController.newRequestScroll,
                  shrinkWrap: true,
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: list.length +
                      (adminEventsController.isLoadingMore.value ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == list.length) {
                      // Show loading indicator at the end of the list
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16.0),
                          child: CupertinoActivityIndicator(
                            color: whiteColor,
                            radius: 12,
                          ),
                        ),
                      );
                    }

                    dynamic event = list[index];
                    if (event.submitted &&
                        !event.isDeleted &&
                        !event.approved &&
                        !event.isEstimateGenerated) {
                      status = "New Request";
                    } else if (event.submitted &&
                        !event.isDeleted &&
                        !event.isRejected &&
                        event.isEstimateGenerated &&
                        !event.approved) {
                      status = "Estimate";
                    } else if (event.submitted &&
                        !event.isDeleted &&
                        !event.isRejected &&
                        event.isEstimateGenerated &&
                        event.clientApproved &&
                        event.approved) {
                      status = "Events";
                    }
                    return InkWell(
                      onTap: () {
                        if (tabIndex == 0) {
                          if (adminEventsController
                              .searchController.value.text.isNotEmpty) {
                            if (event.submitted &&
                                !event.isDeleted &&
                                !event.approved &&
                                !event.isEstimateGenerated) {
                              Get.toNamed(Routes.eventDetailScreen,
                                  arguments: event);
                            } else if (event.submitted &&
                                !event.isDeleted &&
                                !event.isRejected &&
                                event.isEstimateGenerated &&
                                !event.approved) {
                              Get.toNamed(Routes.estimateDetailScreen,
                                  arguments: {
                                    "isFromGenEvent": false,
                                    "data": event
                                  });
                            } else if (event.submitted &&
                                !event.isDeleted &&
                                !event.isRejected &&
                                event.isEstimateGenerated &&
                                event.clientApproved &&
                                event.approved) {
                              Get.toNamed(Routes.approvedEventDetailScreen,
                                  arguments: {
                                    'event': event.sId,
                                  });
                            }
                          } else {
                            Get.toNamed(Routes.eventDetailScreen,
                                arguments: event);
                          }
                        } else if (tabIndex == 1) {
                          // Get.toNamed(Routes.estimateDetailScreen);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 10),
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                            color: event.eventEditedByClient
                                ? mustardYellowColor
                                : event.isRejected!
                                    ? redColor.withAlpha(60)
                                    : index.isEven
                                        ? whiteColor.withAlpha(30)
                                        : Colors.transparent,
                            border: Border.all(
                                color: whiteColor.withAlpha(30), width: 1.5),
                            borderRadius: BorderRadius.circular(5)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (adminEventsController
                                .searchController.value.text.isNotEmpty)
                              CustomText(
                                text: "Status: $status",
                                textColor: pinkColor,
                                textSize: 9,
                              ),
                            Row(
                              children: [
                                Expanded(
                                    flex: 40,
                                    child: CustomText(
                                      // start date - end date
                                      text:
                                          "${CustomWidgets.formattedStringDates(event.eventStart ?? '')}\n${CustomWidgets.formattedStringDates(event.eventEnd ?? '')}",
                                      textColor: whiteColor,
                                      fontWeight: FontWeight.w400,
                                      textSize: 9,
                                      maxlines: 2,
                                    )),
                                Expanded(
                                    flex: 38,
                                    child: CustomText(
                                      text: event.eventName ?? "N/A",
                                      textAlign: TextAlign.center,
                                      textColor: whiteColor,
                                      fontWeight: FontWeight.w400,
                                      textSize: 9,
                                    )),

                                Expanded(
                                  flex: 38,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      if (userModel!.userRole != "coordinator")
                                        clientDetailWidget(event),
                                      if (userModel!.userRole == "coordinator")
                                        CustomText(
                                          text:
                                              CustomWidgets.formatEventAddress(
                                            venue: event.venue ?? "",
                                            venueCity: event.venueCity ?? "",
                                            venueState: event.venueState ?? "",
                                            // venueZipCode: event.venueZipCode ?? "",
                                          ),
                                          textAlign: TextAlign.end,
                                          textColor: whiteColor,
                                          fontWeight: FontWeight.w300,
                                          textSize: 9,
                                          maxlines: 3,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      if (userModel!.userRole != "coordinator")
                                        CustomText(
                                          text:
                                              CustomWidgets.formatEventAddress(
                                            venue: event.venue ?? "",
                                            venueAddressLine1:
                                                event.venueAddressLine1 ?? "",
                                            venueAddressLine2:
                                                event.venueAddressLine2 ?? "",
                                            venueCity: event.venueCity ?? "",
                                            venueState: event.venueState ?? "",
                                            venueZipCode:
                                                event.venueZipCode ?? "",
                                          ),
                                          textAlign: TextAlign.end,
                                          textColor: whiteColor,
                                          fontWeight: FontWeight.w300,
                                          textSize: 9,
                                          maxlines: 3,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                    ],
                                  ),
                                ),
                                SizedBox(
                                  width: 2.w,
                                ),
                                // if (userModel!.userRole != "coordinator")
                                ThreeDotsButton(onTapDown: (tapDownDetails) {
                                  showThreeOptionsDialog(
                                      tapDownDetails.globalPosition,
                                      event,
                                      index,
                                      true,
                                      false);
                                })
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
        );
      },
    );
  }

  void _showCustomDatePicker(BuildContext context, bool isStartDate,
      TextEditingController controller, Function(DateTime?) onDatePicked) {
    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            isStartDate ? "Select Start Date" : "Select End Date",
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          content: SizedBox(
            width: MediaQuery.of(context).size.width * 0.8,
            child: CustomCalendar(
              selectedDate: selectedDate,
              controller: controller,
              onDatePicked: (pickedDate) {
                if (pickedDate != null) {
                  // controller.text =
                  //     "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
                  controller.text = DateFormat('MM/dd/yyyy').format(
                      DateFormat('yyyy-MM-dd').parse(pickedDate.toString()));
                } else {
                  // controller.clear();
                }
                onDatePicked(pickedDate);
                // adminEventsController.hitNewRequestsSuperAdminApi(
                //     startDate: isStartDate ? controller.text : "",
                //     endDate: isStartDate ? "" : controller.text);
                Navigator.pop(context);
              },
            ),
          ),
        );
      },
    );
  }

  Widget clientDetailWidget(event) {
    final String companyName = event.clientDetail?.companyName?.trim() ?? "";
    final String firstName = event.clientDetail?.firstName?.trim() ?? "";
    final String lastName = event.clientDetail?.lastName?.trim() ?? "";
    final String fullName = "$firstName $lastName".trim();
    if (companyName.isEmpty && fullName.isEmpty) {
      return const SizedBox.shrink();
    }
    return InkWell(
      onTapDown: (TapDownDetails details) {
        final RenderBox overlay =
            Overlay.of(context).context.findRenderObject() as RenderBox;

        showMenu(
            color: blackColor,
            position: RelativeRect.fromRect(
              details.globalPosition &
                  const Size(40, 40), // position of the tap
              Offset.zero & overlay.size, // area of the screen
            ),
            context: context,
            items: [
              PopupMenuItem(
                  height: 0,
                  child: Row(
                    children: [
                      const CustomText(
                        text: "Name: ",
                        textColor: pinkColor,
                        textSize: 10,
                      ),
                      CustomText(
                        text:
                            "${event.clientDetail?.firstName ?? ""} ${event.clientDetail?.lastName ?? ""}",
                        textColor: whiteColor,
                        fontWeight: FontWeight.w300,
                        textSize: 10,
                      )
                    ],
                  )),
              PopupMenuItem(
                  height: 0,
                  child: Row(
                    children: [
                      const CustomText(
                        text: "Email: ",
                        textColor: pinkColor,
                        textSize: 10,
                      ),
                      CustomText(
                        text: "${event.clientDetail?.email ?? ""}",
                        textColor: whiteColor,
                        fontWeight: FontWeight.w300,
                        textSize: 10,
                      )
                    ],
                  )),
              PopupMenuItem(
                  height: 0,
                  child: Row(
                    children: [
                      const CustomText(
                        text: "Mobile: ",
                        textColor: pinkColor,
                        textSize: 10,
                      ),
                      CustomText(
                        text: CustomWidgets.formatMobileNumber(
                            event.clientDetail?.mobile ?? ""),
                        textColor: whiteColor,
                        fontWeight: FontWeight.w300,
                        textSize: 10,
                      )
                    ],
                  )),
              if (event.clientDetail?.companyName != null &&
                  event.clientDetail!.companyName!.trim().isNotEmpty)
                PopupMenuItem(
                    height: 0,
                    child: Row(
                      children: [
                        const CustomText(
                          text: "Company: ",
                          textColor: pinkColor,
                          textSize: 10,
                        ),
                        CustomText(
                          text: "${event.clientDetail?.companyName ?? ""}",
                          textColor: whiteColor,
                          fontWeight: FontWeight.w300,
                          textSize: 10,
                        )
                      ],
                    )),
            ]);
      },
      child: CustomText(
        text: "Client: ${companyName.isNotEmpty ? companyName : fullName}",
        textAlign: TextAlign.end,
        maxlines: 1,
        textColor: whiteColor,
        underline: true,
        fontWeight: FontWeight.w300,
        textSize: 9,
      ),
    );
  }

  _showSessionCalenderFilterOption(
      dynamic offset, VoidCallback onTap, VoidCallback onClear) {
    showMenu(
        color: blackColor,
        context: context,
        position:
            RelativeRect.fromLTRB(offset.dx, offset.dy, offset.dx, offset.dy),
        items: [
          PopupMenuItem(
              enabled: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: () {
                      _showCustomDatePicker(
                        context,
                        true,
                        adminEventsController.startDateController,
                        (date) {
                          // adminEventsController
                          //     .hitNewRequestsSuperAdminApi(
                          //   startDate: adminEventsController
                          //       .startDateController.text,
                          //   endDate: adminEventsController
                          //       .endDateController.text,
                          // );
                          onTap();
                        },
                      );
                    },
                    child: CustomTextField(
                      heading: "Start Date  ",
                      controller: adminEventsController.startDateController,
                      hintText: "MM/DD/YYYY",
                      suffixIcon: 'assets/images/ic_calender.png',
                      textInputType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      enabled: false,
                    ),
                  ),
                ],
              )),
          PopupMenuItem(
              enabled: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 1.h,
                  ),
                  InkWell(
                    onTap: () {
                      _showCustomDatePicker(
                        context,
                        false,
                        adminEventsController.endDateController,
                        (date) {
                          // adminEventsController
                          //     .hitNewRequestsSuperAdminApi(
                          //   startDate: adminEventsController
                          //       .startDateController.text,
                          //   endDate: adminEventsController
                          //       .endDateController.text,
                          // );
                          onTap();
                        },
                      );
                    },
                    child: CustomTextField(
                      heading: "End Date  ",
                      controller: adminEventsController.endDateController,
                      hintText: "MM/DD/YYYY",
                      suffixIcon: 'assets/images/ic_calender.png',
                      textInputType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      enabled: false,
                    ),
                  )
                ],
              )),
          PopupMenuItem(
              enabled: false,
              child: Align(
                  alignment: Alignment.centerRight,
                  child: InkWell(
                      onTap: () {
                        if (adminEventsController
                                .startDateController.text.isNotEmpty ||
                            adminEventsController
                                .endDateController.text.isNotEmpty) {
                          onClear();
                        }

                        adminEventsController.startDateController.clear();

                        adminEventsController.endDateController.clear();
                      },
                      child: const CustomText(
                        text: "Clear",
                        textColor: pinkColor,
                        textSize: 11,
                      )))),
        ]);
  }

  // void _showDateSelectionDialog(BuildContext context, VoidCallback onTap) {
  //   showDialog(
  //     context: context,
  //     builder: (BuildContext context) {
  //       return AlertDialog(
  //         backgroundColor: appColor,
  //         // title: const Text("Select Dates"),
  //         content: Column(
  //           mainAxisSize: MainAxisSize.min,
  //           crossAxisAlignment: CrossAxisAlignment.center,
  //           children: [
  //             // Start Date Field with Clear Option
  //             Row(
  //               mainAxisAlignment: MainAxisAlignment.center,
  //               children: [
  //                 Expanded(
  //                   child: InkWell(
  //                     onTap: () {
  //                       _showCustomDatePicker(
  //                         context,
  //                         true,
  //                         adminEventsController.startDateController,
  //                         (date) {
  //                           // adminEventsController
  //                           //     .hitNewRequestsSuperAdminApi(
  //                           //   startDate: adminEventsController
  //                           //       .startDateController.text,
  //                           //   endDate: adminEventsController
  //                           //       .endDateController.text,
  //                           // );
  //                           onTap();
  //                         },
  //                       );
  //                     },
  //                     child: CustomTextField(
  //                       heading: "Start Date  ",
  //                       controller:
  //                           adminEventsController.startDateController,
  //                       hintText: "MM/DD/YYYY",
  //                       suffixIcon: 'assets/images/ic_calender.png',
  //                       textInputType: TextInputType.text,
  //                       textInputAction: TextInputAction.next,
  //                       enabled: false,
  //                     ),
  //                   ),
  //                 ),
  //               ],
  //             ),
  //             const SizedBox(height: 10),
  //
  //             // End Date Field with Clear Option
  //             Row(
  //               mainAxisAlignment: MainAxisAlignment.center,
  //               children: [
  //                 Expanded(
  //                   child: InkWell(
  //                     onTap: () {
  //                       _showCustomDatePicker(
  //                         context,
  //                         false,
  //                         adminEventsController.endDateController,
  //                         (date) {
  //
  //                     ),
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           ],
  //         ),
  //         actions: [
  //           TextButton(
  //             onPressed: () {
  //               Navigator.pop(context);
  //             },
  //             child: CustomText(
  //               text: "Cancel",
  //               textSize: 12,
  //               textColor: whiteColor,
  //             ),
  //           ),
  //           // TextButton(
  //           //   onPressed: () {
  //           //     // Handle save action
  //           //     log("Start Date: ${startDateController.text}");
  //           //     log("End Date: ${endDateController.text}");
  //           //     Navigator.pop(context);
  //           //   },
  //           //   child: const Text("Save"),
  //           // ),
  //         ],
  //       );
  //     },
  //   );
  // }

  void _showDialogNewRequest(Events eventModel, int index, dynamic dialog) {
    showDialog(
      context: Get.context!,
      builder: (_) => EventDialogNewRequest(
          eventModel: eventModel, index: index, dialog: dialog),
    );
  }

  void _showDialogEstimate(
      EventsEstimate eventModel, int index, dynamic dialog) {
    showDialog(
      context: Get.context!,
      builder: (_) => EventDialogEvent(
          eventModel: eventModel, index: index, dialog: dialog),
    );
  }

  void _showDialogEvents(ApprovedEvents eventModel, int index, dynamic dialog) {
    showDialog(
      context: Get.context!,
      builder: (_) => EventDialogApproveEvent(
          eventModel: eventModel, index: index, dialog: dialog),
    );
  }

  showThreeOptionsDialog(dynamic offset, dynamic event, int index,
      bool isFromNewRequest, bool isFromEvents) {
    showMenu(
        context: context,
        position:
            RelativeRect.fromLTRB(offset.dx, offset.dy, offset.dx, offset.dy),
        items: [
          PopupMenuItem(
            onTap: () {
              final controller = Get.find<AdminEventsController>();
              final filters = controller
                  .getSelectedFilters(FilterPage.values[tabController.index]);
              final isArchivedFilterActive = filters.contains('archived');

              CustomAlertDialog.showAlertDialog(
                onTap: () async {
                  Get.back();
                  CustomWidgets.showLoader();

                  try {
                    final response = await DioClient().put(
                      "${ApiUrls.archiveEvent}?eventId=${event.sId ?? ""}",
                      {},
                    );

                    CustomWidgets.hideLoader();

                    if (response != null && response.statusCode == 200) {
                      CustomWidgets.successSnackBar(
                        content: response.data['message'] ??
                            "${isArchivedFilterActive ? 'Event unarchived' : 'Event archived'} successfully.",
                      );

                      // OPTIMIZATION: Remove from specific list based on current tab
                      if (tabController.index == 0) {
                        adminEventsController.newRequestList.removeAt(index);
                      } else if (tabController.index == 1) {
                        adminEventsController.actionRequiredList
                            .removeAt(index);
                      } else if (tabController.index == 2) {
                        adminEventsController.approvedEventModel
                            .removeAt(index);
                      }
                    }
                  } catch (error) {
                    CustomWidgets.hideLoader();
                    log("Archive error: $error");
                    FirebaseCrashlytics.instance.recordError(error, null);
                    CustomWidgets.errorSnackBar(
                        content:
                            "Failed to ${isArchivedFilterActive ? 'unarchive' : 'archive'} event");
                  }
                },
                title: "Warning",
                subTitle:
                    "Are you sure you want to ${isArchivedFilterActive ? 'unarchive' : 'archive'} this event?",
                btnText: isArchivedFilterActive ? "Unarchive" : "Archive",
              );
            },
            child: Builder(
              builder: (context) {
                final controller = Get.find<AdminEventsController>();
                final filters = controller
                    .getSelectedFilters(FilterPage.values[tabController.index]);
                final isArchivedFilterActive = filters.contains('archived');

                return Row(
                  children: [
                    Icon(
                      size: isTab() ? 30 : 24,
                      isArchivedFilterActive ? Icons.unarchive : Icons.archive,
                      color: pinkColor,
                    ),
                    SizedBox(
                      width: 2.w,
                    ),
                    CustomText(
                      text: isArchivedFilterActive ? "Unarchive" : "Archive",
                      textSize: isTab() ? 4.sp : 8.sp,
                      textColor: pinkColor,
                    ),
                  ],
                );
              },
            ),
          ),
          PopupMenuItem(
            onTap: () {
              // Edit
              // Get.back();
              adminEventsController.eventId.value = event.sId ?? "";
              if (isFromNewRequest == true) {
                _showDialogNewRequest(event, index, 1);
              } else if (isFromNewRequest == false && isFromEvents == false) {
                adminEventsController.eventId.value = event.sId ?? "";
                _showDialogEstimate(event, index, 1);
              } else if (isFromEvents == true) {
                adminEventsController.eventId.value = event.sId ?? "";
                _showDialogEvents(event, index, 1);
              }
            },
            child: Row(
              children: [
                Icon(
                  size: isTab() ? 30 : 24,
                  Icons.edit,
                  color: pinkColor,
                ),
                SizedBox(
                  width: 2.w,
                ),
                CustomText(
                  text: "Edit",
                  textSize: isTab() ? 4.sp : 8.sp,
                  textColor: pinkColor,
                ),
              ],
            ),
          ),
          // if (userModel!.userRole != "admin")
          PopupMenuItem(
            onTap: () async {
              // Delete
              DeleteEventDialoge.showAlertDialog(
                  index: index,
                  adminEventsController: adminEventsController,
                  model: event,
                  eventId: event.sId,
                  isFromEvent: isFromNewRequest);
              // CustomWidgets.showLoader();
              // await DioClient().patch(
              //   "${ApiUrls.deleteEvent}/${event.sId}",
              //   {},
              // ).then((value) {
              //   Get.back();
              //   // submittedContractorsController.hitGetAllContractorsApi();
              // });
            },
            child: Row(
              children: [
                Icon(
                  size: isTab() ? 30 : 24,
                  Icons.delete,
                  color: pinkColor,
                ),
                SizedBox(
                  width: 2.w,
                ),
                CustomText(
                  text: "Delete",
                  textSize: isTab() ? 4.sp : 8.sp,
                  textColor: pinkColor,
                ),
              ],
            ),
          ),
          if (isFromNewRequest)
            PopupMenuItem(
              onTap: () {
                CustomAlertDialog.showAlertDialog(
                  title: "Cancel Event",
                  subTitle: "Are you sure you want to cancel this event?",
                  onTap: () async {
                    Get.back();
                    CustomWidgets.showLoader();

                    try {
                      final response = await DioClient().patch(
                        "${ApiUrls.rejectEvent}/${event.sId ?? ""}",
                        {},
                      );

                      CustomWidgets.hideLoader();

                      if (response != null && response.statusCode == 200) {
                        CustomWidgets.successSnackBar(
                          content: response.data['message'] ??
                              "Event cancelled successfully.",
                        );
                        adminEventsController.newRequestList.removeAt(index);
                      } else {
                        CustomWidgets.errorSnackBar(
                          content: response?.data['message'] ??
                              "Failed to cancel event.",
                        );
                      }
                    } catch (error) {
                      CustomWidgets.hideLoader();
                      log("Cancel error: $error");
                      FirebaseCrashlytics.instance.recordError(error, null);
                      CustomWidgets.errorSnackBar(
                          content: "Failed to cancel event");
                    }
                  },
                );
              },
              child: Row(
                children: [
                  Icon(
                    size: isTab() ? 30 : 24,
                    Icons.cancel,
                    color: pinkColor,
                  ),
                  SizedBox(
                    width: 2.w,
                  ),
                  CustomText(
                    text: "Cancel Event",
                    textSize: isTab() ? 4.sp : 8.sp,
                    textColor: pinkColor,
                  ),
                ],
              ),
            ),
          if (!isFromNewRequest && !isFromEvents)
            PopupMenuItem(
              onTap: () async {
                Get.back();
                adminEventsController.isLoading.value = true;
                if (adminEventsController.isLoading.value) {
                  CustomWidgets.showLoader();
                }

                try {
                  final response = await DioClient().patch(
                    "${ApiUrls.approveEvent}/${event.sId ?? ""}",
                    {},
                  );

                  adminEventsController.isLoading.value = false;
                  CustomWidgets.hideLoader();

                  if (response != null && response.statusCode == 200) {
                    CustomWidgets.successSnackBar(
                        content: "Event is approved Successfully.");

                    // Add Delete Log
                    UserModel userModel = Get.find<Storage>().restoreUserData();
                    await DioClient().put("${ApiUrls.addLog}/${event.sId}", {
                      "actionById": userModel.id,
                      "description": "${event.eventName} event is approved.",
                    });

                    //  adminEventsController.newRequestList.removeAt(index);
                    // Optionally, refetch session data if needed
                    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
                      _tabDataLoaded[1] = false; // Reset estimate tab
                      _tabDataLoaded[2] = false; // Reset approved tab
                      adminEventsController.hitGetActionRequiredApi();
                      adminEventsController.hitGetApprovedEventsApi();
                    });
                  }
                } catch (error) {
                  adminEventsController.isLoading.value = false;
                  CustomWidgets.hideLoader();
                  log("Approval error: $error");
                  FirebaseCrashlytics.instance.recordError(error, null);
                  CustomWidgets.errorSnackBar(
                      content: "Failed to approve event");
                }
              },
              child: Row(
                children: [
                  Icon(
                    size: isTab() ? 30 : 24,
                    Icons.check_box_outlined,
                    color: pinkColor,
                  ),
                  SizedBox(
                    width: 2.w,
                  ),
                  CustomText(
                    text: "Approve",
                    textSize: isTab() ? 4.sp : 8.sp,
                    textColor: pinkColor,
                  ),
                ],
              ),
            ),
          if (!isFromNewRequest && !isFromEvents)
            PopupMenuItem(
              onTap: () async {
                Get.back();
                adminEventsController.isLoading.value = true;
                if (adminEventsController.isLoading.value) {
                  CustomWidgets.showLoader();
                }

                try {
                  final response = await DioClient().patch(
                    "${ApiUrls.rejectEvent}/${event.sId ?? ""}",
                    {},
                  );

                  adminEventsController.isLoading.value = false;
                  CustomWidgets.hideLoader();

                  if (response != null && response.statusCode == 200) {
                    CustomWidgets.successSnackBar(
                        content: "Event is rejected Successfully.");

                    // Add Delete Log
                    UserModel userModel = Get.find<Storage>().restoreUserData();
                    await DioClient().put("${ApiUrls.addLog}/${event.sId}", {
                      "actionById": userModel.id,
                      "description": "${event.eventName} event is rejected.",
                    });

                    //  adminEventsController.newRequestList.removeAt(index);
                    // Optionally, refetch session data if needed
                    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
                      _tabDataLoaded[0] = false; // Reset new requests tab
                      _tabDataLoaded[1] = false; // Reset estimate tab
                      adminEventsController.hitGetActionRequiredApi();
                      adminEventsController.hitNewRequestsSuperAdminApi();
                    });
                  }
                } catch (error) {
                  adminEventsController.isLoading.value = false;
                  CustomWidgets.hideLoader();
                  log("Rejection error: $error");
                  FirebaseCrashlytics.instance.recordError(error, null);
                  CustomWidgets.errorSnackBar(
                      content: "Failed to reject event");
                }
              },
              child: Row(
                children: [
                  const Icon(
                    Icons.cancel_presentation,
                    color: pinkColor,
                  ),
                  SizedBox(
                    width: 2.w,
                  ),
                  CustomText(
                    text: "Reject",
                    textSize: isTab() ? 4.sp : 8.sp,
                    textColor: pinkColor,
                  ),
                ],
              ),
            ),

          // PopupMenuItem(
          //   child: InkWell(
          //     onTap: () {
          //       Get.back();
          //       // View
          //       Get.toNamed(Routes.adminContractorsDetailsScreen,
          //           arguments: event);
          //     },
          //     child: Row(
          //       children: [
          //         const Icon(
          //           Icons.remove_red_eye,
          //           color: pinkColor,
          //         ),
          //         SizedBox(
          //           width: 2.w,
          //         ),
          //         CustomText(
          //           text: "View",
          //           textColor: pinkColor,
          //         ),
          //       ],
          //     ),
          //   ),
          // ),
        ]);
  }
}
