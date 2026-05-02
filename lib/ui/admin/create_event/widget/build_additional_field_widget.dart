import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:sizer/sizer.dart';

class BuildAdditionalFieldWidget extends StatefulWidget {
  final int index;
  final RxList<Map<String, dynamic>> additionalFieldList;
  final Future<void> Function(BuildContext, bool, int, bool,
      {bool isFromAdditional}) selectTime;
  final Future<void> Function(BuildContext, bool, int, bool) selectDatePosition;
  final void Function({Map<String, dynamic>? fieldData}) addNewAdditionalField;
  const BuildAdditionalFieldWidget(
      {super.key,
      required this.index,
      required this.additionalFieldList,
      required this.selectTime,
      required this.selectDatePosition,
      required this.addNewAdditionalField});

  @override
  State<BuildAdditionalFieldWidget> createState() =>
      _BuildAdditionalFieldWidgetState();
}

class _BuildAdditionalFieldWidgetState
    extends State<BuildAdditionalFieldWidget> {
  final buildYourEventController = Get.put(BuildYourEventController());

  void _deleteAdditionalField(int index) {
    setState(() {
      widget.additionalFieldList.removeAt(index);
      buildYourEventController.isAdditionalPickTimeEnables1.removeAt(index);
      buildYourEventController.isAdditionalTBDEnables1.removeAt(index);
    });
  }

  void _clearAdditionalFields() {
    setState(() {
      for (var field in widget.additionalFieldList) {
        field['startDateController']?.clear();
        field['quantityController']?.clear();
        field['numberOfHoursController']?.clear();
        field['timeInController']?.clear();
        field['timeEndController']?.clear();
      }
      widget.additionalFieldList.clear();
      buildYourEventController.isAdditionalPickTimeEnables1.clear();
      buildYourEventController.isAdditionalTBDEnables1.clear();
      widget.additionalFieldList(); // Add a default field
    });
  }

  void toggleAdditionalPickTimeTBD(int index) {
    buildYourEventController.isAdditionalTBDEnables1[index] =
        !buildYourEventController.isAdditionalTBDEnables1[index];
    buildYourEventController.isAdditionalPickTimeEnables1[index] =
        !buildYourEventController.isAdditionalPickTimeEnables1[index];

    if (buildYourEventController.isAdditionalTBDEnables1[index]) {
      widget.additionalFieldList[index]['timeInController'].text = "";
      widget.additionalFieldList[index]['timeEndController'].text = "";
    } else {
      widget.additionalFieldList[index]['numberOfHoursController'].text = "";
    }
  }

  @override
  Widget build(BuildContext context) {
    final field = widget.additionalFieldList[widget.index];
    return Obx(() {
      final showPickTime = buildYourEventController
                  .isAdditionalPickTimeEnables1.length >
              widget.index &&
          buildYourEventController.isAdditionalPickTimeEnables1[widget.index];

      final showTBD = buildYourEventController.isAdditionalTBDEnables1.length >
              widget.index &&
          buildYourEventController.isAdditionalTBDEnables1[widget.index];

      return Container(
        margin: EdgeInsets.only(bottom: 2.h),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
            border: Border.all(width: 1.5, color: pinkColor),
            color: appColor.withOpacity(0.8),
            borderRadius: BorderRadius.circular(10)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      // Handle Date Picker
                      widget.selectDatePosition(
                          context, true, widget.index, false);
                    },
                    child: CustomTextField(
                      heading: "Start Date",
                      controller: field['startDateController'],
                      hintText: "Type here...",
                      suffixIcon: 'assets/images/ic_calender.png',
                      textInputType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      enabled: false,
                    ),
                  ),
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: CustomTextField(
                    controller: field['quantityController'],
                    heading: "Quantity",
                    textInputType: TextInputType.number,
                    hintText: "0",
                  ),
                ),
              ],
            ),
            SizedBox(height: 0.8.h),
            // if (showPickTime)
            //   TextButton(
            //     onPressed: () => toggleAdditionalPickTimeTBD(widget.index),
            //     child: CustomText(
            //       text: "TBD?",
            //       textColor: pinkColor,
            //       fontWeight: FontWeight.w600,
            //     ),
            //   )
            // else if (showTBD)
            //   TextButton(
            //       onPressed: () => toggleAdditionalPickTimeTBD(widget.index),
            //       child: CustomText(
            //         text: "PickTime?",
            //         textColor: pinkColor,
            //         fontWeight: FontWeight.w600,
            //       )),
            if (showPickTime)
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        // Handle Time Picker
                        widget.selectTime(context, true, widget.index, false,
                            isFromAdditional: true);
                      },
                      child: CustomTextField(
                        controller: field['timeInController'],
                        enabled: false,
                        heading: "Time In",
                        suffixHeadingWidget: TextButton(
                          onPressed: () =>
                              toggleAdditionalPickTimeTBD(widget.index),
                          child: const CustomText(
                            text: "TBD?",
                            textColor: pinkColor,
                            fontWeight: FontWeight.w600,
                            textSize: 11,
                          ),
                        ),
                        hintText: "Select Time",
                        suffixIcon: "assets/images/ic_white_clock.png",
                      ),
                    ),
                  ),
                  SizedBox(width: 3.w),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        // Handle Time Picker
                        widget.selectTime(context, false, widget.index, false,
                            isFromAdditional: true);
                      },
                      child: CustomTextField(
                        controller: field['timeEndController'],
                        heading: "Time End",
                        suffixHeadingWidget: const TextButton(
                          onPressed: null,
                          child: CustomText(
                            text: "",
                            textColor: pinkColor,
                            fontWeight: FontWeight.w600,
                            textSize: 11,
                          ),
                        ),
                        enabled: false,
                        hintText: "Select Time",
                        suffixIcon: "assets/images/ic_white_clock.png",
                      ),
                    ),
                  ),
                ],
              )
            else if (showTBD)
              Row(
                children: [
                  Expanded(
                      child: CustomTextField(
                    controller: field['numberOfHoursController'],
                    enabled: true,
                    heading: "No of Hours ",
                    suffixHeadingWidget: TextButton(
                      onPressed: () =>
                          toggleAdditionalPickTimeTBD(widget.index),
                      child: const CustomText(
                        text: "PickTime?",
                        textColor: pinkColor,
                        fontWeight: FontWeight.w600,
                        textSize: 11,
                      ),
                    ),
                    hintText: "10",
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    // suffixIcon: "assets/images/ic_white_clock.png",
                  )),
                  SizedBox(
                    width: 3.w,
                  ),
                  // Expanded(
                  //     child: InkWell(
                  //   onTap: () {
                  //     _selectTime(context, false);
                  //   },
                  //   child: CustomTextField(
                  //       controller: timeEndController,
                  //       heading: "Time End ",
                  //       enabled: false,
                  //       hintText: "Select Time",
                  //       suffixIcon: "assets/images/ic_white_clock.png"),
                  // )),
                ],
              ),
            SizedBox(height: 0.8.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CustomText(
                        text: "OverNight", textSize: 12, textColor: whiteColor),
                    Transform.scale(
                      scale: 1.2,
                      child: Obx(
                        () => Checkbox(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5)),
                          visualDensity: VisualDensity.compact,
                          side: const BorderSide(color: pinkColor),
                          activeColor: pinkColor,
                          checkColor: whiteColor,
                          value: field["isOvernight"].value,
                          onChanged: (value) {
                            field['isOvernight'].value = value!;
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                !buildYourEventController.addAllDatesofSession.value
                    ? Row(
                        children: [
                          //Copy Button
                          InkWell(
                            onTap: () {
                              // _showDeleteSessionDialog(model, index);
                              // _addNewField();
                              widget.addNewAdditionalField(
                                  fieldData:
                                      widget.additionalFieldList[widget.index]);
                            },
                            child: Image(
                              image: const AssetImage(
                                  "assets/images/ic_square.png"),
                              height: 5.2.h,
                            ),
                          ),
                          SizedBox(
                            width: 3.w,
                          ),
                          if (widget.additionalFieldList.length > 1)
                            InkWell(
                              onTap: () {
                                // _showDeleteSessionDialog(model, index);
                                _deleteAdditionalField(widget.index);
                              },
                              child: Image(
                                image: const AssetImage(
                                    "assets/images/ic_delete_admin.png"),
                                height: 5.2.h,
                              ),
                            ),
                        ],
                      )
                    : Row(
                        children: [
                          //Copy Button
                          InkWell(
                            onTap: () {
                              // _showDeleteSessionDialog(model, index);
                              // _addNewField();
                              widget.addNewAdditionalField(
                                  fieldData:
                                      widget.additionalFieldList[widget.index]);
                            },
                            child: Image(
                              image: const AssetImage(
                                  "assets/images/ic_square.png"),
                              height: 5.2.h,
                            ),
                            //  Container(
                            //   height: 5.2.h,
                            //   width: 11.w,
                            //   decoration: BoxDecoration(
                            //       color: whiteColor,
                            //       borderRadius: BorderRadius.circular(8)),
                            //   child: const Center(
                            //     child: Icon(
                            //       Icons.add,
                            //       color: pinkColor,
                            //       size: 30,
                            //     ),
                            //   ),
                            // ),
                          ),
                          SizedBox(
                            width: 3.w,
                          ),
                          InkWell(
                            onTap: () {
                              // _showDeleteSessionDialog(model, index);
                              _deleteAdditionalField(widget.index);
                            },
                            child: Image(
                              image: const AssetImage(
                                  "assets/images/ic_delete_admin.png"),
                              height: 5.2.h,
                            ),
                          ),
                        ],
                      )
              ],
            ),
          ],
        ),
      );
    });
  }
}
