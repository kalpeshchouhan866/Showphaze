import 'package:flutter/material.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:sizer/sizer.dart';

class ThreeDotsButton extends StatelessWidget {
  final Function(TapDownDetails) onTapDown;
  final double? width;
  final double? height;
  const ThreeDotsButton({super.key, required this.onTapDown, this.width, this.height});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: onTapDown,
      child: Container(
        height: height ?? (isTab() ? 4.h : 3.h),
        width: width ?? (isTab() ? 4.h : 3.h),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [
                Color(0xFFFF00FF),
                Color(0xFF8F00FF),
              ],
              begin: FractionalOffset(0.0, 0.0),
              end: FractionalOffset(1.0, 0.0),
              stops: [0.0, 1.0],
              tileMode: TileMode.clamp),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: whiteColor),
        ),
        child: Center(
          child: Icon(
            Icons.more_vert,
            color: whiteColor,
            size: isTab() ? 26 : 15,
          ),
        ),
      ),
    );
  }
}
