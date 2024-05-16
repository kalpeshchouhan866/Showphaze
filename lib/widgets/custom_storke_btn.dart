import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';
import 'colors.dart';
import 'custom_text.dart';

class CustomStrokeBtn extends StatelessWidget {


  CustomStrokeBtn({
    Key? key,
    required this.onTap,
    required this.title,
    this.isElevation = 2.0,
    this.textColor = whiteColor,
    this.textSize = 12,
  }) : super(key: key);

  final Function() onTap;
  final Color textColor;
  final String title;
  final double isElevation;
  final double textSize;

  @override
  Widget build(BuildContext context) {
    bool isTab = MediaQuery.of(context).size.shortestSide > 600;
    return SizedBox(
      height:  5.5.h,
      width: Get.width,
      child: ElevatedButton(
        style: ButtonStyle(
            elevation:
                MaterialStateProperty.resolveWith((states) => isElevation),
            backgroundColor:
                MaterialStateColor.resolveWith((states) =>Colors. transparent),

            shadowColor:
                MaterialStateColor.resolveWith((states) => Colors.transparent),
            shape: MaterialStateProperty.resolveWith(
              (states) => RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(color: Colors.white)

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
