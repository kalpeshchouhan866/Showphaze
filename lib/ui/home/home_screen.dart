import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:showphaze/ui/home/notification/notification_screen.dart';
import 'package:showphaze/ui/home/oppertunities/opportunities_screen.dart';
import 'package:showphaze/ui/home/resources/resources_screen.dart';
import 'package:showphaze/ui/home/schedule/schedule_screen.dart';
import 'package:showphaze/widgets/common_heading.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../widgets/colors.dart';
import 'controller/home_controller.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  PageController pageController = PageController();

  final homeController = Get.put(HomeController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: CustomWidgets.noAppBar(),
      backgroundColor: blackColor,
      bottomNavigationBar: Obx(() {
        return Container(
          padding: const EdgeInsets.all(15),
          height: isTab()?10.h:12.h,
          color: pinkColor,
          child: Center(
            child: Row(
              children: [
                commonBottomBarItem(
                    'Opportunities',
                    "assets/images/ic_opportunties.png",
                    homeController.pageIndex.value == 0,
                    0),
                commonBottomBarItem(
                    'Schedule',
                    "assets/images/ic_schedule.png",
                    homeController.pageIndex.value == 1,
                    1),
                commonBottomBarItem(
                    'Notifications',
                    "assets/images/ic_notification.png",
                    homeController.pageIndex.value == 2,
                    2),
                commonBottomBarItem(
                    'Resources',
                    "assets/images/ic_resources.png",
                    homeController.pageIndex.value == 3,
                    3),
              ],
            ),
          ),
        );
      }),
      body: Container(
        height: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: const AssetImage("assets/images/ic_loginbg.png"),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.7),
              BlendMode.darken,
            ),
          ),
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.max,
          children: [
            SizedBox(height: 4.h,),
            CommonHeading(),
            Expanded(
                child: PageView(
                    controller: pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    onPageChanged: (index) {
                      homeController.pageIndex.value = index;
                    },
                    children: const [
                  OpportunitiesScreen(),
                  ScheduleScreen(),
                  NotificationScreen(),
                  ResourceScreen()
                ])),

          ],
        ),
      ),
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
              CustomText(
                text: title,
                textColor: isSelected ? whiteColor : whiteColor.withAlpha(120),
                textSize: 9,
                fontWeight: FontWeight.w300,
              )
            ],
          ),
        ),
      ),
    );
  }
}
