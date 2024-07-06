import 'package:flutter/material.dart';
import 'package:showphaze/ui/client_side/home/client_home_screen.dart';
import 'package:showphaze/ui/client_side/message/message_screen.dart';
import 'package:showphaze/ui/client_side/profile/client_profile_screen.dart';
import 'package:showphaze/ui/client_side/request_logs/request_logs_screens.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:sizer/sizer.dart';

class ClientMainScreen extends StatefulWidget {
  const ClientMainScreen({super.key});

  @override
  State<ClientMainScreen> createState() => _ClientMainScreenState();
}

class _ClientMainScreenState extends State<ClientMainScreen> {
  int _selectedIndex = 0;

  static final List<Widget> _widgetOptions = <Widget>[
    const ClientHomeScreen(),
    const RequestLogsScreen(),
    const MessageScreen(),
    const ClientProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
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

class CustomBottomNavigationBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onItemTapped;

  const CustomBottomNavigationBar({super.key,
    required this.currentIndex,
    required this.onItemTapped,
  });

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
          //     child: _buildNavItem("assets/images/ic_request_logs.png",
          //         'Request Logs', 1)),
          Expanded(
              child: _buildNavItem("assets/images/ic_mail.png", 'Message', 1)),
          Expanded(
              child: _buildNavItem("assets/images/ic_mail.png", 'Message', 2)),
          Expanded(
              child:
                  _buildNavItem("assets/images/ic_profile.png", 'Profile', 3)),
        ],
      ),
    );
  }

  Widget _buildNavItem(String icon, String label, int index) {
    bool isSelected = currentIndex == index;
    return InkWell(
      onTap: () => onItemTapped(index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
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
              height: 3.h,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
