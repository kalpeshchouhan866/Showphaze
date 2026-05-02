import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class AddExtraEmailDialog {
  static void showAddExtraEmailDialog(
      String eventId, Function(dynamic responseData) onSuccess) {
    final TextEditingController emailController = TextEditingController();
    final TextEditingController nameController = TextEditingController();
    showDialog(
        context: Get.context!,
        builder: (context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              side: const BorderSide(
                color: pinkColor,
                width: 1,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            backgroundColor: blackColor,
            title: const CustomText(
              text: "Add New Email",
              textColor: whiteColor,
              textSize: 14,
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomTextField(
                  controller: nameController,
                  hintText: "Full Name",
                  heading: "Name",
                ),
                const SizedBox(
                  height: 8,
                ),
                CustomTextField(
                  controller: emailController,
                  hintText: "Email Address",
                  heading: "Email",
                ),
              ],
            ),
            actions: [
              Row(
                children: [
                  Expanded(
                      child: CustomStrokeBtn(
                          onTap: () => Get.back(), title: "Cancel")),
                  const SizedBox(
                    width: 8,
                  ),
                  Expanded(
                    child: CustomButton(
                      onTap: () async {
                        if (nameController.text.isEmpty) {
                          CustomWidgets.errorSnackBar(
                            content: "Please enter name.",
                          );
                          return;
                        }
                        if (emailController.text.isEmpty) {
                          CustomWidgets.errorSnackBar(
                            content: "Please enter email address.",
                          );
                          return;
                        }

                        if (!GetUtils.isEmail(emailController.text)) {
                          CustomWidgets.errorSnackBar(
                            content: "Please enter valid email address.",
                          );
                          return;
                        }
                        Get.back();
                        CustomWidgets.showLoader();
                        await DioClient()
                            .put("${ApiUrls.addExtraEmails}?eventId=$eventId", {
                          "emailData": [
                            {
                              "email": CustomWidgets.sanitizeEmail(
                                  emailController.text),
                              "name": nameController.text
                            }
                          ]
                        }).then((value) async {
                          CustomWidgets.hideLoader();
                          if (value != null && value.statusCode == 200) {
                            CustomWidgets.successSnackBar(
                              content: "Email added successfully.",
                            );
                            // Pass the response data back to the caller
                            onSuccess(value.data);
                          } else {
                            CustomWidgets.errorSnackBar(
                              content: value?.data['message'] ??
                                  "Failed to add email.",
                            );
                          }
                        });
                      },
                      color: pinkColor,
                      title: "Add Email",
                    ),
                  ),
                ],
              ),
            ],
          );
        });
  }
}
