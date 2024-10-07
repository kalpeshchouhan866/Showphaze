import 'package:flutter/material.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:sizer/sizer.dart';

class CustomDrawerBtn extends StatelessWidget {
  final VoidCallback onTap;
  final String title;
  final bool isSelected;
  final String icon;

  const CustomDrawerBtn({
    required this.onTap,
    required this.title,
    this.isSelected = false,
    required this.icon,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 24.0),
        decoration: BoxDecoration(
          color: isSelected ? pinkColor : Colors.transparent,
          border: Border.all(color: isSelected ? pinkColor : Colors.white, width: 0.2.w),
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Image(
              image: AssetImage(icon),
              height: 3.h,
            ),
            SizedBox(width: 8.0.w),
            Expanded(
              child: Text(
                title,
                style:  TextStyle(
                  color: whiteColor,
                  fontSize: 12.0.sp,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}