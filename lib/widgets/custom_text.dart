import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

import 'colors.dart';

class CustomText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final bool? underline;
  final bool? capitalise;
  final int? maxlines;
  final TextAlign? textAlign;
  final String? fontFamily;
  final FontWeight? fontWeight;
  final double? lineHeight;
  final FontStyle? fontStyle;
  final Color? textColor;
  final double? textSize;
  final overflow;

  CustomText(
      {required this.text,
      this.style,
      this.maxlines,
      this.textAlign,
      this.underline,
      this.fontFamily,
      this.fontWeight,
      this.lineHeight,
      this.fontStyle,
      this.capitalise,
      this.textSize=16,
      this.textColor,
      this.overflow});

  @override
  Widget build(BuildContext context) {

    final data = MediaQueryData.fromWindow(WidgetsBinding.instance.window);
    return Text(
      capitalise != null && capitalise! ? text.toUpperCase() : text,
      maxLines: maxlines,
      overflow: overflow,
      textAlign: textAlign,
      style: style ??
          TextStyle(
            color: textColor ?? blackColor,
            height: lineHeight,
            fontSize:data.size.shortestSide < 600 ? textSize?.sp??0:((textSize??0)-2).sp,
            fontWeight: fontWeight ?? FontWeight.w400,
            decorationColor:textColor,
            decoration: underline != null && underline == true
                ? TextDecoration.underline
                : null,
          ),
    );
  }
}
