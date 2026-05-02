import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/admin_user.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/event_logs_model.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/services/api_service.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_and_positions_controller.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_controller.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_logs_controller.dart';
import 'package:showphaze/ui/admin/controllers/admin_approved_event_resource_controller.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_download_sheet_controller.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_sow_and_po_controller.dart';
import 'package:showphaze/ui/admin/home/approved_events/widgets/admin_create_invoice_dialog.dart';
import 'package:showphaze/ui/admin/home/estimate/widgets/dialouge.dart';
import 'package:showphaze/ui/admin/home/estimate/widgets/estimate_event_information_widget.dart';
import 'package:showphaze/ui/admin/home/new_request/event_deatil_screen.dart';
import 'package:showphaze/ui/admin/users/controller/user_admin_controller.dart';
import 'package:showphaze/ui/admin/widget/admin_estimate_print.dart';

import 'package:showphaze/ui/admin/widget/contact_information_widget.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/admin/widget/event_information_widget.dart';
import 'package:showphaze/ui/admin/widget/new_request_resource_tab.dart';
import 'package:showphaze/ui/admin/widget/session_information_widget.dart';
import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
import 'package:showphaze/ui/home/notesOneToOne/controller/notes_controller.dart';
import 'package:showphaze/ui/home/notesOneToOne/controller/notes_message_controller.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/utils/keyboard_dismiss_on_tap.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_search_dropdown.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/notes_icon_widget.dart';
import 'package:sizer/sizer.dart';

import '../estimate/widgets/dropdownEstimateCoordinator.dart';
import '../helper/freelance_badge.dart';
import 'widgets/admin_freelance_ec_widget.dart';
import 'admin_event_media_screen.dart';
import 'widgets/reimbursement_deduction_widget.dart';
import 'widgets/contractor_list_tab_widget.dart';

class ApprovedEventDetailScreen extends StatefulWidget {
  const ApprovedEventDetailScreen({super.key});

  @override
  State<ApprovedEventDetailScreen> createState() =>
      _ApprovedEventDetailScreenState();
}

