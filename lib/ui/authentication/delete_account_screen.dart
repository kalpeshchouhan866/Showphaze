import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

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
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    CommonToolBar(),
                    SizedBox(
                      height: 5.h,
                    ),
                    CustomText(
                      text: "Delete Account",
                      style: const TextStyle(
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
                      child: CustomText(
                        text: "Your Security Matters to Us",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 2.h,
                    ),
                    CustomText(
                      text:
                          "We prioritize your security and strive to provide the best experience for our users. We understand that sometimes you may choose to delete your account, but please consider the following before proceeding:",
                      style: const TextStyle(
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
                      child: CustomText(
                        text: "Think Twice Before You Go",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 2.h,
                    ),
                    CustomText(
                      text:
                          "We value our users and are committed to maintaining a secure and user-friendly environment. If you have any concerns or issues, please don't hesitate to contact our support team. We're here to help!",
                      style: const TextStyle(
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
                        _showDialog();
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
              CustomText(
                text: "Delete Account",
                textColor: redColor,
              ),
              SizedBox(
                height: 2.h,
              ),
              CustomText(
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
        CustomText(
          text: "• ",
          style: const TextStyle(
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
