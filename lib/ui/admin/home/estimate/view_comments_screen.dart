import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:sizer/sizer.dart';

import '../../../../widgets/colors.dart';
import '../../../../widgets/custom_text.dart';
import '../../../../widgets/custom_widgets.dart';

class ViewCommentsScreen extends StatefulWidget {
  const ViewCommentsScreen({super.key});

  @override
  State<ViewCommentsScreen> createState() => _ViewCommentsScreenState();
}

class _ViewCommentsScreenState extends State<ViewCommentsScreen> {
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
          padding: const EdgeInsets.all(10.0),
          child: Column(
            children: [
              CommonToolBar(),
              SizedBox(
                height: 2.h,
              ),
              CustomText(
                text: "Comments",
                textColor: whiteColor,
                fontWeight: FontWeight.w400,
                textSize: 20,
              ),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                margin: const EdgeInsets.only(bottom: 5, top: 5),
                decoration: BoxDecoration(
                    border:
                        Border.all(color: whiteColor.withAlpha(30), width: 1.5),
                    borderRadius: BorderRadius.circular(5)),
                child: Column(
                  children: [
                    CustomText(
                      text: "Event Name (Session Name)",
                      textColor: whiteColor,
                      fontWeight: FontWeight.w400,
                    ),
                    CustomText(
                      text: "Position Name",
                      textColor: whiteColor,
                      fontWeight: FontWeight.w400,
                      textSize: 13,
                    ),
                    CustomText(
                      text: "Jan 14, 2024 12:00 pm - 2:30 pm",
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
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                      border: Border.all(color: pinkColor),
                      borderRadius: BorderRadius.circular(5)),
                  child: ListView.builder(
                      itemCount: 5,
                      shrinkWrap: true,
                      itemBuilder: (context, index) {
                        return Container(
                          padding: EdgeInsets.all(10),
                          margin: EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: index.isOdd
                                ? greenColor.withAlpha(40)
                                : whiteColor.withAlpha(40),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                      child: CustomText(
                                    text: index.isOdd
                                        ? "Admin Name"
                                        : "Client Name",
                                    textSize: 12,
                                    textColor:
                                        index.isOdd ? greenColor : whiteColor,
                                  )),
                                  CustomText(
                                    text: "15 Jan, 2023",
                                    textSize: 9,
                                    textColor:
                                    index.isOdd ? greenColor : whiteColor,
                                    fontWeight: FontWeight.w300,
                                  )
                                ],
                              ),
                              CustomText(
                                text: "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Curabitur faucibus venenatis tincidunt. Pellentesque habitant morbi tristique senectus et netus et malesuada fames ac turpis egestas. Donec vulputate bibendum nulla in viverra.",
                                textSize: 9,
                                textColor:
                                index.isOdd ? greenColor : whiteColor,
                              )
                            ],
                          ),
                        );
                      }),
                ),
              ),
              SizedBox(
                height: 1.h,
              ),
              CustomTextField(
                controller: TextEditingController(),
                hintText: "Type here",
                suffixIcon: "assets/images/ic_sent.png",
              )
            ],
          ),
        ),
      ),
    );
  }
}
