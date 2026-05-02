import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/positions.dart';
import 'package:showphaze/network/model/admin_model/update_position_model.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class SubmitPositions extends GetxController {
  var getAllPositionsList = <Position>[].obs;
  var getAllPositionsSearchList = <Position>[].obs;
  var getAllPositionsListSearchEnable = false.obs;
  final positionsScrollController = ScrollController();

  RxInt page = 1.obs;
  RxInt limit = 10.obs;
  RxInt totalPages = 0.obs;

  RxBool isLoadingMore = false.obs;
  RxBool isLoading = false.obs;
  RxString currentSearchTerm = ''.obs;

  var getAllPositionsModel = Position().obs;

  hitGetAllPositionsApi({String? search, bool resetPage = false}) async {
    // Reset page to 1 if this is a new search or explicit reset
    if (resetPage) {
      page.value = 1;
    }

    // Only show main loading indicator on first page
    if (page.value == 1) {
      isLoading.value = true;
    }

    String url = ApiUrls.fetchPositionsV3;

    // Add pagination parameters
    if (search != null) {
      url = "$url?name=$search&page=${page.value}&limit=${limit.value}";
    } else {
      url = "$url?page=${page.value}&limit=${limit.value}";
    }

    // Clear search list only on first page
    if (page.value == 1 && search != null) {
      getAllPositionsSearchList.clear();
    }

    await DioClient().get(url).then((value) {
      isLoading.value = false;
      isLoadingMore.value = false;
      // Get.back();
      if (value != null) {
        var response = SingleResponse<PositionData>.fromJson(
          value.data,
          (json) => PositionData.fromJson(json),
        );
        if (response.success ?? false) {
          PositionData model = response.data ?? PositionData();
          totalPages.value = model.totalPages ?? 1;

          if (search == null) {
            if (page.value == 1) {
              getAllPositionsList.clear();
            }

            getAllPositionsList.addAll(model.positions ?? []);
            // getAllPositionsList
            //   ..addAll(model.positions ?? [])
            //   ..sort((a, b) => a.positionName!.compareTo(b.positionName!));
          } else {
            if (page.value == 1) {
              getAllPositionsSearchList.clear();
            }
            getAllPositionsSearchList.addAll(model.positions ?? []);
            // getAllPositionsSearchList
            //   ..addAll(model.positions ?? [])
            //   ..sort((a, b) => a.positionName!.compareTo(b.positionName!));
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitGetPositionsById({dynamic id = ''}) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });
    await DioClient().get("${ApiUrls.fetchPositionById}/$id").then((value) {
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

  hitDeletePositionsInfoApi({id}) async {
    CustomWidgets.showLoader();
    await DioClient().patch(
      "${ApiUrls.positionDelete}/$id",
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
        var response = SingleResponse<UpdatePosition>.fromJson(
          value.data,
          (json) => UpdatePosition.fromJson(json),
        );
        if (response.success ?? false) {
          Get.back();
          CustomWidgets.successSnackBar(content: response.message.toString());
          // getAllPositionsModel.value = response.data ?? Position();
          hitGetPositionsById(id: response.data?.id);
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitupdateIsActiveStatus({id, isActive}) async {
    CustomWidgets.showLoader();
    await DioClient().patch(
      "${ApiUrls.updateIsActiveStatus}/$id",
      {"isActive": isActive},
    ).then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<Position>.fromJson(
          value.data,
          (json) => Position.fromJson(json),
        );
        if (response.success ?? false) {
          CustomWidgets.successSnackBar(content: response.message.toString());
          getAllPositionsModel.value = response.data ?? Position();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  Future<void> loadMorePositions({String? search}) async {
    if (!isLoadingMore.value && page.value < totalPages.value) {
      isLoadingMore.value = true;
      page.value += 1;
      await hitGetAllPositionsApi(search: search);
    }
  }

  void resetPagination() {
    page.value = 1;
    getAllPositionsList.clear();
    getAllPositionsSearchList.clear();
  }

  @override
  void onInit() {
    positionsScrollController.addListener(() {
      if (positionsScrollController.position.pixels ==
          positionsScrollController.position.maxScrollExtent) {
        // Pass current search term if searching
        String? searchTerm =
            currentSearchTerm.value.isEmpty ? null : currentSearchTerm.value;
        loadMorePositions(search: searchTerm);
      }
    });
    super.onInit();
  }
}
