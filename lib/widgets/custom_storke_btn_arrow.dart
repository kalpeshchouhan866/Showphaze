import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';
import 'colors.dart';
import 'custom_text.dart';

class CustomStrokeBtnArrow extends StatelessWidget {
  const CustomStrokeBtnArrow({
    Key? key,
    required this.onTap,
    required this.title,
    this.isElevation = 2.0,
    this.textColor = appColor,
    this.textSize = 13,
  }) : super(key: key);

  final Function() onTap;
  final Color textColor;
  final String title;
  final double isElevation;
  final double textSize;

  @override
  Widget build(BuildContext context) {
    bool isTab = MediaQuery.of(context).size.shortestSide > 600;
    return InkWell(
      onTap: onTap,
      child: Container(
        // height: 6.5.h,
        width: Get.width,
        padding: const EdgeInsets.fromLTRB(15, 6, 6, 6),
        decoration: BoxDecoration(
          color: lightBlue,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            CustomText(
              text: title,
              fontWeight: FontWeight.w500,
              textAlign: TextAlign.center,
              textSize: isTab ? 8 : textSize,
              textColor: textColor,
            ),
            const Spacer(),
            Container(
              height: 44,
              width: 44,
              decoration: BoxDecoration(
                  color: appColor, borderRadius: BorderRadius.circular(12)),
              child: const Icon(
                CupertinoIcons.arrow_right,
                color: Colors.white,
                size: 20,
              ),
            )
          ],
        ),
      ),
    );
  }
}
