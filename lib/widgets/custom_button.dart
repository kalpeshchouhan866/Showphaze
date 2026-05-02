import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';
import 'colors.dart';
import 'custom_text.dart';

class CustomButton extends StatelessWidget {
  const CustomButton(
      {super.key,
      required this.onTap,
      required this.color,
      required this.title,
      this.isEnabled = true,
      this.isElevation = 2.0,
      this.textColor = whiteColor,
      this.textSize = 12,
      this.buttonFocusNode,
      this.isFill = true,
      this.isStrokeBtn = false,
      this.width,
      this.height});

  final Function()? onTap; // Change this to nullable
  final Color color;
  final Color textColor;
  final String title;
  final double isElevation;
  final double textSize;
  final double? width;
  final bool isStrokeBtn;
  final bool isFill;

  final double? height;
  final FocusNode? buttonFocusNode;
  final bool isEnabled;

  @override
  Widget build(BuildContext context) {
    // log("IsEnable $isEnabled");
    return SizedBox(
      height: height ?? 5.5.h,
      width: width ?? Get.width,
      child: ElevatedButton(
        focusNode: buttonFocusNode,
        style: ButtonStyle(
          elevation: WidgetStateProperty.resolveWith(
              (states) => (isEnabled && onTap != null) ? isElevation : 0.0),
          backgroundColor: WidgetStateProperty.resolveWith((states) => isFill
              ? ((isEnabled && onTap != null) ? color : color.withOpacity(0.5))
              : Colors.transparent),
          shadowColor: WidgetStateProperty.resolveWith(
              (states) => isFill ? Colors.transparent : shadowColor),
          shape: WidgetStateProperty.resolveWith(
            (states) => RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
                side: BorderSide(color: isStrokeBtn ? appColor : color)),
          ),
        ),
        onPressed: (isEnabled && onTap != null) ? onTap : null,
        child: CustomText(
          text: title,
          fontWeight: FontWeight.w500,
          textAlign: TextAlign.center,
          textSize: textSize,
          textColor: (isEnabled && onTap != null)
              ? textColor
              : textColor.withOpacity(0.5),
        ),
      ),
    );
  }
}
