import 'dart:ffi';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_dropdown.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final nameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final numberController = TextEditingController();
  final addressController = TextEditingController();
  final cityController = TextEditingController();
  final stateController = TextEditingController();
  final postalCodeController = TextEditingController();
  final companyNameController = TextEditingController();
  final einNumberController = TextEditingController();

  PageController pageController = PageController();

  int? _radioSelected;
  String _radioVal = "";

  List<Widget> widgetsList = [];

  OnboardingController onboardingController = Get.put(OnboardingController());

  @override
  void initState() {
    super.initState();
    widgetsList = [
      pageOne(),
      pageTwo(),
      pageThree(),
      pageFourth(),
      pageFifth()
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: blackColor,
      body: Container(
          height: double.infinity,
          decoration:  BoxDecoration(
            image: DecorationImage(
              image: AssetImage(
                  "assets/images/ic_loginbg.png",
              ),
              fit: BoxFit.cover,
              colorFilter: ColorFilter.mode(
                Colors.black.withOpacity(0.7),
                BlendMode.darken,
              ),
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Image(
                    image: const AssetImage(
                      "assets/images/ic_splash_logo.png",
                    ),
                    height: 15.h,
                  ),
                ),
                Obx(() {
                  String title = "";
                  String subTitle = "";

                  switch (onboardingController.pageIndex.value) {
                    case 0:
                      title = "Welcome Aboard to showphaze!";
                      subTitle = "Our app is your all-in-one solution for scheduling and staying informed. Use it to share your experience, certifications, goals, former roles, references, and career highlights. Plus, showcase your gear knowledge to shine bright.";
                      break;
                    case 1:
                      title = "Contractor Profile";
                      subTitle = "Let’s build your professional story together. Your expertise deserves recognition!\n\nHere, you have the opportunity to outline the roles you’re familiar with, certifications, references and gear knowledge,";
                      break;
                    case 2:
                      title = "Contractor Profile";
                      subTitle = "Ready to showcase your experience and aspirations?\n\nFill out these sections for career highlights and your goals to craft a comprehensive profile. Your input here will help paint a vivid picture of your professional journey and ambitions.";
                      break;
                    case 3:
                      title = "Contractor Profile";
                      subTitle = "Tell us about your depth of experience and range of capabilities.";
                      break;
                  }

                  return onboardingController.pageIndex.value == 4
                      ? Container()
                      : Column(
                          children: [
                            CustomText(
                              text: title.toUpperCase(),
                              fontWeight: FontWeight.w400,
                              textAlign: TextAlign.center,
                              textColor: whiteColor,
                              textSize: 14,
                            ),
                            SizedBox(
                              height: 1.h,
                            ),
                            Padding(
                              padding: const EdgeInsets.all(20),
                              child: CustomText(
                                text:
                                    subTitle,
                                fontWeight: FontWeight.w300,
                                textAlign: TextAlign.center,
                                textColor: whiteColor,
                                textSize: 12,
                              ),
                            ),
                          ],
                        );
                }),
                Obx(() {
                  return onboardingController.pageIndex.value == 4
                      ? Container()
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image(
                              image: const AssetImage(
                                  "assets/images/ic_one_selected.png"),
                              height: 2.5.h,
                            ),
                            SizedBox(
                              width: 2.w,
                            ),
                            Image(
                              image: AssetImage(
                                  onboardingController.pageIndex.value >= 1
                                      ? "assets/images/ic_two_selected.png"
                                      : "assets/images/ic_two_unselected.png"),
                              height: 2.5.h,
                            ),
                            SizedBox(
                              width: 2.w,
                            ),
                            Image(
                              image: AssetImage(onboardingController
                                          .pageIndex.value >=
                                      2
                                  ? "assets/images/ic_three_selected.png"
                                  : "assets/images/ic_three_unselected.png"),
                              height: 2.5.h,
                            ),
                            SizedBox(
                              width: 2.w,
                            ),
                            Image(
                              image: AssetImage(
                                  onboardingController.pageIndex.value >= 3
                                      ? "assets/images/ic_four_selected.png"
                                      : "assets/images/ic_four_unselected.png"),
                              height: 2.5.h,
                            ),
                            SizedBox(
                              width: 2.w,
                            ),
                            Image(
                              image: const AssetImage(
                                  "assets/images/ic_five_unselected.png"),
                              height: 2.5.h,
                            ),
                          ],
                        );
                }),
                SizedBox(
                  height: 1.h,
                ),
                SizedBox(
                  height: 100.h,
                  child: PageView(
                      controller: pageController,
                      physics: const NeverScrollableScrollPhysics(),
                      onPageChanged: (index) {
                        onboardingController.pageIndex.value = index;
                      },
                      children: widgetsList),
                ),
              ],
            ),
          )),
    );
  }

  pageOne() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(15),
          margin: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              border: Border.all(color: const Color(0xffD175B6)),
              borderRadius: BorderRadius.circular(5)),
          child: Column(
            children: [
              SizedBox(
                height: 1.h,
              ),
              CustomText(
                text: "Start shaping your professional profile!",
                fontWeight: FontWeight.w400,
                textAlign: TextAlign.center,
                textColor: whiteColor,
                textSize: 12,
              ),
              SizedBox(
                height: 1.h,
              ),
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: nameController,
                      heading: "Name",
                      hintText: "First Name",
                    ),
                  ),
                  SizedBox(
                    width: 2.h,
                  ),
                  Expanded(
                    child: CustomTextField(
                      heading: "  ",
                      controller: lastNameController,
                      hintText: "Last Name",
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
                    child: CustomTextField(
                      controller: emailController,
                      heading: "Email",
                      hintText: "Enter your email",
                    ),
                  ),
                  SizedBox(
                    width: 2.h,
                  ),
                  Expanded(
                    child: CustomTextField(
                      controller: nameController,
                      heading: "Phone",
                      hintText: "Enter phone number",
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 1.5.h,
              ),
              CustomTextField(
                controller: addressController,
                heading: "Mailing Address",
                hintText: "Enter your address to receive mails",
              ),
              SizedBox(
                height: 1.h,
              ),
              Row(
                children: [
                  Expanded(
                    child: CustomDropdownButton(
                      items: const [
                        "City 1",
                        "City 2",
                        "City 3",
                        "City 4",
                      ],
                      onChanged: (value) {},
                      selectedValue: "Select City",
                      heading: "City",
                    ),
                  ),
                  SizedBox(
                    width: 1.5.h,
                  ),
                  Expanded(
                    child: CustomDropdownButton(
                      items: const [
                        "State 1",
                        "State 2",
                        "State 3",
                        "State 4",
                      ],
                      onChanged: (value) {},
                      selectedValue: "Select State",
                      heading: "State",
                    ),
                  ),
                ],
              ),
            CustomTextField(
                  controller: postalCodeController,
                  heading: "Zip",
                  hintText: "Enter your address to receive mails",
                ),
              SizedBox(
                height: 1.h,
              ),
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: companyNameController,
                      heading: "Company Name",
                      hintText: "Enter your business name",
                    ),
                  ),
                  SizedBox(
                    width: 1.5.h,
                  ),
                  Expanded(
                    child: CustomTextField(
                      controller: einNumberController,
                      heading: "EIN Number ",
                      hintText: "Enter your EIN",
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
                      child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomText(
                        text: "Select Option",
                        textSize: 12,
                        fontWeight: FontWeight.w300,
                        textColor: whiteColor,
                      ),
                      Row(
                        children: [
                          Radio(
                            value: 1,
                            groupValue: _radioSelected,
                            activeColor: pinkColor,
                            onChanged: (value) {
                              setState(() {
                                _radioSelected = value as int;
                                _radioVal = 'Own Company';
                                print(_radioVal);
                              });
                            },
                          ),
                          CustomText(
                            text: "Own Company",
                            textSize: 12,
                            textColor:
                                _radioSelected == 1 ? pinkColor : whiteColor,
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Radio(
                            value: 2,
                            groupValue: _radioSelected,
                            activeColor: pinkColor,
                            onChanged: (value) {
                              setState(() {
                                _radioSelected = value as int;
                                _radioVal = 'Work Individualt';
                                print(_radioVal);
                              });
                            },
                          ),
                          CustomText(
                            text: "Work Individual",
                            textSize: 12,
                            textColor:
                                _radioSelected == 2 ? pinkColor : whiteColor,
                          ),
                        ],
                      ),
                    ],
                  )),
                  Expanded(
                      child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          width: 7.5.h,
                          height: 7.5.h,
                          decoration: BoxDecoration(
                              border: Border.all(color: whiteColor),
                              borderRadius: BorderRadius.circular(100)),
                          padding: const EdgeInsets.all(18),
                          child: const Image(
                            image:
                                AssetImage("assets/images/ic_placeholder.png"),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 1.5.w,
                      ),
                      Column(
                        children: [
                          CustomText(
                            text: "Upload Photo",
                            textSize: 12,
                            fontWeight: FontWeight.w300,
                            textColor: whiteColor,
                          ),
                          SizedBox(
                            height: 1.h,
                          ),
                          SizedBox(
                              width: 25.w,
                              height: 4.h,
                              child: CustomButton(
                                onTap: () {},
                                color: pinkColor,
                                title: "UPLOAD",
                                textSize: 8,
                              ))
                        ],
                      )
                    ],
                  ))
                ],
              ),
              SizedBox(
                height: 1.h,
              ),
              CustomButton(
                  onTap: () {
                    pageController.jumpToPage(1);
                  },
                  color: pinkColor,
                  title: "Save and Continue")
            ],
          ),
        ),
        SizedBox(
          height: 1.h,
        ),
        CustomText(
          text: "Back To Login",
          textSize: 12,
          underline: true,
          textColor: whiteColor,
        ),
        SizedBox(
          height: 2.h,
        ),
      ],
    );
  }

  pageTwo() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(15),
          margin: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              border: Border.all(color: const Color(0xffD175B6)),
              borderRadius: BorderRadius.circular(5)),
          child: Column(
            children: [
              CustomTextField(
                controller: TextEditingController(),
                heading: "List roles worked.",
                hintText: "Enter text here...",
                maxLines: 3,
              ),
              SizedBox(
                height: 1.h,
              ),
              CustomTextField(
                controller: TextEditingController(),
                heading: "What are your preferred pieces of gear?",
                hintText: "Enter text here...",
                maxLines: 3,
              ),
              SizedBox(
                height: 1.h,
              ),
              CustomTextField(
                controller: TextEditingController(),
                heading:
                    "List your certifications, accreditations and/or references.",
                hintText: "Enter text here...",
                maxLines: 3,
              ),
              SizedBox(
                height: 2.h,
              ),
              CustomButton(
                  onTap: () {
                    pageController.jumpToPage(2);
                  },
                  color: const Color(0xff6C61B0),
                  title: "Save and Continue")
            ],
          ),
        ),
        SizedBox(
          height: 1.h,
        ),
        CustomText(
          text: "Go Back",
          textSize: 12,
          underline: true,
          textColor: whiteColor,
        ),
        SizedBox(
          height: 2.h,
        ),
      ],
    );
  }

  pageThree() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(15),
          margin: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              border: Border.all(color: const Color(0xffD175B6)),
              borderRadius: BorderRadius.circular(5)),
          child: Column(
            children: [
              CustomTextField(
                controller: TextEditingController(),
                heading: "Tell us about your career highlights",
                hintText: "Enter text here...",
                maxLines: 5,
              ),
              SizedBox(
                height: 1.h,
              ),
              CustomTextField(
                controller: TextEditingController(),
                heading: "What are your professional goals",
                hintText: "Enter text here...",
                maxLines: 5,
              ),
              SizedBox(
                height: 1.h,
              ),
              CustomButton(
                  onTap: () {
                    pageController.jumpToPage(3);
                  },
                  color: const Color(0xff0087D1),
                  title: "Save and Continue")
            ],
          ),
        ),
        SizedBox(
          height: 1.h,
        ),
        CustomText(
          text: "Go Back",
          textSize: 12,
          underline: true,
          textColor: whiteColor,
        ),
        SizedBox(
          height: 2.h,
        ),
      ],
    );
  }

  pageFourth() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(15),
          margin: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              border: Border.all(color: const Color(0xffD175B6)),
              borderRadius: BorderRadius.circular(5)),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: CustomText(
                      text: "Roles",
                      textColor: Color(0xff00EEC5),
                      textSize: 12,
                    ),
                  ),
                  CustomText(
                    text: "Years of experience",
                    textColor: Color(0xff00EEC5),
                    textSize: 12,
                  ),
                ],
              ),
              SizedBox(
                height: 1.5.h,
              ),
              ListView.builder(
                  shrinkWrap: true,
                  itemCount: 8,
                  physics:NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    return Container(
                      margin: EdgeInsets.only(bottom: 1.h),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 15, vertical: 10),
                      decoration: BoxDecoration(
                          border: Border.all(color: whiteColor, width: 1),
                          borderRadius: BorderRadius.circular(5)),
                      child: Row(
                        children: [
                          Expanded(
                              child: CustomText(
                            text: "A1 - Operator",
                            textColor: whiteColor,
                            textSize: 10,
                          )),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 5, vertical: 5),
                            decoration: BoxDecoration(
                                border: Border.all(color: whiteColor, width: 1),
                                borderRadius: BorderRadius.circular(5)),
                            child: Row(
                              children: [
                                Image(
                                  image: const AssetImage(
                                      "assets/images/ic_minus.png"),
                                  height: 2.5.h,
                                ),
                                SizedBox(
                                  width: 10.w,
                                  child: Center(
                                    child: CustomText(
                                      text: "1",
                                      textColor: whiteColor,
                                      textSize: 11,
                                    ),
                                  ),
                                ),
                                Image(
                                  image: const AssetImage(
                                      "assets/images/ic_plus.png"),
                                  height: 2.5.h,
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                    );
                  }),
              SizedBox(
                height: 1.h,
              ),
            ],
          ),
        ),
        SizedBox(
          height: 1.h,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: CustomButton(
              onTap: () {
                pageController.jumpToPage(4);
              },
              color: const Color(0xff0087D1),
              title: "Save and Continue"),
        ),
        SizedBox(
          height: 1.h,
        ),
        CustomText(
          text: "Go Back",
          textSize: 12,
          underline: true,
          textColor: whiteColor,
        ),
        SizedBox(
          height: 2.h,
        ),
      ],
    );
  }

  pageFifth() {
    return Column(
      children: [
        Container(
          height: 12.h,
          width: 12.h,
          decoration: BoxDecoration(
              color: whiteColor, borderRadius: BorderRadius.circular(100)),
        ),
        SizedBox(
          height: 1.h,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomText(
              text: "Hi, ",
              textColor: whiteColor,
              fontWeight: FontWeight.w500,
              textSize: 20,
            ),
            CustomText(
              text: "Muhammad Asad",
              textColor: Color(0xff00BFCD),
              fontWeight: FontWeight.w500,
              textSize: 20,
            )
          ],
        ),
        Container(
          width: double.infinity,
          height: 50.h,
          padding: const EdgeInsets.all(15),
          margin: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              border: Border.all(color: const Color(0xffD175B6)),
              borderRadius: BorderRadius.circular(5)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomText(
                text: "Thanks for applying!".toUpperCase(),
                textColor: whiteColor,
                fontWeight: FontWeight.w500,
                textSize: 18,
              ),
              SizedBox(
                height: 4.h,
              ),
              CustomText(
                text: "You’ve successfully created your profile.",
                textColor: whiteColor,
                textSize: 14,
              ),
              SizedBox(
                height: 4.h,
              ),
              CustomText(
                text:
                    "Our team will evaluate this application based on  quality standards. An onboarding information email will be sent to “abc@abc.com” after evaluation.",
                textColor: whiteColor,
                textAlign: TextAlign.center,
                fontWeight: FontWeight.w300,
                textSize: 13,
              )
            ],
          ),
        ),
        SizedBox(
          height: 1.h,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: CustomButton(
              onTap: () {},
              color: const Color(0xff0087D1),
              title: "Log out".toUpperCase()),
        ),
        SizedBox(
          height: 1.h,
        ),
      ],
    );
  }
}
