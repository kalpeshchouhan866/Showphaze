import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class ScheduleDetailScreen extends StatefulWidget {
  const ScheduleDetailScreen({super.key});

  @override
  State<ScheduleDetailScreen> createState() => _ScheduleDetailScreenState();
}

class _ScheduleDetailScreenState extends State<ScheduleDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  @override
  void initState() {
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      setState(() {});
    });
    super.initState();
  }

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
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Column(
            children: [
              CommonToolBar(),
              SizedBox(
                height: 1.5.h,
              ),
              Container(
                height: 5.5.h,
                decoration: BoxDecoration(
                    border: Border.all(color: pinkColor, width: 2),
                    borderRadius: BorderRadius.circular(5)),
                child: TabBar(
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelStyle: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        fontFamily: "Kanit"),
                    dividerColor: Colors.transparent,
                    indicator: const BoxDecoration(
                      color: pinkColor,
                    ),
                    labelColor: whiteColor,
                    unselectedLabelColor: whiteColor,
                    controller: tabController,
                    tabs: const [
                      Tab(
                        text: 'Event Details',
                      ),
                      Tab(
                        text: 'Event Logs',
                      ),
                    ]),
              ),
              SizedBox(
                height: 2.h,
              ),
              Expanded(
                  child: TabBarView(
                      physics: NeverScrollableScrollPhysics(),
                      controller: tabController,
                      children: [
                        SingleChildScrollView(
                          child: Column(
                            children: [
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.symmetric(
                                    horizontal: 15, vertical: 15),
                                margin: EdgeInsets.only(bottom: 10),
                                decoration: BoxDecoration(
                                    border: Border.all(
                                        color: whiteColor.withAlpha(30),
                                        width: 1.5),
                                    borderRadius: BorderRadius.circular(5)),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        CustomText(
                                          text: "Position Name ",
                                          textColor: whiteColor,
                                          fontWeight: FontWeight.w500,
                                        ),
                                        CustomText(
                                          text: "(Event Name)",
                                          textColor: greenColor,
                                          fontWeight: FontWeight.w300,
                                        ),
                                      ],
                                    ),
                                    CustomText(
                                      text: "Client: Axis AV",
                                      textColor: whiteColor,
                                      fontWeight: FontWeight.w400,
                                      textSize: 11,
                                    ),
                                    CustomText(
                                      text:
                                      "ShowPhaze Lead : Ed Love - 954.758.0219",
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
                                decoration: BoxDecoration(
                                    border: Border.all(color: pinkColor),
                                    borderRadius: BorderRadius.circular(6)),
                                padding: EdgeInsets.all(15),
                                child: Column(
                                  children: [
                                    CustomText(
                                      text: 'Jan 14, 2024 12:00 pm - 2:30 pm',
                                      textAlign: TextAlign.end,
                                      textColor: whiteColor,
                                      fontWeight: FontWeight.w400,
                                      textSize: 12,
                                    ),
                                    Divider(
                                      color: pinkColor,
                                      height: 3.h,
                                    ),
                                    Row(
                                      children: [
                                        Expanded(
                                          flex: 2,
                                          child: Row(
                                            children: [
                                              CustomText(
                                                text: "Complexity: ",
                                                textColor: pinkColor,
                                                textSize: 11,
                                                fontWeight: FontWeight.w400,
                                              ),
                                              CustomText(
                                                text: "Medium",
                                                textColor: whiteColor,
                                                textSize: 11,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ],
                                          ),
                                        ),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.end,
                                          children: [
                                            CustomText(
                                              text: "Attire: ",
                                              textColor: pinkColor,
                                              textSize: 11,
                                              fontWeight: FontWeight.w400,
                                            ),
                                            CustomText(
                                              text: "AV Black",
                                              textColor: whiteColor,
                                              textSize: 11,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ],
                                        ),
                                        Expanded(
                                          child: Row(
                                            mainAxisAlignment:
                                            MainAxisAlignment.end,
                                            children: [
                                              CustomText(
                                                text: "Info: ",
                                                textColor: pinkColor,
                                                textSize: 11,
                                                fontWeight: FontWeight.w400,
                                              ),
                                              CustomText(
                                                text: "LP",
                                                textColor: whiteColor,
                                                textSize: 11,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    Divider(
                                      color: pinkColor,
                                      height: 3.h,
                                    ),
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        CustomText(
                                          text: "Comments: ",
                                          textColor: pinkColor,
                                          textSize: 11,
                                          fontWeight: FontWeight.w400,
                                        ),
                                        Expanded(
                                          child: CustomText(
                                            text:
                                            "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Phasellus sed libero sit amet urna hendrerit sollicitudin.",
                                            textColor: whiteColor,
                                            textSize: 11,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Divider(
                                      color: pinkColor,
                                      height: 3.h,
                                    ),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Row(
                                            children: [
                                              CustomText(
                                                text: "Actual Start: ",
                                                textColor: greenColor,
                                                textSize: 11,
                                                fontWeight: FontWeight.w400,
                                              ),
                                              CustomText(
                                                text: "12:00 pm",
                                                textColor: whiteColor,
                                                textSize: 11,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ],
                                          ),
                                        ),
                                        Expanded(
                                          child: Row(
                                            children: [
                                              CustomText(
                                                text: "Actual End: ",
                                                textColor: greenColor,
                                                textSize: 11,
                                                fontWeight: FontWeight.w400,
                                              ),
                                              CustomText(
                                                text: "12:00 pm",
                                                textColor: whiteColor,
                                                textSize: 11,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    Divider(
                                      color: pinkColor,
                                      height: 3.h,
                                    ),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Row(
                                            children: [
                                              CustomText(
                                                text: "OT: ",
                                                textColor: pinkColor,
                                                textSize: 11,
                                                fontWeight: FontWeight.w400,
                                              ),
                                              CustomText(
                                                text: "1 Hour",
                                                textColor: whiteColor,
                                                textSize: 11,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ],
                                          ),
                                        ),
                                        Expanded(
                                          child: Row(
                                            mainAxisAlignment:
                                            MainAxisAlignment.end,
                                            children: [
                                              CustomText(
                                                text: "DT: ",
                                                textColor: pinkColor,
                                                textSize: 11,
                                                fontWeight: FontWeight.w400,
                                              ),
                                              CustomText(
                                                text: "4 Hours",
                                                textColor: whiteColor,
                                                textSize: 11,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ],
                                          ),
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: Row(
                                            mainAxisAlignment:
                                            MainAxisAlignment.end,
                                            children: [
                                              CustomText(
                                                text: "Meal Penalty: ",
                                                textColor: pinkColor,
                                                textSize: 11,
                                                fontWeight: FontWeight.w400,
                                              ),
                                              CustomText(
                                                text: "Yes",
                                                textColor: whiteColor,
                                                textSize: 11,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    Divider(
                                      color: pinkColor,
                                      height: 3.h,
                                    ),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Row(
                                            children: [
                                              CustomText(
                                                text: "1st Break: ",
                                                textColor: pinkColor,
                                                textSize: 11,
                                                fontWeight: FontWeight.w400,
                                              ),
                                              CustomText(
                                                text: "10:00 am",
                                                textColor: whiteColor,
                                                textSize: 11,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ],
                                          ),
                                        ),
                                        Expanded(
                                          child: Row(
                                            children: [
                                              CustomText(
                                                text: "In: ",
                                                textColor: pinkColor,
                                                textSize: 11,
                                                fontWeight: FontWeight.w400,
                                              ),
                                              CustomText(
                                                text: "10:30 am",
                                                textColor: whiteColor,
                                                textSize: 11,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    Divider(
                                      color: pinkColor,
                                      height: 3.h,
                                    ),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Row(
                                            children: [
                                              CustomText(
                                                text: "2st Break: ",
                                                textColor: pinkColor,
                                                textSize: 11,
                                                fontWeight: FontWeight.w400,
                                              ),
                                              CustomText(
                                                text: "10:00 am",
                                                textColor: whiteColor,
                                                textSize: 11,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ],
                                          ),
                                        ),
                                        Expanded(
                                          child: Row(
                                            children: [
                                              CustomText(
                                                text: "In: ",
                                                textColor: pinkColor,
                                                textSize: 11,
                                                fontWeight: FontWeight.w400,
                                              ),
                                              CustomText(
                                                text: "10:30 am",
                                                textColor: whiteColor,
                                                textSize: 11,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    Divider(
                                      color: pinkColor,
                                      height: 3.h,
                                    ),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Row(
                                            children: [
                                              CustomText(
                                                text: "Notes: ",
                                                textColor: greenColor,
                                                textSize: 11,
                                                fontWeight: FontWeight.w400,
                                              ),
                                              CustomText(
                                                text: "Lorem ipsum dolor sit",
                                                textColor: whiteColor,
                                                textSize: 11,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ],
                                          ),
                                        ),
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
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        children: [
                                          CustomText(
                                            text: 'Churchill Downs',
                                            textColor: whiteColor,
                                            fontWeight: FontWeight.w300,
                                            textSize: 9,
                                          ),
                                          CustomText(
                                            text:
                                            '700 Central Ave, Louisvilla, KY 40208',
                                            textColor: whiteColor,
                                            textAlign: TextAlign.center,
                                            fontWeight: FontWeight.w300,
                                            textSize: 9,
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      width: 2.w,
                                    ),
                                    Expanded(
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(6),
                                          child: Image(
                                              height: 10.h,
                                              width: 18.h,
                                              fit: BoxFit.cover,
                                              image: AssetImage(
                                                  "assets/images/ic_map.png")),
                                        ))
                                  ],
                                ),
                              ),
                              SizedBox(
                                height: 2.h,
                              ),
                              Row(
                                children: [
                                  Expanded(
                                    child: CustomButton(
                                        onTap: () {
                                          Get.toNamed(Routes.scheduleSowScreen);
                                        },
                                        color: nameColor,
                                        title: "View SOW"),
                                  ),
                                  SizedBox(width: 2.w),
                                  Expanded(
                                    child: CustomButton(
                                        onTap: () {},
                                        color: redColor,
                                        title: "Report Issue"),
                                  ),
                                ],
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              CustomButton(
                                  onTap: () {}, color: nameColor, title: "View PO")
                            ],
                          ),
                        ),
                        ListView.builder(
                            shrinkWrap: true,
                            itemCount: 8,
                            itemBuilder: (context, index) {
                              return InkWell(
                                onTap: () {
                                  Get.toNamed(Routes.reportIssueScreen);
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 15, vertical: 15),
                                  margin: EdgeInsets.only(bottom: 10),
                                  decoration: BoxDecoration(
                                      color: index.isEven
                                          ? whiteColor.withAlpha(30)
                                          : Colors.transparent,
                                      border: Border.all(
                                          color: whiteColor.withAlpha(30),
                                          width: 1.5),
                                      borderRadius: BorderRadius.circular(5)),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      CustomText(
                                        text: 'Log Title Here',
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w300,
                                        textSize: 10,
                                      ),
                                      CustomText(
                                        text:
                                        "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Phasellus sed libero sit amet urna hendrerit sollicitudin.",
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w300,
                                        textSize: 9,
                                      ),
                                      SizedBox(height: 1.h,),
                                      Row(
                                        children: [
                                          CustomText(
                                            text: 'Muhammad Asad',
                                            textColor: greenColor,
                                            fontWeight: FontWeight.w300,
                                            textSize: 8,
                                          ),
                                          Expanded(
                                            child: Row(
                                              crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                              mainAxisAlignment: MainAxisAlignment.end,
                                              children: [
                                                CustomText(
                                                  text: 'Activity Time:  ',
                                                  textColor: whiteColor.withAlpha(90),
                                                  fontWeight: FontWeight.w300,
                                                  textSize: 9,
                                                ),
                                                CustomText(
                                                  text: '10:12 am jan 20, 2024',
                                                  textAlign: TextAlign.end,
                                                  textColor: whiteColor,
                                                  fontWeight: FontWeight.w300,
                                                  textSize: 9,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                              );
                            })
                      ]))
            ],
          ),
        ),
      ),
    );
  }
}
