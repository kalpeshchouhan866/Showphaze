import 'package:flutter/material.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:sizer/sizer.dart';

import '../../../widgets/colors.dart';
import '../../../widgets/custom_text.dart';
import '../../../widgets/custom_widgets.dart';

class AdminEventChatScreen extends StatefulWidget {
  const AdminEventChatScreen({super.key});

  @override
  State<AdminEventChatScreen> createState() => _AdminEventChatScreenState();
}

class _AdminEventChatScreenState extends State<AdminEventChatScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: Container(
        height: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: const AssetImage("assets/images/ic_loginbg.png"),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.7),
              BlendMode.darken,
            ),
          ),
        ),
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
                      CustomText(
                        text: "Messages",
                        textColor: whiteColor,
                        textSize: 16,
                      ),
                      SizedBox(
                        height: 2.h,
                      ),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 15, vertical: 15),
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                            border: Border.all(
                                color: whiteColor.withAlpha(30), width: 1.5),
                            borderRadius: BorderRadius.circular(5)),
                        child: Column(
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CustomText(
                                  text: "Position Name ",
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.w400,
                                  textSize: 14,
                                ),
                                CustomText(
                                  text: "(Event Name)",
                                  textColor: greenColor,
                                  fontWeight: FontWeight.w300,
                                  textSize: 14,
                                ),
                              ],
                            ),
                            CustomText(
                              text: "Client: Inspire",
                              textColor: whiteColor,
                              fontWeight: FontWeight.w400,
                              textSize: 11,
                            ),
                            CustomText(
                              text: "ShowPhaze Lead : Ed Love - 954.758.0219",
                              textColor: whiteColor,
                              fontWeight: FontWeight.w300,
                              textSize: 11,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 1.h,
                      ),
                      ListView.builder(
                          shrinkWrap: true,
                          itemCount: 2,
                          physics: NeverScrollableScrollPhysics(),
                          scrollDirection: Axis.vertical,
                          itemBuilder: (context, index) {
                            return Container(
                              margin: EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                  color: blackColor.withOpacity(0.6),
                                  border:
                                      Border.all(color: greenColor, width: 1),
                                  borderRadius: BorderRadius.circular(5)),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(
                                        left: 10.0, top: 10, right: 10),
                                    child: Row(
                                      children: [
                                        Image(
                                          image: AssetImage(
                                              "assets/images/ic_user_placeholder.png"),
                                          height: 5.h,
                                        ),
                                        SizedBox(
                                          width: 4.w,
                                        ),
                                        Expanded(
                                            child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            CustomText(
                                              text: 'Muhammad Asad',
                                              textColor: whiteColor,
                                              fontWeight: FontWeight.w500,
                                              textSize: 12,
                                            ),
                                            CustomText(
                                              text: '12 May, 2024 10:00 am',
                                              textColor: whiteColor,
                                              fontWeight: FontWeight.w400,
                                              textSize: 9,
                                            ),
                                          ],
                                        )),
                                        Icon(
                                          Icons.more_vert,
                                          color: whiteColor,
                                        )
                                      ],
                                    ),
                                  ),
                                  Divider(
                                    color: greenColor.withOpacity(.5),
                                    height: 3.h,
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        CustomText(
                                          text:
                                              'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed mollis orci lectus, in fringilla felis finibus eu.',
                                          textColor: whiteColor,
                                          fontWeight: FontWeight.w400,
                                          textSize: 10,
                                        ),
                                      ],
                                    ),
                                  ),
                                  index == 0
                                      ? Column(
                                          children: [
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 10),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  CustomText(
                                                    text:
                                                        '20 more messages from ABC, XYZ and 2 more...',
                                                    textColor: pinkColor,
                                                    fontWeight: FontWeight.w400,
                                                    underline: true,
                                                    textSize: 9,
                                                  ),
                                                  Divider(
                                                    color: greenColor
                                                        .withOpacity(.5),
                                                    height: 3.h,
                                                  ),
                                                  Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Image(
                                                        image: AssetImage(
                                                            "assets/images/ic_user_placeholder.png"),
                                                        height: 4.h,
                                                      ),
                                                      SizedBox(
                                                        width: 4.w,
                                                      ),
                                                      Expanded(
                                                          child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Row(
                                                            children: [
                                                              CustomText(
                                                                text:
                                                                    'Muhammad Asad  ',
                                                                textColor:
                                                                    whiteColor,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                                textSize: 12,
                                                              ),
                                                              CustomText(
                                                                text:
                                                                    ' 12 May, 2024',
                                                                textColor:
                                                                    whiteColor,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                                textSize: 9,
                                                              ),
                                                            ],
                                                          ),
                                                          CustomText(
                                                            text:
                                                                'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed mollis orci lectus, in fringilla felis finibus eu.',
                                                            textColor:
                                                                whiteColor,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                            textSize: 10,
                                                          ),
                                                          CustomText(
                                                            text: 'See More',
                                                            textColor:
                                                                pinkColor,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                            underline: true,
                                                            textSize: 9,
                                                          ),
                                                        ],
                                                      )),
                                                      Icon(
                                                        Icons.more_vert,
                                                        color: whiteColor,
                                                      )
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        )
                                      : Container(),
                                  Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: Row(
                                      children: [
                                        Image(
                                          image: AssetImage(
                                              'assets/images/ic_reply.png'),
                                          height: 3.h,
                                        ),
                                        CustomText(
                                          text: '  Reply',
                                          textColor: whiteColor,
                                          fontWeight: FontWeight.w400,
                                          textSize: 10,
                                        ),
                                      ],
                                    ),
                                  )
                                ],
                              ),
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
