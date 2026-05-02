import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class PaymentScheduleDialog extends StatefulWidget {
  final Function(DateTime) onSave;
  final DateTime? initialDate;

  const PaymentScheduleDialog({
    Key? key,
    required this.onSave,
    this.initialDate,
  }) : super(key: key);

  @override
  State<PaymentScheduleDialog> createState() => _PaymentScheduleDialogState();
}

class _PaymentScheduleDialogState extends State<PaymentScheduleDialog> {
  final TextEditingController _dateController = TextEditingController();
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    if (widget.initialDate != null) {
      _selectedDate = widget.initialDate;
      _dateController.text =
          CustomWidgets.formattedStringDate(_selectedDate!.toIso8601String());
    }
  }

  @override
  void dispose() {
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(3000),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateController.text =
            CustomWidgets.formattedStringDate(picked.toIso8601String());
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.zero,
      backgroundColor: Colors.black,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: pinkColor),
      ),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.all(15),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: blackColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: pinkColor, width: 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: CustomText(
                text: "Enter Expected Payment Date",
                fontWeight: FontWeight.w400,
                textAlign: TextAlign.center,
                textColor: whiteColor,
                textSize: 14,
              ),
            ),
            SizedBox(height: 2.h),
            const CustomText(
              text:
                  "Please provide the Expected Payment Date before marking this purchase order as 'Schedule Payment.' This ensures accurate tracking of upcoming payments.",
              textColor: whiteColor,
              textAlign: TextAlign.center,
              textSize: 11,
              fontWeight: FontWeight.w300,
            ),
            SizedBox(height: 2.h),
            InkWell(
              onTap: () => _selectDate(context),
              child: CustomTextField(
                heading: "Expected Payment Date",
                controller: _dateController,
                hintText: "Select Date",
                suffixIcon: 'assets/images/ic_calender.png',
                textInputType: TextInputType.text,
                textInputAction: TextInputAction.done,
                enabled: false,
              ),
            ),
            SizedBox(height: 2.5.h),
            Row(
              children: [
                Expanded(
                  child: CustomStrokeBtn(
                    onTap: () => Get.back(),
                    title: "Close",
                  ),
                ),
                SizedBox(width: 4.w),
                Expanded(
                  child: CustomButton(
                    onTap: () {
                      if (_selectedDate == null) {
                        CustomWidgets.errorSnackBar(
                            content: "Please select expected payment date");
                        return;
                      }
                      // Format DateTime to string in yyyy-MM-dd format
                      Get.back();
                      widget.onSave(_selectedDate!);
                    },
                    color: pinkColor,
                    title: "Save",
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
