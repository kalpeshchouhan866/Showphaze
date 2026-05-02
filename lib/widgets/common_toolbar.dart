import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

CommonToolBar({
  Function? onBackClick,
  Future<bool> Function()? onBackPressed, // ✅ Add async callback
}) {
  return Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Row(
      children: [
        InkWell(
          onTap: () async {
            if (onBackClick != null) {
              onBackClick();
              return;
            }
            
            // ✅ If async callback provided, use it
            if (onBackPressed != null) {
              final shouldPop = await onBackPressed();
              if (!shouldPop) {
                // Custom handler prevented default back
                return;
              }
            }
            
            // Default back behavior
            Get.back();
          },
          child: Image(
            image: const AssetImage("assets/images/ic_back.png"),
            height: 4.h,
          ),
        ),
        Expanded(
          child: SizedBox(
            height: 5.h,
            child: Align(
              alignment: Alignment.center,
              child: Image.asset(
                "assets/images/ic_splash_logo.png",
              ),
            ),
          ),
        ),
      ],
    ),
  );
}