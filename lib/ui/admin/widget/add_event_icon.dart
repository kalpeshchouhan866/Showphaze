import 'package:flutter/material.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:sizer/sizer.dart';

class AddEventIcon extends StatelessWidget {
  final VoidCallback onTap;
  const AddEventIcon({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 48, // Fixed height in logical pixels
        width: 48,
        padding: const EdgeInsets.all(6),
        // margin: const EdgeInsets.only(bottom: 5),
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
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: whiteColor, width: 1.5),
        ),
        child: Container(
          // height: 2.5.h,
          // width: 2.5.h,
          // margin: EdgeInsets.all(8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: whiteColor, width: 1.5),
          ),
          child: Center(
            child: Icon(
              Icons.add_rounded,
              color: whiteColor,
              size: isTab() ? 32 : 25,
            ),
          ),
        ),
      ),
    );
  }
}
