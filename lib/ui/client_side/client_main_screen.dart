import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/ui/client_side/home/client_home_screen.dart';
import 'package:showphaze/ui/client_side/message/message_screen.dart';
import 'package:showphaze/ui/client_side/profile/client_profile_screen.dart';
import 'package:showphaze/ui/client_side/request_logs/request_logs_screens.dart';
import 'package:showphaze/ui/home/notification/controller/notification_controller.dart';
import 'package:showphaze/ui/home/notification/notification_screen.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:sizer/sizer.dart';

class ClientMainScreen extends StatefulWidget {
  const ClientMainScreen({super.key});

  @override
  State<ClientMainScreen> createState() => _ClientMainScreenState();
}

class _ClientMainScreenState extends State<ClientMainScreen> {
  int _selectedIndex = 0;
  int? tabIndex;

  List<Widget> _widgetOptions = <Widget>[];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  void initState() {
    super.initState();
    try {
      tabIndex = Get.arguments["tabIndex"];
    } catch (e) {
      log(e.toString());
    }
    _widgetOptions = [
      ClientHomeScreen(tabIndex: tabIndex),
      const RequestLogsScreen(),
      const NotificationScreen(isClient: true),
      const ClientProfileScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
        child: _widgetOptions.elementAt(_selectedIndex),
      ),
      bottomNavigationBar: CustomBottomNavigationBar(
        currentIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }
}

class CustomBottomNavigationBar extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onItemTapped;

  const CustomBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onItemTapped,
  });

  @override
  State<CustomBottomNavigationBar> createState() =>
      _CustomBottomNavigationBarState();
}

class _CustomBottomNavigationBarState extends State<CustomBottomNavigationBar> {
  final notificationController = Get.put(NotificationController());

  @override
  void initState() {
    super.initState();
    notificationController.hitGetNotificationsApi();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: pinkColor,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
      child: Row(
        children: [
          Expanded(
              child:
                  _buildNavItem("assets/images/ic_calender.png", 'Events', 0)),
          Expanded(
              child: _buildNavItem(
                  "assets/images/ic_request_logs.png", 'Logs Of Event', 1)),
          // Expanded(
          //     child: _buildNavItem("assets/images/ic_mail.png", 'Message', 1)),
          Expanded(
              child: _buildNavItem(
                  "assets/images/ic_notification.png", 'Notifications', 2)),
          Expanded(
              child:
                  _buildNavItem("assets/images/ic_profile.png", 'Profile', 3)),
        ],
      ),
    );
  }

  Widget _buildNavItem(String icon, String label, int index) {
    bool isSelected = widget.currentIndex == index;
    return InkWell(
      onTap: () => widget.onItemTapped(index),
      child: SizedBox(
        height: 9.h,
        width: 6.h,
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withOpacity(0.3)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image(
                      image: AssetImage(icon),
                      height: 4.h,
                    ),
                    SizedBox(height: 1.h),
                    Text(
                      label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Notification Count
            if (index == 2)
              Positioned(
                top: 0,
                right: 0,
                child: Obx(() {
                  int count =
                      notificationController.unreadNotificationList.length;
                  // formatted notification count with comma
                  String formattedCount = count.toString().replaceAllMapped(
                        RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"),
                        (Match m) => '${m[1]},',
                      );

                  return count > 0
                      ? Container(
                          margin: EdgeInsets.only(
                            right: 5.w,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 2,
                          ),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.all(Radius.circular(90)),
                          ),
                          child: Text(
                            formattedCount.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        )
                      : const SizedBox();
                }),
              ),
          ],
        ),
      ),
    );
  }
}
