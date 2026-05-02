import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/controllers/admin_events_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class DeleteEventDialoge {
  static void showAlertDialog(
      {dynamic model,
      int? index,
      final String? eventId,
      AdminEventsController? adminEventsController,
      bool? isFromEvent}) {
    Get.back();
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          height: 24.h,
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              const CustomText(
                text: "Delete",
                textColor: whiteColor,
              ),
              SizedBox(
                height: 2.h,
              ),
              const CustomText(
                text: "Are you sure you want to delete this event?",
                textColor: whiteColor,
                textAlign: TextAlign.center,
                textSize: 12,
              ),
              SizedBox(
                height: 2.5.h,
              ),
              Row(
                children: [
                  Expanded(
                      child: CustomButton(
                          onTap: () {
                            Get.back();
                            // submittedEventsController.eventId.value = widget.eventData.sId!;
                            showPasswordDialog(model, index!, eventId!,
                                adminEventsController!, isFromEvent!);
                          },
                          color: redColor,
                          title: "Delete")),
                  SizedBox(
                    width: 4.w,
                  ),
                  Expanded(
                      child: CustomStrokeBtn(
                          onTap: () {
                            Get.back();
                          },
                          title: "Cancel"))
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  static void showPasswordDialog(model, int index, String eventId,
      AdminEventsController adminEventsController, bool isFromEvent) {
    final passwordController = TextEditingController();
    var isPasswordOn = false.obs;
    var isLoading = false.obs;

    showDialog(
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
              children: [
                const CustomText(
                  text: "Please enter the password to confirm",
                  textColor: whiteColor,
                  textAlign: TextAlign.center,
                  textSize: 12,
                ),
                SizedBox(height: 2.5.h),
                Obx(() {
                  return CustomTextField(
                    controller: passwordController,
                    heading: "Password",
                    hintText: "Enter password here",
                    password: !isPasswordOn.value,
                    maxLines: 1,
                    textInputAction: TextInputAction.done,
                    surfixIconColor: whiteColor,
                    onTapSurfix: () {
                      isPasswordOn.value = !isPasswordOn.value;
                    },
                    suffixIcon: isPasswordOn.value
                        ? "assets/images/ic_password_off.png"
                        : "assets/images/ic_password_on.png",
                    prefixIcon: "assets/images/ic_password.png",
                  );
                }),
                SizedBox(height: 2.5.h),
                CustomButton(
                  onTap: () async {
                    Get.back();
                    isLoading.value = true;
                    if (isLoading.value) {
                      CustomWidgets.showLoader();
                    }
                    await DioClient().patch(
                      "${ApiUrls.deleteEvent}/${model.sId ?? ""}",
                      {"confirmationPassword": passwordController.text},
                    ).then((value) async {
                      isLoading.value = false;
                      Get.back();
                      CustomWidgets.successSnackBar(
                          content: "Event deleted successfully.");
                      if (value != null && value.statusCode == 200) {
                        // Add Delete Log
                        UserModel userModel =
                            Get.find<Storage>().restoreUserData();
                        await DioClient().put("${ApiUrls.addLog}/$eventId", {
                          "actionById": userModel.id,
                          "sessionId": model.sId,
                          "description": "${model.eventName} event is deleted",
                        });

                        //  submittedEventsController.newRequestList.removeAt(index);
                        // Optionally, refetch session data if needed
                        if (isFromEvent) {
                          adminEventsController.hitNewRequestsSuperAdminApi();
                        } else {
                          adminEventsController.hitGetActionRequiredApi();
                        }
                      }
                    });
                  },
                  color: pinkColor,
                  title: "Submit",
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
