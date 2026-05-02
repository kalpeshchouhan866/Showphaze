import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:interval_time_picker/interval_time_picker.dart';
import 'package:interval_time_picker/models/visible_step.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/ui/admin/contractors/contractors_controlller.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_time_picker.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class SessionManagementFunction {
  static final submittedContractorsController = Get.put(SubmitContractors());

  static void showFlagDialog(model) {
    TextEditingController remarkController = TextEditingController();
    bool isCurrentlyFlagged = model.isContractorFlagged ?? false;

    if (isCurrentlyFlagged) {
      // Show unflag confirmation dialog
      CustomAlertDialog.showAlertDialog(
        onTap: () async {
          Get.back();
          await submittedContractorsController.hitToggleContractorUnFlag(
            id: model.id!,
          );
          Get.back();
          // setState(() {});
        },
        title: "Alert",
        subTitle: "Are you sure you want to unflag this contractor?",
        btnText: "Unflag Contractor",
      );
      return;
    }

    // Show flag dialog with remark input (existing code)
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: blackColor,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: pinkColor, width: 1),
          ),
          padding: const EdgeInsets.all(15),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Center(
                child: const CustomText(
                  text: "Flag Contractor",
                  textColor: whiteColor,
                  textSize: 15,
                ),
              ),
              SizedBox(height: 2.h),
              Row(
                children: [
                  const CustomText(
                    text: "Name: ",
                    textColor: whiteColor,
                    textSize: 12,
                  ),
                  CustomText(
                    text: (model.preferredName != null &&
                            model.preferredName!.isNotEmpty)
                        ? model.preferredName!
                        : "${model.firstName ?? "N/A"} ${model.lastName ?? "N/A"}",
                    textColor: greenColor,
                    textSize: 12,
                  ),
                ],
              ),
              SizedBox(height: 1.h),
              CustomTextField(
                controller: remarkController,
                hintText: "Write your message here",
                heading: "Remark:",
                maxLines: 4,
              ),
              SizedBox(height: 2.h),
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      onTap: () {
                        Get.back();
                      },
                      color: Colors.grey,
                      title: "Close",
                      textSize: 12,
                    ),
                  ),
                  SizedBox(width: 2.w),
                  Expanded(
                    child: CustomButton(
                      onTap: () async {
                        if (remarkController.text.trim().isEmpty) {
                          CustomWidgets.errorSnackBar(
                              content: "Please enter a remark");
                          return;
                        }

                        Get.back();
                        await submittedContractorsController
                            .hitToggleContractorFlag(
                          id: model.id!,
                          remark: remarkController.text.trim(),
                        );
                        Get.back();
                        // setState(() {});
                      },
                      color: pinkColor,
                      title: "Send",
                      textSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

static Future<void> selectTime(
  BuildContext context,
  TextEditingController timeController,
  String posId, // Changed from int index to String posId
  void Function(String) updateEditedPosition, // Callback now takes String
) async {
  // TimeOfDay? pickedTime = await showIntervalTimePicker(
  //   interval: 30,
  //   context: context,
  //   visibleStep: VisibleStep.thirtieths,
  //   initialTime: TimeOfDay.now(),
  // );
    final TimeOfDay? pickedTime = await timePickerDialog(initialTime: TimeOfDay.now());


  if (pickedTime != null) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, pickedTime.hour, pickedTime.minute);
    final format = DateFormat.jm(); // e.g., 2:30 PM
    timeController.text = format.format(dt);

    updateEditedPosition(posId); // Pass posId, not index

    // log("Selected time for posId $posId: ${timeController.text}");
  }
}

  static Future<void> selectTimeForW2(
      BuildContext context, TextEditingController timeController,
      {TextEditingController? otherTimeController,
      bool isStartTime = true,
      PositionsDetails? data,
      String? timeZone}) async {
    // TimeOfDay? pickedTime = await showIntervalTimePicker(
    //   context: context,
    //   interval: 30,
    //   visibleStep: VisibleStep.thirtieths,
    //   initialTime: TimeOfDay.now(),
    // );
    final TimeOfDay? pickedTime = await timePickerDialog(initialTime: TimeOfDay.now());


    if (pickedTime != null) {
      final now = DateTime.now();
      final selectedTime = DateTime(
          now.year, now.month, now.day, pickedTime.hour, pickedTime.minute);
      final format = DateFormat.jm();
      timeController.text = format.format(selectedTime);

      if (otherTimeController != null && otherTimeController.text.isNotEmpty) {
        final otherTimeString =
            otherTimeController.text.trim().replaceAll(RegExp(r'\s+'), ' ');
        final timeFormat = DateFormat("hh:mm a");

        final parsedTime = timeFormat.parse(otherTimeString);
        final now = DateTime.now();
        final otherDateTime = DateTime(
          now.year,
          now.month,
          now.day,
          parsedTime.hour,
          parsedTime.minute,
        );

        final differenceInHours = isStartTime
            ? otherDateTime.difference(selectedTime).inHours.abs()
            : selectedTime.difference(otherDateTime).inHours.abs();

        // if (differenceInHours >= 16) {
        //   showDialog(
        //     context: Get.context!,
        //     builder: (_) => AlertDialog(
        //       contentPadding: EdgeInsets.zero,
        //       insetPadding: EdgeInsets.zero,
        //       backgroundColor: Colors.black,
        //       content: Container(
        //         width: double.infinity,
        //         height: 25.h,
        //         margin: const EdgeInsets.all(15),
        //         decoration: BoxDecoration(
        //             color: blackColor,
        //             borderRadius: BorderRadius.circular(6),
        //             border: Border.all(color: pinkColor, width: 1)),
        //         padding: const EdgeInsets.all(15),
        //         child: Column(
        //           children: [
        //             const CustomText(
        //               text: "Alert",
        //               textColor: whiteColor,
        //             ),
        //             SizedBox(
        //               height: 2.h,
        //             ),
        //             const CustomText(
        //               text:
        //                   "For W2 contractors, the maximum shift duration is 16 hours.",
        //               textColor: whiteColor,
        //               textAlign: TextAlign.center,
        //               textSize: 12,
        //             ),
        //             SizedBox(
        //               height: 2.5.h,
        //             ),
        //             Row(
        //               children: [
        //                 Expanded(
        //                     child: Padding(
        //                   padding: EdgeInsets.symmetric(
        //                       horizontal: isTab() ? 10.w : 15.w),
        //                   child: CustomStrokeBtn(
        //                       onTap: () {
        //                         Get.back();
        //                         if (isStartTime) {
        //                           timeController.text =
        //                               CustomWidgets.utcToTimezone(
        //                                   data?.actualEnd?.trim() ?? '',
        //                                   timeZone!);
        //                         } else {
        //                           timeController.text =
        //                               CustomWidgets.utcToTimezone(
        //                                   data?.actualStart?.trim() ?? '',
        //                                   timeZone!);
        //                         }
        //                         // timeController.clear();
        //                       },
        //                       title: "Close"),
        //                 ))
        //               ],
        //             )
        //           ],
        //         ),
        //       ),
        //     ),
        //   );
        // }
      }
    }
  }


}