import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:sizer/sizer.dart';

CommonToolBar() {
  return Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Row(
      children: [
        InkWell(
          onTap: () {
            Get.back();
          },
          child: Image(
            image: AssetImage("assets/images/ic_back.png"),
            height: 4.h,
          ),
        ),
        Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: Image(
                            image: const AssetImage("assets/images/ic_splash_logo.png"),
                            height: 5.h,
                      ),
            ))
      ],
    ),
  );
}
