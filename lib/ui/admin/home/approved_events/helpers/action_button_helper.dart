// lib/ui/admin/home/approved_events/helper/action_button_helper.dart

import 'package:flutter/material.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:sizer/sizer.dart';

class ActionButtonHelper {
  /// Gradient "Add New" Button
  static Widget buildAddNewButton({
    required VoidCallback onTap,
    String buttonText = "Add New",
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFFFF00FF),
              Color(0xFF8F00FF),
            ],
            begin: FractionalOffset(0.0, 0.0),
            end: FractionalOffset(1.0, 0.0),
            stops: [0.0, 1.0],
            tileMode: TileMode.clamp,
          ),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: whiteColor),
        ),
        child: Center(
          child: CustomText(
            text: buttonText,
            textColor: whiteColor,
            textSize: 12,
          ),
        ),
      ),
    );
  }

  /// Underlined Text Link Button (for Travel Day, Send Opp, etc.)
  static Widget buildTextLinkButton({
    required String text,
    required VoidCallback onTap,
    Color textColor = pinkColor,
    double textSize = 11,
  }) {
    return InkWell(
      onTap: onTap,
      child: CustomText(
        text: text,
        textColor: textColor,
        textSize: textSize,
        underline: true,
      ),
    );
  }

  /// Delete Icon Button
  static Widget buildDeleteButton({
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5),
          color: whiteColor,
        ),
        child: Image(
          image: const AssetImage("assets/images/ic_delete_admin.png"),
          height: 4.0.h,
        ),
      ),
    );
  }

  static Widget buildAssignContractorButton({
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: const CustomText(
        text: "Assign Contractor",
        textColor: pinkColor,
        textSize: 11,
        underline: true,
      ),
    );
  }

  /// Edit Icon Button
  static Widget buildEditButton({
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Image(
        image: const AssetImage("assets/images/ic_edit_admin.png"),
        height: 3.h,
      ),
    );
  }
}
