import 'dart:convert';

import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/client_event_rate_list_model.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class AdminEventRateListController extends GetxController {
  var clientRateList = <ClientEventRateListModel>[].obs;
  var filteredClientRateList = <ClientEventRateListModel>[].obs;
  var rateListWithClient = <ClientEventRateListModel>[].obs;
  var searchQuery = ''.obs;
  var tierCityData = TiersModel().obs;
  var isLoading = false.obs;

  Future<void> getRateListByCity({String? searchQuery}) async {
    CustomWidgets.showLoader();
    try {
      // Build URL with search query if provided
      String url = ApiUrls.fetchRateListByCity;
      if (searchQuery != null && searchQuery.isNotEmpty) {
        url = '$url?search=$searchQuery';
      }

      final data = await DioClient().get(url);
      var response = ListResponse<ClientEventRateListModel>.fromJson(
        data?.data,
        (json) => ClientEventRateListModel.fromJson(json),
      );
      if (response.success ?? false) {
        if (searchQuery != null && searchQuery.isNotEmpty) {
          // Update filtered list with search results
          filteredClientRateList.value = response.data ?? [];
        } else {
          // Update both lists when no search query
          clientRateList.value = response.data ?? [];
          filteredClientRateList.value = response.data ?? [];
        }
      }
    } catch (e) {
      debugPrint("Error in getRateListByCity: $e");
    } finally {
      CustomWidgets.hideLoader();
    }
  }

  Future<void> getTierCityData() async {
    CustomWidgets.showLoader();
    isLoading.value = true;
    try {
      final data = await DioClient().get(ApiUrls.getTierCities);
      var response = SingleResponse<TiersModel>.fromJson(
        data?.data,
        (json) => TiersModel.fromJson(json['tiers']),
      );
      if (response.success ?? false) {
        tierCityData.value = response.data ?? TiersModel();
      }
    } catch (e) {
      debugPrint("Error in getTierCityData: $e");
    } finally {
      isLoading.value = false;
      CustomWidgets.hideLoader();
    }
  }

  Future<void> toggleClientVisibility(String id) async {
    CustomWidgets.showLoader();
    try {
      final data =
          await DioClient().put("${ApiUrls.toggleClientVisibility}?Id=$id", {});
      var response = SingleResponse<ClientEventRateListModel>.fromJson(
        data?.data,
        (json) => ClientEventRateListModel.fromJson(json),
      );
      if (response.success ?? false) {
        getRateListByCity();
        CustomWidgets.successSnackBar(
          content: response.message ?? "Toggle client visibility successfully",
        );
      }
    } catch (e) {
      debugPrint("Error in toggleClientVisibility: $e");
    } finally {
      CustomWidgets.hideLoader();
    }
  }

  Future<void> disableRateList(String id) async {
    CustomWidgets.showLoader();
    try {
      final data = await DioClient().put(ApiUrls.disableRateList, {
        "Ids": [
          {"id": id}
        ]
      });
      var response = SingleResponse<ClientEventRateListModel>.fromJson(
        data?.data,
        (json) => ClientEventRateListModel.fromJson(json),
      );
      if (response.success ?? false) {
        getRateListByCity();
        CustomWidgets.successSnackBar(
          content: response.message ?? "Disable rate list successfully",
        );
      }
    } catch (e) {
      debugPrint("Error in disableRateList: $e");
    } finally {
      CustomWidgets.hideLoader();
    }
  }

  Future<void> fetchNewRateListWithClientDetails(
      {required bool isMaster,
      required String clientId,
      required String id}) async {
    CustomWidgets.showLoader();
    try {
      final data = await DioClient().get(
          "${ApiUrls.fetchNewRateListWithClientDetailsOnly}?isMaster=$isMaster&clientId=$clientId&id=$id");
      var response = ListResponse<ClientEventRateListModel>.fromJson(
        data?.data,
        (json) => ClientEventRateListModel.fromJson(json),
      );
      if (response.success ?? false) {
        rateListWithClient.value = response.data ?? [];
      }
    } catch (e) {
      debugPrint("Error in fetchNewRateListWithClientDetails: $e");
    } finally {
      CustomWidgets.hideLoader();
    }
  }

  Future<void> shareRateList(Map<String, dynamic> body,
      {List<int>? pdfBytes}) async {
    CustomWidgets.showLoader();
    try {
      dynamic data;

      if (pdfBytes != null) {
        // Use FormData when PDF is included
        dio.FormData formData = dio.FormData.fromMap({
          'files': dio.MultipartFile.fromBytes(
            pdfBytes,
            filename: 'rate_list.pdf',
          ),
          'rateListData': jsonEncode(body['rateListData']),
        });

        data = await DioClient().putMultipart(ApiUrls.shareRateList, formData);
      } else {
        data = await DioClient().put(ApiUrls.shareRateList, body);
      }

      if (data?.data['success'] ?? false) {
        CustomWidgets.successSnackBar(
          content: data?.data['message'] ?? "Share rate list successfully",
        );
      }
    } catch (e) {
      debugPrint("Error in shareRateList: $e");
    } finally {
      CustomWidgets.hideLoader();
    }
  }

  var isUpdateIncludeIntegrationLoading = false.obs;
  var isUpdateIsDefaultRateVisibleToClientLoading = false.obs;

  Future<bool> updateClientRateValue(
      String api, String id, bool isFromDefaultRate) async {
    if (isFromDefaultRate) {
      isUpdateIsDefaultRateVisibleToClientLoading.value = true;
    } else {
      isUpdateIncludeIntegrationLoading.value = true;
    }
    try {
      final data = await DioClient().put("$api?Id=$id", {});
      if (data?.data['success'] ?? false) {
        CustomWidgets.successSnackBar(
          content:
              data?.data['message'] ?? "Update client rate value successfully",
        );
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("Error in updateClientRateValue: $e");
      return false;
    } finally {
      if (isFromDefaultRate) {
        isUpdateIsDefaultRateVisibleToClientLoading.value = false;
      } else {
        isUpdateIncludeIntegrationLoading.value = false;
      }
    }
  }

  Future<bool> toggleTierVisibleKeys(String id, String key) async {
    CustomWidgets.showLoader();
    try {
      final data = await DioClient().put("${ApiUrls.toggleTierVisibleKeys}?Id=$id", {
        'key': key,
      });
      if (data?.data['success'] ?? false) {
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("Error in toggleTierVisibleKeys: $e");
      return false;
    } finally {
      CustomWidgets.hideLoader();
    }
  }

  void filterRateList(String query) {
    searchQuery.value = query;
    if (query.isEmpty) {
      // Show original cached list when search is cleared
      filteredClientRateList.value = clientRateList;
    } else {
      // Call API with search query
      getRateListByCity(searchQuery: query);
    }
  }
}
