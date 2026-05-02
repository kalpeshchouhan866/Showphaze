import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import '../../network/client/api_url.dart';
import '../../network/client/dio_client.dart';
import '../../routes/Routes.dart';
import '../../widgets/colors.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text.dart';
import '../../widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_background_container.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _State();
}

class _State extends State<ForgotPasswordScreen> {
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
                  height: isTab() ? 12.w : 15.h,
                ),
                // CustomText(
                //   text: "LET US TAKE CARE OF YOUR CREWING NEEDS",
                //   fontWeight: FontWeight.w400,
                //   textAlign: TextAlign.center,
                //   textColor: whiteColor,
                //   textSize: 16,
                // ),
                SizedBox(
                  height: 10.h,
                ),
                const CustomText(
                  text: "Forgot Password",
                  fontWeight: FontWeight.w500,
                  textAlign: TextAlign.center,
                  textColor: whiteColor,
                  textSize: 30,
                ),
                SizedBox(
                  height: 3.h,
                ),
                const CustomText(
                  text:
                      "Verify your email address to receive verfication code.",
                  fontWeight: FontWeight.w400,
                  textAlign: TextAlign.center,
                  textColor: whiteColor,
                  textSize: 12,
                ),
                SizedBox(
                  height: 4.h,
                ),
                CustomTextField(
                    controller: emailController,
                    heading: "Email",
                    hintText: "Enter your email",
                    textInputType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    prefixIcon: "assets/images/ic_mail.png"),
                SizedBox(
                  height: 1.5.h,
                ),
                SizedBox(
                  height: 3.h,
                ),
                CustomButton(
                    onTap: () {
                      callApi();
                    },
                    color: const Color(0xffD175B6),
                    title: "Verify".toUpperCase()),
                SizedBox(
                  height: 2.h,
                ),
                InkWell(
                  onTap: () {
                    Get.back();
                  },
                  child: const CustomText(
                    text: "Go Back",
                    textSize: 12,
                    underline: true,
                    textColor: whiteColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  callApi() async {
    if (emailController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter email");
      return;
    }
    if (!CustomWidgets.validateEmail(emailController.text.trim())) {
      CustomWidgets.errorSnackBar(content: "Please enter valid email");
      return;
    }

    var formData = {"email": CustomWidgets.sanitizeEmail(emailController.text)};
    CustomWidgets.showLoader();
    // get user type
    String url;
    if (isFromFreelanceEC) {
      url = ApiUrls.generateOTPForgotPasswordFreelanceEC;
    } else if (isFromAdmin || isFromClient) {
      url = ApiUrls.generateOTPForgotPasswordV1;
    } else {
      url = ApiUrls.generateOTPForgotPasswordV2;
    }
    await DioClient().post(url, formData).then((value) {
      Get.back();
      if (value != null) {
        if (value.data["status"] == 200) {
          Get.toNamed(Routes.otpVerifyScreen, arguments: {
            "userId": value.data["data"],
            "email": CustomWidgets.sanitizeEmail(emailController.text),
            "isFromAdmin": isFromAdmin,
            "isFromClient": isFromClient,
            "isFromFreelanceEC": isFromFreelanceEC,
          });
        }
      }
    });
  }
}
