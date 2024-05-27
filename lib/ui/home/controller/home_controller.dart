import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/opportunities_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';

import '../../../network/client/api_url.dart';
import '../../../network/client/dio_client.dart';
import '../../../widgets/custom_widgets.dart';

class HomeController extends GetxController {
  var pageIndex = 0.obs;

  var notRespondingList = <OpportunitiesModel>[].obs;
  var appliedList = <OpportunitiesModel>[].obs;
  var opportunitiesList = <OpportunitiesModel>[].obs;

  var isLoading = false.obs;

  hitGetOpportunitiesApi() async {
    isLoading.value = true;
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      // CustomWidgets.showLoader();
    });

    UserModel userModel = Get.find<Storage>().restoreUserData();

    await DioClient().get("${ApiUrls.viewOpportunities}/${userModel.id}").then((value) {
      isLoading.value = false;
      // Get.back();
      if (value != null) {
        var response = ListResponse<OpportunitiesModel>.fromJson(
          value.data,
          (json) => OpportunitiesModel.fromJson(json),
        );
        if (response.success ?? false) {
          notRespondingList.clear();
          appliedList.clear();
          List<OpportunitiesModel> opportunitiesList = response.data ?? [];
          opportunitiesList.forEach((element) {
            if (element.response?.pending ?? false) {
              notRespondingList.add(element);
            }
            if (element.response?.applied ?? false) {
              appliedList.add(element);
            }
            if (element.response?.declined ?? false) {
              appliedList.add(element);
            }
          });
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }
}
