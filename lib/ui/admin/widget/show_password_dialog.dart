import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/ui/client_side/home/controller/submitted_event_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:sizer/sizer.dart';
import '../../../network/client/api_url.dart';
import '../../../network/client/dio_client.dart';
import '../../../network/model/user_model.dart';
import '../../../storage/get_storage.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_text.dart';
import '../../../widgets/custom_text_field.dart';
import '../../../widgets/custom_widgets.dart';

void showPasswordDialog(SessionData model, int index, SubmittedEventsController submittedEventsController) {

  final passwordController = TextEditingController();
  var isPasswordOn = false.obs;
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
              CustomText(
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
                  CustomWidgets.showLoader();
                  await DioClient().patch(
                    "${ApiUrls.deleteSession}/${model.sId ?? ""}",
                    {"confirmationPassword": passwordController.text},
                  ).then((value) async {
                    Get.back();
                    if (value != null) {
                      if (value.statusCode == 200) {
                        // Add Delete Log
                        UserModel userModel =
                        Get.find<Storage>().restoreUserData();
                        await DioClient().put(
                            "${ApiUrls.addLog}/${submittedEventsController.eventId.value}",
                            {
                              "actionById": userModel.id,
                              "sessionId": model.sId,
                              "description":
                              "${model.sessionName} session is deleted",
                            });
                        submittedEventsController.sessionsList
                            .removeAt(index);
                        submittedEventsController.sessionsList.refresh();
                        submittedEventsController.hitGetSessionsApi(
                          hideLoader: true,
                        );
                      }
                    }
                  });
                },
                color: pinkColor,
                title: "Submit",
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
