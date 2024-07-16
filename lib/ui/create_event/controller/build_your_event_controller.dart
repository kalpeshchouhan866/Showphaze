import 'package:get/get.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/contact_info_model.dart';
import 'package:showphaze/network/model/position_info_model.dart';
import 'package:showphaze/network/model/positions_model.dart';
import 'package:showphaze/storage/get_storage.dart';

import '../../../network/client/api_url.dart';
import '../../../network/client/dio_client.dart';
import '../../../network/model/event_info_model.dart';
import '../../../network/model/position_info_data_model.dart';
import '../../../network/model/session_info_model.dart';
import '../../../widgets/custom_widgets.dart';

class BuildYourEventController extends GetxController {
  var pageIndex = 0.obs;

  var sessionIndex = 0.obs;

  var radioOption = 0.obs;
  var radioOptionEdit = 0.obs;

  var complexity = "None".obs;
  var complexityEdit = "None".obs;

  var attire = "Blacks (Shorts OK)".obs;
  var attireEdit = "Blacks (Shorts OK)".obs;

  var contactInfoModel = ContactInfoModel().obs;

  var eventInfoModel = EventInfoModel().obs;

  var sessionInfoModel = SessionInfoModel().obs;

  var sessionsList = <SessionInfoModel>[].obs;

  var positionDataList = <PositionInfoDataModel>[].obs;

  var lat = "0.0".obs;
  var long = "0.0".obs;

  var positionData = Positions(positionName: "").obs;

  Future hitGetSessionsApi({hideLoader = false}) async {
    if (!hideLoader) {
      CustomWidgets.showLoader();
    }
    final eventInfo = Get.find<Storage>().restoreEventInfo();
    await DioClient()
        .get(
            "${ApiUrls.getSessionsOfSpecificEvent}/${eventInfoModel.value.sId ?? eventInfo?.sId ?? ""}")
        .then((value) {
      if (!hideLoader) {
        Get.back();
      }
      if (value != null) {
        var response = ListResponse<SessionInfoModel>.fromJson(
          value.data,
          (json) => SessionInfoModel.fromJson(json),
        );
        if (response.success ?? false) {
          sessionsList.value = response.data ?? [];
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }
}
