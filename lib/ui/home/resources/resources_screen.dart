import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';

import 'package:sizer/sizer.dart';

class ResourceScreen extends StatefulWidget {
  const ResourceScreen({super.key});

  @override
  State<ResourceScreen> createState() => _ResourceScreenState();
}

class _ResourceScreenState extends State<ResourceScreen>
    with SingleTickerProviderStateMixin {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Column(
          children: [
            const Center(
                child: CustomText(
              text: "Training",
              textColor: whiteColor,
              fontWeight: FontWeight.w500,
              textSize: 20,
            )),
            SizedBox(
              height: 1.5.h,
            ),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: pinkColor),
              ),
              child: ListTile(
                title: const CustomText(
                  text: "Event Resources",
                  textColor: whiteColor,
                  fontWeight: FontWeight.w500,
                  textSize: 14,
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                  color: whiteColor,
                ),
                onTap: () {
                  Get.toNamed(Routes.eventResourcesScreen);
                },
              ),
            ),
            SizedBox(
              height: 1.5.h,
            ),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: pinkColor),
              ),
              child: ListTile(
                title: const CustomText(
                  text: "Safety and non-harassment videos",
                  textColor: whiteColor,
                  fontWeight: FontWeight.w500,
                  textSize: 14,
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                  color: whiteColor,
                ),
                onTap: () {
                  Get.toNamed(Routes.adminHarassmentVideoScreen,
                      arguments: {"isFromContractor": true});
                },
              ),
            ),
            SizedBox(
              height: 1.5.h,
            ),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: pinkColor),
              ),
              child: ListTile(
                title: const CustomText(
                  text: "Tutorial Videos",
                  textColor: whiteColor,
                  fontWeight: FontWeight.w500,
                  textSize: 14,
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                  color: whiteColor,
                ),
                onTap: () {
                  Get.toNamed(Routes.tutorialVideoScreen);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
