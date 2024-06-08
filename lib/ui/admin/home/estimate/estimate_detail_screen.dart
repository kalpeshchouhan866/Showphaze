import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_dropdown.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../../../widgets/colors.dart';
import '../../../../widgets/custom_button.dart';
import '../../../../widgets/custom_storke_btn.dart';
import '../../../../widgets/custom_text_field.dart';

class EstimateDetailScreen extends StatefulWidget {
  const EstimateDetailScreen({super.key});

  @override
  State<EstimateDetailScreen> createState() => _EstimateDetailScreenState();
}

class _EstimateDetailScreenState extends State<EstimateDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  @override
  void initState() {
    tabController = TabController(length: 3, vsync: this);
    tabController.addListener(() {
      setState(() {});
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomWidgets.noAppBar(),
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
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Column(
            children: [
              CommonToolBar(),
              SizedBox(
                height: 2.h,
              ),
              Expanded(
                child: Column(
                  children: [
                    Container(
                      height: 5.5.h,
                      decoration: BoxDecoration(
                          border: Border.all(color: pinkColor, width: 2),
                          borderRadius: BorderRadius.circular(5)),
                      child: TabBar(
                          indicatorSize: TabBarIndicatorSize.tab,
                          labelStyle: TextStyle(
                              fontSize: isTab() ? 8.sp : 12.sp,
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
                              text: 'Estimate',
                            ),
                            Tab(
                              text: 'Event Log ',
                            ),
                          ]),
                    ),
                    SizedBox(
                      height: 2.h,
                    ),
                    Expanded(
                        child: TabBarView(
                            physics: const NeverScrollableScrollPhysics(),
                            controller: tabController,
                            children: [
                          pageEventDetail(),
                          pageEstimateDetail(),
                          ListView.builder(
                              shrinkWrap: true,
                              itemCount: 8,
                              itemBuilder: (context, index) {
                                return InkWell(
                                  onTap: () {
                                    // Get.toNamed(Routes.reportIssueScreen);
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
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
                                        SizedBox(
                                          height: 1.h,
                                        ),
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
                                                mainAxisAlignment:
                                                    MainAxisAlignment.end,
                                                children: [
                                                  CustomText(
                                                    text: 'Activity Time:  ',
                                                    textColor: whiteColor
                                                        .withAlpha(90),
                                                    fontWeight: FontWeight.w300,
                                                    textSize: 9,
                                                  ),
                                                  CustomText(
                                                    text:
                                                        '10:12 am jan 20, 2024',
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
                              }),
                        ]))
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  pageEventDetail() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomDropdownButton(
              selectedValue: "Search Coordinator",
              heading: "Assign Coordinator",
              items: ["Assign Coordinator1", "Assign Coordinator2"],
              onChanged: (value) {}),
          SizedBox(
            height: 1.h,
          ),
          CustomText(
            text: "Event Information",
            textColor: whiteColor,
            textSize: 15,
          ),
          SizedBox(
            height: 0.5.h,
          ),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
                border: Border.all(color: pinkColor),
                borderRadius: BorderRadius.circular(5)),
            padding: EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  text: "Event Name:",
                  textColor: pinkColor,
                  textSize: 11,
                ),
                CustomText(
                  text: "Something",
                  textColor: whiteColor,
                  textSize: 12,
                ),
                SizedBox(
                  height: 0.5.h,
                ),
                CustomText(
                  text: "Venue Address: ",
                  textColor: pinkColor,
                  textSize: 11,
                ),
                CustomText(
                  text: "Some Location 12,  Name Here, City, State.",
                  textColor: whiteColor,
                  textSize: 12,
                ),
                SizedBox(
                  height: 0.5.h,
                ),
                Row(
                  children: [
                    Expanded(
                        child: Row(
                      children: [
                        CustomText(
                          text: "Date Start: ",
                          textColor: pinkColor,
                          textSize: 11,
                        ),
                        CustomText(
                          text: "12-12-2023",
                          textColor: whiteColor,
                          textSize: 12,
                        ),
                      ],
                    )),
                    Expanded(
                        child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        CustomText(
                          text: "Date Ends: ",
                          textColor: pinkColor,
                          textSize: 11,
                        ),
                        CustomText(
                          text: "12-12-2023",
                          textColor: whiteColor,
                          textSize: 12,
                        ),
                      ],
                    ))
                  ],
                )
              ],
            ),
          ),
          SizedBox(
            height: 1.h,
          ),
          CustomText(
            text: "Contact Information",
            textColor: whiteColor,
            textSize: 15,
          ),
          SizedBox(
            height: 0.5.h,
          ),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
                border: Border.all(color: pinkColor),
                borderRadius: BorderRadius.circular(5)),
            padding: EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: CustomText(
                        text: "Full Name:",
                        textColor: pinkColor,
                        textSize: 11,
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          CustomText(
                            text: "Full Name: ",
                            textColor: pinkColor,
                            textSize: 11,
                          ),
                          CustomText(
                            text: "1234562023",
                            textColor: whiteColor,
                            textSize: 12,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: CustomText(
                        text: "Something",
                        textColor: whiteColor,
                        textSize: 12,
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          CustomText(
                            text: "Email: ",
                            textColor: pinkColor,
                            textSize: 11,
                          ),
                          CustomText(
                            text: "abc@abc.com",
                            textColor: whiteColor,
                            textSize: 12,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 0.5.h,
                ),
                Row(
                  children: [
                    Expanded(
                      child: CustomText(
                        text: "Location: ",
                        textColor: pinkColor,
                        textSize: 11,
                      ),
                    ),
                    Expanded(
                      child: CustomText(
                        text: "Company Name: ",
                        textColor: pinkColor,
                        textSize: 11,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: CustomText(
                        text: "Some Location 12,  Name Here, City, State.",
                        textColor: whiteColor,
                        textSize: 12,
                      ),
                    ),
                    Expanded(
                      child: CustomText(
                        text: "Company Name Private Limited",
                        textColor: whiteColor,
                        textSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(
            height: 1.h,
          ),
          Center(
            child: CustomText(
              text: "Sessions",
              textColor: whiteColor,
              textSize: 15,
            ),
          ),
          SizedBox(
            height: 0.5.h,
          ),
          ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: 3,
              itemBuilder: (context, index) {
                return InkWell(
                  onTap: () {
                    Get.toNamed(Routes.adminPositionScreen);
                  },
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(15),
                    margin: EdgeInsets.only(bottom: 15),
                    decoration: BoxDecoration(
                        border: Border.all(color: pinkColor),
                        borderRadius: BorderRadius.circular(5)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CustomText(
                              text: "Meeting Room 1",
                              textColor: whiteColor,
                              textSize: 13,
                            ),
                            SizedBox(
                              width: 2.w,
                            ),
                            Image(
                              image: AssetImage("assets/images/ic_star.png"),
                              height: 2.h,
                            ),
                            SizedBox(
                              width: 2.w,
                            ),
                            CustomText(
                              text: "12 Positions",
                              textColor: pinkColor,
                              fontWeight: FontWeight.w300,
                              textSize: 12,
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        CustomText(
                          text:
                              "Start from 12 Jan, 2023 - Ends at 15 Jan, 2023",
                          textColor: whiteColor,
                          fontWeight: FontWeight.w300,
                          textSize: 10,
                        ),
                        SizedBox(
                          height: 1.5.h,
                        ),
                        Row(
                          children: [
                            InkWell(
                              onTap: () {
                                _showEditDialog();
                              },
                              child: Image(
                                image: AssetImage(
                                    "assets/images/ic_edit_admin.png"),
                                height: 4.25.h,
                              ),
                            ),
                            SizedBox(
                              width: 4.w,
                            ),
                            InkWell(
                              onTap: () {
                                _showDialog();
                              },
                              child: Image(
                                image: AssetImage(
                                    "assets/images/ic_delete_admin.png"),
                                height: 4.2.h,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              })
        ],
      ),
    );
  }

  pageEstimateDetail() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomDropdownButton(
              selectedValue: "Search Coordinator",
              heading: "Assign Coordinator",
              items: ["Assign Coordinator1", "Assign Coordinator2"],
              onChanged: (value) {}),
          SizedBox(
            height: 1.h,
          ),
          CustomText(
            text: "Contact Information",
            textColor: whiteColor,
            textSize: 15,
          ),
          SizedBox(
            height: 0.5.h,
          ),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
                border: Border.all(color: pinkColor),
                borderRadius: BorderRadius.circular(5)),
            padding: EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          CustomText(
                            text: "First Name: ",
                            textColor: pinkColor,
                            textSize: 11,
                          ),
                          CustomText(
                            text: "Abc",
                            textColor: whiteColor,
                            textSize: 11,
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          CustomText(
                            text: "Last Name: ",
                            textColor: pinkColor,
                            textSize: 11,
                          ),
                          CustomText(
                            text: "Abc",
                            textColor: whiteColor,
                            textSize: 11,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Divider(
                  color: pinkColor,
                  height: 20,
                ),
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          CustomText(
                            text: "Phone: ",
                            textColor: pinkColor,
                            textSize: 11,
                          ),
                          CustomText(
                            text: "9876543210",
                            textColor: whiteColor,
                            textSize: 11,
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          CustomText(
                            text: "Emails: ",
                            textColor: pinkColor,
                            textSize: 11,
                          ),
                          CustomText(
                            text: "abc@abc.com",
                            textColor: whiteColor,
                            textSize: 11,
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
            height: 1.h,
          ),
          CustomText(
            text: "Sessions",
            textColor: whiteColor,
            textSize: 15,
          ),
          SizedBox(
            height: 0.5.h,
          ),
          ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: 2,
              itemBuilder: (context, index) {
                return InkWell(
                  onTap: () {
                    Get.toNamed(Routes.adminPositionScreen);
                  },
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(10),
                    margin: EdgeInsets.only(bottom: 15),
                    decoration: BoxDecoration(
                        border: Border.all(color: pinkColor),
                        borderRadius: BorderRadius.circular(5)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CustomText(
                              text: "Meeting Room 1",
                              textColor: whiteColor,
                              textSize: 13,
                            ),
                            SizedBox(
                              width: 2.w,
                            ),
                            Image(
                              image: AssetImage("assets/images/ic_star.png"),
                              height: 2.h,
                            ),
                            SizedBox(
                              width: 2.w,
                            ),
                            CustomText(
                              text: "12 Positions",
                              textColor: pinkColor,
                              fontWeight: FontWeight.w300,
                              textSize: 12,
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        CustomText(
                          text:
                              "Start from 12 Jan, 2023 - Ends at 15 Jan, 2023",
                          textColor: whiteColor,
                          fontWeight: FontWeight.w300,
                          textSize: 10,
                        ),
                        SizedBox(
                          height: 1.5.h,
                        ),
                        Row(
                          children: [
                            InkWell(
                              onTap: () {
                                _showEditDialog();
                              },
                              child: Image(
                                image: AssetImage(
                                    "assets/images/ic_edit_admin.png"),
                                height: 4.25.h,
                              ),
                            ),
                            SizedBox(
                              width: 4.w,
                            ),
                            InkWell(
                              onTap: () {
                                _showDialog();
                              },
                              child: Image(
                                image: AssetImage(
                                    "assets/images/ic_delete_admin.png"),
                                height: 4.2.h,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
          CustomText(
            text: "Terms",
            textColor: whiteColor,
            textSize: 15,
          ),
          SizedBox(
            height: 0.5.h,
          ),
          Container(
              width: double.infinity,
              padding: EdgeInsets.all(10),
              margin: EdgeInsets.only(bottom: 15),
              decoration: BoxDecoration(
                  border: Border.all(color: pinkColor),
                  borderRadius: BorderRadius.circular(5)),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              CustomText(
                                text: "Half day hours: ",
                                textColor: pinkColor,
                                textSize: 10,
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  border: Border.all(color: pinkColor),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                padding: EdgeInsets.symmetric(horizontal: 5),
                                height: 4.h,
                                width: 18.w,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    CustomText(
                                      text: "0",
                                      textColor: whiteColor,
                                      textSize: 12,
                                    ),
                                    CustomText(
                                      text: "hours",
                                      textColor: whiteColor.withAlpha(90),
                                      fontWeight: FontWeight.w300,
                                      textSize: 12,
                                    ),
                                  ],
                                ),
                              )
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 1.w,
                        ),
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              CustomText(
                                text: "Full day hours: ",
                                textColor: pinkColor,
                                textSize: 10,
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  border: Border.all(color: pinkColor),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                padding: EdgeInsets.symmetric(horizontal: 5),
                                height: 4.h,
                                width: 18.w,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    CustomText(
                                      text: "0",
                                      textColor: whiteColor,
                                      textSize: 12,
                                    ),
                                    CustomText(
                                      text: "hours",
                                      textColor: whiteColor.withAlpha(90),
                                      fontWeight: FontWeight.w300,
                                      textSize: 12,
                                    ),
                                  ],
                                ),
                              )
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              CustomText(
                                text: "Overtime hours\n(after full day):",
                                textColor: pinkColor,
                                textSize: 10,
                              ),
                              SizedBox(
                                width: 1.w,
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  border: Border.all(color: pinkColor),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                padding: EdgeInsets.symmetric(horizontal: 5),
                                height: 4.h,
                                width: 18.w,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    CustomText(
                                      text: "0",
                                      textColor: whiteColor,
                                      textSize: 12,
                                    ),
                                    CustomText(
                                      text: "hours",
                                      textColor: whiteColor.withAlpha(90),
                                      fontWeight: FontWeight.w300,
                                      textSize: 12,
                                    ),
                                  ],
                                ),
                              )
                            ],
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: CustomText(
                              text:
                                  "Note: Rest of the hours will be double time hours",
                              textColor: whiteColor,
                              textAlign: TextAlign.center,
                              textSize: 10,
                            ),
                          ),
                        )
                      ],
                    )
                  ])),
          CustomText(
            text: "Total",
            textColor: whiteColor,
            textSize: 15,
          ),
          SizedBox(
            height: 0.5.h,
          ),
          Container(
              width: double.infinity,
              padding: EdgeInsets.all(10),
              margin: EdgeInsets.only(bottom: 15),
              decoration: BoxDecoration(
                  border: Border.all(color: pinkColor),
                  borderRadius: BorderRadius.circular(5)),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: CustomText(
                            text: "s1(sub total):",
                            textColor: pinkColor,
                            textAlign: TextAlign.end,
                            textSize: 10,
                          ),
                        ),
                        SizedBox(
                          width: 1.w,
                        ),
                        Expanded(
                          child: CustomText(
                            text: "+\$ 100.00",
                            textColor: whiteColor,
                            textAlign: TextAlign.end,
                            textSize: 10,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: CustomText(
                            text: "s2(sub total):",
                            textColor: pinkColor,
                            textAlign: TextAlign.end,
                            textSize: 10,
                          ),
                        ),
                        SizedBox(
                          width: 1.w,
                        ),
                        Expanded(
                          child: CustomText(
                            text: "+\$ 100.00",
                            textColor: whiteColor,
                            textAlign: TextAlign.end,
                            textSize: 10,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: CustomText(
                            text: "Total:",
                            textColor: pinkColor,
                            textAlign: TextAlign.end,
                            textSize: 10,
                          ),
                        ),
                        SizedBox(
                          width: 1.w,
                        ),
                        Expanded(
                          child: CustomText(
                            text: "+\$ 200.00",
                            textColor: whiteColor,
                            textAlign: TextAlign.end,
                            textSize: 10,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              CustomText(
                                text: "Tax Name: ",
                                textColor: pinkColor,
                                textSize: 10,
                              ),
                              SizedBox(
                                width: 1.w,
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  border: Border.all(color: pinkColor),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                padding: EdgeInsets.symmetric(horizontal: 5),
                                height: 4.h,
                                width: 18.w,
                                child: Center(
                                  child: CustomText(
                                    text: "Tax",
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w300,
                                    textSize: 12,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 1.w,
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  border: Border.all(color: pinkColor),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                padding: EdgeInsets.symmetric(horizontal: 5),
                                height: 4.h,
                                width: 18.w,
                                child: Center(
                                  child: CustomText(
                                    text: "% 0.00",
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w300,
                                    textSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Center(
                          child: CustomText(
                            text: "\$ 00.00",
                            textColor: whiteColor,
                            textAlign: TextAlign.center,
                            textSize: 10,
                          ),
                        )
                      ],
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: CustomText(
                            text: "Grand Total:",
                            textColor: pinkColor,
                            textAlign: TextAlign.end,
                            textSize: 15,
                          ),
                        ),
                        SizedBox(
                          width: 1.w,
                        ),
                        Expanded(
                          child: CustomText(
                            text: "+\$ 200.00",
                            textColor: whiteColor,
                            textAlign: TextAlign.end,
                            textSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ])),
          SizedBox(
            height: 1.h,
          ),
          CustomButton(onTap: () {}, color: nameColor, title: "Submit"),
          SizedBox(
            height: 1.h,
          ),
          CustomStrokeBtn(
              onTap: () {
                Get.toNamed(Routes.viewCommentsScreen);
              },
              title: "View Comments"),
          SizedBox(
            height: 1.h,
          ),
        ],
      ),
    );
  }

  void _showDialog() {
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          height: 24.h,
          margin: EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: EdgeInsets.all(15),
          child: Column(
            children: [
              CustomText(
                text: "Delete",
                textColor: whiteColor,
              ),
              SizedBox(
                height: 2.h,
              ),
              CustomText(
                text: "Are you sure you want to delete this position?",
                textColor: whiteColor,
                textAlign: TextAlign.center,
                textSize: 12,
              ),
              SizedBox(
                height: 2.5.h,
              ),
              Row(
                children: [
                  Expanded(
                      child: CustomButton(
                          onTap: () {}, color: redColor, title: "Delete")),
                  SizedBox(
                    width: 4.w,
                  ),
                  Expanded(
                      child: CustomStrokeBtn(onTap: () {}, title: "Cancel"))
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  void _showEditDialog() {
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          height: 66.h,
          margin: EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: CustomText(
                  text: "Edit Session",
                  textColor: whiteColor,
                  textSize: 15,
                ),
              ),
              SizedBox(
                height: 1.h,
              ),
              CustomTextField(
                controller: TextEditingController(),
                hintText: "Type here",
                heading: "Session name",
              ),
              SizedBox(
                height: 0.5.h,
              ),
              Row(
                children: [
                  Expanded(
                      child: CustomTextField(
                          controller: TextEditingController(),
                          heading: "Session Start",
                          hintText: "Select Date",
                          suffixIcon: "assets/images/ic_calender.png")),
                  SizedBox(
                    width: 3.w,
                  ),
                  Expanded(
                      child: CustomTextField(
                          controller: TextEditingController(),
                          heading: "Session End",
                          hintText: "Select Date",
                          suffixIcon: "assets/images/ic_calender.png")),
                ],
              ),
              SizedBox(
                height: 0.5.h,
              ),
              CustomTextField(
                controller: TextEditingController(),
                heading: "Session Point Of Contact",
                hintText: "Type here",
                textInputAction: TextInputAction.next,
                maxLength: 10,
              ),
              SizedBox(
                height: 0.5.h,
              ),
              CustomTextField(
                controller: TextEditingController(),
                heading: "Contact Phone",
                hintText: "Type here",
                textInputAction: TextInputAction.next,
                maxLength: 10,
              ),
              SizedBox(
                height: 0.5.h,
              ),
              CustomTextField(
                controller: TextEditingController(),
                heading: "Session Check-In Location",
                hintText: "Type here",
                textInputAction: TextInputAction.next,
                maxLength: 10,
              ),
              SizedBox(
                height: 2.h,
              ),
              SizedBox(
                height: 5.h,
                child: Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        onTap: () {},
                        color: pinkColor,
                        title: 'Edit',
                      ),
                    ),
                    SizedBox(
                      width: 2.w,
                    ),
                    Expanded(
                        child: CustomStrokeBtn(
                      onTap: () {},
                      title: 'Cancel',
                    ))
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
