import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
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
import 'controller/submitted_event_controller.dart';

class ClientSessionInfoScreen extends StatefulWidget {
  const ClientSessionInfoScreen({super.key});

  @override
  State<ClientSessionInfoScreen> createState() =>
      _ClientSessionInfoScreenState();
}

class _ClientSessionInfoScreenState extends State<ClientSessionInfoScreen> {
  final submittedEventsController = Get.put(SubmittedEventsController());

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
              Expanded(
                child: ListView.builder(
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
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
                                              text: "Complexity:: ",
                                              textColor:
                                                  whiteColor.withAlpha(90),
                                              textSize: 8,
                                            ),
                                            CustomText(
                                              text: "Medium",
                                              textColor: whiteColor,
                                              textSize: 8,
                                            )
                                          ],
                                        ),
                                        Row(
                                          children: [
                                            CustomText(
                                              text: "Attire: ",
                                              textColor:
                                                  whiteColor.withAlpha(90),
                                              textSize: 8,
                                            ),
                                            CustomText(
                                              text: "AV Black",
                                              textColor: whiteColor,
                                              textSize: 8,
                                            )
                                          ],
                                        ),
                                        Row(
                                          children: [
                                            CustomText(
                                              text: "Info: ",
                                              textColor:
                                                  whiteColor.withAlpha(90),
                                              textSize: 8,
                                            ),
                                            CustomText(
                                              text: "LP",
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
                                                  text: "Actual Start: ",
                                                  textColor: whiteColor,
                                                  textSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                                CustomText(
                                                  text: " hh : mm : aa",
                                                  textColor: pinkColor,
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
                                                CustomText(
                                                  text: "Actual End: ",
                                                  textColor: whiteColor,
                                                  textSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                                CustomText(
                                                  text: " hh : mm : aa",
                                                  textColor: pinkColor,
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
                                                  text: "OT: ",
                                                  textColor: pinkColor,
                                                  textSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                                CustomText(
                                                  text: " hh : mm : aa",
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
                                                  text: "DT: ",
                                                  textColor: pinkColor,
                                                  textSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                                CustomText(
                                                  text: " hh : mm : aa",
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
                                                  text: "Meal Penalty: ",
                                                  textColor: pinkColor,
                                                  textSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                                CustomText(
                                                  text: " No",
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
                                                  text: "1st Break:: ",
                                                  textColor: pinkColor,
                                                  textSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                                CustomText(
                                                  text: " hh : mm : aa",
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
                                                  text: "In: ",
                                                  textColor: pinkColor,
                                                  textSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                                CustomText(
                                                  text: " hh : mm : aa",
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
                                                  text: "2nd Break:: ",
                                                  textColor: pinkColor,
                                                  textSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                                CustomText(
                                                  text: " hh : mm : aa",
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
                                                  text: "In: ",
                                                  textColor: pinkColor,
                                                  textSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                                CustomText(
                                                  text: " hh : mm : aa",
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
                                            text: "Notes: ",
                                            textColor: whiteColor,
                                            textSize: 10,
                                            fontWeight: FontWeight.w400,
                                          ),
                                          Expanded(
                                            child: CustomText(
                                              text:
                                                  "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Phasellus sed libero sit amet urna hendrerit sollicitudin.",
                                              textColor: whiteColor,
                                              textSize: 9,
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
              ),
              SizedBox(
                height: 2.h,
              ),
              // CustomButton(
              //     onTap: () {
              //       _showAddPositionDialog();
              //     },
              //     color: pinkColor,
              //     title: "Add Position")
            ],
          ),
        ),
      ),
    );
  }

  void _showAddPositionDialog() {
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          height: 85.h,
          margin: EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: EdgeInsets.all(15),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 0.5.h,
                  ),
                  Center(
                    child: CustomText(
                      text: "Add Position",
                      fontWeight: FontWeight.w400,
                      textAlign: TextAlign.center,
                      textColor: whiteColor,
                      textSize: 14,
                    ),
                  ),
                  SizedBox(
                    height: 1.5.h,
                  ),
                  CustomTextField(
                    controller: TextEditingController(),
                    hintText: "Type here to search position...",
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
                            submittedEventsController.radioOption.value = 0;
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
                                        color: submittedEventsController
                                                    .radioOption.value ==
                                                0
                                            ? pinkColor
                                            : Colors.transparent),
                                  )),
                              CustomText(
                                text: "  Launch Provided",
                                textSize: 12,
                                fontWeight: FontWeight.w300,
                                textColor: submittedEventsController
                                            .radioOption.value ==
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
                            submittedEventsController.radioOption.value = 1;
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
                                        color: submittedEventsController
                                                    .radioOption.value ==
                                                1
                                            ? pinkColor
                                            : Colors.transparent),
                                  )),
                              CustomText(
                                text: "  1 Hour Walkaway",
                                textSize: 12,
                                fontWeight: FontWeight.w300,
                                textColor: submittedEventsController
                                            .radioOption.value ==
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
                  Row(
                    children: [
                      Expanded(
                          child: CustomButton(
                              onTap: () {},
                              color: pinkColor,
                              title: "Add Position")),
                      SizedBox(
                        width: 4.w,
                      ),
                      Expanded(
                          child: CustomStrokeBtn(onTap: () {}, title: "Cancel"))
                    ],
                  ),
                  SizedBox(
                    height: 1.5.h,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
