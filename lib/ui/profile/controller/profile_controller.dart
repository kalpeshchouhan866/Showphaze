import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/routes/Routes.dart';

import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class ProfileController extends GetxController {
  final userModel = Get.find<Storage>().restoreUserData();

  Future<void> hitDeleteUserAccountApi({required String password}) async {
    OnboardingController onboardingController = Get.put(OnboardingController());

    try {
      CustomWidgets.showLoader();
      final response = await DioClient().patch(
          "${ApiUrls.deleteUserAccount}?userId=${userModel.id}",
          {"confirmationPassword": password});
      Get.back();

      if (response?.data != null) {
        if (response?.data["success"] ?? false) {
          WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
            CustomWidgets.showToast(message: response?.data["message"]);
          });
          Future.delayed(const Duration(seconds: 1));
          onboardingController.logOutApi();
          // Get.find<Storage>().clearData();
          // Get.offAllNamed(Routes.loginOptionScreen);
        } else {
          CustomWidgets.errorSnackBar(content: response?.data["message"]);
        }
      }
    } catch (e) {
      Get.back();
      CustomWidgets.errorSnackBar(content: "Error fetching sessions: $e");
    }
  }
}
