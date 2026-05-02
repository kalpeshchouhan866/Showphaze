import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/phone_formatter.dart';
import 'package:sizer/sizer.dart';

class BuildBillingFormWidget extends StatelessWidget {
  final TextEditingController billingFullNameController;
  final TextEditingController billingEmailController;
  final TextEditingController billingPhoneController;

  final Function() onConfirm;
  final Function() onCancel;

  const BuildBillingFormWidget({
    super.key,
    required this.billingFullNameController,
    required this.billingEmailController,
    required this.billingPhoneController,
    required this.onConfirm,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: pinkColor),
      ),
      child: Column(
        children: [
          CustomTextField(
              controller: billingFullNameController,
              hintText: "Full Name",
              heading: "Full Name"),
          // SizedBox(height: .5.h),
          CustomTextField(
            controller: billingEmailController,
            hintText: "Email",
            heading: "Email",
            textInputType: TextInputType.emailAddress,
          ),
          // SizedBox(height: .5.h),
          CustomTextField(
            controller: billingPhoneController,
            hintText: "Phone number",
            heading: "Phone number",
            textInputType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              PhoneNumberFormatter(),
            ],
            maxLength: 12,
          ),
          SizedBox(height: 1.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // InkWell(onTap: onCancel, child: Icon(Icons.close, color: whiteColor, size: 22)),
              Expanded(child: CustomStrokeBtn(onTap: onCancel, title: "Close")),
              SizedBox(width: 1.w),
              Expanded(
                  child: CustomButton(
                      onTap: onConfirm, color: pinkColor, title: "Add")),
              // InkWell(onTap: onConfirm, child: Icon(Icons.check, color: whiteColor, size: 22)),
            ],
          ),
          SizedBox(height: 1.h),
        ],
      ),
    );
  }
}