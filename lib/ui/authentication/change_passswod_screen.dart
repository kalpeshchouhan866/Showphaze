import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../network/client/api_url.dart';
import '../../network/client/dio_client.dart';
import '../../widgets/colors.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text.dart';
import '../../widgets/custom_text_field.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final oldPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  var isOldPasswordOn = false.obs;
  var isNewPasswordOn = false.obs;
  var isConfirmPasswordOn = false.obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: CustomWidgets.noAppBar(),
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
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Column(
              children: [
                CommonToolBar(),
                SizedBox(
                  height: 5.h,
                ),
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: CustomText(
                    text: "LET US TAKE CARE OF YOUR CREWING NEEDS",
                    fontWeight: FontWeight.w400,
                    textAlign: TextAlign.center,
                    textColor: whiteColor,
                    textSize: 16,
                  ),
                ),
                SizedBox(
                  height: 4.h,
                ),
                CustomText(
                  text: "Change Password",
                  fontWeight: FontWeight.w500,
                  textAlign: TextAlign.center,
                  textColor: whiteColor,
                  textSize: 30,
                ),
                SizedBox(
                  height: 3.h,
                ),
                Obx(() {
                  return CustomTextField(
                      controller: oldPasswordController,
                      heading: "Old password:",
                      hintText: "Enter old password here",
                      password: !isOldPasswordOn.value,
                      maxLines: 1,
                      textInputAction: TextInputAction.done,
                      surfixIconColor: whiteColor,
                      onTapSurfix: () {
                        isOldPasswordOn.value = !isOldPasswordOn.value;
                      },
                      suffixIcon: isOldPasswordOn.value
                          ? "assets/images/ic_password_off.png"
                          : "assets/images/ic_password_on.png",
                      prefixIcon: "assets/images/ic_password.png");
                }),
                SizedBox(
                  height: 1.5.h,
                ),
                Obx(() {
                  return CustomTextField(
                      controller: newPasswordController,
                      heading: "New password:",
                      hintText: "Enter new password here",
                      password: !isNewPasswordOn.value,
                      maxLines: 1,
                      textInputAction: TextInputAction.done,
                      surfixIconColor: whiteColor,
                      onTapSurfix: () {
                        isNewPasswordOn.value = !isNewPasswordOn.value;
                      },
                      suffixIcon: isNewPasswordOn.value
                          ? "assets/images/ic_password_off.png"
                          : "assets/images/ic_password_on.png",
                      prefixIcon: "assets/images/ic_password.png");
                }),
                SizedBox(
                  height: 1.5.h,
                ),
                Obx(() {
                  return CustomTextField(
                      controller: confirmPasswordController,
                      heading: "Confirm password:",
                      hintText: "Enter confirm password here",
                      password: !isConfirmPasswordOn.value,
                      maxLines: 1,
                      textInputAction: TextInputAction.done,
                      surfixIconColor: whiteColor,
                      onTapSurfix: () {
                        isConfirmPasswordOn.value = !isConfirmPasswordOn.value;
                      },
                      suffixIcon: isConfirmPasswordOn.value
                          ? "assets/images/ic_password_off.png"
                          : "assets/images/ic_password_on.png",
                      prefixIcon: "assets/images/ic_password.png");
                }),
                SizedBox(
                  height: 6.h,
                ),
                CustomButton(
                    onTap: () {
                      hitApi();
                    },
                    color: const Color(0xffD175B6),
                    title: "Submit".toUpperCase()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  hitApi() async {
    if (!validate()) {
      return;
    }

    var map = {
      "newPassword": confirmPasswordController.text.trim(),
      "oldPassword": oldPasswordController.text.trim()
    };

    UserModel userModel = Get.find<Storage>().restoreUserData();

    CustomWidgets.showLoader();
    String url = '';
    if (userModel.userRole == "client") {
      url = ApiUrls.resetPasswordClient;
    } else if (userModel.userRole?.toLowerCase().contains("admin") ?? false) {
      url = ApiUrls.resetPasswordClient;
    } else {
      url = ApiUrls.resetPassword;
    }
    await DioClient().patch("$url${userModel.id ?? ""}", map).then((value) {
      Get.back();
      if (value != null) {
        if (value.data["status"] == 200) {
          Get.back();
          CustomWidgets.successSnackBar(
              content: "Password successfully changed.");
        }
      }
    });
  }

  bool validate() {
    if (oldPasswordController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter old password");
      return false;
    }
    if (newPasswordController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter old password");
      return false;
    }
    if (!CustomWidgets.validatePassword(newPasswordController.text.trim())) {
      CustomWidgets.errorSnackBar(
          content:
              "Password must contain at least one uppercase letter, one lowercase letter, one digit, one special character, and be at least 8 characters long");
      return false;
    }
    if (confirmPasswordController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter old password");
      return false;
    }
    if (newPasswordController.text.trim() !=
        confirmPasswordController.text.trim()) {
      CustomWidgets.errorSnackBar(content: "Password do no match");
      return false;
    }

    return true;
  }
}
