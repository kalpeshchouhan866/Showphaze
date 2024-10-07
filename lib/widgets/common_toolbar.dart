import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:sizer/sizer.dart';

CommonToolBar({
  Function? onBackClick,
}) {
  return Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Row(
      children: [
        InkWell(
          onTap: () {
            if (onBackClick != null) {
              onBackClick();
              return;
            }
            Get.back();
          },
          child: Image(
            image: AssetImage("assets/images/ic_back.png"),
            height: 4.h,
          ),
        ),
        Expanded(
            child: Align(
              alignment: Alignment.center,
              child: Image(
                            image: const AssetImage("assets/images/ic_splash_logo.png"),
                            height: 5.h,
                      ),
            ))
      ],
    ),
  );
}
