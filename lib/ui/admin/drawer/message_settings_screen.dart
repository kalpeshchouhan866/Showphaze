import 'package:flutter/material.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../../widgets/custom_text_field.dart';

class MessageSettingsScreen extends StatefulWidget {
  const MessageSettingsScreen({super.key});

  @override
  State<MessageSettingsScreen> createState() => _MessageSettingsScreenState();
}

class _MessageSettingsScreenState extends State<MessageSettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      body: CustomBackgroundContainer(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Column(
            children: [
              CommonToolBar(),
              SizedBox(
                height: 2.h,
              ),
              const CustomText(
                text: "Message Settings",
                textColor: whiteColor,
              ),
              SizedBox(
                height: 2.h,
              ),
              CustomTextField(
                  controller: TextEditingController(),
                  hintText: 'Add new member',
                  prefixIcon: "assets/images/ic_search.png"),
              SizedBox(
                height: 2.h,
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                    color: blackColor.withOpacity(0.6),
                    border: Border.all(color: pinkColor, width: 1),
                    borderRadius: BorderRadius.circular(5)),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 10),
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                          color: blackColor.withOpacity(0.6),
                          border: Border.all(color: pinkColor, width: 1),
                          borderRadius: BorderRadius.circular(5)),
                      child: Row(
                        children: [
                          Image(
                            image: const AssetImage(
                                "assets/images/ic_user_placeholder.png"),
                            height: 5.h,
                          ),
                          SizedBox(
                            width: 2.w,
                          ),
                          const CustomText(
                            text: 'Name Here',
                            textColor: whiteColor,
                            fontWeight: FontWeight.w500,
                            textSize: 12,
                          ),
                          SizedBox(
                            width: 3.w,
                          ),
                          Image(
                            image:
                                const AssetImage("assets/images/ic_star.png"),
                            height: 2.h,
                          ),
                          SizedBox(
                            width: 3.w,
                          ),
                          const CustomText(
                            text: 'Client',
                            textColor: pinkColor,
                            fontWeight: FontWeight.w300,
                            textSize: 11,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 10),
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                          color: blackColor.withOpacity(0.6),
                          border: Border.all(color: pinkColor, width: 1),
                          borderRadius: BorderRadius.circular(5)),
                      child: Row(
                        children: [
                          Image(
                            image: const AssetImage(
                                "assets/images/ic_user_placeholder.png"),
                            height: 5.h,
                          ),
                          SizedBox(
                            width: 2.w,
                          ),
                          const CustomText(
                            text: 'Name Here',
                            textColor: whiteColor,
                            fontWeight: FontWeight.w500,
                            textSize: 12,
                          ),
                          SizedBox(
                            width: 3.w,
                          ),
                          Image(
                            image:
                                const AssetImage("assets/images/ic_star.png"),
                            height: 2.h,
                          ),
                          SizedBox(
                            width: 3.w,
                          ),
                          const CustomText(
                            text: 'Contractor',
                            textColor: pinkColor,
                            fontWeight: FontWeight.w300,
                            textSize: 11,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 10),
                      decoration: BoxDecoration(
                          color: blackColor.withOpacity(0.6),
                          border: Border.all(color: pinkColor, width: 1),
                          borderRadius: BorderRadius.circular(5)),
                      child: Row(
                        children: [
                          Image(
                            image: const AssetImage(
                                "assets/images/ic_user_placeholder.png"),
                            height: 5.h,
                          ),
                          SizedBox(
                            width: 2.w,
                          ),
                          const CustomText(
                            text: 'Name Here',
                            textColor: whiteColor,
                            fontWeight: FontWeight.w500,
                            textSize: 12,
                          ),
                          SizedBox(
                            width: 3.w,
                          ),
                          Image(
                            image:
                                const AssetImage("assets/images/ic_star.png"),
                            height: 2.h,
                          ),
                          SizedBox(
                            width: 3.w,
                          ),
                          const CustomText(
                            text: 'Coordinator',
                            textColor: pinkColor,
                            fontWeight: FontWeight.w300,
                            textSize: 11,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.only(
                    left: 15, top: 7, bottom: 7, right: 15),
                decoration: BoxDecoration(
                  color: whiteColor.withAlpha(25),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    Image(
                      image: const AssetImage(
                          "assets/images/ic_user_placeholder.png"),
                      height: 5.h,
                    ),
                    SizedBox(
                      width: 2.w,
                    ),
                    const CustomText(
                      text: 'Name Here',
                      textColor: whiteColor,
                      fontWeight: FontWeight.w500,
                      textSize: 12,
                    ),
                    const Spacer(),
                    const CustomText(
                      text: 'Allow Chat:',
                      textColor: whiteColor,
                      fontWeight: FontWeight.w300,
                      textSize: 11,
                    ),
                    Transform.scale(
                      scale: 0.70,
                      child: Switch(
                        value: false,
                        onChanged: (value) {
                          setState(() {});
                        },
                        activeColor: pinkColor,
                        activeTrackColor: whiteColor,
                        inactiveThumbColor: Colors.grey,
                        inactiveTrackColor: Colors.white,
                      ),
                    ),
                    SizedBox(
                      width: 2.w,
                    ),
                    Image(
                      image:
                          const AssetImage("assets/images/ic_delete_admin.png"),
                      height: 3.5.h,
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 1.h,
              ),
              Container(
                padding: const EdgeInsets.only(
                    left: 15, top: 7, bottom: 7, right: 15),
                decoration: BoxDecoration(
                  color: whiteColor.withAlpha(25),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    Image(
                      image: const AssetImage(
                          "assets/images/ic_user_placeholder.png"),
                      height: 5.h,
                    ),
                    SizedBox(
                      width: 2.w,
                    ),
                    const CustomText(
                      text: 'Name Here',
                      textColor: whiteColor,
                      fontWeight: FontWeight.w500,
                      textSize: 12,
                    ),
                    const Spacer(),
                    const CustomText(
                      text: 'Allow Chat:',
                      textColor: whiteColor,
                      fontWeight: FontWeight.w300,
                      textSize: 11,
                    ),
                    Transform.scale(
                      scale: 0.70,
                      child: Switch(
                        value: true,
                        onChanged: (value) {
                          setState(() {});
                        },
                        activeColor: pinkColor,
                        activeTrackColor: whiteColor,
                        inactiveThumbColor: Colors.grey,
                        inactiveTrackColor: Colors.white,
                      ),
                    ),
                    SizedBox(
                      width: 2.w,
                    ),
                    Image(
                      image:
                          const AssetImage("assets/images/ic_delete_admin.png"),
                      height: 3.5.h,
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 1.h,
              ),
              Container(
                padding: const EdgeInsets.only(
                    left: 15, top: 7, bottom: 7, right: 15),
                decoration: BoxDecoration(
                  color: whiteColor.withAlpha(25),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    Image(
                      image: const AssetImage(
                          "assets/images/ic_user_placeholder.png"),
                      height: 5.h,
                    ),
                    SizedBox(
                      width: 2.w,
                    ),
                    const CustomText(
                      text: 'Name Here',
                      textColor: whiteColor,
                      fontWeight: FontWeight.w500,
                      textSize: 12,
                    ),
                    const Spacer(),
                    const CustomText(
                      text: 'Allow Chat:',
                      textColor: whiteColor,
                      fontWeight: FontWeight.w300,
                      textSize: 11,
                    ),
                    Transform.scale(
                      scale: 0.70,
                      child: Switch(
                        value: true,
                        onChanged: (value) {
                          setState(() {});
                        },
                        activeColor: pinkColor,
                        activeTrackColor: whiteColor,
                        inactiveThumbColor: Colors.grey,
                        inactiveTrackColor: Colors.white,
                      ),
                    ),
                    SizedBox(
                      width: 2.w,
                    ),
                    Image(
                      image:
                          const AssetImage("assets/images/ic_delete_admin.png"),
                      height: 3.5.h,
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 1.h,
              ),
              Container(
                padding: const EdgeInsets.only(
                    left: 15, top: 7, bottom: 7, right: 15),
                decoration: BoxDecoration(
                  color: whiteColor.withAlpha(25),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    Image(
                      image: const AssetImage(
                          "assets/images/ic_user_placeholder.png"),
                      height: 5.h,
                    ),
                    SizedBox(
                      width: 2.w,
                    ),
                    const CustomText(
                      text: 'Name Here',
                      textColor: whiteColor,
                      fontWeight: FontWeight.w500,
                      textSize: 12,
                    ),
                    const Spacer(),
                    const CustomText(
                      text: 'Allow Chat:',
                      textColor: whiteColor,
                      fontWeight: FontWeight.w300,
                      textSize: 11,
                    ),
                    Transform.scale(
                      scale: 0.70,
                      child: Switch(
                        value: true,
                        onChanged: (value) {
                          setState(() {});
                        },
                        activeColor: pinkColor,
                        activeTrackColor: whiteColor,
                        inactiveThumbColor: Colors.grey,
                        inactiveTrackColor: Colors.white,
                      ),
                    ),
                    SizedBox(
                      width: 2.w,
                    ),
                    Image(
                      image:
                          const AssetImage("assets/images/ic_delete_admin.png"),
                      height: 3.5.h,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
