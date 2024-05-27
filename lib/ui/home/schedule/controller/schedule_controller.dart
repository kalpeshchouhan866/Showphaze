import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../network/client/api_url.dart';
import '../../../../network/client/dio_client.dart';
import '../../../../network/model/common_models/list_response.dart';
import '../../../../network/model/schedule_model.dart';
import '../../../../network/model/user_model.dart';
import '../../../../storage/get_storage.dart';
import '../../../../widgets/custom_widgets.dart';

class ScheduleController extends GetxController {
  var selectedDate = DateTime.now().obs;

  var monthlyList = <ScheduleModel>[].obs;
  var weeklyList = <ScheduleModel>[].obs;
  var dailyList = <ScheduleModel>[].obs;

  var isLoading = false.obs;

  hitGetScheduleApi(int isFrom) async {
    bool isMonthly = false;
    bool isWeekly = false;
    bool isDaily = false;
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    if (isFrom == 0) {
      isMonthly = true;
    }
    if (isFrom == 1) {
      isWeekly = true;
    }
    if (isFrom == 2) {
      isDaily = true;
    }

    String apiUrl = "";

    if (isMonthly) {
      String date = DateFormat('MM-yyyy').format(selectedDate.value);

      apiUrl = "${ApiUrls.getPositionsOfAssignedContractor}?month=$date";
    }
    if (isWeekly) {
      String date = DateFormat('MM-yyyy').format(selectedDate.value);
      apiUrl = "${ApiUrls.getPositionsOfAssignedContractor}?week=$date";
    }
    if (isDaily) {
      String date =  DateFormat('yyyy-MM-dd').format(selectedDate.value);
      apiUrl = "${ApiUrls.getPositionsOfAssignedContractor}?daily=$date";
    }

    isLoading.value = true;
    await DioClient().get(apiUrl).then((value) {
      isLoading.value = false;
      Get.back();
      if (value != null) {
        var response = ListResponse<ScheduleModel>.fromJson(
          value.data,
          (json) => ScheduleModel.fromJson(json),
        );
        if (response.success ?? false) {
          if (isMonthly) {
            monthlyList.value = response.data ?? [];
          }
          if (isWeekly) {
            weeklyList.value = response.data ?? [];
          }
          if (isDaily) {
            dailyList.value = response.data ?? [];
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }
}
