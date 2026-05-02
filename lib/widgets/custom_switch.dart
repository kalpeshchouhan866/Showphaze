import 'package:flutter/material.dart';
import 'package:flutter_switch/flutter_switch.dart';
import 'package:showphaze/widgets/colors.dart';

class CustomSwitch extends StatelessWidget {
  final double? width;
  final double? height;
  final bool isActive;
  final bool disabled;
  final Function(bool) onChanged;
  const CustomSwitch(
      {super.key,
      required this.isActive,
      required this.onChanged,
      this.width,
      this.height,
      this.disabled = false});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FlutterSwitch(
        width: width ?? 40.0,
        height: height ?? 20.0,
        padding: 2,
        inactiveToggleBorder: Border.all(
          color: Colors.white,
          width: 1.5,
        ),
        activeToggleBorder: Border.all(
          color: Colors.white,
        ),
        disabled: disabled,
        // valueFontSize: 25.0,
        // toggleSize: 45.0,
        // borderRadius: 30.0,
        // padding: 8.0,

        value: isActive,
        onToggle: onChanged,
        inactiveToggleColor: const Color(0xff767676),
        inactiveColor: whiteColor.withOpacity(0.5),
        activeColor: whiteColor,
        activeToggleColor: pinkColor,
      ),
    );
  }
}
