
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';
import 'colors.dart';
import 'custom_text.dart';

class CustomButton extends StatelessWidget {
  const CustomButton({
    Key? key,
    required this.onTap,
    required this.color,
    required this.title,
    this.isElevation = 2.0,
    this.textColor = whiteColor,
    this.textSize = 12,
    this.isStrokeBtn=false,
    this.width
  }) : super(key: key);

  final Function() onTap;
  final Color color;
  final Color textColor;
  final String title;
  final double isElevation;
  final double textSize;
  final double? width;
  final bool isStrokeBtn;

  @override
  Widget build(BuildContext context) {
    bool isTab = MediaQuery.of(context).size.shortestSide > 600;
    return SizedBox(
      height: 5.5.h,
      width:width?? Get.width,
      child: ElevatedButton(
        style: ButtonStyle(
            elevation:
                MaterialStateProperty.resolveWith((states) => isElevation),
            backgroundColor: MaterialStateColor.resolveWith((states) => color),
            shadowColor: MaterialStateColor.resolveWith((states) => shadowColor),
            shape: MaterialStateProperty.resolveWith(
              (states) => RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
                side: BorderSide(color:isStrokeBtn? appColor:color)
              ),
            )),
        onPressed: onTap,

        child: CustomText(
          text: title,
          fontWeight: FontWeight.w500,
          textAlign: TextAlign.center,
          textSize: isTab ? 8 : textSize,
          textColor: textColor,
        ),
      ),
    );
  }
}
