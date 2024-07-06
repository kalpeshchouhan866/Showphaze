import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/get_specific_position.dart';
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
import 'dart:math' as math;

class ClientSessionInfoScreen extends StatefulWidget {
  const ClientSessionInfoScreen({super.key});

  @override
  State<ClientSessionInfoScreen> createState() =>
      _ClientSessionInfoScreenState();
}

class _ClientSessionInfoScreenState extends State<ClientSessionInfoScreen> {
  final submittedEventsController = Get.put(SubmittedEventsController());

  @override
  void initState() {
    submittedEventsController.hitGetSpecificEventApi();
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
              Obx(() => Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(child: CustomText(
                    text: submittedEventsController.eventName.value,
                    textColor: whiteColor,
                  )),
                  SizedBox(
                    width: 2.w,
                  ),
                  Expanded(child: CustomText(
                    text: "(${submittedEventsController.sessionName.value})",
                    fontWeight: FontWeight.w300,
                    textColor: greenColor,
                  ))
                ],
              ),),
              SizedBox(
                height: 1.h,
              ),
              Expanded(
                child: Obx(() {
                  return ListView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: submittedEventsController.specificPosition.length,
                    itemBuilder: (context, index) {
                      PositionData? model = submittedEventsController.specificPosition[index];

                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          border: Border.all(color: whiteColor),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Column(
                          children: [
                            InkWell(
                              onTap: () {
                                bool isExpand = model.isExpand ?? false;
                                isExpand = !isExpand;
                                model.isExpand = isExpand;
                                submittedEventsController.specificPosition.refresh();
                              },
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        CustomText(
                                          text:  model.positionName ?? "N/a",
                                          textColor: whiteColor,
                                          textSize: 10,
                                        ),
                                        CustomText(
                                          text: CustomWidgets.formattedStringDates(model.startDate),
                                          textColor: whiteColor,
                                          textSize: 8,
                                        ),
                                        CustomText(
                                          text:"${CustomWidgets.formattedStringTime(model.timeIn ?? "N/A")} - ${CustomWidgets.formattedStringTime(model.timeOut ?? "N/a")}",
                                          textColor: whiteColor,
                                          textSize: 8,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Column(
                                          children: [
                                            Row(
                                              children: [
                                                CustomText(
                                                  text: "Complexity: ",
                                                  textColor: whiteColor.withAlpha(90),
                                                  textSize: 8,
                                                ),
                                                CustomText(
                                                  text: model.complexity.capitalizeFirst ?? "",
                                                  textColor: whiteColor,
                                                  textSize: 8,
                                                ),
                                              ],
                                            ),
                                            Row(
                                              children: [
                                                CustomText(
                                                  text: "Attire: ",
                                                  textColor: whiteColor.withAlpha(90),
                                                  textSize: 8,
                                                ),
                                                CustomText(
                                                  text: model.attire ,
                                                  textColor: whiteColor,
                                                  textSize: 8,
                                                ),
                                              ],
                                            ),
                                            Row(
                                              children: [
                                                CustomText(
                                                  text: "Info: ",
                                                  textColor: whiteColor.withAlpha(90),
                                                  textSize: 8,
                                                ),
                                                CustomText(
                                                  text: model.selectOption.capitalizeFirst ?? "",
                                                  textColor: whiteColor,
                                                  textSize: 8,
                                                ),
                                              ],
                                            ),

                                          ],
                                        ),
                                        SizedBox(
                                          width: 2.w,
                                        ),
                                        Transform.rotate(
                                          angle: (model.isExpand ?? false) ? -80 * math.pi / 80 : 0,
                                          child: Image(
                                            image: const AssetImage('assets/images/ic_arrow_down.png'),
                                            height: 3.h,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Visibility(
                              visible: model.isExpand ?? false,
                              child: Column(
                                children: [
                                  Divider(
                                    color: pinkColor,
                                    height: 2.h,
                                  ),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: RichText(
                                          text: TextSpan(
                                            children: [
                                              const TextSpan(
                                                text: 'Comments: ',
                                                style: TextStyle(
                                                  color: pinkColor,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ),
                                              TextSpan(
                                                text: model.positionDescription ?? "N/A",
                                                style: const TextStyle(
                                                  color: whiteColor, // Set white color for the rest of the text
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ),
                                            ],
                                          ),
                                          maxLines: 5,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  )
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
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
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: const EdgeInsets.all(15),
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
