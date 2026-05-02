import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/home/pre_book_contractors/controller/pre_book_contractors_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_calendar_with_range.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class AddHoldDownShiftDialog extends StatefulWidget {
  const AddHoldDownShiftDialog({super.key});

  @override
  State<AddHoldDownShiftDialog> createState() => _AddHoldDownShiftDialogState();
}

class _AddHoldDownShiftDialogState extends State<AddHoldDownShiftDialog> {
  final preBookContractorsController = Get.put(PreBookContractorsController());
  final commentController = TextEditingController();

  @override
  void initState() {
    preBookContractorsController.selectedContractors.clear();
    preBookContractorsController.selectedDates.clear();
    preBookContractorsController.externalRangeDates.clear();
    preBookContractorsController.startDateController.clear();
    preBookContractorsController.endDateController.clear();
    preBookContractorsController.selectedStartDate.value = null;
    preBookContractorsController.selectedEndDate.value = null;
    preBookContractorsController.isRangeCheckBox.value = false;

    commentController.clear();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.all(15),
        decoration: BoxDecoration(
            color: blackColor,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: pinkColor, width: 1)),
        padding: const EdgeInsets.all(15),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const CustomText(
                text: "Hold Down Shift",
                textSize: 12,
                textColor: whiteColor,
              ),
              SizedBox(
                height: 1.5.h,
              ),
              // MultipleContractorSelectDropdown(
              //   selectedContractors:
              //       preBookContractorsController.selectedContractors,
              //   onChanged: (newList) {
              //     setState(
              //       () {
              //         preBookContractorsController.selectedContractors
              //             .addAll(newList);
              //       },
              //     );
              //   },
              //   heading: "Select Contractors",
              //   isContractor: true,
              // ),
              // SizedBox(
              //   height: 1.5.h,
              // ),
              CustomCalendarWithRange(
                initialDate: DateTime.now(),
                startDate: DateTime.now(),
                endDate: DateTime(2030),
                onDatesSelected: (dates) => log(dates.length.toString()),
                externalRangeStart:
                    preBookContractorsController.selectedStartDate.value,
                externalRangeEnd:
                    preBookContractorsController.selectedEndDate.value,
              ),
              Row(
                children: [
                  Checkbox(
                    visualDensity: VisualDensity.compact,
                    checkColor: blackColor,
                    side: const BorderSide(color: whiteColor),
                    value: preBookContractorsController.isRangeCheckBox.value,
                    onChanged: (value) {
                      preBookContractorsController.isRangeCheckBox.value =
                          value!;
                      if (!value) {
                        preBookContractorsController.selectedStartDate.value =
                            null;
                        preBookContractorsController.selectedEndDate.value =
                            null;
                        preBookContractorsController.selectedDates.clear();
                        preBookContractorsController.selectedContractors
                            .clear();
                        preBookContractorsController.externalRangeDates.clear();
                        preBookContractorsController.startDateController
                            .clear();
                        preBookContractorsController.endDateController.clear();
                      }
                    },
                    activeColor: whiteColor,
                  ),
                  SizedBox(
                    width: 0.01.w,
                  ),
                  const Expanded(
                    child: CustomText(
                      text: "Select date range",
                      textColor: whiteColor,
                      textSize: 11,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 1.5.h,
              ),
              if (preBookContractorsController.isRangeCheckBox.value)
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _selectStartDate(context),
                        child: CustomTextField(
                          heading: "Start Date  ",
                          controller:
                              preBookContractorsController.startDateController,
                          hintText: "Select Date",
                          suffixIcon: 'assets/images/ic_calender.png',
                          textInputType: TextInputType.text,
                          textInputAction: TextInputAction.next,
                          enabled: false,
                        ),
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _selectEndDate(context),
                        child: CustomTextField(
                          heading: "End Date  ",
                          controller:
                              preBookContractorsController.endDateController,
                          hintText: "Select Date",
                          suffixIcon: 'assets/images/ic_calender.png',
                          textInputType: TextInputType.text,
                          textInputAction: TextInputAction.next,
                          enabled: false,
                        ),
                      ),
                    ),
                  ],
                ),
              SizedBox(
                height: 1.5.h,
              ),
              CustomTextField(
                controller: commentController,
                heading: "Comment:",
                hintText: "Type here...",
                maxLines: 4,
              ),
              SizedBox(
                height: 1.5.h,
              ),
              Row(
                children: [
                  Expanded(
                      child: CustomStrokeBtn(
                          onTap: () {
                            Get.back();
                          },
                          title: "Cancel")),
                  SizedBox(
                    width: 2.h,
                  ),
                  Expanded(
                      child: CustomButton(
                          onTap: () {
                            if (preBookContractorsController
                                .selectedDates.isEmpty) {
                              CustomWidgets.errorSnackBar(
                                  content: "Please select at least one date.");
                              return;
                            }

                            final data = {
                              "comment": commentController.text,
                              "contractorData": _buildContractorData(),
                              "holdDownShift": "holdDown"
                            };
                            Get.back();
                            preBookContractorsController
                                .hitCheckScheduledBookedDatesApi(data);
                          },
                          color: pinkColor,
                          title: "Submit"))
                ],
              )
            ],
          ),
        ),
      );
    });
  }

  List<Map<String, dynamic>> _buildContractorData() {
    final userModel = Get.find<Storage>().restoreUserData();

    final List<Map<String, dynamic>> result = [];
    final dates = preBookContractorsController.selectedDates;

    for (final date in dates) {
      result.add({
        "contractorId": userModel.id,
        "date": DateFormat('yyyy-MM-dd').format(date)
      });
    }
    return result;
  }

  Future<void> _selectStartDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      preBookContractorsController.selectedStartDate.value = picked;
      preBookContractorsController.startDateController.text =
          CustomWidgets.formattedStringDate(picked.toIso8601String());

      preBookContractorsController.updateExternalRange(
        picked,
        preBookContractorsController.selectedEndDate.value,
      );
    }
  }

  Future<void> _selectEndDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      preBookContractorsController.selectedEndDate.value = picked;
      preBookContractorsController.endDateController.text =
          CustomWidgets.formattedStringDate(picked.toIso8601String());
      preBookContractorsController.updateExternalRange(
        preBookContractorsController.selectedStartDate.value,
        picked,
      );
    }
  }
}

void showAddHoldDownContDialog() {
  showDialog(
      context: Get.context!,
      builder: (_) => StatefulBuilder(builder: (context, setState) {
            return const Dialog(
                // contentPadding: EdgeInsets.zero,
                insetPadding: EdgeInsets.zero,
                backgroundColor: Colors.black,
                child: AddHoldDownShiftDialog());
          }));
}
