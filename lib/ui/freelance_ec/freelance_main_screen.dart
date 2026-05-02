import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/services/deep_link_service.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/freelance_ec/home/freelance_home_screen.dart';
import 'package:showphaze/ui/home/notesOneToOne/controller/notes_controller.dart';
import 'package:showphaze/ui/home/notesOneToOne/controller/notes_message_controller.dart';
import 'package:showphaze/ui/home/notification/controller/notification_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:sizer/sizer.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
// Add this import
import 'package:showphaze/ui/client_side/message/message_screen.dart';

import '../biometric/controller/security_settings_controller.dart';
import 'controller/freelance_events_controller.dart';

class FreelanceMainScreen extends StatefulWidget {
  const FreelanceMainScreen({super.key});

  @override
  State<FreelanceMainScreen> createState() => _FreelanceMainScreenState();
}

class _FreelanceMainScreenState extends State<FreelanceMainScreen> {
  int _selectedIndex = 0;
  int tabIndex = 0;
  final UserModel userModel = Get.find<Storage>().restoreUserData();
  final securitySettingsController = Get.put(SecuritySettingsController());

  // Add widget list
  late List<Widget> _widgetOptions;

  void _onItemTapped(int index) {
    if (index == 2) {
      // Profile is now at index 2
      Get.toNamed(Routes.freelanceProfileScreen);
    } else {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    try {
      tabIndex = Get.arguments?["tabIndex"] ?? 0;
    } catch (e) {
      log(e.toString());
    }
    securitySettingsController.loadUsers();

    // Initialize widget options
    _widgetOptions = <Widget>[
      FreelanceHomeScreen(tabIndex: tabIndex),
      const MessageScreen(),
    ];

    // Check for pending contractor signup dialog
    WidgetsBinding.instance.addPostFrameCallback((_) {
      DeepLinkService().showPendingContractorDialog();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomBackgroundContainer(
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
  // final notesController = Get.find<NotesController>();
  // final notesMessageController = Get.put(NotesMessageController());

  @override
  void initState() {
    super.initState();
    notificationController.hitGetFreelanceEcNotificationCountApi();
    // notesController.hitGetAllNotesApi(isLimitUse: false).then((_) {
    //   notesController.getUnreadNotesCount();
    //   notesController.getNewAssigneeNotesCount();
    // });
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
                  _buildNavItem("assets/images/ic_home_admin.png", 'Home', 0)),
          Expanded(
              child: _buildNavItem("assets/images/ic_mail.png", 'Messages', 1)),
          Expanded(
              child: _buildNavItem(
                  "assets/images/ic_profile_admin.png", 'Profile', 2)),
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
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color:
                isSelected ? Colors.white.withOpacity(0.3) : Colors.transparent,
            borderRadius: BorderRadius.circular(5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image(
                image: AssetImage(icon),
                height: 3.5.h,
                color: whiteColor,
              ),
              SizedBox(height: 1.h),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
