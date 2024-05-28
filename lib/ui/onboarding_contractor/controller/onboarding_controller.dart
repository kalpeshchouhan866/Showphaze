import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/positions_model.dart';
import 'package:showphaze/network/model/user_model.dart';

import '../../../network/client/api_url.dart';
import '../../../network/client/dio_client.dart';
import '../../../network/model/common_models/single_model.dart';
import '../../../widgets/custom_widgets.dart';

class OnboardingController extends GetxController {
  var pageIndex = 0.obs;

  var radioOption = 0.obs;

  var imageFile = File("").obs;
  var imageUrl = "".obs;

  var city = "Select City".obs;

  var state = "Select State".obs;

  var positionsList = <Positions>[].obs;

  var pageController = PageController().obs;

  var isDisableEmail =false.obs;

  var userModel = UserModel().obs;

  @override
  void onInit() {
    super.onInit();
    hitGetPositionsApi();
  }

  hitGetPositionsApi() async {
    await DioClient().get(ApiUrls.fetchPositions).then((value) {
      if (value != null) {
        var response = SingleResponse<PositionsModel>.fromJson(
          value.data,
          (json) => PositionsModel.fromJson(json),
        );
        if (response.success ?? false) {
          positionsList.value = response.data?.positions ?? [];
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }
}
