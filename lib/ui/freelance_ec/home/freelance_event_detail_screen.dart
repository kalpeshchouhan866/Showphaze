import 'dart:developer';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/utils/keyboard_dismiss_on_tap.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../../routes/Routes.dart';
import '../../../widgets/custom_button.dart';
import '../../admin/home/helper/freelance_badge.dart';
import '../controller/freelance_events_controller.dart';

class FreelanceEventDetailScreen extends StatefulWidget {
  const FreelanceEventDetailScreen({super.key});

  @override
  State<FreelanceEventDetailScreen> createState() =>
      _FreelanceEventDetailScreenState();
}

class _FreelanceEventDetailScreenState extends State<FreelanceEventDetailScreen>
    with TickerProviderStateMixin {
  late TabController tabController;

  // Tab list - only one tab
  List<String> tabList = [];

  // Use existing controller
  final FreelanceEventsController controller =
      Get.find<FreelanceEventsController>();

  // User model
  UserModel? userModel;

  // Event ID and data from arguments
  String? eventId;
  var eventData;

  // Initial tab index
  int initialIndex = 0;

  // Performance optimization variables
  bool _isInitialLoadComplete = false;
  Map<int, bool> _tabDataLoaded = {};
  Map<int, bool> _tabDataLoading = {};

  // NEW: Track if all session counts are loaded
  bool _allSessionCountsLoaded = false;

  @override
  void initState() {
    super.initState();

    // Get user model
    userModel = Get.find<Storage>().restoreUserData();

    // Get arguments
    Map<String, dynamic> arguments = Get.arguments ?? {};
    eventId = arguments['eventId'] as String?;
    eventData = arguments['eventData']; // FreelanceEventModel
    initialIndex = arguments['index'] as int? ?? 0;

    // Initialize TabController with 1 tab
    tabController = TabController(
      length: tabList.isEmpty ? 1 : tabList.length,
      vsync: this,
      initialIndex: 0,
    );

    // Add listener for tab changes
    tabController.addListener(() {
      if (mounted) {
        final currentIndex = tabController.index;
        log("Tab changed to index: $currentIndex");

        // Load data for the current tab if not already loaded
        if (_tabDataLoaded[currentIndex] != true &&
            _tabDataLoading[currentIndex] != true) {
          _loadTabDataLazily(currentIndex);
        }
        setState(() {});
      }
    });

    // Set event ID in controller
    if (eventId != null) {
      controller.eventId.value = eventId!;
    }

    // Schedule API calls after the current frame to avoid setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeCriticalData();
      _loadTabDataLazily(initialIndex);
    });
  }

  /// Load only critical data for initial screen display
  Future<void> _initializeCriticalData() async {
    try {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomWidgets.showLoader();
      });
      final eventIdSafe = eventId ?? "";
      if (eventIdSafe.isEmpty) {
        log("Error: eventId is empty");
        WidgetsBinding.instance.addPostFrameCallback((_) {
          CustomWidgets.errorSnackBar(content: "Event ID is missing");
          Get.back();
        });
        return;
      }

      // Load event information first
      await _executeApi(
        () => controller.getEventInformation(eventIdSafe),
        'getEventInformation',
      );

      final coordinatorIds = eventData?.assignedCoordinatorId ?? [];
      if (coordinatorIds.isNotEmpty) {
        await _executeApi(
          () => controller
              .hitGetAssignedCoordinatorsApi(List<String>.from(coordinatorIds)),
          'getAssignedCoordinatorsApi',
        );
      }

      // Load sessions with positions
      await _executeApi(
        () => controller.getSessionsOfEvent(eventIdSafe, hideLoader: false),
        'getSessionsOfEvent (Critical)',
      );

      // Mark that all counts are loaded
      _allSessionCountsLoaded = true;
      _isInitialLoadComplete = true;

      if (mounted) {
        setState(() {});
      }
    } catch (error, stackTrace) {
      log("Error in _initializeCriticalData: $error\n$stackTrace");
      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          CustomWidgets.errorSnackBar(content: "Failed to load event data");
        });
      }
    }
  }

  /// Load tab-specific data lazily
  Future<void> _loadTabDataLazily(int tabIndex) async {
    // Skip if already loaded or currently loading
    if (_tabDataLoaded[tabIndex] == true || _tabDataLoading[tabIndex] == true) {
      log("Tab $tabIndex: Skipping load - already loaded/loading");
      return;
    }

    // Mark as loading
    _tabDataLoading[tabIndex] = true;
    log("Tab $tabIndex: Starting to load data");

    try {
      switch (tabIndex) {
        case 0: // Assigned Contractors tab
          log("Loading data for Assigned Contractors tab");

          // Position details are already loaded in _initializeCriticalData
          // This method now just marks the tab as loaded
          log("Position details already loaded during initialization");
          break;
      }

      // Mark tab data as loaded
      _tabDataLoaded[tabIndex] = true;
      log("Tab $tabIndex: Data loading completed");

      if (mounted) {
        setState(() {});
      }
    } catch (error, stackTrace) {
      log("Error loading tab $tabIndex data: $error\n$stackTrace");
      // Don't show error snackbar for ConcurrentModificationError if data loaded successfully
      if (!error.toString().contains('ConcurrentModificationError')) {
        if (mounted) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            CustomWidgets.errorSnackBar(content: "Failed to load tab data");
          });
        }
      }
    } finally {
      // Mark as no longer loading
      _tabDataLoading[tabIndex] = false;
    }
  }

  /// API execution helper with error handling and timing
  Future<void> _executeApi(
      Future<void> Function() apiCall, String apiName) async {
    log('Starting $apiName');
    final startTime = DateTime.now();
    try {
      await apiCall();
      final duration = DateTime.now().difference(startTime);
      log('$apiName completed in ${duration.inMilliseconds}ms');

      // Micro-delay to prevent UI blocking
      if (duration.inMilliseconds > 100) {
        await Future.delayed(const Duration(milliseconds: 1));
      }
    } catch (e, stackTrace) {
      log('Error in $apiName: $e\n$stackTrace');
      // Don't rethrow - handle error gracefully
      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          CustomWidgets.errorSnackBar(content: "Error: $apiName failed");
        });
      }
    }
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomWidgets.noAppBar(),
      body: KeyboardDismissOnTap(
        child: CustomBackgroundContainer(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Column(
              children: [
                CommonToolBar(),
                SizedBox(height: 2.h),
                // Expanded(
                //   child: Column(
                //     children: [
                //       // Tab Bar
                //       Container(
                //         height: 5.5.h,
                //         decoration: BoxDecoration(
                //           border: Border.all(color: pinkColor, width: 2),
                //           borderRadius: BorderRadius.circular(5),
                //         ),
                //         child: TabBar(
                //           indicatorSize: TabBarIndicatorSize.tab,
                //           labelStyle: TextStyle(
                //             fontSize: isTab() ? 8.sp : 9.5.sp,
                //             fontWeight: FontWeight.w500,
                //             fontFamily: "Kanit",
                //           ),
                //           dividerColor: Colors.transparent,
                //           indicator: const BoxDecoration(
                //             color: pinkColor,
                //           ),
                //           labelColor: whiteColor,
                //           unselectedLabelColor: whiteColor,
                //           controller: tabController,
                //           onTap: (index) {
                //             log("Tab tapped: $index");
                //             if (_tabDataLoaded[index] != true &&
                //                 _tabDataLoading[index] != true) {
                //               _loadTabDataLazily(index);
                //             }
                //           },
                //           tabs: tabList.map((tab) => Tab(text: tab)).toList(),
                //         ),
                //       ),
                //       SizedBox(height: 2.h),

                //       // Tab Content
                //       Expanded(
                //         child: TabBarView(
                //           physics: const NeverScrollableScrollPhysics(),
                //           controller: tabController,
                //           children: [
                //             Expanded(
                //               child: _buildAssignedContractorsTab(),
                //             ),
                //           ],
                //         ),
                //       ),
                //     ],
                //   ),
                // ),
                Expanded(
                  child: _buildAssignedContractorsTab(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Assigned Contractors Tab Content
  /// Assigned Contractors Tab Content
  Widget _buildAssignedContractorsTab() {
    return RefreshIndicator(
      backgroundColor: pinkColor,
      color: whiteColor,
      onRefresh: () async {
        // Reset the flag
        setState(() {
          _allSessionCountsLoaded = false;
        });

        await controller.refreshEventData(eventId ?? "");
        await _loadTabDataLazily(tabController.index);

        // Set flag after refresh
        setState(() {
          _allSessionCountsLoaded = true;
        });
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Event Information Section
            const CustomText(
              text: "Event Information",
              textColor: whiteColor,
              textSize: 15,
            ),
            SizedBox(height: 0.5.h),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: pinkColor),
                borderRadius: BorderRadius.circular(5),
              ),
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CustomText(
                    text: "Event Name: ",
                    textColor: pinkColor,
                    textSize: 11,
                  ),
                  CustomText(
                    text: eventData?.eventName ?? "Event Name",
                    textColor: whiteColor,
                    fontWeight: FontWeight.w600,
                    textSize: 14,
                  ),
                  SizedBox(height: 0.5.h),
                  const CustomText(
                    text: "Venue Address: ",
                    textColor: pinkColor,
                    textSize: 11,
                  ),
                  CustomText(
                    text: CustomWidgets.formatEventAddress(
                      venue: eventData?.venue ?? "",
                      venueAddressLine1: eventData?.venueAddressLine1 ?? "",
                      venueAddressLine2: eventData?.venueAddressLine2 ?? "",
                      venueCity: eventData?.venueCity ?? "",
                      venueState: eventData?.venueState ?? "",
                      venueZipCode: eventData?.venueZipCode ?? "",
                    ),
                    textColor: whiteColor,
                    textSize: 12,
                  ),
                  SizedBox(height: 0.5.h),
                  Divider(
                    color: pinkColor,
                    height: 2.h,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const CustomText(
                              text: "Start: ",
                              textColor: pinkColor,
                              textSize: 11,
                            ),
                            Expanded(
                              child: CustomText(
                                text: CustomWidgets
                                    .formattedStringDateTimeWithFormatIOS(
                                  eventData?.eventStart ?? "",
                                  "E MM/dd/yyyy",
                                ),
                                textColor: whiteColor,
                                textSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            const CustomText(
                              text: "Ends: ",
                              textColor: pinkColor,
                              textSize: 11,
                            ),
                            Expanded(
                              child: CustomText(
                                text: CustomWidgets
                                    .formattedStringDateTimeWithFormatIOS(
                                  eventData?.eventEnd ?? "",
                                  "E MM/dd/yyyy",
                                ),
                                textColor: whiteColor,
                                textSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(height: 1.h),
            const CustomText(
              text: "Assigned Coordinator(s)",
              textColor: whiteColor,
              textSize: 15,
            ),
            SizedBox(height: 0.5.h),
            Obx(() => controller.clientCoordinatorList.isEmpty
                ? const CustomText(
                    text: "No Coordinator Assigned",
                    textColor: whiteColor,
                    textSize: 9,
                  )
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: controller.clientCoordinatorList.map((e) {
                        return Container(
                          margin: const EdgeInsets.only(right: 5),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: pinkColor,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  CustomText(
                                    text: "${e.fullName ?? ""} ",
                                    textColor: whiteColor,
                                    textSize: 12,
                                  ),
                                  FreelanceBadge().freelanceBadge(e)
                                ],
                              ),
                              SizedBox(width: 1.w),
                              InkWell(
                                onTap: () {
                                  showDialog(
                                      context: context,
                                      builder: (_) {
                                        return AlertDialog(
                                          backgroundColor: blackColor,
                                          content: Container(
                                            padding: const EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                              border:
                                                  Border.all(color: pinkColor),
                                            ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                CustomText(
                                                  text:
                                                      "Name: ${e.firstName ?? ""} ${e.lastName ?? ""}",
                                                  textColor: whiteColor,
                                                  textSize: 12,
                                                ),
                                                SizedBox(height: 1.h),
                                                CustomText(
                                                  text:
                                                      "Email: ${e.email ?? ""}",
                                                  textColor: whiteColor,
                                                  textSize: 12,
                                                ),
                                                SizedBox(height: 1.h),
                                                CustomText(
                                                  text:
                                                      "Phone: ${e.mobile ?? ""}",
                                                  textColor: whiteColor,
                                                  textSize: 12,
                                                ),
                                                SizedBox(height: 2.h),
                                                CustomButton(
                                                    onTap: () {
                                                      Get.back();
                                                    },
                                                    color: pinkColor,
                                                    title: "Close")
                                              ],
                                            ),
                                          ),
                                        );
                                      });
                                },
                                child: Icon(
                                  Icons.info_rounded,
                                  color: whiteColor,
                                  size: 12.sp,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  )),
            SizedBox(height: 1.h),

            // // Contact Information Section
            // const CustomText(
            //   text: "Contact Information",
            //   textColor: whiteColor,
            //   textSize: 15,
            // ),
            // SizedBox(height: 0.5.h),
            // Container(
            //   width: double.infinity,
            //   decoration: BoxDecoration(
            //     border: Border.all(color: pinkColor),
            //     borderRadius: BorderRadius.circular(5),
            //   ),
            //   padding: const EdgeInsets.all(15),
            //   child: Column(
            //     crossAxisAlignment: CrossAxisAlignment.start,
            //     children: [
            //       Row(
            //         children: [
            //           Expanded(
            //             child: Row(
            //               children: [
            //                 const CustomText(
            //                   text: "First Name: ",
            //                   textColor: pinkColor,
            //                   textSize: 11,
            //                 ),
            //                 Expanded(
            //                   child: CustomText(
            //                     text: eventData?.contactInformationIdDetail
            //                             ?.firstName ??
            //                         "N/A",
            //                     textColor: whiteColor,
            //                     textSize: 12,
            //                   ),
            //                 ),
            //               ],
            //             ),
            //           ),
            //           Expanded(
            //             child: Row(
            //               mainAxisAlignment: MainAxisAlignment.start,
            //               children: [
            //                 const CustomText(
            //                   text: "Last Name: ",
            //                   textColor: pinkColor,
            //                   textSize: 11,
            //                 ),
            //                 Expanded(
            //                   child: CustomText(
            //                     text: eventData?.contactInformationIdDetail
            //                             ?.lastName ??
            //                         "N/A",
            //                     textColor: whiteColor,
            //                     textSize: 12,
            //                   ),
            //                 ),
            //               ],
            //             ),
            //           ),
            //         ],
            //       ),
            //       SizedBox(height: 1.h),
            //       Row(
            //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //         crossAxisAlignment: CrossAxisAlignment.start,
            //         children: [
            //           Expanded(
            //             child: Column(
            //               mainAxisAlignment: MainAxisAlignment.start,
            //               crossAxisAlignment: CrossAxisAlignment.start,
            //               children: [
            //                 const CustomText(
            //                   text: "Phone: ",
            //                   textColor: pinkColor,
            //                   textSize: 11,
            //                 ),
            //                 CustomText(
            //                   text: CustomWidgets.formatMobileNumber(eventData
            //                           ?.contactInformationIdDetail?.mobile) ??
            //                       "N/A",
            //                   textColor: whiteColor,
            //                   textSize: 12,
            //                 ),
            //               ],
            //             ),
            //           ),
            //           Expanded(
            //             child: Column(
            //               mainAxisAlignment: MainAxisAlignment.start,
            //               crossAxisAlignment: CrossAxisAlignment.start,
            //               children: [
            //                 const CustomText(
            //                   text: "Emails: ",
            //                   textColor: pinkColor,
            //                   textSize: 11,
            //                 ),
            //                 CustomText(
            //                   text: eventData
            //                           ?.contactInformationIdDetail?.email ??
            //                       "N/A",
            //                   textColor: whiteColor,
            //                   textSize: 12,
            //                 ),
            //               ],
            //             ),
            //           ),
            //         ],
            //       ),
            //       SizedBox(height: 1.h),
            //       if (eventData?.contactInformationIdDetail?.company != null &&
            //           eventData!
            //               .contactInformationIdDetail!.company!.isNotEmpty)
            //         Column(
            //           mainAxisAlignment: MainAxisAlignment.start,
            //           crossAxisAlignment: CrossAxisAlignment.start,
            //           children: [
            //             const CustomText(
            //               text: "Company Name: ",
            //               textColor: pinkColor,
            //               textSize: 11,
            //             ),
            //             CustomText(
            //               text: eventData.contactInformationIdDetail?.company ??
            //                   "N/A",
            //               textColor: whiteColor,
            //               textSize: 12,
            //             ),
            //           ],
            //         ),
            //     ],
            //   ),
            // ),

            // SizedBox(height: 1.h),

            // Sessions Section
            const CustomText(
              text: "Sessions",
              textColor: whiteColor,
              textSize: 15,
            ),
            SizedBox(height: 0.5.h),

            // Show loading ONLY until all counts are loaded
            if (!_allSessionCountsLoaded ||
                (controller.sessionsList.isEmpty && !_isInitialLoadComplete))
              const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CupertinoActivityIndicator(
                      color: whiteColor,
                      radius: 15,
                    ),
                    SizedBox(height: 10),
                    CustomText(
                      text: "Loading session data...",
                      textColor: whiteColor,
                      textSize: 12,
                    ),
                  ],
                ),
              ),

            // Display sessions ONLY after all counts are loaded
            if (_allSessionCountsLoaded && controller.sessionsList.isNotEmpty)
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: controller.sessionsList.length,
                itemBuilder: (context, index) {
                  var session = controller.sessionsList[index];
                  var sessionId = session.sId ?? "";

                  // Get counts from controller (now guaranteed to be loaded)
                  int positionCount =
                      controller.sessionPositionCounts[sessionId] ?? 0;
                  int shiftCount =
                      controller.sessionShiftCounts[sessionId] ?? 0;

                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(15),
                    margin: const EdgeInsets.only(bottom: 15),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      border: Border.all(color: pinkColor),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Session Header
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: CustomText(
                                text: session.sessionName ?? "Session",
                                textColor: whiteColor,
                                textSize: 13,
                              ),
                            ),
                            Row(
                              children: [
                                Image(
                                  image: const AssetImage(
                                      "assets/images/ic_star.png"),
                                  height: 2.h,
                                ),
                                SizedBox(width: 2.w),
                                CustomText(
                                  text:
                                      "$positionCount Position${positionCount != 1 ? 's' : ''} - $shiftCount Shift${shiftCount != 1 ? 's' : ''}",
                                  textColor: pinkColor,
                                  fontWeight: FontWeight.w300,
                                  textSize: 12,
                                ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: 1.h),

                        // Session Dates
                        CustomText(
                          text:
                              "Start from ${CustomWidgets.formattedStringDateTimeWithFormatIOS(
                            session.sessionStart ?? "",
                            "E MM/dd/yyyy",
                          )} - Ends at ${CustomWidgets.formattedStringDateTimeWithFormatIOS(
                            session.sessionEnd ?? "",
                            "E MM/dd/yyyy",
                          )}",
                          textColor: whiteColor,
                          fontWeight: FontWeight.w300,
                          textSize: 10,
                        ),
                        SizedBox(height: 1.5.h),

                        // View Details Button
                        InkWell(
                          onTap: () {
                            Get.toNamed(
                              Routes.freelanceSessionDetailScreen,
                              arguments: {
                                'sessionId': session.sId,
                                'eventId': eventId,
                                'eventData': eventData,
                                'sessionData': session,
                                'startDate': session.sessionStart,
                                'endDate': session.sessionEnd,
                              },
                            );
                          },
                          child: const CustomText(
                            text: "View Details",
                            textColor: greenColor,
                            fontWeight: FontWeight.w700,
                            underline: true,
                            textSize: 10,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

            // Empty state - show ONLY if counts are loaded but no sessions
            if (_allSessionCountsLoaded &&
                controller.sessionsList.isEmpty &&
                _isInitialLoadComplete)
              Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 10.h),
                  child: Column(
                    children: [
                      Icon(
                        Icons.work_off_outlined,
                        color: whiteColor.withAlpha(100),
                        size: 60,
                      ),
                      SizedBox(height: 2.h),
                      const CustomText(
                        text: "No sessions found for this event",
                        textColor: whiteColor,
                        textSize: 14,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
