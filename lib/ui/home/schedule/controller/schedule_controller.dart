import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/event_logs_model.dart';
import 'package:showphaze/network/model/schedule_detail_model.dart';
import 'package:showphaze/network/model/sow_detail_model.dart';

import '../../../../network/client/api_url.dart';
import '../../../../network/client/dio_client.dart';
import '../../../../network/model/common_models/list_response.dart';
import '../../../../network/model/schedule_model.dart';
import '../../../../network/model/user_model.dart';
import '../../../../routes/Routes.dart';
import '../../../../storage/get_storage.dart';
import '../../../../widgets/custom_widgets.dart';

class ScheduleController extends GetxController {
  var selectedDate = DateTime.now().obs;
  var selectedDate2 = DateTime.now().obs;
  var weekDates = "".obs;

  var monthlyList = <EventData>[].obs;
  var weeklyList = <EventData>[].obs;
  var dailyList = <EventData>[].obs;

  var dailyList2 = <EventData>[].obs;

  var monthDates = <String>[].obs;

  var isLoading = false.obs;

  var weekDaysListWithData = <Map<String, dynamic>>[].obs;

  var positionDataList = <PositionDataModel>[].obs;

  var eventLogsList = <EventLogsModel>[].obs;

  var sessionId = "".obs;
  var eventId = "".obs;
  var positionId = "".obs;
  var scheduleDetailModel = ScheduleDetailModel().obs;
  var sowDetailModel = SowDetailModel().obs;

  var isFromSow = false.obs;

  hitGetScheduleApi(int isFrom) async {
    monthDates.clear();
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
      apiUrl =
          "${ApiUrls.getPositionsOfAssignedContractor}?month=$date&week=${weekDates.value}";
    }
    if (isDaily) {
      String date = DateFormat('yyyy-MM-dd').format(selectedDate.value);
      apiUrl = "${ApiUrls.getPositionsOfAssignedContractor}?daily=$date";
    }

    isLoading.value = true;
    await DioClient().get(apiUrl).then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<ScheduleModel>.fromJson(
            value.data, (json) => ScheduleModel.fromJson(json));
        if (isMonthly) {
          monthlyList.value = response.data?.eventData ?? [];
          for (EventData data in monthlyList) {
            monthDates.add(CustomWidgets.formattedStringDateTimeWithFormatIOS(
                data.startDate ?? "", "dd"));
          }
          Set<String> uniqueStringsSet = monthDates.toSet();
          monthDates.value = uniqueStringsSet.toList();
        }
        if (isWeekly) {
          weeklyList.value = response.data?.eventData ?? [];
          List<Map<String, dynamic>> summary =
              generateEventSummary(response.data?.eventData ?? []);
          weekDaysListWithData.value = summary;
        }
        if (isDaily) {
          dailyList.value = response.data?.eventData ?? [];
        }
        isLoading.value = false;
      }
    });
  }

  List<Map<String, dynamic>> generateEventSummary(List<EventData> events) {
    Map<String, Map<String, dynamic>> dayEventCount = {
      'Monday': {'dayName': 'Monday', 'eventCount': 0, 'startDate': ''},
      'Tuesday': {'dayName': 'Tuesday', 'eventCount': 0, 'startDate': ''},
      'Wednesday': {'dayName': 'Wednesday', 'eventCount': 0, 'startDate': ''},
      'Thursday': {'dayName': 'Thursday', 'eventCount': 0, 'startDate': ''},
      'Friday': {'dayName': 'Friday', 'eventCount': 0, 'startDate': ''},
      'Saturday': {'dayName': 'Saturday', 'eventCount': 0, 'startDate': ''},
      'Sunday': {'dayName': 'Sunday', 'eventCount': 0, 'startDate': ''}
    };

    for (var event in events) {
      DateTime startDate = DateTime.parse(event.startDate ?? "");
      String dayName = DateFormat('EEEE').format(startDate); // Get the day name

      if (dayEventCount.containsKey(dayName)) {
        dayEventCount[dayName]!['eventCount'] += 1;
        dayEventCount[dayName]!['startDate'] =
            DateFormat('yyyy-MM-dd').format(startDate);
      }
    }

    // Convert the map to a list of maps
    return dayEventCount.values.toList();
  }

  hitGetScheduleApiForList() async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    String date = DateFormat('yyyy-MM-dd').format(selectedDate2.value);
    String apiUrl = "${ApiUrls.getPositionsOfAssignedContractor}?daily=$date";
    isLoading.value = true;
    await DioClient().get(apiUrl).then((value) {
      isLoading.value = false;
      Get.back();
      if (value != null) {
        var response = SingleResponse<ScheduleModel>.fromJson(
            value.data, (json) => ScheduleModel.fromJson(json));
        dailyList2.value = response.data?.eventData ?? [];
      }
    });
  }

  hitGetScheduleDetailApi() async {
    isLoading.value = true;
    await DioClient()
        .get(
            "${ApiUrls.getSinglePositionData}?sessionId=${sessionId.value}&id=${positionId.value}")
        .then((value) {
      isLoading.value = false;
      if (value != null) {
        var response = SingleResponse<ScheduleDetailModel>.fromJson(
            value.data, (json) => ScheduleDetailModel.fromJson(json));
        scheduleDetailModel.value = response.data ?? ScheduleDetailModel();
      }
    });
  }

  hitGetEventLogsApi() async {
    await DioClient().get(ApiUrls.getTenLatestLogsContractor).then((value) {
      isLoading.value = false;
      if (value != null) {
        var response = ListResponse<EventLogsModel>.fromJson(
            value.data, (json) => EventLogsModel.fromJson(json));
        eventLogsList.value = response.data ?? [];
      }
    });
  }

  hitSowDetailApi() async {
    isFromSow.value = true;
    UserModel userModel = Get.find<Storage>().restoreUserData();
    CustomWidgets.showLoader();
    await DioClient()
        .get(
            "${ApiUrls.getEventContractorDetailsForSow}?eventId=${eventId.value}&contractorId=${userModel.id ?? ""}")
        .then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<SowDetailModel>.fromJson(
            value.data, (json) => SowDetailModel.fromJson(json));
        sowDetailModel.value = response.data ?? SowDetailModel();
        positionDataList.clear();
        for (PositionData positionData
            in (sowDetailModel.value.positionData ?? [])) {
          for (PositionDataModel positionDataModel
              in (positionData.positionData ?? [])) {
            positionDataList.add(positionDataModel);
          }
        }

        Get.toNamed(Routes.scheduleSowScreen);
      }
    });
  }

  hitPoDetailApi() async {
    isFromSow.value = false;
    UserModel userModel = Get.find<Storage>().restoreUserData();
    CustomWidgets.showLoader();
    await DioClient()
        .get(
            "${ApiUrls.getEventContractorDetailsForPo}?eventId=${eventId.value}&contractorId=${userModel.id ?? ""}")
        .then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<SowDetailModel>.fromJson(
            value.data, (json) => SowDetailModel.fromJson(json));
        sowDetailModel.value = response.data ?? SowDetailModel();
        positionDataList.clear();
        for (PositionData positionData
            in (sowDetailModel.value.positionData ?? [])) {
          for (PositionDataModel positionDataModel
              in (positionData.positionData ?? [])) {
            positionDataList.add(positionDataModel);
          }
        }

        Get.toNamed(Routes.scheduleSowScreen);
      }
    });
  }
}
