import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/promotion_data_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/network/notifications_services.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/phone_formatter.dart';

class RaffleFormDialog extends StatefulWidget {
  final VoidCallback onClose;

  const RaffleFormDialog({super.key, required this.onClose});

  @override
  State<RaffleFormDialog> createState() => _RaffleFormDialogState();
}

class _RaffleFormDialogState extends State<RaffleFormDialog> {
  PromotionDataModel promotionDataModel =
      Get.find<Storage>().restorePromotionData();
  bool dontShowAgain = false;
  bool isAvFreelancer = false;
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController companyNameController = TextEditingController();
  final TextEditingController jobTitleController = TextEditingController();
  void closeDialog() {
    widget.onClose(); // Reset dialog state in controller
    Get.back();
  }

  bool validateForm() {
    if (nameController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter your full name");
      return false;
    }
    // check email format
    if (!GetUtils.isEmail(emailController.text.trim())) {
      CustomWidgets.errorSnackBar(
          content: "Please enter a valid email address");
      return false;
    }
    if (emailController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter your email address");
      return false;
    }
    if (phoneController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter your phone number");
      return false;
    }
    // check phone number format
    if (phoneController.text.replaceAll("-", "").trim().length < 10) {
      CustomWidgets.errorSnackBar(content: "Please enter a valid phone number");
      return false;
    }
    return true;
  }

  hitApi() async {
    // close the keyboard
    // FocusScope.of(context).unfocus();
    // validate the form
    if (!validateForm()) {
      return;
    }

    String deviceToken = await NotificationServices().getDeviceToken();
    UserModel userModel = Get.find<Storage>().restoreUserData();
    Map<String, dynamic> body = {
      "userName": nameController.text,
      "email": CustomWidgets.sanitizeEmail(emailController.text),
      "mobile": phoneController.text.replaceAll("-", "").trim(),
      "userId": userModel.id,
      "deviceToken": deviceToken,
      "companyName": companyNameController.text,
      "jobTitle": jobTitleController.text,
      "isAvFreelancer": isAvFreelancer,
    };
    CustomWidgets.showLoader();
    await DioClient()
        .post(ApiUrls.triggerRaffleNotification, body)
        .then((value) async {
      CustomWidgets.hideLoader(); // Close loader explicitly
      if (value != null) {
        final PromotionDataResult promotionData =
            PromotionDataResult.fromJson(value.data);

        if (value.data["status"] == 200) {
          closeDialog();
          CustomWidgets.successSnackBar(
              content: promotionData.message ?? "Success");
          promotionDataModel.dontShowAgain = true;
          Get.find<Storage>().storePromotionData(promotionDataModel);
        } else {
          CustomWidgets.errorSnackBar(
              content: promotionData.message ?? "Something went wrong");
          // Get.back();
        }
      }
      Get.back();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
            height: 70,
            width: 70,
            child: Image.asset('assets/images/ic_two_tickets.png')),
        const CustomText(
          text: "Enter the raffle to get a chance to win Prizes.",
          fontWeight: FontWeight.w400,
          textAlign: TextAlign.center,
          textColor: whiteColor,
          textSize: 14,
        ),
        CustomTextField(
          height: 45,
          prefixIcon: "assets/images/ic_user_sharing.png",
          isDark: true,
          controller: nameController,
          heading: "Full Name",
          hintText: "Enter your full name",
          textInputType: TextInputType.text,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(
          height: 6,
        ),
        CustomTextField(
          height: 45,
          prefixIcon: "assets/images/ic_mail.png",
          isDark: true,
          controller: emailController,
          heading: "Email",
          hintText: "Enter your email address",
          textInputType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(
          height: 6,
        ),
        CustomTextField(
          height: 45,
          prefixIcon: "assets/images/ic_calling.png",
          isDark: true,
          controller: phoneController,
          heading: "Phone Number",
          hintText: "Enter your phone number",
          textInputType: TextInputType.phone,
          maxLength: 12,
          textInputAction: TextInputAction.done,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            PhoneNumberFormatter(),
          ],
        ),
        const SizedBox(
          height: 6,
        ),
        CustomTextField(
          height: 45,
          prefixIcon: "assets/images/office-building.png",
          isDark: true,
          controller: companyNameController,
          heading: "Company Name (Optional)",
          hintText: "Enter your company name",
          textInputType: TextInputType.text,
          // showOptional: true,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(
          height: 6,
        ),
        CustomTextField(
          height: 45,
          prefixIcon: "assets/images/briefcase.png",

          isDark: true,
          controller: jobTitleController,
          heading: "Job Title (Optional)",
          hintText: "Enter your job title",
          textInputType: TextInputType.text,
          // showOptional: true,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(
          height: 6,
        ),
        Row(
          children: [
            // Checkbox
            Checkbox(
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
                value: isAvFreelancer,
                activeColor: pinkColor,
                // border color
                side: const BorderSide(color: pinkColor),
                onChanged: (v) {
                  setState(() {
                    isAvFreelancer = v ?? false;
                  });
                }),
            const Expanded(
              child: CustomText(
                text: "Are you a AV freelancer?",
                style: TextStyle(
                  color: pinkColor,
                  fontSize: 16,
                ),
              ),
            )
          ],
        ),
        const SizedBox(
          height: 10,
        ),
        Row(
          children: [
            Expanded(
              child: CustomButton(
                color: pinkColor,
                title: "Participate Now",
                onTap: () async {
                  // log("Participate now clicked");
                  await hitApi();
                },
              ),
            ),
            const SizedBox(
              width: 10,
            ),
            Expanded(
              child: CustomStrokeBtn(
                title: "Close",
                onTap: () {
                  // check if the user has checked the don't show again checkbox
                  if (dontShowAgain) {
                    promotionDataModel.dontShowAgain = true;
                    Get.find<Storage>().storePromotionData(promotionDataModel);
                  }
                  closeDialog();
                },
              ),
            ),
          ],
        ),
        const SizedBox(
          height: 10,
        ),
        Row(
          children: [
            // Checkbox
            Checkbox(
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
                value: dontShowAgain,
                activeColor: pinkColor,
                // border color
                side: const BorderSide(color: pinkColor),
                onChanged: (v) {
                  setState(() {
                    dontShowAgain = v ?? false;
                  });
                }),
            const Expanded(
              child: CustomText(
                text: "Don't show this pop up again!",
                style: TextStyle(
                  color: pinkColor,
                  fontSize: 16,
                ),
              ),
            )
          ],
        ),
      ],
    );
  }
}

void showRaffleFormDialog({required VoidCallback onClose}) {
  showDialog(
    context: Get.context!,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return WillPopScope(
        onWillPop: () async {
          onClose();
          return true;
        },
        child: SimpleDialog(
          backgroundColor: blackColor,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(5),
              side: const BorderSide(color: pinkColor)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 20,
          ),
          children: [
            RaffleFormDialog(onClose: onClose),
          ],
        ),
      );
    },
  ).then((_) {
    // Reset dialog state in controller
    onClose();
  });
}
