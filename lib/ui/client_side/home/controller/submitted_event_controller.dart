import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/new_request_event_model.dart';

import '../../../../network/client/api_url.dart';
import '../../../../network/client/dio_client.dart';
import '../../../../network/model/common_models/list_response.dart';
import '../../../../network/model/common_models/single_model.dart';
import '../../../../network/model/opportunities_model.dart';
import '../../../../network/model/user_model.dart';
import '../../../../storage/get_storage.dart';
import '../../../../widgets/custom_widgets.dart';

class SubmittedEventsController extends GetxController {
  var sessionIndex = 0.obs;
  var radioOption = 0.obs;

  hitGetNewRequestApi() async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    UserModel userModel = Get.find<Storage>().restoreUserData();

    await
    DioClient().get("${ApiUrls.getNewEventsForClients}/${userModel.id}").then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<NewRequestEventModel>.fromJson(
          value.data,
              (json) => NewRequestEventModel.fromJson(json),
        );
        if (response.success ?? false) {

        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }
}
