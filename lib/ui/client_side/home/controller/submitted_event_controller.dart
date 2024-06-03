import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/new_request_event_model.dart';
import '../../../../network/client/api_url.dart';
import '../../../../network/client/dio_client.dart';
import '../../../../network/model/event_estimate_model.dart';
import '../../../../network/model/common_models/list_response.dart';
import '../../../../network/model/common_models/single_model.dart';
import '../../../../network/model/event_logs_model.dart';
import '../../../../network/model/opportunities_model.dart';
import '../../../../network/model/user_model.dart';
import '../../../../storage/get_storage.dart';
import '../../../../widgets/custom_widgets.dart';

class SubmittedEventsController extends GetxController {
  var sessionIndex = 0.obs;
  var radioOption = 0.obs;

  var newRequestList = <Events>[].obs;
  var actionRequiredList = <EventsEstimate>[].obs;
  var eventsList = <EventsEstimate>[].obs;
  var newRequestSearchList = <Events>[].obs;
  var actionRequiredSearchList = <EventsEstimate>[].obs;
  var eventLogsList = <EventLogsModel>[].obs;
  var newRequestSearchEnable = false.obs;
  var actionRequiredSearchEnable = false.obs;

  hitGetNewRequestApi() async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    UserModel userModel = Get.find<Storage>().restoreUserData();

    await DioClient()
        .get("${ApiUrls.getNewEventsForClients}/${userModel.id}")
        .then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<NewRequestEventModel>.fromJson(
          value.data,
          (json) => NewRequestEventModel.fromJson(json),
        );
        if (response.success ?? false) {
          NewRequestEventModel model = response.data ?? NewRequestEventModel();
          newRequestList.value = model.events ?? [];
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitGetActionRequiredApi() async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    UserModel userModel = Get.find<Storage>().restoreUserData();

    await DioClient().get("${ApiUrls.getAllEventsEstimate}").then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<EventEstimateModel>.fromJson(
          value.data,
          (json) => EventEstimateModel.fromJson(json),
        );
        if (response.success ?? false) {
          EventEstimateModel model = response.data ?? EventEstimateModel();
          actionRequiredList.value = model.events ?? [];
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitGetEventsApi() async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    UserModel userModel = Get.find<Storage>().restoreUserData();

    await DioClient()
        .get("${ApiUrls.getApprovedEventsOfSpecificClient}/${userModel.id}")
        .then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<EventEstimateModel>.fromJson(
          value.data,
          (json) => EventEstimateModel.fromJson(json),
        );
        if (response.success ?? false) {
          EventEstimateModel model = response.data ?? EventEstimateModel();
          eventsList.value = model.events ?? [];
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitGetNewRequestSearchApi(String search) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    UserModel userModel = Get.find<Storage>().restoreUserData();

    await DioClient()
        .get("${ApiUrls.getNewEventsForClients}/${userModel.id}?eventName=$search")
        .then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<NewRequestEventModel>.fromJson(
          value.data,
          (json) => NewRequestEventModel.fromJson(json),
        );
        if (response.success ?? false) {
          NewRequestEventModel model = response.data ?? NewRequestEventModel();
          newRequestSearchList.value = model.events ?? [];
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitGetActionRequiredSearchApi(String search) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    UserModel userModel = Get.find<Storage>().restoreUserData();

    await DioClient().get("${ApiUrls.getAllEventsEstimate}?eventName=$search").then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<EventEstimateModel>.fromJson(
          value.data,
              (json) => EventEstimateModel.fromJson(json),
        );
        if (response.success ?? false) {
          EventEstimateModel model = response.data ?? EventEstimateModel();
          actionRequiredSearchList.value = model.events ?? [];
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitGetEventLogsApi() async {
    await DioClient().get(ApiUrls.getTenLogsOfSpecificUser).then((value) {
      if (value != null) {
        var response = ListResponse<EventLogsModel>.fromJson(
            value.data, (json) => EventLogsModel.fromJson(json));
        eventLogsList.value = response.data ?? [];
      }
    });
  }
}
