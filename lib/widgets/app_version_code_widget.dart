import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/services/version_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';

class AppVersionCodeWidget extends StatelessWidget {
  AppVersionCodeWidget({super.key});
  final VersionController versionController = Get.find<VersionController>();

  @override
  Widget build(BuildContext context) {
    versionController.loadAppVersion();

    return Align(
      alignment: Alignment.bottomCenter,
      child: Obx(
        () => CustomText(
          text: "Version ${versionController.appVersion.value}",
          textColor: whiteColor,
          textSize: 10,
        ),
      ),
    );
  }
}
