import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/admin/widget/show_password_dialog.dart';
import 'package:showphaze/ui/profile/controller/profile_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import 'package:showphaze/widgets/custom_background_container.dart';

class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: CustomBackgroundContainer(
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    CommonToolBar(),
                    SizedBox(
                      height: 5.h,
                    ),
                    const CustomText(
                      text: "Delete Account",
                      style: TextStyle(
                        color: redColor,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(
                      height: 2.h,
                    ),
                    Container(
                      alignment: Alignment.centerLeft,
                      child: const CustomText(
                        text: "Your Security Matters to Us",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 2.h,
                    ),
                    const CustomText(
                      text:
                          "We prioritize your security and strive to provide the best experience for our users. We understand that sometimes you may choose to delete your account, but please consider the following before proceeding:",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(
                      height: 2.h,
                    ),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        BulletPoint(
                          text:
                              "Deleting your account is a permanent and irreversible action.",
                        ),
                        SizedBox(height: 10),
                        BulletPoint(
                          text:
                              "All your information will be deleted permanently and cannot be recovered.",
                        ),
                        SizedBox(height: 10),
                        BulletPoint(
                          text:
                              "You are always welcome to sign up again for a fresh start if you change your mind in the future.",
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 2.h,
                    ),
                    Container(
                      alignment: Alignment.centerLeft,
                      child: const CustomText(
                        text: "Think Twice Before You Go",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 2.h,
                    ),
                    const CustomText(
                      text:
                          "We value our users and are committed to maintaining a secure and user-friendly environment. If you have any concerns or issues, please don't hesitate to contact our support team. We're here to help!",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(
                      height: 2.h,
                    ),
                    CustomStrokeBtn(
                      onTap: () {
                        Get.back();
                      },
                      title: "Cancel",
                    ),
                    SizedBox(
                      height: 2.h,
                    ),
                    CustomButton(
                      onTap: () {
                        // _showDialog();
                        CustomAlertDialog.showAlertDialog(
                            onTap: () async {
                              Get.back();
                              final password = await ShowPasswordDialog
                                  .showConfirmTextFieldDialog(
                                      isHaveValidation: false,
                                      onTap: () {},
                                      btnText: "Confirm",
                                      hintText: "Your password",
                                      title:
                                          "Enter your password to delete your account");
                              if (password != null && password.isNotEmpty) {
                                Get.put(ProfileController())
                                    .hitDeleteUserAccountApi(
                                        password: password);
                              } else {}
                            },
                            color: redColor,
                            title: "Alert",
                            subTitle:
                                "Are you sure you want to delete your account?");
                      },
                      color: redColor,
                      title: "Delete Account",
                    ),
                    SizedBox(
                      height: 2.h,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showDialog() {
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
                text: "Delete Account",
                textColor: redColor,
              ),
              SizedBox(
                height: 2.h,
              ),
              const CustomText(
                text: "Are you sure you want to delete this account?",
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
                            deleteContractor();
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

  deleteContractor() async {
    Get.back();
    UserModel userModel = Get.find<Storage>().restoreUserData();
    var map = {
      "contractorId": userModel.id,
    };

    CustomWidgets.showLoader();
    await DioClient()
        .patch(ApiUrls.deleteContractor + (userModel.id ?? ""), map)
        .then((value) {
      Get.back();
      if (value != null) {
        if (value.data["status"] == 200) {
          // Clear all data and navigate to login screen
          Get.find<Storage>().clearData();
          Get.offAllNamed(Routes.loginOptionScreen);
          CustomWidgets.successSnackBar(
              content: value.data["message"] ?? "Account deleted successfully");
        } else {
          CustomWidgets.errorSnackBar(
              content: value.data["message"] ?? "Something went wrong");
        }
      }
    });
  }
}

class BulletPoint extends StatelessWidget {
  final String text;
  const BulletPoint({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CustomText(
          text: "• ",
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
          ),
        ),
        Expanded(
          child: CustomText(
            text: text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
            ),
          ),
        ),
      ],
    );
  }
}
