import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/app_flavor.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/services/deep_link_service.dart';
import 'package:showphaze/services/version_controller.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/home/super_admin_home_screen.dart';
import 'package:showphaze/ui/admin/message/admin_message_screen.dart';
import 'package:showphaze/ui/admin/profile/admin_profile_screen.dart';
import 'package:showphaze/ui/admin/users/user_screen.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/client_side/message/message_screen.dart';
import 'package:showphaze/ui/home/notification/controller/notification_controller.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_drawer_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:sizer/sizer.dart';

import '../../widgets/common_bottom_bar.dart';

class AdminMainScreen extends StatefulWidget {
  const AdminMainScreen({super.key});

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  final onboardingController = Get.put(OnboardingController());
  final notificationController = Get.put(NotificationController());

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final VersionController versionController = Get.find<VersionController>();

  int _selectedIndex = 0; // bottom-nav index
  int _drawerSelected = -1; // drawer highlight
  late final UserModel? userModel;
  // Add local state for new messages
  bool _hasNewMessages = true;

  @override
  void initState() {
    super.initState();
    userModel = Get.find<Storage>().restoreUserData();

    notificationController.hitGetNotificationCountApi();
    Future.delayed(Duration.zero, () {
      versionController.loadAppVersion();

      // Check for pending contractor signup dialog
      DeepLinkService().showPendingContractorDialog();
    });
    // For testing purposes, set _hasNewMessages to true
    // In the future, this would be set based on your API response
    _hasNewMessages = true;
  }

  // -------- Drawer item data  -------------------------------------------
  final List<Map<String, dynamic>> _drawerItems = [
    {
      "title": "Positions",
      "icon": 'assets/images/positions_icon.png',
      "route": Routes.adminPositions
    },
    {
      "title": "Contractors",
      "icon": 'assets/images/contractors_icon.png',
      "route": Routes.adminContractor
    },
    {
      "title": "Logistics Quotes",
      "icon": 'assets/images/inventory-management.png',
      "route": Routes.logisticsQuotesScreen,
      "hideForCoordinator": true
    },
    {
      "title": "SOW/(PO/TimeSheet)",
      "icon": 'assets/images/ic_request_logs.png',
      "route": Routes.adminSearchSowAndPo
    },
    {
      "title": "Media Gallery",
      "icon": 'assets/images/media-svgrepo-com.png',
      "route": Routes.adminMediaGallaryScreen,
      // "hideForCoordinator": true
    },
    {
      "title": "Reports",
      "icon": 'assets/images/report.png',
      "route": Routes.adminReportScreen,
      "hideForCoordinator": true,
      "isExpanded": true
    },
    {
      "title": "Users",
      "icon": 'assets/images/users_icon.png',
      "route": Routes.adminUsersScreen
    },
    {
      "title": "Text Templates",
      "icon": 'assets/images/form.png',
      "route": Routes.adminTextTemplatesScreen
    },
    {
      "title": "Safety and non-harassment videos",
      "icon": 'assets/images/cam-recorder.png',
      "route": Routes.adminHarassmentVideoScreen,
      "hideForCoordinator": true
    },
    {
      "title": "Manage Airports",
      "icon": 'assets/images/airport_icon.png',
      "route": Routes.manageAiports,
      "hideForCoordinator": true
    },
    {
      "title": "Generate QR Code",
      "icon": 'assets/images/qr_code.png',
      "route": Routes.qrGenerationScreen
    },
    {
      "title": "Tutorial Video",
      "icon": 'assets/images/cam-recorder.png',
      "route": Routes.tutorialVideoScreen,
      // "hideForCoordinator": true
    },
    {
      "title": "Event Rate List",
      "icon": 'assets/images/price-list.png',
      "route": Routes.eventRateListScreen,
      // "hideForCoordinator": true
    },
    {
      "title": "Onboarding Links",
      "icon": 'assets/images/form.png',
      "route": Routes.adminOnboardingLinksScreen,
      "hideForCoordinator": true
    },
  ];

  // --------  Bottom-nav widgets ------------------------------------------
  List<Widget> get _screens => [
        const SuperAdminHomeScreen(),
        userModel?.userRole == "coordinator"
            ? const MessageScreen()
            : const AdminMessageScreen(),
        const AdminProfileScreen(),
        const UsersScreen(), // drawer opener
      ];

