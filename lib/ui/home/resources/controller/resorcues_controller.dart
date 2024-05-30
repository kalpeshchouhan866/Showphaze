import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/resouces_model.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

import '../../../../network/client/api_url.dart';
import '../../../../network/client/dio_client.dart';
import '../../../../network/model/common_models/single_model.dart';

class ResourcesController extends GetxController {
  var isLoading = false.obs;

  var resourcesList = <ResourcesModel>[].obs;

  hitGetResourcesApi() async {
    isLoading.value = true;
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });
    await DioClient().get(ApiUrls.getContractorEvents).then((value) {
      Get.back();
      isLoading.value = false;
      if (value != null) {
        var response = ListResponse<ResourcesModel>.fromJson(
            value.data, (json) => ResourcesModel.fromJson(json));
        resourcesList.value = response.data ?? [];
      }
    });
  }
}
