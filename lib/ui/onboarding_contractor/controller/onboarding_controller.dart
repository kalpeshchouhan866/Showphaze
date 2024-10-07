import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/positions_model.dart';
import 'package:showphaze/network/model/reported_issue_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/network/notifications_services.dart';
import 'package:showphaze/storage/get_storage.dart';

import '../../../network/client/api_url.dart';
import '../../../network/client/dio_client.dart';
import '../../../network/model/common_models/single_model.dart';
import '../../../routes/constants_keys.dart';
import '../../../widgets/custom_widgets.dart';

class OnboardingController extends GetxController {
  var pageIndex = 0.obs;

  var radioOption = 0.obs;
  var isVendor = false.obs;

  var imageFile = File("").obs;
  var imageUrl = "".obs;

  var city = "Select City".obs;

  var state = "Select State".obs;

  var positionsList = <Positions>[].obs;

  var filteredPositionsList = <Positions>[].obs;

  var reportedIssuesList = <ReportedIssues>[].obs;

  var pageController = PageController().obs;

  var isDisableEmail = false.obs;

  var userModel = UserModel().obs;

  var isLoading = false.obs;

  var isTerms = false.obs;

  Future<List<Positions>> getData(filter) async {
    return positionsList;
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

  hitGetReportedIssuesApi() async {
    isLoading.value = true;
    UserModel userModel = Get.find<Storage>().restoreUserData();
    await DioClient()
        .get(
            "${ApiUrls.getAllReportedIssueOfContractor}?contractorId=${userModel.id ?? ""}")
        .then((value) {
      isLoading.value = false;
      if (value != null) {
        var response = SingleResponse<ReportedIssueModel>.fromJson(
          value.data,
          (json) => ReportedIssueModel.fromJson(json),
        );
        if (response.success ?? false) {
          reportedIssuesList.value = response.data?.reportedIssues ?? [];
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  Future<String> checkLoginTimeStamp() async {
    String timeStamp =
        Get.find<Storage>().getValue(ConstantKeys.loginTimeStamps) ?? "";
    if (timeStamp.isNotEmpty) {
      print("Saved time $timeStamp");

      DateTime currentTime = DateTime.now();
      Duration timeDifference =
          currentTime.difference(DateTime.parse(timeStamp));
      if (timeDifference.inMinutes >= 59) {
        await hitRefreshTokenContractor();
      }
    }
    return "";
  }

  Future<String> hitRefreshTokenContractor() async {
    String refreshToken =
        Get.find<Storage>().getValue(ConstantKeys.refreshToken) ?? "";
    if (refreshToken.isNotEmpty) {
      var params = {"refreshToken": refreshToken};

      var result = await DioClient().post(
          ApiUrls.refreshTokenContractor, params,
          isFromRefreshToken: true);
      if (result != null) {
        if (result.statusCode == 200) {
          Get.find<Storage>()
              .storeValue(ConstantKeys.userToken, result.data["token"] ?? "");
          // Get.find<Storage>().storeValue(ConstantKeys.refreshToken,
          //     result.data["data"]["refreshToken"] ?? "");
          Get.find<Storage>().storeValue(
              ConstantKeys.loginTimeStamps, DateTime.now().toString());
        }
      }
    }
    return "";
  }

  logOutApi() async {
    UserModel userModel = Get.find<Storage>().restoreUserData();
    String deviceToken = await NotificationServices().getDeviceToken();
    var formData = {"email": userModel.email, "deviceToken": deviceToken};
    CustomWidgets.showLoader();
    await DioClient().post(ApiUrls.logout, formData).then((value) {
      Get.back();
      if (value != null) {
        if (value.data["status"] == 200) {}
      }
    });
  }
}
