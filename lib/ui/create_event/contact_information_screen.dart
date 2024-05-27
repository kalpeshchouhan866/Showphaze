import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/get_state_manager.dart';
import 'package:showphaze/network/model/opportunities_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/ui/create_event/controller/contact_information_controller.dart';
import 'package:showphaze/ui/home/controller/home_controller.dart';
import 'package:showphaze/ui/home/oppertunities/opportunities_detail_screen.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_heading.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_dropdown.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../widgets/custom_text_field.dart';

class ContactInformationScreen extends StatefulWidget {
  const ContactInformationScreen({super.key});

  @override
  State<ContactInformationScreen> createState() =>
      _ContactInformationScreenState();
}

class _ContactInformationScreenState extends State<ContactInformationScreen> {
  final nameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final numberController = TextEditingController();
  final companyController = TextEditingController();

  final pageController = PageController();

  final contactInfoController = Get.put(ContactInfoController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: CustomWidgets.noAppBar(),
        body: Container(
            height: double.infinity,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/bg_login_options.png"),
                fit: BoxFit.cover,
              ),
            ),
            child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Column(children: [
                  CommonHeading(),
                  SizedBox(
                    height: 2.h,
                  ),
                  Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 30, vertical: 10),
                      decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xffD175B6)),
                          borderRadius: BorderRadius.circular(5)),
                      child: StepBar()),
                  SizedBox(
                    height: 2.h,
                  ),
                  Expanded(
                    child: PageView(
                        controller: pageController,
                        physics: const NeverScrollableScrollPhysics(),
                        onPageChanged: (index) {
                          contactInfoController.pageIndex.value = index;
                        },
                        children: [page1(), page2(), page3(), page4()]),
                  ),
                ]))));
  }

  page1() {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
                border: Border.all(color: const Color(0xffD175B6)),
                borderRadius: BorderRadius.circular(5)),
            child: Column(
              children: [
                SizedBox(
                  height: 1.h,
                ),
                CustomText(
                  text: "Contact Information",
                  fontWeight: FontWeight.w400,
                  textAlign: TextAlign.center,
                  textColor: whiteColor,
                  textSize: 12,
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: nameController,
                  heading: "First Name",
                  hintText: "Type here...",
                  textInputType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  heading: "Last Name  ",
                  controller: lastNameController,
                  hintText: "Type here...",
                  textInputType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: numberController,
                  heading: "Phone Number",
                  hintText: "(XXX) XXX XXXX",
                  textInputType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  maxLines: 1,
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: emailController,
                  heading: "Email",
                  hintText: "abc@xyz.com",
                  textInputType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  maxLength: 10,
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: companyController,
                  heading: "Company Name",
                  hintText: "Type here...",
                  textInputType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(
                  height: 1.h,
                ),
              ],
            ),
          ),
          SizedBox(
            height: 5.h,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: CustomButton(
                    onTap: () {
                      Get.back();
                    },
                    color: whiteColor,
                    title: 'Back',
                    textColor: pinkColor,
                  ),
                ),
                SizedBox(
                  width: 4.w,
                ),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      pageController.jumpToPage(1);
                    },
                    child: SizedBox(
                      height: 5.5.h,
                      child: Stack(
                        children: [
                          const Image(
                            image:
                            AssetImage("assets/images/ic_gredient_btn.png"),
                            height: double.infinity,
                            fit: BoxFit.fill,
                          ),
                          Positioned.fill(
                            child: Center(
                              child: CustomText(
                                text: "Next",
                                textColor: whiteColor,
                                textSize: 12,
                                fontWeight: FontWeight.w400,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 1.h,
          ),
        ],
      ),
    );
  }

  page2() {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
                border: Border.all(color: const Color(0xffD175B6)),
                borderRadius: BorderRadius.circular(5)),
            child: Column(
              children: [
                SizedBox(
                  height: 0.5.h,
                ),
                CustomText(
                  text: "Event Information",
                  fontWeight: FontWeight.w400,
                  textAlign: TextAlign.center,
                  textColor: whiteColor,
                  textSize: 14,
                ),
                SizedBox(
                  height: 1.5.h,
                ),
                CustomTextField(
                  controller: nameController,
                  heading: "Event Name",
                  hintText: "Type here...",
                  textInputType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(
                  height: 1.h,
                ),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        heading: "Event Start  ",
                        controller: TextEditingController(),
                        hintText: "Type here...",
                        suffixIcon: 'assets/images/ic_calender.png',
                        textInputType: TextInputType.text,
                        textInputAction: TextInputAction.next,
                      ),
                    ),
                    SizedBox(
                      width: 1.5.h,
                    ),
                    Expanded(
                      child: CustomTextField(
                        heading: "Event End ",
                        controller: TextEditingController(),
                        hintText: "Type here...",
                        suffixIcon: 'assets/images/ic_calender.png',
                        textInputType: TextInputType.text,
                        textInputAction: TextInputAction.next,
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: TextEditingController(),
                  heading: "Venue",
                  hintText: "Type here...",
                  textInputType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  maxLines: 1,
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: TextEditingController(),
                  heading: "PO Number",
                  hintText: "Type here...",
                  textInputType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  maxLength: 10,
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: TextEditingController(),
                  heading: "Venue Address Line 1",
                  hintText: "Type here...",
                  textInputType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: TextEditingController(),
                  heading: "Venue Address Line 2",
                  hintText: "Type here...",
                  textInputType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: TextEditingController(),
                  heading: "Venue City",
                  hintText: "Type here...",
                  textInputType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(
                  height: 1.h,
                ),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        heading: "Venue State ",
                        controller: TextEditingController(),
                        hintText: "Type here...",
                        textInputType: TextInputType.text,
                        textInputAction: TextInputAction.next,
                      ),
                    ),
                    SizedBox(
                      width: 1.5.h,
                    ),
                    Expanded(
                      child: CustomTextField(
                        heading: "Venue Zip Code",
                        controller: TextEditingController(),
                        hintText: "Type here...",
                        textInputType: TextInputType.text,
                        textInputAction: TextInputAction.next,
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 1.h,
                ),
              ],
            ),
          ),
          SizedBox(
            height: 3.h,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: CustomButton(
                    onTap: () {
                      pageController.jumpToPage(0);
                    },
                    color: whiteColor,
                    title: 'Back',
                    textColor: pinkColor,
                  ),
                ),
                SizedBox(
                  width: 4.w,
                ),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      pageController.jumpToPage(2);
                    },
                    child: SizedBox(
                      height: 5.5.h,
                      child: Stack(
                        children: [
                          const Image(
                            image:
                            AssetImage("assets/images/ic_gredient_btn.png"),
                            height: double.infinity,
                            fit: BoxFit.fill,
                          ),
                          Positioned.fill(
                            child: Center(
                              child: CustomText(
                                text: "Next",
                                textColor: whiteColor,
                                textSize: 12,
                                fontWeight: FontWeight.w400,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  page3() {
    return Obx(() {
      return SingleChildScrollView(
        child: Column(
          children: [
            contactInfoController.sessionIndex.value == 0
                ? Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xffD175B6)),
                      borderRadius: BorderRadius.circular(5)),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 0.5.h,
                      ),
                      CustomText(
                        text: "Sessions",
                        fontWeight: FontWeight.w400,
                        textAlign: TextAlign.center,
                        textColor: whiteColor,
                        textSize: 14,
                      ),
                      SizedBox(
                        height: 1.5.h,
                      ),
                      Row(
                        children: [
                          Expanded(
                              child: CustomButton(
                                onTap: () {  },
                                color: pinkColor,
                                title: 'View All Sessions',
                              )
                          ),
                          SizedBox(
                            width:3.w,
                          ),
                          Expanded(
                              child: CustomStrokeBtn(
                                onTap: () {
                                },
                                title: 'Skip Sessions',

                              ))
                        ],
                      ),
                      SizedBox(
                        height: 1.5.h,
                      ),
                      CustomTextField(
                        controller: nameController,
                        heading: "Session name",
                        hintText: "Type here...",
                        textInputType: TextInputType.text,
                        textInputAction: TextInputAction.next,
                      ),
                      SizedBox(
                        height: 1.h,
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
                              heading: "Event Start  ",
                              controller: TextEditingController(),
                              hintText: "Type here...",
                              suffixIcon: 'assets/images/ic_calender.png',
                              textInputType: TextInputType.text,
                              textInputAction: TextInputAction.next,
                            ),
                          ),
                          SizedBox(
                            width: 1.5.h,
                          ),
                          Expanded(
                            child: CustomTextField(
                              heading: "Event End ",
                              controller: TextEditingController(),
                              hintText: "Type here...",
                              suffixIcon: 'assets/images/ic_calender.png',
                              textInputType: TextInputType.text,
                              textInputAction: TextInputAction.next,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 1.h,
                      ),
                      CustomTextField(
                        controller: TextEditingController(),
                        heading: "Session Point Of Contact",
                        hintText: "Type here...",
                        textInputType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        maxLines: 1,
                      ),
                      SizedBox(
                        height: 1.h,
                      ),
                      CustomTextField(
                        controller: TextEditingController(),
                        heading: "Contact Phone",
                        hintText: "Optional",
                        textInputType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        maxLength: 10,
                      ),
                      SizedBox(
                        height: 1.h,
                      ),
                      CustomTextField(
                        controller: TextEditingController(),
                        heading: "Session Check-In Location",
                        hintText: "Type here...",
                        textInputType: TextInputType.text,
                        textInputAction: TextInputAction.next,
                      ),
                      SizedBox(
                        height: 2.h,
                      ),
                      SizedBox(
                        width: 50.w,
                        child: Center(
                          child: CustomButton(
                            onTap: () {
                              contactInfoController.sessionIndex.value =
                              1;
                            },
                            color: pinkColor,
                            title: 'Continue',
                            textColor: whiteColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 4.h,
                ),
                SizedBox(
                  height: 1.h,
                )
              ],
            )
                : contactInfoController.sessionIndex.value == 1
                ? Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                      border:
                      Border.all(color: const Color(0xffD175B6)),
                      borderRadius: BorderRadius.circular(5)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 0.5.h,
                      ),
                      Stack(
                        children: [
                          Center(
                            child: CustomText(
                              text: "Sessions",
                              fontWeight: FontWeight.w400,
                              textAlign: TextAlign.center,
                              textColor: whiteColor,
                              textSize: 14,
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              contactInfoController
                                  .sessionIndex.value = 0;
                            },
                            child: Image(
                              image: const AssetImage(
                                  "assets/images/ic_back.png"),
                              height: 4.h,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 1.5.h,
                      ),
                      ListView.builder(
                          shrinkWrap: true,
                          physics:
                          const NeverScrollableScrollPhysics(),
                          itemCount: 3,
                          itemBuilder: (context, index) {
                            return Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(15),
                              margin:
                              const EdgeInsets.only(bottom: 15),
                              decoration: BoxDecoration(
                                  border:
                                  Border.all(color: pinkColor),
                                  borderRadius:
                                  BorderRadius.circular(5)),
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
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
                                        image: const AssetImage(
                                            "assets/images/ic_star.png"),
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
                                      Image(
                                        image: const AssetImage(
                                            "assets/images/ic_edit_admin.png"),
                                        height: 4.25.h,
                                      ),
                                      SizedBox(
                                        width: 4.w,
                                      ),
                                      Image(
                                        image: const AssetImage(
                                            "assets/images/ic_delete_admin.png"),
                                        height: 4.2.h,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          }),
                      SizedBox(
                        height: 1.5.h,
                      ),
                      Center(
                        child: SizedBox(
                          width: 50.w,
                          child: CustomButton(
                            onTap: () {
                              contactInfoController
                                  .sessionIndex.value = 2;
                            },
                            color: pinkColor,
                            title: 'Add New Session',
                            textColor: whiteColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 4.h,
                ),
              ],
            )
                : contactInfoController.sessionIndex.value == 2
                ? Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                      border: Border.all(
                          color: const Color(0xffD175B6)),
                      borderRadius: BorderRadius.circular(5)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 0.5.h,
                      ),
                      Stack(
                        children: [
                          Row(
                            mainAxisAlignment:
                            MainAxisAlignment.center,
                            children: [
                              Center(
                                child: CustomText(
                                  text: "Sessions",
                                  fontWeight: FontWeight.w400,
                                  textAlign: TextAlign.center,
                                  textColor: whiteColor,
                                  textSize: 14,
                                ),
                              ),
                              Container(
                                color: pinkColor,
                                height: 3.h,
                                width: 2,
                                margin:
                                const EdgeInsets.symmetric(
                                    horizontal: 10),
                              ),
                              Column(
                                children: [
                                  CustomText(
                                    text: "Meeting Room 1",
                                    fontWeight: FontWeight.w300,
                                    textAlign: TextAlign.center,
                                    textColor: whiteColor,
                                    textSize: 10,
                                  ),
                                  CustomText(
                                    text: "Session Name",
                                    fontWeight: FontWeight.w300,
                                    textAlign: TextAlign.center,
                                    textColor: whiteColor,
                                    textSize: 10,
                                  ),
                                ],
                              )
                            ],
                          ),
                          InkWell(
                            onTap: () {
                              contactInfoController
                                  .sessionIndex.value = 1;
                            },
                            child: Image(
                              image: const AssetImage(
                                  "assets/images/ic_back.png"),
                              height: 4.h,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 1.5.h,
                      ),
                      CustomTextField(
                        controller: TextEditingController(),
                        hintText:
                        "Type here to search position...",
                        borderColor: pinkColor,
                        prefixIcon: "assets/images/ic_search.png",
                        surfixIconColor: pinkColor,
                      ),
                      SizedBox(
                        height: 0.5.h,
                      ),
                      CustomDropdownButton(
                        items: [],
                        onChanged: (onChanged) {},
                        selectedValue: "Select date",
                        heading: "Start Date",
                      ),
                      SizedBox(
                        height: 0.5.h,
                      ),
                      Row(
                        children: [
                          Expanded(
                              child: CustomTextField(
                                  controller:
                                  TextEditingController(),
                                  heading: "Time In ",
                                  hintText: "Select Time",
                                  suffixIcon:
                                  "assets/images/ic_white_clock.png")),
                          SizedBox(
                            width: 3.w,
                          ),
                          Expanded(
                              child: CustomTextField(
                                  controller:
                                  TextEditingController(),
                                  heading: "Time End ",
                                  hintText: "Select Time",
                                  suffixIcon:
                                  "assets/images/ic_white_clock.png")),
                        ],
                      ),
                      SizedBox(
                        height: 1.5.h,
                      ),
                      Row(
                        children: [
                          Expanded(
                              child: CustomDropdownButton(
                                items: [],
                                onChanged: (value) {},
                                heading: "Quantity",
                                selectedValue: "0",
                              )),
                          SizedBox(
                            width: 3.w,
                          ),
                          Expanded(
                              child: CustomDropdownButton(
                                items: [],
                                onChanged: (value) {},
                                heading: "Complexity",
                                selectedValue: "None",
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
                                contactInfoController
                                    .radioOption.value = 0;
                              },
                              child: Row(
                                children: [
                                  Container(
                                      height: 2.2.h,
                                      width: 2.2.h,
                                      decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                              color: whiteColor,
                                              width: 1.5)),
                                      child: Container(
                                        height: 2.h,
                                        width: 2.h,
                                        decoration: BoxDecoration(
                                            shape:
                                            BoxShape.circle,
                                            color: contactInfoController
                                                .radioOption
                                                .value ==
                                                0
                                                ? pinkColor
                                                : Colors
                                                .transparent),
                                      )),
                                  CustomText(
                                    text: "  Launch Provided",
                                    textSize: 12,
                                    fontWeight: FontWeight.w300,
                                    textColor:
                                    contactInfoController
                                        .radioOption
                                        .value ==
                                        0
                                        ? pinkColor
                                        : whiteColor,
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
                                contactInfoController
                                    .radioOption.value = 1;
                              },
                              child: Row(
                                children: [
                                  Container(
                                      height: 2.2.h,
                                      width: 2.2.h,
                                      decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                              color: whiteColor,
                                              width: 1.5)),
                                      child: Container(
                                        height: 2.h,
                                        width: 2.h,
                                        decoration: BoxDecoration(
                                            shape:
                                            BoxShape.circle,
                                            color: contactInfoController
                                                .radioOption
                                                .value ==
                                                1
                                                ? pinkColor
                                                : Colors
                                                .transparent),
                                      )),
                                  CustomText(
                                    text: "  1 Hour Walkaway",
                                    textSize: 12,
                                    fontWeight: FontWeight.w300,
                                    textColor:
                                    contactInfoController
                                        .radioOption
                                        .value ==
                                        1
                                        ? pinkColor
                                        : whiteColor,
                                  )
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 0.5.h,
                      ),
                      CustomTextField(
                        controller: TextEditingController(),
                        heading: "Attire",
                        hintText: "Type here...",
                        textInputAction: TextInputAction.next,
                        maxLength: 10,
                      ),
                      SizedBox(
                        height: 0.5.h,
                      ),
                      CustomTextField(
                        controller: TextEditingController(),
                        heading: "Additional Comment",
                        hintText: "Type here...",
                        textInputAction: TextInputAction.next,
                        maxLength: 10,
                      ),
                      SizedBox(
                        height: 1.5.h,
                      ),
                      SizedBox(
                        height: 5.h,
                        child: Row(
                          children: [
                            Expanded(
                              child: Stack(
                                children: [
                                  const Image(
                                    image: AssetImage(
                                        "assets/images/bg_build_btn.png"),
                                    width: double.infinity,
                                    height: double.infinity,
                                    fit: BoxFit.fill,
                                  ),
                                  Positioned.fill(
                                    child: Center(
                                      child: InkWell(
                                        onTap: () {},
                                        child: CustomText(
                                          text: "Add Postion",
                                          textColor: whiteColor,
                                          textSize: 12,
                                          fontWeight:
                                          FontWeight.w400,
                                          textAlign:
                                          TextAlign.center,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 3.w,
                            ),
                            Expanded(
                              child: CustomStrokeBtn(
                                onTap: () {
                                  contactInfoController
                                      .sessionIndex.value = 3;
                                },
                                title: 'View All Positions',
                                textSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 1.5.h,
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 3.h,
                ),
              ],
            )
                : contactInfoController.sessionIndex.value == 3
                ? Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                      border: Border.all(
                          color: const Color(0xffD175B6)),
                      borderRadius: BorderRadius.circular(5)),
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 0.5.h,
                      ),
                      Stack(
                        children: [
                          Row(
                            mainAxisAlignment:
                            MainAxisAlignment.center,
                            children: [
                              Center(
                                child: CustomText(
                                  text: "Sessions Name",
                                  fontWeight: FontWeight.w400,
                                  textAlign: TextAlign.center,
                                  textColor: whiteColor,
                                  textSize: 14,
                                ),
                              ),
                            ],
                          ),
                          InkWell(
                            onTap: () {
                              contactInfoController
                                  .sessionIndex.value = 2;
                            },
                            child: Image(
                              image: const AssetImage(
                                  "assets/images/ic_back.png"),
                              height: 4.h,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 1.5.h,
                      ),
                      CustomText(
                        text: "Positions",
                        fontWeight: FontWeight.w400,
                        textAlign: TextAlign.center,
                        textColor: whiteColor,
                        textSize: 14,
                      ),
                      SizedBox(
                        height: 0.5.h,
                      ),
                      ListView.builder(
                          physics:
                          const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemCount: 3,
                          itemBuilder: (context, index) {
                            return Container(
                              width: double.infinity,
                              padding:
                              const EdgeInsets.all(10),
                              margin: const EdgeInsets.only(
                                  bottom: 8),
                              decoration: BoxDecoration(
                                  border: Border.all(
                                      color: whiteColor),
                                  borderRadius:
                                  BorderRadius.circular(
                                      5)),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                            CrossAxisAlignment
                                                .start,
                                            children: [
                                              CustomText(
                                                text:
                                                "Position Name",
                                                textColor:
                                                whiteColor,
                                                textSize: 10,
                                              ),
                                              CustomText(
                                                text:
                                                "Jan 14, 2024 12:00 pm - 2:30 pm",
                                                textColor:
                                                whiteColor,
                                                textSize: 8,
                                              )
                                            ],
                                          )),
                                      Expanded(
                                          child: Row(
                                            mainAxisAlignment:
                                            MainAxisAlignment
                                                .end,
                                            children: [
                                              Column(
                                                children: [
                                                  Row(
                                                    children: [
                                                      CustomText(
                                                        text:
                                                        "Info: ",
                                                        textColor:
                                                        whiteColor
                                                            .withAlpha(90),
                                                        textSize:
                                                        8,
                                                      ),
                                                      CustomText(
                                                        text:
                                                        "LP default",
                                                        textColor:
                                                        whiteColor,
                                                        textSize:
                                                        8,
                                                      )
                                                    ],
                                                  ),
                                                  Row(
                                                    children: [
                                                      CustomText(
                                                        text:
                                                        "Quantity: ",
                                                        textColor:
                                                        whiteColor
                                                            .withAlpha(90),
                                                        textSize:
                                                        8,
                                                      ),
                                                      CustomText(
                                                        text:
                                                        "20 Seats",
                                                        textColor:
                                                        whiteColor,
                                                        textSize:
                                                        8,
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
                                        color:
                                        pinkColor,
                                        height: 2.h,
                                      ),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Row(
                                              children: [
                                                CustomText(
                                                  text:
                                                  "Date Start: ",
                                                  textColor:
                                                  pinkColor,
                                                  textSize:
                                                  10,
                                                  fontWeight:
                                                  FontWeight.w400,
                                                ),
                                                CustomText(
                                                  text:
                                                  "Jan 14, 2024",
                                                  textColor:
                                                  whiteColor,
                                                  textSize:
                                                  10,
                                                  fontWeight:
                                                  FontWeight.w400,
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
                                                Image(
                                                  image:
                                                  const AssetImage("assets/images/ic_edit_admin.png"),
                                                  height:
                                                  3.h,
                                                ),
                                                SizedBox(
                                                  width:
                                                  2.w,
                                                ),
                                                Image(
                                                  image:
                                                  const AssetImage("assets/images/ic_delete_admin.png"),
                                                  height:
                                                  3.h,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      Divider(
                                        color:
                                        pinkColor,
                                        height: 2.h,
                                      ),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Row(
                                              children: [
                                                CustomText(
                                                  text:
                                                  "Time In: ",
                                                  textColor:
                                                  pinkColor,
                                                  textSize:
                                                  10,
                                                  fontWeight:
                                                  FontWeight.w400,
                                                ),
                                                CustomText(
                                                  text:
                                                  "12:00 PM",
                                                  textColor:
                                                  whiteColor,
                                                  textSize:
                                                  10,
                                                  fontWeight:
                                                  FontWeight.w400,
                                                ),
                                              ],
                                            ),
                                          ),
                                          Expanded(
                                            child: Row(
                                              children: [
                                                CustomText(
                                                  text:
                                                  "Time Out: ",
                                                  textColor:
                                                  pinkColor,
                                                  textSize:
                                                  10,
                                                  fontWeight:
                                                  FontWeight.w400,
                                                ),
                                                CustomText(
                                                  text:
                                                  "12:00 PM",
                                                  textColor:
                                                  whiteColor,
                                                  textSize:
                                                  10,
                                                  fontWeight:
                                                  FontWeight.w400,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      Divider(
                                        color:
                                        pinkColor,
                                        height: 2.h,
                                      ),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Row(
                                              children: [
                                                CustomText(
                                                  text:
                                                  "Complexity: ",
                                                  textColor:
                                                  pinkColor,
                                                  textSize:
                                                  10,
                                                  fontWeight:
                                                  FontWeight.w400,
                                                ),
                                                CustomText(
                                                  text:
                                                  "Medium",
                                                  textColor:
                                                  whiteColor,
                                                  textSize:
                                                  10,
                                                  fontWeight:
                                                  FontWeight.w400,
                                                ),
                                              ],
                                            ),
                                          ),
                                          Expanded(
                                            child: Row(
                                              children: [
                                                CustomText(
                                                  text:
                                                  "Attire: ",
                                                  textColor:
                                                  pinkColor,
                                                  textSize:
                                                  10,
                                                  fontWeight:
                                                  FontWeight.w400,
                                                ),
                                                CustomText(
                                                  text:
                                                  "Black",
                                                  textColor:
                                                  whiteColor,
                                                  textSize:
                                                  10,
                                                  fontWeight:
                                                  FontWeight.w400,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      Divider(
                                        color:
                                        pinkColor,
                                        height: 2.h,
                                      ),
                                      Row(
                                        children: [
                                          CustomText(
                                            text:
                                            "Info: ",
                                            textColor:
                                            pinkColor,
                                            textSize:
                                            10,
                                            fontWeight:
                                            FontWeight
                                                .w400,
                                          ),
                                          CustomText(
                                            text:
                                            "Launch Provided",
                                            textColor:
                                            whiteColor,
                                            textSize:
                                            10,
                                            fontWeight:
                                            FontWeight
                                                .w400,
                                          ),
                                        ],
                                      ),
                                      Divider(
                                        color:
                                        pinkColor,
                                        height: 2.h,
                                      ),
                                      Row(
                                        crossAxisAlignment:
                                        CrossAxisAlignment
                                            .start,
                                        children: [
                                          CustomText(
                                            text:
                                            "Comment: ",
                                            textColor:
                                            pinkColor,
                                            textSize:
                                            10,
                                            fontWeight:
                                            FontWeight
                                                .w400,
                                          ),
                                          Expanded(
                                            child:
                                            CustomText(
                                              text:
                                              "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Phasellus sed libero sit amet urna hendrerit sollicitudin.",
                                              textColor:
                                              whiteColor,
                                              textSize:
                                              10,
                                              fontWeight:
                                              FontWeight
                                                  .w400,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  )
                                ],
                              ),
                            );
                          })
                    ],
                  ),
                ),
                SizedBox(
                  height: 3.h,
                ),
              ],
            )
                : Container(),
            SizedBox(
              height: 1.h,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      onTap: () {
                        pageController.jumpToPage(1);
                      },
                      color: whiteColor,
                      title: 'Back',
                      textColor: pinkColor,
                    ),
                  ),
                  SizedBox(
                    width: 4.w,
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        pageController.jumpToPage(3);
                      },
                      child: SizedBox(
                        height: 5.5.h,
                        child: Stack(
                          children: [
                            const Image(
                              image: AssetImage(
                                  "assets/images/ic_gredient_btn.png"),
                              height: double.infinity,
                              fit: BoxFit.fill,
                            ),
                            Positioned.fill(
                              child: Center(
                                child: CustomText(
                                  text: "Next",
                                  textColor: whiteColor,
                                  textSize: 12,
                                  fontWeight: FontWeight.w400,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 1.h,
            )
          ],
        ),
      );
    });
  }

  page4() {
    return Obx(() {
      return contactInfoController.sessionIndex.value == 4
          ? Container(
        width: double.infinity,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
            border: Border.all(color: const Color(0xffD175B6)),
            borderRadius: BorderRadius.circular(5)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                InkWell(
                  onTap: () {
                    contactInfoController.sessionIndex.value = 3;
                  },
                  child: Image(
                    image: const AssetImage("assets/images/ic_back.png"),
                    height: 4.h,
                  ),
                ),
                Center(
                  child: CustomText(
                    text: "Session Name",
                    fontWeight: FontWeight.w300,
                    textAlign: TextAlign.center,
                    textColor: whiteColor,
                    textSize: 14,
                  ),
                ),
              ],
            ),
            SizedBox(
              height: 2.h,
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
                        borderRadius: BorderRadius.circular(5)),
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
                                      text: "Jan 14, 2024 12:00 pm - 2:30 pm",
                                      textColor: whiteColor,
                                      textSize: 8,
                                    )
                                  ],
                                )),
                            Expanded(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Column(
                                      children: [
                                        Row(
                                          children: [
                                            CustomText(
                                              text: "Info: ",
                                              textColor:
                                              whiteColor.withAlpha(90),
                                              textSize: 8,
                                            ),
                                            CustomText(
                                              text: "LP default",
                                              textColor: whiteColor,
                                              textSize: 8,
                                            )
                                          ],
                                        ),
                                        Row(
                                          children: [
                                            CustomText(
                                              text: "Quantity: ",
                                              textColor:
                                              whiteColor.withAlpha(90),
                                              textSize: 8,
                                            ),
                                            CustomText(
                                              text: "20 Seats",
                                              textColor: whiteColor,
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
                                        text: "Date Start: ",
                                        textColor: pinkColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      CustomText(
                                        text: "Jan 14, 2024",
                                        textColor: whiteColor,
                                        textSize: 10,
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
                                      InkWell(
                                        onTap: () {
                                          // _showEditDialog();
                                        },
                                        child: Image(
                                          image: const AssetImage(
                                              "assets/images/ic_edit_admin.png"),
                                          height: 3.h,
                                        ),
                                      ),
                                      SizedBox(
                                        width: 2.w,
                                      ),
                                      InkWell(
                                        onTap: () {
                                          // _showDialog();
                                        },
                                        child: Image(
                                          image: const AssetImage(
                                              "assets/images/ic_delete_admin.png"),
                                          height: 3.h,
                                        ),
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
                                        text: "Time In: ",
                                        textColor: pinkColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      CustomText(
                                        text: "12:00 pm",
                                        textColor: whiteColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Row(
                                    children: [
                                      CustomText(
                                        text: "Time End: ",
                                        textColor: pinkColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      CustomText(
                                        text: "12:00 pm",
                                        textColor: whiteColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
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
                                        text: "Complexity: ",
                                        textColor: pinkColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      CustomText(
                                        text: "Medium",
                                        textColor: whiteColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Row(
                                    children: [
                                      CustomText(
                                        text: "Attire: ",
                                        textColor: pinkColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      CustomText(
                                        text: "AV Black",
                                        textColor: whiteColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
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
                              CrossAxisAlignment.start,
                              children: [
                                CustomText(
                                  text: "Comment: ",
                                  textColor: pinkColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                                Expanded(
                                  child: CustomText(
                                    text:
                                    "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Phasellus sed libero sit amet urna hendrerit sollicitudin.",
                                    textColor: whiteColor,
                                    textSize: 10,
                                    fontWeight: FontWeight.w400,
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
      )
          : SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomText(
              text: "Event Information",
              fontWeight: FontWeight.w400,
              textAlign: TextAlign.center,
              textColor: whiteColor,
              textSize: 13,
            ),
            SizedBox(
              height: 0.5.h,
            ),
            Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xffD175B6)),
                    borderRadius: BorderRadius.circular(5)),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomText(
                        text: "Event Name: ",
                        textColor: pinkColor,
                        textSize: 10,
                        fontWeight: FontWeight.w400,
                      ),
                      CustomText(
                        text: "Launch Provided",
                        textColor: whiteColor,
                        textSize: 10,
                        fontWeight: FontWeight.w400,
                      ),
                      SizedBox(
                        height: 0.5.h,
                      ),
                      CustomText(
                        text: "Venue Address: ",
                        textColor: pinkColor,
                        textSize: 10,
                        fontWeight: FontWeight.w400,
                      ),
                      CustomText(
                        text:
                        "Some Location 12,  Name Here, City, State.",
                        textColor: whiteColor,
                        textSize: 10,
                        fontWeight: FontWeight.w400,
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
                                  text: "Start Date: ",
                                  textColor: pinkColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                                CustomText(
                                  text: "12-12-2023",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Row(
                              children: [
                                CustomText(
                                  text: "End Date: ",
                                  textColor: pinkColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                                CustomText(
                                  text: "12-12-2023",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ])),
            SizedBox(
              height: 2.h,
            ),
            CustomText(
              text: "Contact Information",
              fontWeight: FontWeight.w400,
              textAlign: TextAlign.center,
              textColor: whiteColor,
              textSize: 13,
            ),
            SizedBox(
              height: 0.5.h,
            ),
            Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xffD175B6)),
                    borderRadius: BorderRadius.circular(5)),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: CustomText(
                              text: "Event Name: ",
                              textColor: pinkColor,
                              textSize: 10,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          Expanded(
                            child: Row(
                              children: [
                                CustomText(
                                  text: "Phone: ",
                                  textColor: pinkColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                                CustomText(
                                  text: "9876543210",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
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
                              text: "Launch Provided",
                              textColor: whiteColor,
                              textSize: 10,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          Expanded(
                            child: Row(
                              children: [
                                CustomText(
                                  text: "Email: ",
                                  textColor: pinkColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                                CustomText(
                                  text: "abc@gmail.com",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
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
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                CustomText(
                                  text: "Location: ",
                                  textColor: pinkColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                                CustomText(
                                  text:
                                  "Some Location 12,  Name Here, City, State.",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                CustomText(
                                  text: "Company Name: ",
                                  textColor: pinkColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                                CustomText(
                                  text: "Company Name Private Limited",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ])),
            SizedBox(
              height: 1.5.h,
            ),
            Center(
              child: CustomText(
                text: "Session",
                fontWeight: FontWeight.w400,
                textAlign: TextAlign.center,
                textColor: whiteColor,
                textSize: 13,
              ),
            ),
            SizedBox(
              height: 1.5.h,
            ),
            ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 3,
                itemBuilder: (context, index) {
                  return InkWell(
                    onTap: () {
                      contactInfoController.sessionIndex.value = 4;
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(15),
                      margin: const EdgeInsets.only(bottom: 10),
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
                                textSize: 12,
                              ),
                              SizedBox(
                                width: 2.w,
                              ),
                              Image(
                                image: const AssetImage(
                                    "assets/images/ic_star.png"),
                                height: 2.h,
                              ),
                              SizedBox(
                                width: 2.w,
                              ),
                              CustomText(
                                text: "12 Positions",
                                textColor: pinkColor,
                                fontWeight: FontWeight.w300,
                                textSize: 11,
                              ),
                            ],
                          ),
                          SizedBox(
                            height: 0.5.h,
                          ),
                          CustomText(
                            text:
                            "Start from 12 Jan, 2023 - Ends at 15 Jan, 2023",
                            textColor: whiteColor,
                            fontWeight: FontWeight.w300,
                            textSize: 9,
                          ),
                          SizedBox(
                            height: 1.5.h,
                          ),
                          Row(
                            children: [
                              Image(
                                image: const AssetImage(
                                    "assets/images/ic_edit_admin.png"),
                                height: 3.5.h,
                              ),
                              SizedBox(
                                width: 2.w,
                              ),
                              Image(
                                image: const AssetImage(
                                    "assets/images/ic_delete_admin.png"),
                                height: 3.5.h,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            SizedBox(
              height: 1.h,
            ),
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image(
                    image: const AssetImage(
                        "assets/images/ic_pink_check_box.png"),
                    height: 2.5.h,
                  ),
                  SizedBox(
                    width: 2.w,
                  ),
                  CustomText(
                    text: "Lorem ipsum dolor sit amet",
                    textColor: whiteColor,
                    textSize: 12,
                    fontWeight: FontWeight.w300,
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 2.h,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      onTap: () {
                        pageController.jumpToPage(2);
                      },
                      color: whiteColor,
                      title: 'Back',
                      textColor: pinkColor,
                    ),
                  ),
                  SizedBox(
                    width: 4.w,
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        Get.toNamed(Routes.thankYouScreen);
                      },
                      child: SizedBox(
                        height: 5.5.h,
                        child: Stack(
                          children: [
                            const Image(
                              image: AssetImage(
                                  "assets/images/ic_gredient_btn.png"),
                              height: double.infinity,
                              fit: BoxFit.fill,
                            ),
                            Positioned.fill(
                              child: Center(
                                child: CustomText(
                                  text: "Submit",
                                  textColor: whiteColor,
                                  textSize: 12,
                                  fontWeight: FontWeight.w400,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 2.h,
            ),
          ],
        ),
      );
    });
  }
}

class StepBar extends StatelessWidget {
  final contactInfoController = Get.put(ContactInfoController());

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: <Widget>[
          StepIcon(
            icon: 'assets/images/ic_user.png',
            isActive: contactInfoController.pageIndex.value >= 0,
          ),
          Expanded(child: StepConnector()),
          StepIcon(
            icon: 'assets/images/ic_calender.png',
            isActive: contactInfoController.pageIndex.value >= 1,
          ),
          Expanded(child: StepConnector()),
          StepIcon(
            icon: "assets/images/ic_clock.png",
            isActive: contactInfoController.pageIndex.value >= 2,
          ),
          Expanded(child: StepConnector()),
          StepIcon(
            icon: 'assets/images/ic_password_on.png',
            isActive: contactInfoController.pageIndex.value >= 3,
          ),
        ],
      );
    });
  }
}

class StepIcon extends StatelessWidget {
  final String icon;
  final bool isActive;

  StepIcon({required this.icon, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Container(
        height: 4.5.h,
        padding: const EdgeInsets.all(9.0),
        decoration: BoxDecoration(
          color: isActive ? pinkColor : Colors.transparent,
          shape: BoxShape.circle,
          border: Border.all(
            color: pinkColor,
            width: 2.0,
          ),
        ),
        child: Image(
          image: AssetImage(icon),
          height: 2.h,
          color: isActive ? Colors.white : pinkColor,
        ));
  }
}

class StepConnector extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 2.0,
      color: pinkColor,
    );
  }
}
