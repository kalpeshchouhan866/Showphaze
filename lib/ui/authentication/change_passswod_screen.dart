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
import 'package:showphaze/widgets/custom_background_container.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final oldPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool isPasswordValid(String password) {
    return password.length >= 8 &&
        password.contains(RegExp(r'[A-Z]')) &&
        password.contains(RegExp(r'[a-z]')) &&
        password.contains(RegExp(r'[0-9]')) &&
        password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
  }

  var isOldPasswordOn = false.obs;
  var isNewPasswordOn = false.obs;
  var isConfirmPasswordOn = false.obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: CustomWidgets.noAppBar(),
      body: CustomBackgroundContainer(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CommonToolBar(),
                SizedBox(
                  height: 5.h,
                ),
                // Padding(
                //   padding: const EdgeInsets.all(20.0),
                //   child: CustomText(
                //     text: "LET US TAKE CARE OF YOUR CREWING NEEDS",
                //     fontWeight: FontWeight.w400,
                //     textAlign: TextAlign.center,
                //     textColor: whiteColor,
                //     textSize: 16,
                //   ),
                // ),
                SizedBox(
                  height: 8.h,
                ),
                const CustomText(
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
                PasswordValidationWidget(controller: newPasswordController),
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
    } else if (userModel.userRole == "FreelanceEC") {
      url = ApiUrls.resetPasswordFreelanceEc;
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
    if (!isPasswordValid(newPasswordController.text.trim())) {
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

// ...existing code...

class PasswordValidationWidget extends StatefulWidget {
  final TextEditingController controller;
  const PasswordValidationWidget({super.key, required this.controller});

  @override
  State<PasswordValidationWidget> createState() =>
      _PasswordValidationWidgetState();
}

class _PasswordValidationWidgetState extends State<PasswordValidationWidget> {
  late String password;

  @override
  void initState() {
    super.initState();
    password = widget.controller.text;
    widget.controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    setState(() {
      password = widget.controller.text;
    });
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  final List<String> _passwordRequirements = [
    "At least 8 characters",
    "At least one uppercase letter",
    "At least one lowercase letter",
    "At least one number",
    "At least one special character",
  ];

  @override
  Widget build(BuildContext context) {
    bool hasMinLength = password.length >= 8;
    bool hasUppercase = password.contains(RegExp(r'[A-Z]'));
    bool hasLowercase = password.contains(RegExp(r'[a-z]'));
    bool hasDigit = password.contains(RegExp(r'[0-9]'));
    bool hasSpecialChar = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));

    bool checkRequirement(String requirement) {
      switch (requirement) {
        case "At least 8 characters":
          return hasMinLength;
        case "At least one uppercase letter":
          return hasUppercase;
        case "At least one lowercase letter":
          return hasLowercase;
        case "At least one number":
          return hasDigit;
        case "At least one special character":
          return hasSpecialChar;
        default:
          return false;
      }
    }

    Color getColor(bool valid) => valid ? nameColor : Colors.red;
    Icon getIcon(bool valid) => Icon(
          valid ? Icons.check_circle : Icons.cancel,
          color: getColor(valid),
          size: 18,
        );

    return Padding(
      padding:
          const EdgeInsets.only(top: 8.0, left: 2.0, right: 2.0, bottom: 2.0),
      // child: Column(
      //   crossAxisAlignment: CrossAxisAlignment.start,
      //   children: [
      //     Row(
      //       children: [
      //         getIcon(hasMinLength),
      //         const SizedBox(width: 4),
      //         CustomText(
      //           text: "At least 8 characters",
      //           textColor: getColor(hasMinLength),
      //           textSize: 11,
      //         ),
      //         const SizedBox(width: 10),
      //         getIcon(hasUppercase),
      //         const SizedBox(width: 4),
      //         CustomText(
      //           text: "At least one uppercase letter",
      //           textColor: getColor(hasUppercase),
      //           textSize: 11,
      //         ),
      //       ],
      //     ),
      //     const SizedBox(height: 2),
      //     Row(
      //       children: [
      //         getIcon(hasLowercase),
      //         const SizedBox(width: 4),
      //         CustomText(
      //           text: "At least one lowercase letter",
      //           textColor: getColor(hasLowercase),
      //           textSize: 11,
      //         ),
      //         const SizedBox(width: 10),
      //         getIcon(hasDigit),
      //         const SizedBox(width: 4),
      //         CustomText(
      //           text: "At least one number",
      //           textColor: getColor(hasDigit),
      //           textSize: 11,
      //         ),
      //       ],
      //     ),
      //     const SizedBox(height: 2),
      //     Row(
      //       children: [
      //         getIcon(hasSpecialChar),
      //         const SizedBox(width: 4),
      //         CustomText(
      //           text: "At least one special character",
      //           textColor: getColor(hasSpecialChar),
      //           textSize: 11,
      //         ),
      //       ],
      //     ),
      //   ],
      // ),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.start,
        children: [
          for (var requirement in _passwordRequirements)
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                getIcon(checkRequirement(requirement)),
                const SizedBox(width: 4),
                CustomText(
                  text: requirement,
                  textColor: getColor(checkRequirement(requirement)),
                  textSize: 11,
                ),
              ],
            ),
        ],
      ),
    );
  }
}
