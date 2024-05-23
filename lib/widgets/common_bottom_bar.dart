import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import 'colors.dart';

class CustomBottomNavigationBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onItemTapped;

  CustomBottomNavigationBar({
    required this.currentIndex,
    required this.onItemTapped,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: pinkColor,
      padding: EdgeInsets.symmetric(vertical: 10,horizontal: 10),
      child: Row(
        children: [
          Expanded(
              child:
              _buildNavItem("assets/images/ic_home_admin.png", 'Home', 0)),
          Expanded(
              child: _buildNavItem("assets/images/ic_notification_admin.png",
                  'Notifications', 1)),
          Expanded(
              child: _buildNavItem(
                  "assets/images/ic_profile_admin.png", 'Profile', 2)),
          Expanded(
              child: _buildNavItem(
                  "assets/images/ic_menu_admin.png", 'Navigation', 3)),
        ],
      ),
    );
  }

  Widget _buildNavItem(String icon, String label, int index) {
    bool isSelected = currentIndex == index;
    return InkWell(
      onTap: () => onItemTapped(index),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 8),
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
            SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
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