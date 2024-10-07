import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:sizer/sizer.dart';
import '../../../widgets/colors.dart';
import '../../../widgets/custom_widgets.dart';

class ReportIssueScreen extends StatefulWidget {
  const ReportIssueScreen({super.key});

  @override
  State<ReportIssueScreen> createState() => _ReportIssueScreenState();
}

class _ReportIssueScreenState extends State<ReportIssueScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        // appBar: CustomWidgets.noAppBar(),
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
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                children: [
                  Row(
                    children: [
                      InkWell(
                        onTap: () {
                          Get.back();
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
                                CustomText(
                                  text: "Axis Event",
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.w400,
                                ),
                                CustomText(
                                  text: "G.A.V.",
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.w400,
                                  textSize: 11,
                                ),
                                CustomText(
                                  text: "01:00 pm - 09:00 pm",
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.w400,
                                  textSize: 9,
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
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    CustomText(
                                      text: 'Date Start:',
                                      textColor: pinkColor,
                                      fontWeight: FontWeight.w400,
                                      textSize: 12,
                                    ),
                                    CustomText(
                                      text: ' Jan 14, 2024',
                                      textAlign: TextAlign.end,
                                      textColor: whiteColor,
                                      fontWeight: FontWeight.w400,
                                      textSize: 12,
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
                                            text: "Time In: ",
                                            textColor: pinkColor,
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
                                            text: "Time End: ",
                                            textColor: pinkColor,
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
                                    Expanded(
                                      child: Row(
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
                                    ),
                                  ],
                                ),
                                Divider(
                                  color: pinkColor,
                                  height: 3.h,
                                ),
                                Row(
                                  children: [
                                    CustomText(
                                      text: "Info: ",
                                      textColor: pinkColor,
                                      textSize: 11,
                                      fontWeight: FontWeight.w400,
                                    ),
                                    CustomText(
                                      text: "Launch Provided",
                                      textColor: whiteColor,
                                      textSize: 11,
                                      fontWeight: FontWeight.w400,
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
                              ],
                            ),
                          ),
                          SizedBox(
                            height: 2.h,
                          ),
                        ],
                      ),
                    ),
                  ),
                  CustomButton(
                      onTap: () {
                        _showDialog();
                      },
                      color: redColor,
                      title: "Report Issue")
                ],
              ),
            ),
          ),
        ));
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
          height: 38.h,
          margin: EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: EdgeInsets.all(15),
          child: Column(
            children: [
              CustomText(
                text: "Report An Issue",
                textColor: whiteColor,
              ),
              SizedBox(
                height: 2.h,
              ),
              CustomTextField(
                controller: TextEditingController(),
                heading: "Please enter your issue:",
                hintText: "Please report your issue here...",
                maxLines: 4,
              ),
              SizedBox(
                height: 2.5.h,
              ),
              Row(
                children: [
                  Expanded(
                      child: CustomButton(
                          onTap: () {},
                          color: redColor,
                          title: "Report Issue")),
                  SizedBox(
                    width: 2.w,
                  ),
                  Expanded(
                      child:
                          CustomStrokeBtn(onTap: () {}, title: "Report Issue"))
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
