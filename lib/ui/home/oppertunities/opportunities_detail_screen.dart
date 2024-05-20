import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:sizer/sizer.dart';

import '../../../widgets/colors.dart';
import '../../../widgets/custom_widgets.dart';

class OpportunitiesDetailScreen extends StatefulWidget {
  const OpportunitiesDetailScreen({super.key});

  @override
  State<OpportunitiesDetailScreen> createState() =>
      _OpportunitiesDetailScreenState();
}

class _OpportunitiesDetailScreenState extends State<OpportunitiesDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: CustomWidgets.noAppBar(),
        backgroundColor: blackColor,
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
            padding: const EdgeInsets.all(15),
            child: Column(
              children: [
                Row(
                  children: [
                    InkWell(
                      onTap: () {
                       Navigator.pop(context);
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
                        image: const AssetImage(
                            "assets/images/ic_splash_logo.png"),
                        height: 5.h,
                      ),
                    ))
                  ],
                ),
                SizedBox(
                  height: 2.h,
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        SizedBox(
                          height: 7.h,
                          child: CustomButton(
                            onTap: () {},
                            color: Color(0xff00BFCD).withAlpha(80),
                            title: 'APPLIED',
                            textSize: 16,
                          ),
                        ),
                        SizedBox(
                          height: 2.h,
                        ),
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                              horizontal: 15, vertical: 15),
                          margin: EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                              border: Border.all(
                                  color: whiteColor.withAlpha(30), width: 1.5),
                              borderRadius: BorderRadius.circular(5)),
                          child: Column(
                            children: [
                              CustomText(
                                text: "Kentucky Derby",
                                textColor: whiteColor,
                                fontWeight: FontWeight.w400,
                              ),
                              CustomText(
                                text: "Client: Inspire",
                                textColor: whiteColor,
                                fontWeight: FontWeight.w400,
                                textSize: 11,
                              ),
                              CustomText(
                                text: "Crew Lead : AK Lamoza - 504.717.8252",
                                textColor: whiteColor,
                                fontWeight: FontWeight.w400,
                                textSize: 11,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 2.h,
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 10, vertical: 10),
                          margin: EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                              color: whiteColor.withAlpha(30),
                              border: Border.all(
                                  color: whiteColor.withAlpha(30),
                                  width: 1.5),
                              borderRadius: BorderRadius.circular(5)),
                          child: Row(
                            children: [
                              Expanded(
                                  child: CustomText(
                                    text: 'Start time',
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w300,
                                    textSize: 9,
                                  )),
                              Expanded(
                                  child: CustomText(
                                    text: '09:00 PM',
                                    textAlign: TextAlign.end,
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w300,
                                    textSize: 10,
                                  )),
                            ],
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 10, vertical: 10),
                          margin: EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                              color: whiteColor.withAlpha(30),
                              border: Border.all(
                                  color: whiteColor.withAlpha(30),
                                  width: 1.5),
                              borderRadius: BorderRadius.circular(5)),
                          child: Row(
                            children: [
                              Expanded(
                                  child: CustomText(
                                    text: 'End time',
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w300,
                                    textSize: 9,
                                  )),
                              Expanded(
                                  child: CustomText(
                                    text: '11:00 PM',
                                    textAlign: TextAlign.end,
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w300,
                                    textSize: 10,
                                  )),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 2.h,
                        ),
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                              horizontal: 10, vertical: 10),
                          margin: EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                              border: Border.all(
                                  color: whiteColor.withAlpha(30), width: 1.5),
                              borderRadius: BorderRadius.circular(5)),
                          child: Column(
                            children: [
                             // Start time, End time, complexity, attire, LP/WA, comment
                              Row(
                                children: [
                                  Expanded(
                                      child: CustomText(
                                        text: 'Complexity',
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w300,
                                        textSize: 9,
                                      )),
                                  Expanded(
                                      child: CustomText(
                                        text: '09:00 PM',
                                        textAlign: TextAlign.end,
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w300,
                                        textSize: 10,
                                      )),
                                ],
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              Row(
                                children: [
                                  Expanded(
                                      child: CustomText(
                                        text: 'Attire',
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w300,
                                        textSize: 9,
                                      )),
                                  Expanded(
                                      child: CustomText(
                                        text: '09:00 PM',
                                        textAlign: TextAlign.end,
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w300,
                                        textSize: 10,
                                      )),
                                ],
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              Row(
                                children: [
                                  Expanded(
                                      child: CustomText(
                                        text: 'LP/WA',
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w300,
                                        textSize: 9,
                                      )),
                                  Expanded(
                                      child: CustomText(
                                        text: '09:00 PM',
                                        textAlign: TextAlign.end,
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w300,
                                        textSize: 10,
                                      )),
                                ],
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              Row(
                                children: [
                                  Expanded(
                                      child: CustomText(
                                        text: 'Comment',
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w300,
                                        textSize: 9,
                                      )),
                                  Expanded(
                                      child: CustomText(
                                        text: '09:00 PM',
                                        textAlign: TextAlign.end,
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w300,
                                        textSize: 10,
                                      )),
                                ],
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 2.h,
                        ),
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: pinkColor.withAlpha(100),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Column(
                            children: [
                              CustomText(
                                text: 'Churchill Downs',
                                textColor: whiteColor,
                                fontWeight: FontWeight.w300,
                                textSize: 11,
                              ),
                              CustomText(
                                text: '700 Central Ave, Louisvilla, KY 40208',
                                textColor: whiteColor,
                                fontWeight: FontWeight.w300,
                                textSize: 10,
                              ),
                              SizedBox(
                                height: 2.h,
                              ),
                              Image(
                                  image: AssetImage("assets/images/ic_map.png"))
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 2.h,
                        ),
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: whiteColor,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Column(
                            children: [
                              CustomText(
                                text: 'Accept Opportunity',
                                textColor: pinkColor,
                              ),
                              SizedBox(
                                height: 2.h,
                              ),
                              Row(
                                children: [
                                  Expanded(
                                      child: SizedBox(
                                    height: 4.5.h,
                                    child: CustomButton(
                                      onTap: () {},
                                      color: greenColor,
                                      title: 'ACCEPT',
                                    ),
                                  )),
                                  SizedBox(
                                    width: 2.w,
                                  ),
                                  Expanded(
                                      child: SizedBox(
                                    height: 4.5.h,
                                    child: CustomButton(
                                      onTap: () {},
                                      color: pinkColor,
                                      title: 'DENY',
                                    ),
                                  ))
                                ],
                              )
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ));
  }
}
