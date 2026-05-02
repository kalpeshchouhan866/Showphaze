import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/services/deep_link_service.dart';
import 'package:showphaze/ui/home/messages/contractor_message_screen.dart';
import 'package:showphaze/ui/home/notesOneToOne/controller/notes_controller.dart';
import 'package:showphaze/ui/home/notesOneToOne/controller/notes_message_controller.dart';
import 'package:showphaze/ui/home/notification/controller/notification_controller.dart';
import 'package:showphaze/ui/home/oppertunities/new_opportunities_screen.dart';
import 'package:showphaze/ui/home/resources/resources_screen.dart';
import 'package:showphaze/ui/home/schedule/schedule_screen.dart';
import 'package:showphaze/widgets/common_heading.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:sizer/sizer.dart';
import 'package:showphaze/widgets/custom_background_container.dart';

import '../../routes/constants_keys.dart';
import '../../widgets/colors.dart';
import '../../routes/Routes.dart';
import '../../storage/get_storage.dart';
import '../../widgets/custom_widgets.dart';
import '../onboarding_contractor/controller/onboarding_controller.dart';
import 'controller/home_controller.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  PageController pageController = PageController();
  final notificationController = Get.put(NotificationController());
  final notesController = Get.find<NotesController>();
  final notesMessageController = Get.put(NotesMessageController());
  final homeController = Get.put(HomeController());
  OnboardingController onboardingController = Get.put(OnboardingController());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      homeController.pageIndex.value = 0;
      notificationController.hitGetNotificationCountApi();
      notesController.hitGetAllNotesCountApi();

      await onboardingController.updateUserProfile(showLoader: true);

      // Check for pending contractor signup dialog
      DeepLinkService().showPendingContractorDialog();

      // Detect contractorType change — if changed, redirect to agreement screen
      await _checkAndHandleContractorTypeChange();
    });

    // Remove deep link processing - no longer needed here
    // QR data is now handled directly in RouteGenerator and after login
  }

  Future<void> _checkAndHandleContractorTypeChange() async {
    // Fetch fresh profile from server - but maybe skip if we just logged in?

    // If the server says agreements are not yet accepted, show the agreement screen
    final userData = Get.find<Storage>().restoreUserData();
    final bool? isAgreementAccepted = userData.isAgreementAccepted;
    final String? contractorType = userData.contractorType;
    final bool? isApproved = userData.isApproved;

    if (contractorType != null &&
        contractorType.isNotEmpty &&
        contractorType != "NA" &&
        contractorType != "TBD") {
      if (isAgreementAccepted == false && isApproved == true) {
        Get.toNamed(Routes.documentAndContractsScreen);
      }
    }
  }

  @override
  void dispose() {
    homeController.pageIndex.value = 0;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: CustomWidgets.noAppBar(),
      backgroundColor: blackColor,
      bottomNavigationBar: Obx(() {
        return Container(
          padding: const EdgeInsets.all(15),
          height: isTab() ? 10.h : 12.h,
          color: pinkColor,
          child: Center(
            child: Row(
              children: [
                commonBottomBarItem(
                    'Opportunities',
                    "assets/images/ic_opportunties.png",
                    homeController.pageIndex.value == 0,
                    0),
                commonBottomBarItem('Schedule', "assets/images/ic_schedule.png",
                    homeController.pageIndex.value == 1, 1),
                // commonBottomBarItem(
                //     'Notifications',
                //     "assets/images/ic_notification.png",
                //     homeController.pageIndex.value == 2,
                //     2),
                commonBottomBarItem(
                    'Training',
                    "assets/images/ic_resources.png",
                    homeController.pageIndex.value == 2,
                    2),
                commonBottomBarItem('Message', "assets/images/ic_mail.png",
                    homeController.pageIndex.value == 3, 3),
              ],
            ),
          ),
        );
      }),
      body: Obx(() {
        return Stack(
          children: [
            CustomBackgroundContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.max,
                children: [
                  Obx(() {
                    // Conditionally display CommonHeading
                    return homeController.pageIndex.value != 3
                        ? SizedBox(
                            height: 4.h,
                          )
                        : const SizedBox.shrink();
                  }),
                  Obx(() {
                    // Conditionally display CommonHeading
                    return homeController.pageIndex.value != 3
                        ? CommonHeading()
                        : const SizedBox.shrink();
                  }),
                  Expanded(
                      child: PageView(
                          controller: pageController,
                          physics: const NeverScrollableScrollPhysics(),
                          onPageChanged: (index) {
                            homeController.pageIndex.value = index;
                          },
                          children: const [
                        NewOpportunitiesScreen(),
                        ScheduleScreen(),
                        // NotificationScreen(),
                        ResourceScreen(),
                        ContractorMessageScreen()
                      ])),
                ],
              ),
            ),
            if (onboardingController.isScreenLoading.value)
              Positioned.fill(
                child: Container(
                  color: Colors.transparent,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: CustomWidgets.cupertino(),
                    ),
                  ),
                ),
              ),
          ],
        );
      }),
    );
  }

  commonBottomBarItem(String title, String image, bool isSelected, int index) {
    return Expanded(
      child: InkWell(
        onTap: () {
          pageController.jumpToPage(index);
        },
        child: Container(
          decoration: BoxDecoration(
              color: isSelected ? whiteColor.withAlpha(30) : Colors.transparent,
              borderRadius: BorderRadius.circular(5)),
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image(
                image: AssetImage(image),
                height: 2.8.h,
                color: isSelected ? whiteColor : whiteColor.withAlpha(120),
              ),
              SizedBox(
                height: 0.5.h,
              ),
              Expanded(
                child: CustomText(
                  text: title,
                  textColor:
                      isSelected ? whiteColor : whiteColor.withAlpha(120),
                  textSize: 9,
                  fontWeight: FontWeight.w300,
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
