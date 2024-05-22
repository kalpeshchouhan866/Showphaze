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
        backgroundColor: Colors.transparent,
        appBar: CustomWidgets.noAppBar(),
        body: Container(
            height: double.infinity,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: const AssetImage("assets/images/bg_login_options.png"),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                  Colors.black.withOpacity(0.7),
                  BlendMode.darken,
                ),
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
                    padding: const EdgeInsets.all(15),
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
                        children: [
                          page1(),
                          page2(),
                          page3(),
                        ]),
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
            padding: EdgeInsets.symmetric(horizontal: 20),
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
                  child: CustomButton(
                    onTap: () {
                      pageController.jumpToPage(1);
                    },
                    color: pinkColor,
                    title: 'Next',
                    textColor: whiteColor,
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
            height: 7.h,
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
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
                  child: CustomButton(
                    onTap: () {
                      pageController.jumpToPage(2);
                    },
                    color: pinkColor,
                    title: 'Next',
                    textColor: whiteColor,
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
                  text: "Sessions",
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
            width: 50.w,
            child: Center(
              child: CustomButton(
                    onTap: () {
                      Get.back();
                    },
                    color: whiteColor,
                    title: 'Back',
                    textColor: pinkColor,
                  ),
            ),
          ),
          SizedBox(
            height: 1.h,
          )
              ],
            ),
    );
  }


}


class StepBar extends StatelessWidget {
  final contactInfoController = Get.put(ContactInfoController());

  @override
  Widget build(BuildContext context) {
    return Obx(
      () {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            StepIcon(
              icon: 'assets/images/ic_user.png',
              isActive: contactInfoController.pageIndex.value == 0,
            ),
            StepConnector(),
            StepIcon(
              icon: 'assets/images/ic_calender.png',
              isActive: contactInfoController.pageIndex.value == 1,
            ),
            StepConnector(),
            StepIcon(
              icon: "assets/images/ic_clock.png",
              isActive: contactInfoController.pageIndex.value == 2,
            ),
            StepConnector(),
            StepIcon(
              icon: 'assets/images/ic_password_on.png',
              isActive: contactInfoController.pageIndex.value == 3,
            ),
          ],
        );
      }
    );
  }
}

class StepIcon extends StatelessWidget {
  final String icon;
  final bool isActive;

  StepIcon({required this.icon, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: isActive ? pinkColor : Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(
          color: pinkColor,
          width: 2.0,
        ),
      ),
      child:Image(
          image: AssetImage(
            icon
          ),
        height: 3.h,
        color: isActive ? Colors.white : pinkColor,
      )
    );
  }
}

class StepConnector extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40.0,
      height: 2.0,
      color: pinkColor,
    );
  }
}
