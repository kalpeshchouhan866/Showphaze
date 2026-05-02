import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/services/deep_link_service.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/client_side/configuration/client_configuration_screen.dart';
import 'package:showphaze/ui/client_side/home/client_home_screen.dart';
import 'package:showphaze/ui/client_side/home/controller/client_config_controller.dart';
import 'package:showphaze/ui/client_side/message/message_screen.dart';
import 'package:showphaze/ui/client_side/request_logs/request_logs_screens.dart';
import 'package:showphaze/ui/home/notesOneToOne/controller/notes_controller.dart';
import 'package:showphaze/ui/home/notesOneToOne/controller/notes_message_controller.dart';
import 'package:showphaze/ui/home/notification/controller/notification_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:url_launcher/url_launcher.dart';

class ClientMainScreen extends StatefulWidget {
  const ClientMainScreen({super.key});

  @override
  State<ClientMainScreen> createState() => _ClientMainScreenState();
}

class _ClientMainScreenState extends State<ClientMainScreen> {
  int _selectedIndex = 0;
  int tabIndex = 0;
  final UserModel userModel = Get.find<Storage>().restoreUserData();

  final clientConfigController = Get.put(ClientConfigController());
  void launchSupportEmail(String clientName, String? companyName) async {
    final hasCompany = companyName != null && companyName.trim().isNotEmpty;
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
        Uri.parse('mailto:support@showphaze.com?subject=$subject&body=$body');

    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri, mode: LaunchMode.externalApplication);
    } else {
      // Optional: show a message to the user
      log('Could not launch email client');
    }
  }

  void _onItemTapped(int index) {
    if ((userModel.isApproved == null || userModel.isApproved == false) &&
        index != 0) {
      CustomWidgets.alertSnackBar(RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          text:
              'We’re delighted to have you with us at ShowPhaze. Your profile is under review. For support, feel free to reach out at support@showphaze.com.',
          style: const TextStyle(
            color: blackColor,
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
          children: [
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: GestureDetector(
                onTap: () {
                  launchSupportEmail(
                    "${userModel.firstName} ${userModel.lastName}",
                    userModel.companyName,
                  );
                },
                child: const Text(
                  'support@showphaze.com',
                  style: TextStyle(
                    color: blackColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    decorationColor: blackColor,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ),
          ],
        ),
      ));
      return;
    }
    setState(() {
      _selectedIndex = index;
    });
  }

  late List<Widget> _widgetOptions;
  @override
  void initState() {
    super.initState();
    try {
      tabIndex = Get.arguments["tabIndex"];
    } catch (e) {
      log(e.toString());
    }
    _widgetOptions = <Widget>[
      ClientHomeScreen(tabIndex: tabIndex),
      const MessageScreen(),
      const ClientConfigurationScreen(),
    ];

    // Check for pending contractor signup dialog
    WidgetsBinding.instance.addPostFrameCallback((_) {
      DeepLinkService().showPendingContractorDialog();
    });
  }

  @override
  Widget build(BuildContext context) {
    print(_widgetOptions.length);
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
  final notesController = Get.find<NotesController>();
  final notesMessageController = Get.put(NotesMessageController());

  @override
  void initState() {
    super.initState();
    // notificationController.hitGetNotificationsApi();
    notificationController.hitGetNotificationCountApi();
    notesController.hitGetAllNotesApi(isLimitUse: false).then((_) {
      notesController.getUnreadNotesCount();
      notesController.getNewAssigneeNotesCount();
    });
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
          // Expanded(
          //     child: _buildNavItem(
          //         "assets/images/ic_request_logs.png", 'Logs Of Event', 1)),
          // Expanded(
          //     child: _buildNavItem("assets/images/ic_mail.png", 'Message', 1)),
          Expanded(
              child: _buildNavItem("assets/images/ic_mail.png", 'Messages', 1)),
          Expanded(
              child: _buildNavItem(
                  "assets/images/setting.png", 'Configuration', 2)),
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
                    ),
                  ],
                ),
              ),
            ),
            // Notification Count
            // if (index == 2)
            //   Positioned(
            //     top: 0,
            //     right: 0,
            //     child: Obx(() {
            //       int count =
            //           notificationController.unreadNotificationList.length;
            //       // formatted notification count with comma
            //       String formattedCount = count.toString().replaceAllMapped(
            //             RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"),
            //             (Match m) => '${m[1]},',
            //           );
            //
            //       return count > 0
            //           ? Container(
            //               margin: EdgeInsets.only(
            //                 right: 5.w,
            //               ),
            //               padding: const EdgeInsets.symmetric(
            //                 horizontal: 5,
            //                 vertical: 2,
            //               ),
            //               decoration: const BoxDecoration(
            //                 color: Colors.red,
            //                 borderRadius: BorderRadius.all(Radius.circular(90)),
            //               ),
            //               child: Text(
            //                 formattedCount.toString(),
            //                 style: const TextStyle(
            //                   color: Colors.white,
            //                   fontSize: 12,
            //                 ),
            //               ),
            //             )
            //           : const SizedBox();
            //     }),
            //   ),
          ],
        ),
      ),
    );
  }
}
