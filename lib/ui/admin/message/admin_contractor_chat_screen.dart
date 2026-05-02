import 'package:flutter/material.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:sizer/sizer.dart';

import '../../../widgets/colors.dart';
import '../../../widgets/custom_text.dart';
import '../../../widgets/custom_widgets.dart';

class AdminContractorChatScreen extends StatefulWidget {
  const AdminContractorChatScreen({super.key});

  @override
  State<AdminContractorChatScreen> createState() => _AdminContractorChatScreenState();
}

class _AdminContractorChatScreenState extends State<AdminContractorChatScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: CustomBackgroundContainer(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              CommonToolBar(),
              SizedBox(
                height: 2.h,
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 15, vertical: 15),
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                            color: const Color(0xff2A2A2A).withOpacity(.8),
                            borderRadius: BorderRadius.circular(10)),
                        child: Row(
                          children: [
                            Image(
                              image: const AssetImage(
                                  "assets/images/ic_user_placeholder.png"),
                              height: 5.5.h,
                            ),
                            SizedBox(
                              width: 4.w,
                            ),
                            const Expanded(
                                child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CustomText(
                                  text: 'Muhammad Asad',
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.w500,
                                  textSize: 12,
                                ),
                                CustomText(
                                  text: 'Last activity: 12 May, 2024 10:00 am',
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.w400,
                                  textSize: 10,
                                ),
                              ],
                            )),
                            const Icon(
                              Icons.more_vert,
                              color: whiteColor,
                            )
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 1.h,
                      ),
                      ListView.builder(
                          shrinkWrap: true,
                          itemCount: 1,
                          physics: const NeverScrollableScrollPhysics(),
                          scrollDirection: Axis.vertical,
                          itemBuilder: (context, index) {
                            return Column(
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Column(
                                      children: [
                                        Image(
                                          image: const AssetImage(
                                              "assets/images/ic_user_placeholder.png"),
                                          height: 5.h,
                                        ),
                                        SizedBox(
                                          height: 0.5.h,
                                        ),
                                        const CustomText(
                                          text: '12 May',
                                          textColor: whiteColor,
                                          fontWeight: FontWeight.w400,
                                          textSize: 9,
                                        ),
                                      ],
                                    ),
                                    SizedBox(
                                      width: 2.w,
                                    ),
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                            color: blackColor.withOpacity(0.6),
                                            border: Border.all(
                                                color: pinkColor, width: 1),
                                            borderRadius:
                                                const BorderRadius.only(
                                                    topRight:
                                                        Radius.circular(10),
                                                    bottomLeft:
                                                        Radius.circular(10),
                                                    bottomRight:
                                                        Radius.circular(10))),
                                        child: const CustomText(
                                          text:
                                              'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed mollis orci lectus, in fringilla felis finibus eu. Aliquam vel dolor semper, eleifend nibh quis, viverra risus.',
                                          textColor: whiteColor,
                                          fontWeight: FontWeight.w300,
                                          textSize: 9,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(
                                  height: 2.h,
                                ),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                            color: blackColor.withOpacity(0.6),
                                            border: Border.all(
                                                color: greenColor, width: 1),
                                            borderRadius:
                                                const BorderRadius.only(
                                                    topLeft:
                                                        Radius.circular(10),
                                                    bottomLeft:
                                                        Radius.circular(10),
                                                    bottomRight:
                                                        Radius.circular(10))),
                                        child: const CustomText(
                                          text:
                                              'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed mollis orci lectus, in fringilla felis finibus eu. Aliquam vel dolor semper, eleifend nibh quis, viverra risus.',
                                          textColor: whiteColor,
                                          fontWeight: FontWeight.w300,
                                          textSize: 9,
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 2.w,
                                    ),
                                    Column(
                                      children: [
                                        Image(
                                          image: const AssetImage(
                                              "assets/images/ic_user_placeholder.png"),
                                          height: 5.h,
                                        ),
                                        SizedBox(
                                          height: 0.5.h,
                                        ),
                                        const CustomText(
                                          text: '12 May',
                                          textColor: whiteColor,
                                          fontWeight: FontWeight.w400,
                                          textSize: 9,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            );
                          }),
                    ],
                  ),
                ),
              ),
              CustomTextField(
                controller: TextEditingController(),
                hintText: "Start a new chat",
                suffixIcon: "assets/images/ic_sent.png",
              )
            ],
          ),
        ),
      ),
    );
  }
}
