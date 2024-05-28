import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../../../widgets/custom_dropdown.dart';
import '../../../../widgets/custom_text_field.dart';

class ClientSessionInfoScreen extends StatefulWidget {
  const ClientSessionInfoScreen({super.key});

  @override
  State<ClientSessionInfoScreen> createState() =>
      _ClientSessionInfoScreenState();
}

class _ClientSessionInfoScreenState extends State<ClientSessionInfoScreen>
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
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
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
                              fontSize: 10.sp,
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
                              text: 'Event Information',
                            ),
                            Tab(
                              text: 'Event Logs',
                            ),
                          ]),
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    Expanded(
                        child: TabBarView(
                            physics: const NeverScrollableScrollPhysics(),
                            controller: tabController,
                            children: [
                          Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CustomText(
                                    text: "Event Name ",
                                    textColor: whiteColor,
                                  ),
                                  CustomText(
                                    text: " (Session Name)",
                                    fontWeight: FontWeight.w300,
                                    textColor: greenColor,
                                  )
                                ],
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              ListView.builder(
                                  physics: const NeverScrollableScrollPhysics(),
                                  shrinkWrap: true,
                                  itemCount: 3,
                                  itemBuilder: (context, index) {
                                    return Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(10),
                                      margin: const EdgeInsets.only(bottom: 8),
                                      decoration: BoxDecoration(
                                          border: Border.all(color: whiteColor),
                                          borderRadius:
                                              BorderRadius.circular(5)),
                                      child: Column(
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                  child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  CustomText(
                                                    text: "Position Name",
                                                    textColor: whiteColor,
                                                    textSize: 10,
                                                  ),
                                                  CustomText(
                                                    text:
                                                        "Jan 14, 2024 12:00 pm - 2:30 pm",
                                                    textColor: whiteColor,
                                                    textSize: 8,
                                                  )
                                                ],
                                              )),
                                              Expanded(
                                                  child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.end,
                                                children: [
                                                  Column(
                                                    children: [
                                                      Row(
                                                        children: [
                                                          CustomText(
                                                            text:
                                                                "Complexity:: ",
                                                            textColor:
                                                                whiteColor
                                                                    .withAlpha(
                                                                        90),
                                                            textSize: 8,
                                                          ),
                                                          CustomText(
                                                            text: "Medium",
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 8,
                                                          )
                                                        ],
                                                      ),
                                                      Row(
                                                        children: [
                                                          CustomText(
                                                            text: "Attire: ",
                                                            textColor:
                                                                whiteColor
                                                                    .withAlpha(
                                                                        90),
                                                            textSize: 8,
                                                          ),
                                                          CustomText(
                                                            text: "AV Black",
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 8,
                                                          )
                                                        ],
                                                      ),
                                                      Row(
                                                        children: [
                                                          CustomText(
                                                            text: "Info: ",
                                                            textColor:
                                                                whiteColor
                                                                    .withAlpha(
                                                                        90),
                                                            textSize: 8,
                                                          ),
                                                          CustomText(
                                                            text: "LP",
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 8,
                                                          )
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                  SizedBox(
                                                    width: 2.w,
                                                  ),
                                                  Image(
                                                    image: const AssetImage(
                                                        'assets/images/ic_arrow_down.png'),
                                                    height: 3.h,
                                                  )
                                                ],
                                              )),
                                            ],
                                          ),
                                          index != 0
                                              ? Container()
                                              : Column(
                                                  children: [
                                                    Divider(
                                                      color: pinkColor,
                                                      height: 2.h,
                                                    ),
                                                    Row(
                                                      children: [
                                                        Expanded(
                                                          child: Row(
                                                            children: [
                                                              CustomText(
                                                                text:
                                                                    "Actual Start: ",
                                                                textColor:
                                                                    whiteColor,
                                                                textSize: 10,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                              ),
                                                              CustomText(
                                                                text:
                                                                    " hh : mm : aa",
                                                                textColor:
                                                                    pinkColor,
                                                                textSize: 10,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                        Expanded(
                                                          child: Row(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .end,
                                                            children: [
                                                              CustomText(
                                                                text:
                                                                    "Actual End: ",
                                                                textColor:
                                                                    whiteColor,
                                                                textSize: 10,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                              ),
                                                              CustomText(
                                                                text:
                                                                    " hh : mm : aa",
                                                                textColor:
                                                                    pinkColor,
                                                                textSize: 10,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    Divider(
                                                      color: pinkColor,
                                                      height: 2.h,
                                                    ),
                                                    Row(
                                                      children: [
                                                        Expanded(
                                                          child: Row(
                                                            children: [
                                                              CustomText(
                                                                text: "OT: ",
                                                                textColor:
                                                                    pinkColor,
                                                                textSize: 10,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                              ),
                                                              CustomText(
                                                                text:
                                                                    " hh : mm : aa",
                                                                textColor:
                                                                    whiteColor,
                                                                textSize: 10,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                        Expanded(
                                                          child: Row(
                                                            children: [
                                                              CustomText(
                                                                text: "OT: ",
                                                                textColor:
                                                                    pinkColor,
                                                                textSize: 10,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                              ),
                                                              CustomText(
                                                                text:
                                                                    " hh : mm : aa",
                                                                textColor:
                                                                    whiteColor,
                                                                textSize: 10,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                        Expanded(
                                                          child: Row(
                                                            children: [
                                                              CustomText(
                                                                text:
                                                                    "Meal Penalty: ",
                                                                textColor:
                                                                    pinkColor,
                                                                textSize: 10,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                              ),
                                                              CustomText(
                                                                text: " No",
                                                                textColor:
                                                                    whiteColor,
                                                                textSize: 10,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    Divider(
                                                      color: pinkColor,
                                                      height: 2.h,
                                                    ),
                                                    Row(
                                                      children: [
                                                        Expanded(
                                                          child: Row(
                                                            children: [
                                                              CustomText(
                                                                text:
                                                                    "1st Break:: ",
                                                                textColor:
                                                                    pinkColor,
                                                                textSize: 10,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                              ),
                                                              CustomText(
                                                                text:
                                                                    " hh : mm : aa",
                                                                textColor:
                                                                    whiteColor,
                                                                textSize: 10,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                        Expanded(
                                                          child: Row(
                                                            children: [
                                                              CustomText(
                                                                text: "In: ",
                                                                textColor:
                                                                    pinkColor,
                                                                textSize: 10,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                              ),
                                                              CustomText(
                                                                text:
                                                                    " hh : mm : aa",
                                                                textColor:
                                                                    whiteColor,
                                                                textSize: 10,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    Divider(
                                                      color: pinkColor,
                                                      height: 2.h,
                                                    ),
                                                    Row(
                                                      children: [
                                                        Expanded(
                                                          child: Row(
                                                            children: [
                                                              CustomText(
                                                                text:
                                                                    "2nd Break:: ",
                                                                textColor:
                                                                    pinkColor,
                                                                textSize: 10,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                              ),
                                                              CustomText(
                                                                text:
                                                                    " hh : mm : aa",
                                                                textColor:
                                                                    whiteColor,
                                                                textSize: 10,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                        Expanded(
                                                          child: Row(
                                                            children: [
                                                              CustomText(
                                                                text: "In: ",
                                                                textColor:
                                                                    pinkColor,
                                                                textSize: 10,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                              ),
                                                              CustomText(
                                                                text:
                                                                    " hh : mm : aa",
                                                                textColor:
                                                                    whiteColor,
                                                                textSize: 10,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    Divider(
                                                      color: pinkColor,
                                                      height: 2.h,
                                                    ),
                                                    Row(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        CustomText(
                                                          text: "Notes: ",
                                                          textColor: whiteColor,
                                                          textSize: 10,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                        ),
                                                        Expanded(
                                                          child: CustomText(
                                                            text:
                                                                "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Phasellus sed libero sit amet urna hendrerit sollicitudin.",
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 9,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    SizedBox(
                                                      height: 1.h,
                                                    ),
                                                  ],
                                                )
                                        ],
                                      ),
                                    );
                                  }),
                            ],
                          ),
                          Expanded(
                            child: ListView.builder(
                                shrinkWrap: true,
                                itemCount: 4,
                                itemBuilder: (context, index) {
                                  return InkWell(
                                    onTap: () {},
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 5, vertical: 5),
                                      margin: EdgeInsets.only(bottom: 10),
                                      decoration: BoxDecoration(
                                          color: index.isEven
                                              ? whiteColor.withAlpha(30)
                                              : Colors.transparent,
                                          border: Border.all(
                                              color: whiteColor.withAlpha(30),
                                              width: 1.5),
                                          borderRadius:
                                              BorderRadius.circular(5)),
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
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              CustomText(
                                                text: 'Muhammad Asad:  ',
                                                textColor: greenColor,
                                                fontWeight: FontWeight.w300,
                                                textSize: 9,
                                              ),
                                              SizedBox(
                                                width: 9.w,
                                              ),
                                              Row(
                                                children: [
                                                  CustomText(
                                                    text:
                                                        'Activity Time::  ',
                                                    textColor: whiteColor
                                                        .withAlpha(90),
                                                    fontWeight:
                                                        FontWeight.w300,
                                                    textSize: 9,
                                                  ),
                                                  CustomText(
                                                    text:
                                                        '10:12 am jan 20, 2024',
                                                    textAlign:
                                                        TextAlign.end,
                                                    textColor: whiteColor,
                                                    fontWeight:
                                                        FontWeight.w300,
                                                    textSize: 9,
                                                  ),
                                                ],
                                              ),
                                            ],
                                          )
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                          )
                        ]))
                  ],
                ),
              ),
            ],
          ),
        ),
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
          height: 68.h,
          margin: EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomTextField(
                controller: TextEditingController(),
                hintText: "Type here to search position...",
                // borderColor: pinkColor,
                prefixIcon: "assets/images/ic_search.png",
                surfixIconColor: pinkColor,
              ),
              SizedBox(
                height: 0.5.h,
              ),
              Row(
                children: [
                  Expanded(
                    child: CustomDropdownButton(
                      items: [],
                      onChanged: (onChanged) {},
                      selectedValue: "Select date",
                      heading: "Start Date",
                    ),
                  ),
                  SizedBox(
                    width: 3.w,
                  ),
                  Expanded(
                      child: CustomDropdownButton(
                    items: [],
                    onChanged: (value) {},
                    heading: "Complexity",
                    selectedValue: "Select Option",
                  )),
                ],
              ),
              SizedBox(
                height: 0.5.h,
              ),
              Row(
                children: [
                  Expanded(
                      child: CustomTextField(
                          controller: TextEditingController(),
                          heading: "Time In ",
                          hintText: "Select Time",
                          suffixIcon: "assets/images/ic_white_clock.png")),
                  SizedBox(
                    width: 3.w,
                  ),
                  Expanded(
                      child: CustomTextField(
                          controller: TextEditingController(),
                          heading: "Time End ",
                          hintText: "Select Time",
                          suffixIcon: "assets/images/ic_white_clock.png")),
                ],
              ),
              SizedBox(
                height: 1.5.h,
              ),
              Row(
                children: [
                  Expanded(
                      child: CustomTextField(
                    onChanged: (value) {},
                    prefixIcon: "assets/images/ic_minus.png",
                    suffixIcon: "assets/images/ic_plus.png",
                    heading: "Quantity",
                    controller: TextEditingController(text: "0"),
                    textAlign: TextAlign.center,
                  )),
                  SizedBox(
                    width: 3.w,
                  ),
                  Expanded(
                      child: CustomDropdownButton(
                    items: [],
                    onChanged: (value) {},
                    heading: "Attire",
                    selectedValue: "Select Option",
                  )),
                ],
              ),
              SizedBox(
                height: 1.5.h,
              ),
              CustomText(
                text: "Select An Option",
                textSize: 12,
                fontWeight: FontWeight.w300,
                textColor: whiteColor,
              ),
              SizedBox(
                height: 1.h,
              ),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        // contactInfoController
                        //     .radioOption.value = 0;
                      },
                      child: Row(
                        children: [
                          Container(
                              height: 2.2.h,
                              width: 2.2.h,
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: whiteColor, width: 1.5)),
                              child: Container(
                                height: 2.h,
                                width: 2.h,
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.transparent),
                              )),
                          CustomText(
                            text: "  Launch Provided",
                            textSize: 12,
                            fontWeight: FontWeight.w300,
                            textColor: whiteColor,
                          )
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        // contactInfoController
                        //     .radioOption.value = 1;
                      },
                      child: Row(
                        children: [
                          Container(
                              height: 2.2.h,
                              width: 2.2.h,
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: whiteColor, width: 1.5)),
                              child: Container(
                                height: 2.h,
                                width: 2.h,
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle, color: pinkColor),
                              )),
                          CustomText(
                            text: "  1 Hour Walkaway",
                            textSize: 12,
                            fontWeight: FontWeight.w300,
                            textColor: pinkColor,
                          )
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 2.h,
              ),
              CustomTextField(
                controller: TextEditingController(),
                heading: "Additional Comment",
                hintText: "Type here...",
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
