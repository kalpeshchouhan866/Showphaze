import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';
import 'colors.dart';
import 'custom_text.dart';

class CustomButtonIcon extends StatelessWidget {


  CustomButtonIcon({
    Key? key,
    required this.onTap,
    required this.color,
    required this.title,
    required this.icon,
    this.isElevation = 2.0,
    this.textColor = whiteColor,
    this.textSize = 14,
  }) : super(key: key);

  final Function() onTap;
  final Color color;
  final Color textColor;
  final String title;
  final double isElevation;
  final double textSize;
  final String icon;

  @override
  Widget build(BuildContext context) {
    bool isTab = MediaQuery.of(context).size.shortestSide > 600;
    return SizedBox(
      height:  6.5.h,
      width: Get.width,
      child: ElevatedButton(
        style: ButtonStyle(
            elevation:
                MaterialStateProperty.resolveWith((states) => isElevation),
            backgroundColor: MaterialStateColor.resolveWith((states) => color),
            shadowColor:
                MaterialStateColor.resolveWith((states) => shadowColor),
            shape: MaterialStateProperty.resolveWith(
              (states) => RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            )),
        onPressed: onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image(
              image: AssetImage(icon),
              color: Colors.white,
              height: 2.8.h,
            ),
            SizedBox(
              width: 2.w,
            ),
            CustomText(
              text: title,
              fontWeight: FontWeight.w400,
              textAlign: TextAlign.center,
              textSize: isTab ? 8 : textSize,
              textColor: textColor,
            ),
          ],
        ),
      ),
    );
  }
}
