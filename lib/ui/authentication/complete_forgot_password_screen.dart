import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import '../../routes/Routes.dart';
import '../../widgets/colors.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text.dart';
import '../../widgets/custom_text_field.dart';

class CompleteForgotPasswordScreen extends StatefulWidget {
  const CompleteForgotPasswordScreen({super.key});

  @override
  State<CompleteForgotPasswordScreen> createState() => _State();
}

class _State extends State<CompleteForgotPasswordScreen> {
  final emailController = TextEditingController();

  bool isFromClient = false;
  bool isFromAdmin = false;
  @override
  Widget build(BuildContext context) {
    isFromAdmin = Get.arguments?["isFromAdmin"] ?? false;
    isFromClient = Get.arguments?["isFromClient"] ?? false;
    return Scaffold(
      // appBar: CustomWidgets.noAppBar(),
      backgroundColor: blackColor,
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
                CustomText(
                  text: "LET US TAKE CARE OF YOUR CREWING NEEDS",
                  fontWeight: FontWeight.w400,
                  textAlign: TextAlign.center,
                  textColor: whiteColor,
                  textSize: 16,
                ),
                SizedBox(
                  height: 15.h,
                ),
                CustomText(
                  text: "Forgot Password",
                  fontWeight: FontWeight.w500,
                  textAlign: TextAlign.center,
                  textColor: whiteColor,
                  textSize: 30,
                ),
                SizedBox(
                  height: 7.h,
                ),
                CustomText(
                  text:
                      "Successfully send you the link to change your password to your email address.",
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
                      Get.toNamed(Routes.loginScreen, arguments: {
                        "isFromAdmin": isFromAdmin,
                        "isFromClient": isFromClient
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
