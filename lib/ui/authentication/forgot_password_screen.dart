import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import '../../routes/Routes.dart';
import '../../widgets/colors.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text.dart';
import '../../widgets/custom_text_field.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _State();
}

class _State extends State<ForgotPasswordScreen> {
  final emailController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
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
                text: "Forget Password",
                fontWeight: FontWeight.w500,
                textAlign: TextAlign.center,
                textColor: whiteColor,
                textSize: 30,
              ),
              SizedBox(
                height: 3.h,
              ),
              CustomText(
                text: "Verify your email address. To receive OTP Code.",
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
                  textInputAction: TextInputAction.next,
                  prefixIcon: "assets/images/ic_mail.png"),
              SizedBox(
                height: 1.5.h,
              ),
              SizedBox(
                height: 3.h,
              ),
              CustomButton(
                  onTap: () {
                    Get.toNamed(Routes.otpVerifyScreen);
                  },
                  color: const Color(0xffD175B6),
                  title: "Verify".toUpperCase()),
              SizedBox(
                height: 1.h,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