  // -------- Helpers ----------------------------------------------------------
  void _onBottomNavTap(int index) {
    if (index == 3) {
      _scaffoldKey.currentState?.openEndDrawer();
    } else {
      setState(() => _selectedIndex = index);
    }
  }

  List<Map<String, dynamic>> get _visibleDrawerItems =>
      _drawerItems.where((item) {
        final hideForCoord = item['hideForCoordinator'] == true;

        // Check for specific hiding logic
        if (item['title'] == "Onboarding Links") {
          // Hide if addAdpLink is false/null, ONLY for "admin" role
          if (userModel?.userRole == "admin" && userModel?.addAdpLink != true) {
            return false;
          }
        }

        return !(hideForCoord && userModel?.userRole == "coordinator");
      }).toList();

  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        key: _scaffoldKey,
        endDrawer: Drawer(
          width: isTab() ? MediaQuery.of(context).size.width / 2 : null,
          child: CustomBackgroundContainer(
            child: Column(
              children: [
                SizedBox(height: 2.h),
                // --- logo ----------------------------------------------------
                SizedBox(
                  height: isTab() ? 2.5.h : 5.h,
                  child: Align(
                    alignment: Alignment.center,
                    child: Transform.scale(
                      scale: 0.8.sp,
                      child: Image.asset("assets/images/ic_splash_logo.png"),
                    ),
                  ),
                ),
                SizedBox(height: 3.h),

                // --- drawer list --------------------------------------------
                Expanded(
                  child: ListView.builder(
                    itemCount: _visibleDrawerItems.length,
                    itemBuilder: (context, index) {
                      final item = _visibleDrawerItems[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 8, horizontal: 16),
                        child: CustomDrawerBtn(
                          title: item['title'],
                          icon: item['icon'],
                          isExpanded: item['isExpanded'],
                          children: [
                            ExpandableDrawerItemModel(
                              title: "Contractor Work Report",
                              route: Routes.adminReportScreen,
                              isSelected: _drawerSelected == index,
                            ),
                            ExpandableDrawerItemModel(
                              title: "Assigned By Users Report",
                              route: Routes.assignedByUsersReportScreen,
                              isSelected: _drawerSelected == index,
                            ),
                            ExpandableDrawerItemModel(
                              title: "Payroll Report",
                              route: Routes.payrollReportScreen,
                              isSelected: _drawerSelected == index,
                            ),
                          ],
                          isSelected: _drawerSelected == index,
                          onTap: () async {
                            setState(() => _drawerSelected = index);
                            Get.back(); // close drawer
                            if (item['route'] == Routes.eventRateListScreen) {
                              CustomAlertDialog.showAlertDialog(
                                onTap: () {
                                  Get.back();
                                  String baseUrl =
                                      AppFlavor.appFlavor == Flavor.prod
                                          ? "https://app.showphaze.com"
                                          : "https://dev-app.showphaze.com";
                                  final url =
                                      "$baseUrl/?email=true&redirect=/configuration/rate-list";

                                  Get.toNamed(
                                    Routes.inAppBrowserScreen,
                                    arguments: {
                                      'url': url,
                                      'title': 'Event Rate List',
                                    },
                                  );
                                },
                                title: "Alert",
                                subTitle:
                                    "To view this event rate list, you will be redirected to the web view. Are you sure you want to proceed?",
                                btnText: "Proceed",
                              );
                            } else {
                              Get.toNamed(item['route']);
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Obx(
                    () => CustomText(
                      text: "Version ${versionController.appVersion.value}",
                      textColor: whiteColor,
                      textSize: 10,
                    ),
                  ),
                ),

                // --- logout button ------------------------------------------
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: CustomStrokeBtn(
                    title: "LOGOUT",
                    onTap: () async {
                      await onboardingController.logOutApi(showConfirm: true);
                      // Get.find<Storage>().clearData();
                    },
                  ),
                ),
              ],
            ),
          ),
        ),

        // ------------------- MAIN CONTENT -----------------------------------
        body: CustomBackgroundContainer(
          child: _screens[_selectedIndex],
        ),

        // ------------------- BOTTOM NAV -------------------------------------
        bottomNavigationBar: CustomBottomNavigationBar(
          currentIndex: _selectedIndex,
          onItemTapped: _onBottomNavTap,
          hasNewMessages:
              _hasNewMessages, // Pass the state to show notification dot
        ),
      ),
    );
  }
}
