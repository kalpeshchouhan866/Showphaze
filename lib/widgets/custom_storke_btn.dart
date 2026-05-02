import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';
import 'colors.dart';
import 'custom_text.dart';

class CustomStrokeBtn extends StatelessWidget {
  const CustomStrokeBtn({
    super.key,
    required this.onTap,
    required this.title,
    this.btnEnabled = true,
    this.isElevation = 2.0,
    this.borderColor = whiteColor,
    this.textColor = whiteColor,
    this.fontWeight = FontWeight.w500,
    this.textSize = 12,
    this.width,
    this.height,
  });

  final Function() onTap;
  final bool btnEnabled;
  final Color textColor;
  final Color borderColor;
  final String title;
  final double isElevation;
  final FontWeight fontWeight;
  final double textSize;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    bool isTab = MediaQuery.of(context).size.shortestSide > 600;
    return SizedBox(
      height: height ?? 5.5.h,
      width: width ?? Get.width,
      child: ElevatedButton(
        style: ButtonStyle(
            elevation: WidgetStateProperty.resolveWith((states) => isElevation),
            backgroundColor:
                WidgetStateColor.resolveWith((states) => Colors.transparent),
            shadowColor:
                WidgetStateColor.resolveWith((states) => Colors.transparent),
            shape: WidgetStateProperty.resolveWith(
              (states) => RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                  side: BorderSide(color: borderColor ?? Colors.white)),
            )),
        onPressed: btnEnabled ? onTap : null,
        child: CustomText(
          text: title,
          fontWeight: fontWeight,
          textAlign: TextAlign.center,
          textSize: textSize,
          textColor: textColor,
        ),
      ),
    );
  }
}
