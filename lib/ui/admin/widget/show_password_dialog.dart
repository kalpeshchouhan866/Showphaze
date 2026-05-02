import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:sizer/sizer.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_text.dart';
import '../../../widgets/custom_text_field.dart';

class ShowPasswordDialog {
  static Future<String?> showConfirmTextFieldDialog({
    required VoidCallback onTap,
    required String title,
    String? btnText,
    String? hintText,
    bool isHaveValidation = true,
    bool isPassword = false,
  }) async {
    final textController = TextEditingController();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    return await showDialog<String>(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: SingleChildScrollView(
          child: Container(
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  text: title,
                  textColor: whiteColor,
                  textAlign: TextAlign.center,
                  textSize: 12,
                ),
                SizedBox(height: 2.5.h),
                Form(
                  key: formKey,
                  child: Column(
                    children: [
                      CustomTextField(
                        controller: textController,
                        hintText: hintText ?? "Confirm",
                        maxLines: 1,
                        
                        password: isPassword,
                        textInputAction: TextInputAction.done,
                        surfixIconColor: whiteColor,
                        validator: (value) {
                          if (isHaveValidation) {
                            // Apply validation only if isHaveValidation is true
                            if (value == null || value.isEmpty) {
                              return 'Please enter confirmation text';
                            }
                            if (value.trim().toLowerCase() != 'confirm') {
                              return 'Confirmation text must be "confirm"';
                            }
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 2.5.h),
                    ],
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: CustomStrokeBtn(
                          onTap: () {
                            Get.back();
                          },
                          title: "Cancel"),
                    ),
                    SizedBox(width: 2.h),
                    Expanded(
                      child: CustomButton(
                        onTap: () {
                          if (isHaveValidation &&
                              formKey.currentState!.validate()) {
                            onTap();
                          } else {
                            Get.back(result: textController.text);
                          }
                        },
                        color: pinkColor,
                        title: btnText ?? "Approve",
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
