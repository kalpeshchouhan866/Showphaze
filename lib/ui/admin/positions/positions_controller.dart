import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/contractor.dart';
import 'package:showphaze/network/model/admin_model/cordinators.dart';
import 'package:showphaze/network/model/admin_model/positions.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class SubmitPositions extends GetxController {
  var getAllPositionsList = <Position>[].obs;
  var getAllPositionsSearchList = <Position>[].obs;
  var getAllPositionsListSearchEnable = false.obs;

  var getAllPositionsModel = Position().obs;

  hitGetAllPositionsApi({String search = ''}) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    String url = "";

    if (search.isEmpty) {
      url = ApiUrls.fetchPositions;
    } else {
      url = "${ApiUrls.fetchPositions}?search=$search";
    }
    getAllPositionsSearchList.clear();
    await DioClient().get(url).then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<PositionData>.fromJson(
          value.data,
          (json) => PositionData.fromJson(json),
        );
        if (response.success ?? false) {
          PositionData model = response.data ?? PositionData();
          if (search.isEmpty) {
            getAllPositionsList.value = model.positions ?? [];
          } else {
            getAllPositionsSearchList.value = model.positions ?? [];
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitGetPositionsById({dynamic Id = ''}) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });
    await DioClient().get("${ApiUrls.fetchPositionById}/${Id}").then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<Position>.fromJson(
          value.data,
          (json) => Position.fromJson(json),
        );
        if (response.success ?? false) {
          getAllPositionsModel.value = response.data ?? Position();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitDeletePositionsInfoApi({Id}) async {
    CustomWidgets.showLoader();
    await DioClient().patch(
      "${ApiUrls.positionDelete}/$Id",
      {},
    ).then((value) {
      Get.back();
      Get.back(result: 'hit api');
      hitGetAllPositionsApi();
    });
  }

  hitAddPositionApi({model}) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });
    await DioClient().post(ApiUrls.positionAdd, model).then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<Position>.fromJson(
          value.data,
          (json) => Position.fromJson(json),
        );
        if (response.success ?? false) {
          Get.back();
          CustomWidgets.successSnackBar(content: response.message.toString());
          hitGetAllPositionsApi();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitUpdatePositionApi({model}) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });
    await DioClient()
        .put("${ApiUrls.positionUpdate}/${model['id']}", model)
        .then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<Position>.fromJson(
          value.data,
          (json) => Position.fromJson(json),
        );
        if (response.success ?? false) {
          Get.back();
          CustomWidgets.successSnackBar(content: response.message.toString());
          hitGetPositionsById(Id: model['id']);
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }
}
