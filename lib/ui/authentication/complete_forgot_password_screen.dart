import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';
import '../../routes/Routes.dart';
import '../../widgets/colors.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_background_container.dart';

class CompleteForgotPasswordScreen extends StatefulWidget {
  const CompleteForgotPasswordScreen({super.key});

  @override
  State<CompleteForgotPasswordScreen> createState() => _State();
}

class _State extends State<CompleteForgotPasswordScreen> {
  final emailController = TextEditingController();

  bool isFromClient = false;
  bool isFromAdmin = false;
  bool isFromFreelanceEC = false;
  @override
  Widget build(BuildContext context) {
    isFromAdmin = Get.arguments?["isFromAdmin"] ?? false;
    isFromClient = Get.arguments?["isFromClient"] ?? false;
    isFromFreelanceEC = Get.arguments?["isFromFreelanceEC"] ?? false;
    return Scaffold(
      // appBar: CustomWidgets.noAppBar(),
      backgroundColor: blackColor,
      body: CustomBackgroundContainer(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(15),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Image(
                  image: const AssetImage(
                    "assets/images/ic_splash_logo.png",
                  ),
                  height: 15.h,
                ),
                // CustomText(
                //   text: "LET US TAKE CARE OF YOUR CREWING NEEDS",
                //   fontWeight: FontWeight.w400,
                //   textAlign: TextAlign.center,
                //   textColor: whiteColor,
                //   textSize: 16,
                // ),
                SizedBox(
                  height: 12.h,
                ),
                const CustomText(
                  text: "Forgot Password",
                  fontWeight: FontWeight.w500,
                  textAlign: TextAlign.center,
                  textColor: whiteColor,
                  textSize: 30,
                ),
                SizedBox(
                  height: 7.h,
                ),
                const CustomText(
                  text: "A new password has been sent to your email address.",
                  fontWeight: FontWeight.w500,
                  textAlign: TextAlign.center,
                  textColor: greenColor,
                  textSize: 15,
                ),
                SizedBox(
                  height: 10.h,
                ),
                CustomButton(
                    onTap: () {
                      Get.offAndToNamed(Routes.loginScreen, arguments: {
                        "isFromAdmin": isFromAdmin || isFromFreelanceEC,
                        "isFromClient": isFromClient,
                        "isFromFreelanceEC": isFromFreelanceEC,
                      });
                    },
                    color: const Color(0xffD175B6),
                    title: "Login Now".toUpperCase()),
                SizedBox(
                  height: 1.h,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