class _ApprovedEventDetailScreenState extends State<ApprovedEventDetailScreen>
    with TickerProviderStateMixin {
  bool _isLoading = false;
  bool _isLoadingDeposit = false;
  late TabController tabController;
  late TabController tabController1;
  List<String> tabList = [
    "Event Details",
    "Estimate",
    "Assign Contractor",
    "Session Management",
    "Resources",
    "Event Log",
    "Reported Issues",
    "Reimbursement",
    "Contractor List",
    "Media Gallery", // NEW TAB
  ];
  List<String> tabList1 = [
    "Event Details",
    "Assign Contractor",
    "Session Management",
    "Resources",
    "Event Log",
    "Reported Issues",
    "Reimbursement",
    "Contractor List",
    "Media Gallery"
  ];

  AdminApprovedEventAndPositionsController approvedEventAndPositionsController =
      Get.put(AdminApprovedEventAndPositionsController());

  AdminApprovedEventLogsController approvedEventLogsController =
      Get.put(AdminApprovedEventLogsController());
  AdminEventResourceController approvedEventResourceController =
      Get.put(AdminEventResourceController());
  AdminSowAndPoController adminSowAndPoController =
      Get.put(AdminSowAndPoController());
  NewRequestDetailModel event = NewRequestDetailModel();
  String? eventId;
  int initalIndex = 0;
  SubmitUserAdmin submittedUserAdminController = Get.put(SubmitUserAdmin());
  final onboardingController = Get.put(OnboardingController());

  AdminApprovedEventController approvedEventController =
      Get.put(AdminApprovedEventController());
  var eventData;

  UserData selectedCoordinator = UserData();
  UserModel? userModel;
  final buildYourEventController = Get.put(BuildYourEventController());
  final notesMessageController = Get.put(NotesMessageController());
  final notesController = Get.find<NotesController>();

  String roomId = "";

  // Performance optimization variables
  bool _isInitialLoadComplete = false;
  bool _isSessionDataLoaded = false;
  Map<int, bool> _tabDataLoaded = {};
  Map<int, bool> _tabDataLoading = {}; // Track which tabs are currently loading
  bool _hasShownSessionManagementAlert = false;

  @override
  void dispose() {
    super.dispose();
    approvedEventAndPositionsController.result(null);
    approvedEventAndPositionsController.sessionPositions.clear();
    approvedEventAndPositionsController.sessionsList.clear();
    buildYourEventController.sessionPointOfContactList.clear();
    onboardingController.updateUserProfile();
  }

  @override
  void initState() {
    userModel = Get.find<Storage>().restoreUserData() ?? UserModel();
    Map<String, dynamic> arguments = Get.arguments;
    eventData = Get.arguments['data'];
    adminSowAndPoController.filterPositionName.value = '';
    adminSowAndPoController.filterContractorName.value = '';

    eventId = arguments['event'] as String?;
    initalIndex = arguments['index'] as int? ?? 0;
    if (userModel!.userRole == "coordinator") {
      tabController = TabController(length: tabList1.length, vsync: this);
    } else {
      tabController = TabController(
          length: tabList.length, vsync: this, initialIndex: initalIndex);
    }
    approvedEventAndPositionsController.showOTDTSeparately(false);

    tabController1 = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      if (mounted) {
        final currentIndex = tabController.index;
        final previousIndex = tabController.previousIndex;
        log("Tab changed to index: $currentIndex");

        // Clear filters when switching away from Media Gallery tab
        final mediaTabIndex = userModel!.userRole == "coordinator" ? 8 : 9;
        if (previousIndex == mediaTabIndex && currentIndex != mediaTabIndex) {
          // Clear media gallery filters
          approvedEventResourceController.clearAllFilters();
          log("Media Gallery filters cleared on tab switch");
        }

        // Load data for the current tab if not already loaded
        if (_tabDataLoaded[currentIndex] != true &&
            _tabDataLoading[currentIndex] != true) {
          _loadTabDataLazily(currentIndex);
        }
        setState(() {});
      }
    });
    tabController1.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
    if (userModel!.userRole != "coordinator") {
      approvedEventController.initializeTabController();
    }

    approvedEventAndPositionsController.eventId.value = eventId!;

    // Load critical data first, then lazy load other data
    _initializeCriticalData();
    approvedEventAndPositionsController.isSameAddressAsEvent(true);

    // Load initial tab data
    _loadTabDataLazily(initalIndex);

    super.initState();
  }

  /// Optimized: Load only critical data for initial screen display
  Future<void> _initializeCriticalData() async {
    try {
      final eventIdSafe = eventId ?? "";
      if (eventIdSafe.isEmpty) {
        log("Error in _initializeCriticalData: eventId is empty");
        CustomWidgets.errorSnackBar(content: "Event ID is missing");
        return;
      }

      // Load event details first
      await _executeApi(
        () => approvedEventAndPositionsController.hitGetActionRequiredDetailApi(
          eventIdSafe,
          isEventsTab: false,
        ),
        'hitGetActionRequiredDetailApi (Critical)',
      );

      // Load submitted estimate data early to get terms
      await _executeApi(
        () => approvedEventAndPositionsController.hitGetSubmittedEstimateApi(
          eventId: eventIdSafe,
          hideLoader: true,
        ),
        'hitGetSubmittedEstimateApi (Critical)',
      );

      // Load configured estimate for admin users
      if (userModel?.userRole != "coordinator") {
        await _executeApi(() async {
          await approvedEventController.hitGetSubmittedConfiguredEstimateApi(
              eventIdSafe, true);
          approvedEventController.initializeTabController();
          final poNumber =
              approvedEventController.currentConfig?.PONumber ?? "";
          approvedEventController.estimatepoNumberController.text = poNumber;
        }, 'hitGetSubmittedConfiguredEstimateApi (Critical)');
      }

      _isInitialLoadComplete = true;

      if (mounted) {
        setState(() {});
      }

      // Load remaining data in background
      _loadSessionDataInBackground(eventIdSafe);
      _loadSecondaryDataInBackground(eventIdSafe);
    } catch (error, stackTrace) {
      log("Error in _initializeCriticalData: $error\n$stackTrace");
      CustomWidgets.errorSnackBar(content: "Failed to load event data: $error");
    }
  }

  /// Load session data separately with loading state
  Future<void> _loadSessionDataInBackground(String eventIdSafe) async {
    try {
      // Only load basic session info, NOT positions
      // Positions will be loaded per tab when needed
      _isSessionDataLoaded = true;

      if (mounted) {
        setState(() {}); // Refresh UI to show session data
      }
    } catch (error, stackTrace) {
      log("Error in _loadSessionDataInBackground: $error\n$stackTrace");
      _isSessionDataLoaded =
          true; // Still mark as loaded to hide loading indicator
      if (mounted) {
        setState(() {});
      }
    }
  }

  Future<void> _loadSecondaryDataInBackground(String eventIdSafe) async {
    try {
      // Use Future.microtask to ensure this runs after current frame
      await Future.microtask(() async {
        // Load estimate data (needed for tab 1)
        await _executeApi(
          () => approvedEventAndPositionsController.hitGetSubmittedEstimateApi(
            eventId: eventIdSafe,
          ),
          'hitGetSubmittedEstimateApi (Background)',
        );

        // Load configured estimate for non-coordinators
        if (userModel?.userRole != "coordinator") {
          await _executeApi(() async {
            await approvedEventController.hitGetSubmittedConfiguredEstimateApi(
                eventIdSafe, true);
            approvedEventController.initializeTabController();
            final poNumber =
                approvedEventController.currentConfig?.PONumber ?? "";
            approvedEventController.estimatepoNumberController.text = poNumber;
          }, 'hitGetSubmittedConfiguredEstimateApi (Background)');
        }

        // Load unsubmitted positions
        await _executeApi(
          () => approvedEventAndPositionsController
              .hitGetUnsubmittedEditedPositionsApi(
            eventId: eventIdSafe,
          ),
          'hitGetUnsubmittedEditedPositionsApi (Background)',
        );

        // Initialize notes room connection
        if (mounted) {
          notesMessageController.joinNotesRoom([roomId], eventIdSafe);
          log('Background data loading completed');
        }
      });
    } catch (error, stackTrace) {
      log("Error in _loadSecondaryDataInBackground: $error\n$stackTrace");
      // Don't show error for background loading to avoid interrupting user
    }
  }

  /// Load non-critical data in background without blocking UI
  Future<void> _loadTabDataLazily(int tabIndex) async {
    // Skip if already loaded or currently loading
    if (_tabDataLoaded[tabIndex] == true || _tabDataLoading[tabIndex] == true) {
      log("Tab $tabIndex: Skipping load - already loaded: ${_tabDataLoaded[tabIndex]}, loading: ${_tabDataLoading[tabIndex]}");
      return;
    }

    // Mark as loading
    _tabDataLoading[tabIndex] = true;
    log("Tab $tabIndex: Starting to load data");

    try {
      final eventIdSafe = eventId ?? "";

      switch (tabIndex) {
        case 0: // Event Details tab - Load session positions for this tab only
          log("Loading data for Event Details tab");
          await _executeApi(
            () => approvedEventAndPositionsController.fetchSessionPositions(
              eventIds: eventIdSafe,
              hideLoader: true,
            ),
            'Load Session Positions for Event Details Tab',
          );
          break;

        case 1: // Estimate tab (admin only) or Assign Contractor (coordinator)
          if (userModel!.userRole != "coordinator") {
            // Admin: Estimate tab
            log("Loading data for Estimate tab (Admin)");
            await _executeApi(
              () => approvedEventAndPositionsController.fetchSessionPositions(
                eventIds: eventIdSafe,
                hideLoader: true,
              ),
              'Load Session Positions for Estimate Tab',
            );
            await _executeApi(
              () => submittedUserAdminController.hitGetActiveCoordinatorsApi(),
              'Load Coordinators for Assign Contractor Tab',
            );
          } else {
            // Coordinator: Assign Contractor tab
            log("Loading data for Assign Contractor tab (Coordinator)");
            await _executeApi(
              () => submittedUserAdminController.hitGetActiveCoordinatorsApi(),
              'Load Coordinators for Assign Contractor Tab',
            );
          }
          break;

        case 2: // Assign Contractor (admin) or Session Management (coordinator)
          if (userModel!.userRole != "coordinator") {
            // Admin: Assign Contractor tab
            log("Loading data for Assign Contractor tab (Admin)");
            await _executeApi(
              () => submittedUserAdminController.hitGetActiveCoordinatorsApi(),
              'Load Coordinators for Tab $tabIndex',
            );
            await _executeApi(
              () => approvedEventAndPositionsController.fetchSessionPositions(
                eventIds: eventIdSafe,
                hideLoader: true,
              ),
              'Load Session Positions for Assign Contractor Tab',
            );
          } else {
            // Coordinator: Session Management tab
            log("Loading data for Session Management tab (Coordinator)");
            await _executeApi(
              () => approvedEventAndPositionsController.fetchSessionPositions(
                eventIds: eventIdSafe,
                hideLoader: true,
              ),
              'Load Session Positions for Session Management Tab',
            );
          }
          break;

        case 3: // Session Management (admin) or Resources (coordinator)
          if (userModel!.userRole != "coordinator") {
            // Admin: Session Management tab
            log("Loading data for Session Management tab (Admin)");
            await _executeApi(
              () => approvedEventAndPositionsController.fetchSessionPositions(
                eventIds: eventIdSafe,
                hideLoader: true,
              ),
              'Load Session Positions for Session Management Tab',
            );
          } else {
            // Coordinator: Resources tab
            log("Loading data for Resources tab (Coordinator)");
            await _executeApi(
              () => approvedEventResourceController.hitGetScheduleApi(
                  eventId: eventIdSafe),
              'Load Schedule for Resources Tab',
            );
            await _executeApi(
              () => approvedEventResourceController.hitGetContentApi(
                  eventId: eventIdSafe),
              'Load Content for Resources Tab',
            );
          }
          break;

        case 4: // Resources (admin) or Event Log (coordinator)
          if (userModel!.userRole != "coordinator") {
            // Admin: Resources tab
            log("Loading data for Resources tab (Admin)");
            await _executeApi(
              () => approvedEventResourceController.hitGetScheduleApi(
                  eventId: eventIdSafe),
              'Load Schedule for Resources Tab',
            );
            await _executeApi(
              () => approvedEventResourceController.hitGetContentApi(
                  eventId: eventIdSafe),
              'Load Content for Resources Tab',
            );
          } else {
            // Coordinator: Event Log tab
            log("Loading data for Event Log tab (Coordinator)");
            await _executeApi(
              () => approvedEventLogsController
                  .hitGetActionRequiredEventLogsApi(eventId: eventIdSafe),
              'Load Event Logs for Tab $tabIndex',
            );
          }
          break;

        case 5: // Event Log (admin) or Reported Issues (coordinator)
          if (userModel!.userRole != "coordinator") {
            // Admin: Event Log tab
            log("Loading data for Event Log tab (Admin)");
            await _executeApi(
              () => approvedEventLogsController
                  .hitGetActionRequiredEventLogsApi(eventId: eventIdSafe),
              'Load Event Logs for Tab $tabIndex',
            );
          } else {
            // Coordinator: Reported Issues tab
            log("Loading data for Reported Issues tab (Coordinator)");
            await _executeApi(
              () => approvedEventAndPositionsController.fetchSessionPositions(
                eventIds: eventIdSafe,
                hideLoader: true,
              ),
              'Load Session Positions for Reported Issues Tab',
            );
          }
          break;

        case 6: // Reported Issues (admin) or Reimbursement (coordinator)
          if (userModel!.userRole != "coordinator") {
            // Admin: Reported Issues tab
            log("Loading data for Reported Issues tab (Admin)");
            await _executeApi(
              () => approvedEventAndPositionsController.fetchSessionPositions(
                eventIds: eventIdSafe,
                hideLoader: true,
              ),
              'Load Session Positions for Reported Issues Tab',
            );
          } else {
            // Coordinator: Reimbursement tab
            log("Loading data for Reimbursement tab (Coordinator)");
            await _executeApi(
              () => approvedEventAndPositionsController.fetchSessionPositions(
                eventIds: eventIdSafe,
                hideLoader: true,
              ),
              'Load Session Positions for Reimbursement Tab',
            );
          }
          break;

        case 7: // Reimbursement (admin) or Contractor List (coordinator)
          if (userModel!.userRole != "coordinator") {
            // Admin: Reimbursement tab
            log("Loading data for Reimbursement tab (Admin)");
            await _executeApi(
              () => approvedEventAndPositionsController.fetchSessionPositions(
                eventIds: eventIdSafe,
                hideLoader: true,
              ),
              'Load Session Positions for Reimbursement Tab',
            );
          } else {
            // Coordinator: Contractor List tab
            log("Loading data for Contractor List tab (Coordinator)");
            await _executeApi(
              () => approvedEventAndPositionsController
                  .hitGetAssignedContractorsForEventApi(eventIdSafe),
              'Load Contractors for Tab $tabIndex',
            );
          }
          break;

        case 8: // Contractor List (admin) or Media (coordinator)
          if (userModel!.userRole != "coordinator") {
            // Admin: Contractor List tab
            log("Loading data for Contractor List tab (Admin)");
            await _executeApi(
              () => approvedEventAndPositionsController
                  .hitGetAssignedContractorsForEventApi(eventIdSafe),
              'Load Contractors for Tab $tabIndex',
            );
          } else {
            await _executeApi(
              () => approvedEventResourceController.hitGetEventMediaApi(
                  eventId: eventIdSafe, loadMore: false, sortField: 'aToz'),
              'Load Contractors for Tab $tabIndex',
            );
            // Coordinator: Media tab
            // No API call here - AdminEventMediaScreen handles it
            log("Media tab selected for Coordinator - widget will load data");
          }
          break;

        case 9: // Media tab (admin only)
          // if (userModel!.userRole != "coordinator") {
          await _executeApi(
            () => approvedEventResourceController.hitGetEventMediaApi(
                eventId: eventIdSafe, loadMore: false, sortField: 'aToz'),
            'Load Contractors for Tab $tabIndex',
          );
          // No API call here - AdminEventMediaScreen handles it
          log("Media tab selected for Admin - widget will load data");
          // }
          break;
      }

      // Mark tab data as loaded
      _tabDataLoaded[tabIndex] = true;
      log("Tab $tabIndex: Data loading completed");

      if (mounted) {
        // notesMessageController.joinNotesRoom([roomId], eventIdSafe);
        setState(() {});
        log('All API calls completed, UI refreshed');
      }
    } catch (error, stackTrace) {
      log("Error in _initializeData: $error\n$stackTrace");
      CustomWidgets.errorSnackBar(content: "Initialization failed: $error");
    } finally {
      // Mark as no longer loading
      _tabDataLoading[tabIndex] = false;
    }
  }

  /// Optimized API execution helper with better error handling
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
      rethrow;
    }
  }

  /// Legacy method kept for compatibility - now calls optimized version
  Future<void> _initializeData() async {
    if (!_isInitialLoadComplete) {
      await _initializeCriticalData();
    }
  }

  void _initializeHalfDayCheck() {
    bool hasHalfDay = false;

    // Check all positions across sessions
    approvedEventAndPositionsController.newRequestDetailModel.value.sessionData
        ?.forEach((session) {
      final positions =
          approvedEventAndPositionsController.sessionPositions[session.sId] ??
              [];

      if (positions.any((pos) => pos.isHalfdayHours!.value ?? false)) {
        hasHalfDay = true;
      }
    });

    // Update checkbox state based on existing positions' status
    approvedEventController.isHalfDayPriceIncrement.value = hasHalfDay;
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
                SizedBox(
                  height: 2.h,
                ),
                Expanded(
                  child: Column(
                    children: [
                      Container(
                          height: 5.5.h,
                          decoration: BoxDecoration(
                              border: Border.all(color: pinkColor, width: 2),
                              borderRadius: BorderRadius.circular(5)),
                          child: TabBar(
                            tabAlignment: TabAlignment.start,
                            indicatorSize: TabBarIndicatorSize.tab,
                            labelStyle: TextStyle(
                              fontSize: isTab() ? 8.sp : 12.sp,
                              fontWeight: FontWeight.w500,
                              fontFamily: "Kanit",
                            ),
                            isScrollable: true,
                            indicator: const BoxDecoration(
                              color: pinkColor,
                            ),
                            labelColor: whiteColor,
                            unselectedLabelColor: whiteColor,
                            controller: tabController,
                            onTap: (index) {
                              // Lazy load data for specific tabs
                              log("Tab tapped: $index");
                              if (_tabDataLoaded[index] != true &&
                                  _tabDataLoading[index] != true) {
                                _loadTabDataLazily(index);
                              }
                            },
                            tabs: userModel!.userRole == "coordinator"
                                ? tabList1.map((tab) => Tab(text: tab)).toList()
                                : tabList.map((tab) => Tab(text: tab)).toList(),
                          )),
                      SizedBox(
                        height: .5.h,
                      ),
                      if (eventData.eventEditedByClient ?? false)
                        Text.rich(
                          TextSpan(
                            text:
                                "The client has updated information related to this event. Please review the changes at your earliest convenience. ",
                            style: TextStyle(
                              color: whiteColor,
                              fontSize: isTab() ? 8.sp : 11.sp,
                            ),
                            children: [
                              TextSpan(
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {
                                    CustomAlertDialog.showAlertDialog(
                                      onTap: () async {
                                        Get.back();
                                        CustomWidgets.showLoader();
                                        await DioClient().put(
                                          "${ApiUrls.updateEventEditedByClient}?eventId=${eventData.sId}",
                                          {},
                                        ).then((value) async {
                                          CustomWidgets.hideLoader();
                                          if (value != null &&
                                              value.statusCode == 200) {
                                            setState(() {
                                              eventData.eventEditedByClient =
                                                  false;
                                            });
                                            WidgetsBinding.instance
                                                .addPostFrameCallback((_) {
                                              // approvedEventAndPositionsController
                                              //     .hitGetActionRequiredApi();

                                              // Get.back();
                                            });
                                          } else {
                                            CustomWidgets.errorSnackBar(
                                              content: value?.data['message'] ??
                                                  "Failed to cancel event.",
                                            );
                                          }
                                        });
                                      },
                                      title: "Warning",
                                      subTitle:
                                          "This action will remove the alert, make sure you've reviewed all client's changes.",
                                      btnText: "Dismiss Alert",
                                    );
                                  },
                                text: "Dismiss Alert",
                                style: TextStyle(
                                    color: whiteColor,
                                    fontSize: isTab() ? 8.sp : 11.sp,
                                    decoration: TextDecoration.underline,
                                    decorationColor: whiteColor,
                                    fontWeight: FontWeight.w500),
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
                            pageEventDetail(Routes.adminApprovedPositionScreen),
                            if (userModel!.userRole != "coordinator")
                              pageEventDetail(
                                Routes.adminApprovedEstimatePositionScreen,
                              ),
                            // if (userModel!.userRole != "coordinator")
                            assignCoordinatorTab(),
                            sessionManagementTab(),
                            resourceTab(),
                            pageEventLogs(),
                            reportedIssueTab(),
                            // if (userModel!.userRole != "coordinator")
                            pageReimbursementTab(),
                            // if (userModel!.userRole != "coordinator")
                            // pageContractorListTab(),
                            contractorListTab(),

                            // if (userModel!.userRole != "coordinator")
                            mediaTab(),
                          ]))
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  pageEventDetail(String routes) {
    return Obx(() {
      event = approvedEventAndPositionsController.newRequestDetailModel.value;
      EventData eventData = event.eventData ?? EventData();
      ContactInformationData contactInformationData =
          event.contactInformationData ?? ContactInformationData();

      List<SessionData> sessionData = event.sessionData ?? [];

      String getStatusText() {
        if (approvedEventAndPositionsController
            .isSubmittedEstimateAvailable.value) {
          bool hasUnsubmittedChanges = (approvedEventAndPositionsController
                      .getUnSubmittedEditedPositions
                      .value
                      .newAddedPositions
                      ?.isNotEmpty ??
                  false) ||
              (approvedEventAndPositionsController.getUnSubmittedEditedPositions
                      .value.editedPositions?.isNotEmpty ??
                  false) ||
              (approvedEventAndPositionsController.getUnSubmittedEditedPositions
                      .value.deletedPositions?.isNotEmpty ??
                  false);

          if (hasUnsubmittedChanges) {
            return "Event updated after estimate submission";
          } else {
            return "";
          }
        }
        return "";
      }

      return RefreshIndicator(
        backgroundColor: pinkColor,
        color: whiteColor,
        onRefresh: () async {
          await approvedEventAndPositionsController
              .hitGetActionRequiredDetailApi(eventId ?? "", isEventsTab: false);
          await approvedEventAndPositionsController.fetchSessionPositions(
              eventIds: eventId ?? "");
          if (tabController.index == 1) {
            await approvedEventController
                .hitGetSubmittedConfiguredEstimateApi(eventId ?? "")
                .then((value) {
              _initializeHalfDayCheck();
            });
          }
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (tabController.index == 1)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: CustomText(
                        text: getStatusText(),
                        textColor: greenColor,
                        textSize: 12,
                      ),
                    ),
                  ],
                ),

              if (tabController.index == 1)
                if (userModel!.userRole != "coordinator")
                  if (tabController.index == 1)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        InkWell(
                          onTap: () async {
                            setState(() => _isLoading = true);
                            final eventId = approvedEventAndPositionsController
                                .eventId.value;
                            final configurationId =
                                approvedEventController.currentConfig?.id;
                            try {
                              await ApiService.downloadEstimatePDF(
                                configurationId: configurationId!,
                                eventId: eventId,
                                fileName:
                                    "Estimate_${event.eventData?.eventName ?? 'Event'}",
                              );
                              setState(() => _isLoading = false);
                            } catch (e) {
                              setState(() => _isLoading = false);
                            }
                          },
                          child: _isLoading
                              ? const CupertinoActivityIndicator(
                                  color: whiteColor, radius: 12)
                              : Icon(
                                  Icons.print,
                                  color: pinkColor,
                                  size: 3.5.h,
                                ),
                        ),
                        SizedBox(width: 2.w),
                        InkWell(
                          onTap: () async {
                            await approvedEventController
                                .hitGetAllSubmittedEstimateApi(
                                    eventData.sId, true, true)
                                .then((value) => {
                                      if (value == true)
                                        {
                                          if (mounted)
                                            EstimateBoxes.showHistoryDialog(
                                                context,
                                                approvedEventController
                                                    .getAllSubmittedEstimate,
                                                approvedEventAndPositionsController)
                                        }
                                    });
                          },
                          child: Icon(
                            Icons.history,
                            color: pinkColor,
                            size: 3.5.h,
                          ),
                        ),
                        SizedBox(width: 2.w),
                      ],
                    ),
              if (tabController.index == 1)
                if (userModel!.userRole != "coordinator")
                  CustomSearchDropdown(
                    heading: "Assign Coordinator",
                    items: submittedUserAdminController
                        .getAllActiveCoordinatorsList,
                    displayText: (e) => e.fullName ?? "",
                    badgeBuilder: (e) => e.userRole == "FreelanceEC"
                        ? FreelanceBadge().freelanceBadge(e)
                        : const SizedBox(),
                    selectedText: (e) => e.fullName ?? "",
                    selectedValue: "",
                    selectedItems: event.coordinatorData ?? [],
                    onDeleted: (value) {
                      setState(() {});
                      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
                        CustomWidgets.showLoader();
                      });
                      DioClient()
                          .patch("${ApiUrls.removeCoordinator}/$eventId", {
                        "coordinatorId": value.sId,
                      }).then((value) {
                        Get.back();
                        if (value != null) {
                          var response =
                              SingleResponse<NewRequestDetailModel>.fromJson(
                            value.data,
                            (json) => NewRequestDetailModel.fromJson(json),
                          );
                          if (response.success ?? false) {
                            approvedEventAndPositionsController
                                .hitGetActionRequiredDetailApi(
                                    eventData.sId ?? "",
                                    isEventsTab: true);
                          } else {
                            CustomWidgets.errorSnackBar(
                                content: response.message.toString());
                          }
                        }
                      });
                    },
                    onChanged: (value) {
                      try {
                        selectedCoordinator = submittedUserAdminController
                            .getAllActiveCoordinatorsList
                            .firstWhere(
                          (element) => element.sId == value,
                          orElse: () => UserData(), // Provide default value
                        );

                        // Check if a valid coordinator was found
                        if (selectedCoordinator.sId == null ||
                            selectedCoordinator.sId!.isEmpty) {
                          CustomWidgets.errorSnackBar(
                              content: "Coordinator not found");
                          return;
                        }

                        log("Selected Coordinator: ${selectedCoordinator.fullName}");
                        setState(() {});
                        WidgetsBinding.instance
                            .addPostFrameCallback((timeStamp) {
                          CustomWidgets.showLoader();
                        });
                        DioClient()
                            .patch("${ApiUrls.assignCoordinator}/$eventId", {
                          "assignCoordinatorId": selectedCoordinator.sId,
                        }).then((value) {
                          CustomWidgets.hideLoader();

                          if (value != null) {
                            var response =
                                SingleResponse<NewRequestDetailModel>.fromJson(
                              value.data,
                              (json) => NewRequestDetailModel.fromJson(json),
                            );
                            if (response.success ?? false) {
                              approvedEventAndPositionsController
                                  .hitGetActionRequiredDetailApi(
                                      eventData.sId ?? "",
                                      isEventsTab: true);
                            } else {
                              CustomWidgets.errorSnackBar(
                                  content: response.message.toString());
                            }
                          }
                        });
                      } catch (e) {
                        log("Error selecting coordinator: $e");
                        CustomWidgets.errorSnackBar(
                            content: "Failed to select coordinator");
                      }
                    },
                  ),

              SizedBox(
                height: 1.h,
              ),
              // if (tabController.index == 1)
              //   Container(
              //     alignment: Alignment.topRight,
              //     padding: EdgeInsets.only(right: 2.w),
              //     child: InkWell(
              //       onTap: () {
              //         String roomId = notesController.notesList
              //                 .where((note) => note.eventId == eventData?.sId)
              //                 .firstOrNull
              //                 ?.chatId ??
              //             "";
              //         Get.toNamed(Routes.notesOneToOneScreen, arguments: {
              //           "eventId": eventData?.sId,
              //           "roomId": roomId,
              //           "controller": notesController,
              //           "notesMessageController": notesMessageController,
              //           "timeZone": eventData.eventTimeZone,
              //         });
              //       },
              //       child: Stack(
              //         clipBehavior: Clip.none,
              //         children: [
              //           Image(
              //               image:
              //                   const AssetImage("assets/images/ic_notes.png"),
              //               height: isTab() ? 4.5.h : 3.5.h),
              //           // @ sign at top for assigned events
              //           Obx(
              //             () => (notesController
              //                             .getAssigneeNotesCountByEventId(
              //                                 eventData?.sId ?? "")
              //                             .value ??
              //                         0) >
              //                     0
              //                 ? const NotesMentionWidget()
              //                 : const SizedBox.shrink(),
              //           ),
              //           // Unread count at bottom
              //           Obx(
              //             () => (notesController
              //                             .getUnreadNotesCountByEventId(
              //                                 eventData?.sId ?? "")
              //                             .value ??
              //                         0) >
              //                     0
              //                 ? NotesUnreadCount(
              //                     unreadCount: (notesController
              //                         .getUnreadNotesCountByEventId(
              //                             eventData?.sId ?? "")
              //                         .value),
              //                   )
              //                 : const SizedBox.shrink(),
              //           ),
              //         ],
              //       ),
              //     ),
              //   ),
              if (tabController.index == 1)
                SizedBox(
                  height: 0.5.h,
                ),
              if (tabController.index == 1)
                EstimateEventInformationWidget(
                  eventData: eventData,
                  contactInfo: contactInformationData,
                  clients: [
                    ...event.secClientData ?? []
                      ..add(event.client ?? Client())
                  ],
                  clientDetails: event.client?.businessProfileId?.clientDetails,
                  extraContactEmails: event.eventData?.extraContactEmails ?? [],
                  onDeleteSuccess: (responseData) {
                    if (responseData != null &&
                        responseData['data'] != null &&
                        responseData['data']['extraContactEmails'] != null) {
                      var extraEmails =
                          responseData['data']['extraContactEmails'];
                      approvedEventAndPositionsController.newRequestDetailModel
                          .update((val) {
                        if (val?.eventData != null) {
                          val!.eventData!.extraContactEmails =
                              extraEmails.map<ExtraContactEmail>((email) {
                            return ExtraContactEmail(
                              name: email['name'],
                              email: email['email'],
                              id: email['_id'],
                            );
                          }).toList();
                        }
                      });
                    }
                  },
                  onSuccess: (responseData) {
                    if (responseData != null &&
                        responseData['data'] != null &&
                        responseData['data']['extraContactEmails'] != null) {
                      var extraEmails =
                          responseData['data']['extraContactEmails'];
                      approvedEventAndPositionsController.newRequestDetailModel
                          .update((val) {
                        if (val?.eventData != null) {
                          val!.eventData!.extraContactEmails =
                              extraEmails.map<ExtraContactEmail>((email) {
                            return ExtraContactEmail(
                              name: email['name'],
                              email: email['email'],
                              id: email['_id'],
                            );
                          }).toList();
                        }
                      });
                    }
                  },
                ),
              if (tabController.index == 0)
                EventInformationWidget(
                  eventData: eventData,
                  isClientDetails: true,
                ),
              if (tabController.index == 0)
                SizedBox(
                  height: 2.h,
                ),
              if (tabController.index == 0)
                ContactInformationWidget(
                  contactInformationData: contactInformationData,
                ),
              if (tabController.index == 1)
                SizedBox(
                  height: 2.h,
                ),
              if (tabController.index == 1)
                if (tabController.index == 1)
                  Row(
                    children: [
                      /*
                      Expanded(
                        child: CustomButton(
                          onTap: () async {
                            CustomWidgets.showLoader();
                            // setState(() => _isLoading = true);
                            final eventId = eventData?.sId ?? "";
                            final configurationId =
                                approvedEventController.currentConfig?.id ?? "";
                            try {
                              await ApiService.downloadPositionListPDF(
                                configurationId: configurationId,
                                eventId: eventId,
                                fileName:
                                    "Position List_${approvedEventController.currentConfig?.estimateNumber ?? "NA"}",
                              );
                            } finally {
                              CustomWidgets.hideLoader();
                              // setState(() => _isLoading = false);
                            }
                          },
                          color: pinkColor,
                          title: "Position List",
                        ),
                      ),
                      SizedBox(width: 1.w),
                      */
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            CustomWidgets.showLoader();
                            final eventId = eventData?.sId ?? "";
                            final configurationId =
                                approvedEventController.currentConfig?.id ?? "";
                            try {
                              await ApiService.downloadPositionListPDF(
                                configurationId: configurationId,
                                eventId: eventId,
                                fileName:
                                    "Position List_${approvedEventController.currentConfig?.estimateNumber ?? "NA"}",
                              );
                            } finally {
                              CustomWidgets.hideLoader();
                            }
                          },
                          child: Container(
                            height: 5.5.h,
                            decoration: BoxDecoration(
                              color: pinkColor,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.download,
                                    color: whiteColor, size: 18),
                                SizedBox(width: 2.w),
                                const CustomText(
                                  text: "Position List",
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.w500,
                                  textSize: 12,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 2.w),
                      Expanded(
                        child: CustomButton(
                            // width: 40.w,
                            // onTap: () => Get.toNamed(Routes.depositeScreen),
                            onTap: () => CustomAlertDialog.showAlertDialog(
                                onTap: () {
                                  Get.back();
                                },
                                title: "Alert",
                                subTitle:
                                    "This feature is currently available on the web app and will be coming to the mobile app soon.",
                                btnText: "Ok"),
                            color: pinkColor,
                            title: "Create Deposit Invoice"),
                      ),
                    ],
                  ),
              SizedBox(
                height: 2.h,
              ),
              SessionInformationWidget(
                sessionData: sessionData.reversed.toList(),
                eventData: eventData,
                eventId: eventId,
                contactInformationData: contactInformationData,
                tabIndex: tabController.index,
                client: event.client ?? Client(),
                routes: routes,
                terms: approvedEventAndPositionsController
                    .submittedEstimateTerms.value,
                isLoading: !(_tabDataLoaded[tabController.index] ??
                    false), // Tab-specific loading state
              )
            ],
          ),
        ),
      );
    });
  }

  // pageReimbursementTab() {
  //   return Obx(() {
  //     event = approvedEventAndPositionsController.newRequestDetailModel.value;
  //     EventData eventData = event.eventData ?? EventData();
  //     ContactInformationData contactInformationData =
  //         event.contactInformationData ?? ContactInformationData();

  //     List<SessionData> sessionData = event.sessionData ?? [];
  //     return RefreshIndicator(
  //       backgroundColor: pinkColor,
  //       color: whiteColor,
  //       onRefresh: () async {
  //         await approvedEventAndPositionsController
  //             .hitGetActionRequiredDetailApi(eventId ?? "", isEventsTab: true);
  //       },
  //       child: SingleChildScrollView(
  //         physics: const AlwaysScrollableScrollPhysics(),
  //         child: Column(
  //           crossAxisAlignment: CrossAxisAlignment.start,
  //           children: [
  //             SizedBox(
  //               height: 1.h,
  //             ),
  //             EventInformationWidget(
  //               eventData: eventData,
  //             ),
  //             SizedBox(
  //               height: 1.h,
  //             ),
  //             ContactInformationWidget(
  //               contactInformationData: contactInformationData,
  //             ),
  //             SizedBox(
  //               height: 1.h,
  //             ),
  //             SessionInformationWidget(
  //               sessionData: sessionData,
  //               eventData: eventData,
  //               eventId: eventId,
  //               approvedEventAndPositionsController:
  //                   approvedEventAndPositionsController,
  //               routes: Routes.adminreimbursementPositionsScreen,
  //               isLoading: !(_tabDataLoaded[tabController.index] ??
  //                   false), // Tab-specific loading state
  //               // routes: Routes.adminApprovedReportedIssueScreen,
  //             )
  //           ],
  //         ),
  //       ),
  //     );
  //   });
  // }
  pageReimbursementTab() {
    return Obx(() {
      event = approvedEventAndPositionsController.newRequestDetailModel.value;
      EventData eventData = event.eventData ?? EventData();

      return ReimbursementDeductionWidget(
        eventId: eventId ?? "",
        onRefresh: () async {
          await approvedEventAndPositionsController
              .hitGetActionRequiredDetailApi(eventId ?? "", isEventsTab: true);
        },
      );
    });
  }

  // Refactored to ContractorListTabWidget
  contractorListTab() {
    return ContractorListTabWidget(
      eventId: eventId,
      approvedEventAndPositionsController: approvedEventAndPositionsController,
    );
  }

  Widget mediaTab() {
    return AdminEventMediaScreen(eventId: eventId ?? "");
  }

  assignCoordinatorTab() {
    return Obx(() {
      List<UserData> getAllAdminCoordinatorsList =
          submittedUserAdminController.getAllAdminCoordinatorsList;
      event = approvedEventAndPositionsController.newRequestDetailModel.value;
      EventData eventData = event.eventData ?? EventData();
      ContactInformationData contactInformationData =
          event.contactInformationData ?? ContactInformationData();

      List<SessionData> sessionData = event.sessionData ?? [];
      return RefreshIndicator(
        backgroundColor: pinkColor,
        color: whiteColor,
        onRefresh: () async {
          await approvedEventAndPositionsController
              .hitGetActionRequiredDetailApi(eventId ?? "", isEventsTab: true);
          await submittedUserAdminController.hitGetActiveCoordinatorsApi();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (userModel!.userRole != "coordinator")
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CustomText(
                      text: "Contractor Privacy:",
                      textColor: pinkColor,
                      fontWeight: FontWeight.w400,
                      textSize: 14,
                    ),
                    Transform.scale(
                      scale: 0.70,
                      child: Obx(
                        () => Switch(
                          thumbIcon: WidgetStateProperty.all(const Icon(null)),
                          value: approvedEventAndPositionsController
                              .isContractorPrivacyEnabled.value,
                          onChanged: (value) async {
                            approvedEventAndPositionsController
                                .isContractorPrivacyEnabled.value = value;
                            await approvedEventController
                                .toggleContractoInitials(eventId,
                                    showContractorInitials: value);
                          },
                          activeColor: pinkColor,
                          activeTrackColor: whiteColor,
                          inactiveThumbColor: Colors.grey,
                          inactiveTrackColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              EventInformationWidget(
                eventData: eventData,
              ),
              SizedBox(
                height: 1.h,
              ),
              ContactInformationWidget(
                contactInformationData: contactInformationData,
                // isContractorPrivacyEnabled:
                //     approvedEventAndPositionsController.isContractorPrivacyEnabled.value,
              ),
              SizedBox(
                height: 1.h,
              ),
              if (userModel!.userRole == "coordinator")
                CoordinatorListDisplay(
                  selectedItems: event.coordinatorData ?? [],
                  heading: "Assign Coordinator",
                ),
              if (userModel!.userRole != "coordinator")
                CustomSearchDropdown(
                  heading: "Assign Coordinator",
                  items:
                      submittedUserAdminController.getAllActiveCoordinatorsList,
                  displayText: (e) => e.fullName ?? "",
                  badgeBuilder: (e) => e.userRole == "FreelanceEC"
                      ? FreelanceBadge().freelanceBadge(e)
                      : const SizedBox(),
                  selectedText: (e) => e.fullName ?? "",
                  selectedValue: "",
                  selectedItems: event.coordinatorData ?? [],
                  onDeleted: (value) {
                    setState(() {});
                    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
                      CustomWidgets.showLoader();
                    });
                    DioClient().patch("${ApiUrls.removeCoordinator}/$eventId", {
                      "coordinatorId": value.sId,
                    }).then((value) {
                      Get.back();
                      if (value != null) {
                        var response =
                            SingleResponse<NewRequestDetailModel>.fromJson(
                          value.data,
                          (json) => NewRequestDetailModel.fromJson(json),
                        );
                        if (response.success ?? false) {
                          approvedEventAndPositionsController
                              .hitGetActionRequiredDetailApi(
                                  eventData.sId ?? "",
                                  isEventsTab: true);
                        } else {
                          CustomWidgets.errorSnackBar(
                              content: response.message.toString());
                        }
                      }
                    });
                  },
                  onChanged: (value) {
                    try {
                      selectedCoordinator = submittedUserAdminController
                          .getAllActiveCoordinatorsList
                          .firstWhere(
                        (element) => element.sId == value,
                        orElse: () => UserData(), // Provide default value
                      );

                      // Check if a valid coordinator was found
                      if (selectedCoordinator.sId == null ||
                          selectedCoordinator.sId!.isEmpty) {
                        CustomWidgets.errorSnackBar(
                            content: "Coordinator not found");
                        return;
                      }

                      log("Selected Coordinator: ${selectedCoordinator.fullName}");
                      setState(() {});
                      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
                        CustomWidgets.showLoader();
                      });
                      DioClient()
                          .patch("${ApiUrls.assignCoordinator}/$eventId", {
                        "assignCoordinatorId": selectedCoordinator.sId,
                      }).then((value) {
                        CustomWidgets.hideLoader();

                        if (value != null) {
                          var response =
                              SingleResponse<NewRequestDetailModel>.fromJson(
                            value.data,
                            (json) => NewRequestDetailModel.fromJson(json),
                          );
                          if (response.success ?? false) {
                            approvedEventAndPositionsController
                                .hitGetActionRequiredDetailApi(
                                    eventData.sId ?? "",
                                    isEventsTab: true);
                          } else {
                            CustomWidgets.errorSnackBar(
                                content: response.message.toString());
                          }
                        }
                      });
                    } catch (e) {
                      log("Error selecting coordinator: $e");
                      CustomWidgets.errorSnackBar(
                          content: "Failed to select coordinator");
                    }
                  },
                ),
              SizedBox(
                height: 1.h,
              ),
              SessionInformationWidget(
                title: "Assign Contractor",

                eventId: eventId,
                sessionData: sessionData,
                eventData: eventData,
                client: event.client ?? Client(),
                routes: Routes.adminAssignCoordinatorScreen,
                isLoading: !(_tabDataLoaded[tabController.index] ??
                    false), // Tab-specific loading state

                // onTap: () {
                // Get.toNamed(Routes.adminAssignCoordinatorScreen,
                //   // );
                //
                // }
              ),
              CustomButton(
                  onTap: () {
                    CustomAlertDialog.showAlertDialog(
                        onTap: () {
                          Get.back();
                          adminSowAndPoController.hitsendGenerateSowForEventApi(
                              eventId: eventId,
                              sessionPositions:
                                  approvedEventAndPositionsController
                                      .sessionPositions,
                              sessionData: sessionData,
                              eventDetails: eventData);
                        },
                        title: "Alert!",
                        subTitle:
                            "Are you sure you want to generate SOW for the event?",
                        btnText: "Ok");
                  },
                  color: pinkColor,
                  title: "Generate SOW for event"),
              SizedBox(
                height: 2.h,
              )
            ],
          ),
        ),
      );
    });
  }

  sessionManagementTab() {
    return Obx(() {
      event = approvedEventAndPositionsController.newRequestDetailModel.value;
      EventData eventData = event.eventData ?? EventData();
      ContactInformationData contactInformationData =
          event.contactInformationData ?? ContactInformationData();
      // log("markEventComplete ${eventData.markEventComplete}");
      approvedEventAndPositionsController.isChecked.value =
          eventData.markEventComplete ?? false;
      List<SessionData> sessionData = event.sessionData ?? [];

      bool showNotice = false;
      for (var session in sessionData) {
        var positions =
            approvedEventAndPositionsController.sessionPositions[session.sId] ??
                [];
        for (var pos in positions) {
          if ((pos.isContractorChanged ?? false) ||
              (pos.isShiftEditedAfterPOSent ?? false)) {
            showNotice = true;
            break;
          }
        }
        if (showNotice) break;
      }

      if (showNotice && !_hasShownSessionManagementAlert) {
        _hasShownSessionManagementAlert = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          CustomAlertDialog.showAlertDialog(
            onTap: () {
              Get.back();
            },
            title: "Notice",
            subTitle:
                "Working hours for some shifts have been revised; please issue and share an updated PO with the contractors accordingly.",
            btnText: "Close",
            showCancelButton: false,
          );
        });
      }

      return RefreshIndicator(
        backgroundColor: pinkColor,
        color: whiteColor,
        onRefresh: () async {
          await approvedEventAndPositionsController
              .hitGetActionRequiredDetailApi(eventData.sId ?? "",
                  isEventsTab: true);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showNotice)
                Container(
                  decoration: BoxDecoration(
                    color: pinkColor,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: CustomText(
                    text:
                        "Working hours for some shifts have been revised; please issue and share an updated PO with the contractors accordingly.",
                    textColor: whiteColor,
                    textSize: 10,
                    textAlign: TextAlign.center,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              if (showNotice)
                SizedBox(
                  height: 1.h,
                ),
              EventInformationWidget(
                eventData: eventData,
              ),
              SizedBox(
                height: 1.h,
              ),
              ContactInformationWidget(
                contactInformationData: contactInformationData,
              ),
              SizedBox(
                height: 1.h,
              ),
              SessionInformationWidget(
                eventId: eventId,

                sessionData: sessionData,
                eventData: eventData,
                tabIndex: 3,
                client: event.client ?? Client(),
                routes: Routes.adminSessionManagementScreen,
                isLoading: !(_tabDataLoaded[tabController.index] ??
                    false), // Tab-specific loading state
                //   onTap: () {
                //   Get.toNamed(Routes.adminSessionManagementScreen);
                // },
              ),
              SizedBox(height: 2.h),
              AdminFreelanceEcWidget(eventId: eventId ?? ""),
              SizedBox(height: 2.h),
              Center(
                child: CustomButton(
                    width: 40.w,
                    onTap: () {
                      approvedEventAndPositionsController
                          .hitExportExcelSheetSessionApi(
                              eventId: eventId ?? "");
                    },
                    color: pinkColor,
                    title: "Export data "),
              ),
              SizedBox(
                height: 2.h,
              ),
              if (eventData.eventEnd != null &&
                  DateTime.parse(eventData.eventEnd!).isBefore(DateTime.now()))
                if (userModel!.userRole != "coordinator")
                  Obx(() {
                    return Column(
                      children: [
                        InkWell(
                          onTap: () {
                            CustomAlertDialog.showAlertDialog(
                                onTap: () {
                                  Get.back();
                                },
                                title: "Alert",
                                subTitle:
                                    "This feature is currently available on the web app and will be coming to the mobile app soon.",
                                btnText: "Ok");
                            // Prevent navigation to the Estimate tab
                            return;
                            if (eventData.markEventComplete == false) {
                              CustomAlertDialog.showAlertDialog(
                                  onTap: () {
                                    Get.back();
                                    adminCreateInvoiceDialog(
                                        eventData,
                                        sessionData,
                                        contactInformationData,
                                        event.client ?? Client());
                                  },
                                  title: "Alert",
                                  subTitle:
                                      "Are you sure you want to generate an invoice?",
                                  btnText: "Create invoice");
                            }
                            approvedEventAndPositionsController
                                    .isChecked.value =
                                !approvedEventAndPositionsController
                                    .isChecked.value;
                          },
                          child: Center(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                approvedEventAndPositionsController
                                        .isChecked.value
                                    ? Image(
                                        image: const AssetImage(
                                            "assets/images/ic_pink_check_box.png"),
                                        height: 2.5.h,
                                      )
                                    : Container(
                                        height: 2.5.h,
                                        width: 2.5.h,
                                        decoration: BoxDecoration(
                                            border:
                                                Border.all(color: pinkColor),
                                            borderRadius:
                                                BorderRadius.circular(4)),
                                      ),
                                SizedBox(
                                  width: 2.w,
                                ),
                                const Expanded(
                                  child: CustomText(
                                    text:
                                        "By clicking on the check box you are sending the invoice to the client and mark the event as complete.",
                                    textColor: whiteColor,
                                    textSize: 10,
                                    fontWeight: FontWeight.w300,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 2.h,
                        ),
                        CustomButton(
                            isEnabled: approvedEventAndPositionsController
                                .isChecked.value,
                            onTap: () {
                              CustomAlertDialog.showAlertDialog(
                                  onTap: () {
                                    Get.back();
                                  },
                                  title: "Alert",
                                  subTitle:
                                      "This feature is currently available on the web app and will be coming to the mobile app soon.",
                                  btnText: "Ok");
                              // Prevent navigation to the Estimate tab
                              return;
                              approvedEventAndPositionsController.sessionsList
                                  .toList();
                              adminCreateInvoiceDialog(
                                eventData,
                                sessionData,
                                contactInformationData,
                                event.client ?? Client(),
                              );
                            },
                            color: pinkColor,
                            title: eventData.markEventComplete == true
                                ? "Show Invoice"
                                : "Create Invoice"),
                      ],
                    );
                  }),
              SizedBox(
                height: 2.h,
              ),
            ],
          ),
        ),
      );
    });
  }

  pageEventLogs() {
    return Obx(() {
      return (approvedEventLogsController.actionRequiredEventLogsList.isEmpty)
          ? const Center(
              child: CustomText(
                text: "No Logs Found",
                textColor: whiteColor,
              ),
            )
          : ListView.builder(
              shrinkWrap: true,
              itemCount: approvedEventLogsController
                  .actionRequiredEventLogsList.length,
              itemBuilder: (context, index) {
                EventLogsModel model = approvedEventLogsController
                    .actionRequiredEventLogsList[index];
                return Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                        color: index.isEven
                            ? whiteColor.withAlpha(30)
                            : Colors.transparent,
                        border: Border.all(
                            color: whiteColor.withAlpha(30), width: 1.5),
                        borderRadius: BorderRadius.circular(5)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          text: model.eventName ?? "",
                          textColor: whiteColor,
                          fontWeight: FontWeight.w300,
                          textSize: 12,
                        ),
                        CustomText(
                          text: model.description ?? "",
                          textColor: whiteColor,
                          fontWeight: FontWeight.w300,
                          textSize: 10,
                        ),
                        if (model.previousValues != null &&
                            model.updatedValues != null)
                          TextButton(
                            onPressed: () {
                              final prev = model.previousValues!;
                              final updated = model.updatedValues!;
                              final tz =
                                  event.eventData?.eventTimeZone?.toString() ??
                                      'UTC';

                              // DateTime fields (formatted with timezone)
                              final dateTimeFields = <String, List<String?>>{
                                'Time In': [prev.timeIn, updated.timeIn],
                                'Time Out': [prev.timeOut, updated.timeOut],
                                'Actual Start': [
                                  prev.actualStart,
                                  updated.actualStart
                                ],
                                'Actual End': [
                                  prev.actualEnd,
                                  updated.actualEnd
                                ],
                                'Contractor Actual Start': [
                                  prev.contractorActualStart,
                                  updated.contractorActualStart
                                ],
                                'Contractor Actual End': [
                                  prev.contractorActualEnd,
                                  updated.contractorActualEnd
                                ],
                              };

                              // Plain text fields
                              final plainFields = <String, List<String?>>{
                                'OT': [prev.oT, updated.oT],
                                'DT': [prev.dT, updated.dT],
                                'Contractor OT': [
                                  prev.contractorOT,
                                  updated.contractorOT
                                ],
                                'Contractor DT': [
                                  prev.contractorDT,
                                  updated.contractorDT
                                ],
                                'Actual Midnight OT': [
                                  prev.actualMidnightOT,
                                  updated.actualMidnightOT
                                ],
                                'Contractor Actual Midnight OT': [
                                  prev.contractorActualMidnightOT,
                                  updated.contractorActualMidnightOT
                                ],
                                'Meal Penalty': [
                                  prev.mealPenalty,
                                  updated.mealPenalty
                                ],
                                'Meal Penalty Hours': [
                                  prev.mealPenaltyHours,
                                  updated.mealPenaltyHours
                                ],
                                'Contractor Meal Penalty': [
                                  prev.contractorMealPenalty,
                                  updated.contractorMealPenalty
                                ],
                                'Contractor Meal Penalty Hours': [
                                  prev.contractorMealPenaltyHours,
                                  updated.contractorMealPenaltyHours
                                ],
                                'Comments': [prev.comments, updated.comments],
                                'Profit': [
                                  prev.profit?.toString(),
                                  updated.profit?.toString()
                                ],
                                'Grand Total Estimate': [
                                  prev.grandTotalEstimate?.toString(),
                                  updated.grandTotalEstimate?.toString()
                                ],
                              };

                              List<Widget> changeWidgets = [];

                              // Build datetime change rows
                              dateTimeFields.forEach((label, values) {
                                final prevVal = values[0];
                                final updatedVal = values[1];
                                if (prevVal != null || updatedVal != null) {
                                  changeWidgets.add(
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 6),
                                      child: Text.rich(
                                        TextSpan(
                                          children: [
                                            _buildTextSpans('*$label*'),
                                            const TextSpan(
                                                text: ' changed from '),
                                            _buildTextSpans(
                                                '*${prevVal != null ? CustomWidgets.utcDateAndTimeToTimezone(prevVal, tz) : 'N/A'}*'),
                                            const TextSpan(text: ' to '),
                                            _buildTextSpans(
                                                '*${updatedVal != null ? CustomWidgets.utcDateAndTimeToTimezone(updatedVal, tz) : 'N/A'}*'),
                                          ],
                                          style: const TextStyle(
                                              color: Colors.white),
                                        ),
                                      ),
                                    ),
                                  );
                                }
                              });

                              // Build plain text change rows
                              plainFields.forEach((label, values) {
                                final prevVal = values[0];
                                final updatedVal = values[1];
                                if (prevVal != null || updatedVal != null) {
                                  changeWidgets.add(
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 6),
                                      child: Text.rich(
                                        TextSpan(
                                          children: [
                                            _buildTextSpans('*$label*'),
                                            const TextSpan(
                                                text: ' changed from '),
                                            _buildTextSpans(
                                                '*${prevVal ?? 'N/A'}*'),
                                            const TextSpan(text: ' to '),
                                            _buildTextSpans(
                                                '*${updatedVal ?? 'N/A'}*'),
                                          ],
                                          style: const TextStyle(
                                              color: Colors.white),
                                        ),
                                      ),
                                    ),
                                  );
                                }
                              });

                              CustomAlertDialog.showAlertDialog(
                                onTap: () => Get.back(),
                                title: "Changes",
                                subTitle: "Description: ${model.description}",
                                btnText: "Close",
                                cancelBtnText: "Cancel",
                                additionalWidgets: [
                                  const SizedBox(height: 8),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: changeWidgets,
                                    ),
                                  ),
                                ],
                              );
                            },
                            style: TextButton.styleFrom(
                              backgroundColor: Colors.black,
                            ),
                            child: const Text(
                              "Show Changes",
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        SizedBox(
                          height: 1.h,
                        ),
                        Row(
                          children: [
                            CustomText(
                              text: model.actionByUserName ?? '',
                              textColor: greenColor,
                              fontWeight: FontWeight.w300,
                              textSize: isTab() ? 9 : 8,
                            ),
                            Expanded(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  CustomText(
                                    text: 'Activity Time:  ',
                                    textColor: whiteColor.withAlpha(90),
                                    fontWeight: FontWeight.w300,
                                    textSize: 9,
                                  ),
                                  CustomText(
                                    text: model.activityTime != null
                                        ? CustomWidgets.utcToTimezoneWithDate(
                                            model.activityTime ?? "",
                                            event.eventData!.eventTimeZone ??
                                                "UTC")
                                        : '10:12 am jan 20, 2024',
                                    textAlign: TextAlign.end,
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w300,
                                    textSize: 9,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      ],
                    ));
              });
    });
  }

  Widget resourceTab() {
    return Obx(() {
      event = approvedEventAndPositionsController.newRequestDetailModel.value;
      EventData eventData = event.eventData ?? EventData();
      // ContactInformationData contactInformationData =
      //     event.contactInformationData ?? ContactInformationData();

      // List<SessionData> sessionData = event.sessionData ?? [];

      return NewRequestResourceTab(
          tabController1: tabController1,
          approvedEventResourceController: approvedEventResourceController,
          eventData: eventData);
    });
  }

  Widget reportedIssueTab() {
    return Obx(() {
      event = approvedEventAndPositionsController.newRequestDetailModel.value;
      EventData eventData = event.eventData ?? EventData();
      ContactInformationData contactInformationData =
          event.contactInformationData ?? ContactInformationData();

      List<SessionData> sessionData = event.sessionData ?? [];
      return RefreshIndicator(
        backgroundColor: pinkColor,
        color: whiteColor,
        onRefresh: () async {
          await approvedEventAndPositionsController
              .hitGetActionRequiredDetailApi(eventId ?? "", isEventsTab: true);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 1.h,
              ),
              EventInformationWidget(
                eventData: eventData,
              ),
              SizedBox(
                height: 1.h,
              ),
              ContactInformationWidget(
                contactInformationData: contactInformationData,
              ),
              SizedBox(
                height: 1.h,
              ),
              SessionInformationWidget(
                sessionData: sessionData,
                eventData: eventData,
                eventId: eventId,
                routes: Routes.adminReportedPositionsScreen,
                client: event.client ?? Client(),
                isLoading: !(_tabDataLoaded[tabController.index] ??
                    false), // Tab-specific loading state
                // routes: Routes.adminApprovedReportedIssueScreen,
              )
            ],
          ),
        ),
      );
    });
  }

  TextSpan _buildTextSpans(String text) {
    List<TextSpan> spans = [];
    RegExp regExp =
        RegExp(r'\*([^*]+)\*|([^*]+)'); // Regex to find *text* and other text
    Iterable<RegExpMatch> matches = regExp.allMatches(text);

    for (var match in matches) {
      if (match.group(1) != null) {
        // This is the part wrapped in * (bold)
        spans.add(TextSpan(
          text: match.group(1),
          style:
              const TextStyle(fontWeight: FontWeight.bold, color: whiteColor),
        ));
      } else if (match.group(2) != null) {
        // This is the regular text
        spans.add(TextSpan(text: match.group(2)));
      }
    }
    return TextSpan(children: spans);
  }

  hitsendGenerateSowForEventApi({eventId}) async {
    // CustomWidgets.showLoader();
    await DioClient().put(
      "${ApiUrls.sendGenerateSowForEvent}?eventId=$eventId",
      {},
    ).then((value) {
      // Get.back();
      if (value != null) {
        if (value.data['success'] == true) {
          approvedEventAndPositionsController
              .hitGetActionRequiredDetailApi(eventId, isEventsTab: true);
          setState(() {});
        }
      }
    });
  }
}
