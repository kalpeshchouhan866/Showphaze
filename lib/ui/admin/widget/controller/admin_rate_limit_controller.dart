import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_rate_limit_model.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class AdminRateLimitController extends GetxController {
  // var selectedClient = ''.obs;
  // var selectedCity = ''.obs;
  // var selectedTier = ''.obs;
  // var selectedRateId = ''.obs;
  // var selectedClientId = ''.obs;

  var rateList = <AdminRateLimitModel>[].obs;
  var rateListClient = <AdminRateLimitModel>[].obs;
  var isLoadingRateList = false.obs;

  Future<void> fetchNewRateList(
      {String? searchQuery,
      bool isMaster = false,
      bool isFromClient = false}) async {
    isLoadingRateList.value = true;
    try {
      String url = ApiUrls.fetchNewRateList;
      if (searchQuery != null && searchQuery.isNotEmpty) {
        url = '$url?search=$searchQuery';
      }
      if (isMaster) {
        url =
            '$url${searchQuery != null && searchQuery.isNotEmpty ? '&' : '?'}isMaster=true';
      }

      final response = await DioClient().get(url);
      if (response?.statusCode == 200) {
        final data = response?.data;
        var rateLists = ListResponse<AdminRateLimitModel>.fromJson(
          data,
          (json) => AdminRateLimitModel.fromJson(json),
        );

        if (rateLists.success ?? false) {
          if (isFromClient) {
            rateListClient.value = rateLists.data ?? [];
          } else {
            rateList.value = rateLists.data ?? [];
          }
          // rateList.value = rateLists.data ?? [];
        } else {
          CustomWidgets.errorSnackBar(
              content: rateLists.message ?? 'Failed to fetch rate list');
        }
      }
    } catch (e) {
      CustomWidgets.errorSnackBar(content: 'Error fetching rate list: $e');
    } finally {
      isLoadingRateList.value = false;
    }
  }

  Future<void> updateRateTierData(
      Map<String, dynamic> data, String eventId, Function onApiComplete) async {
    CustomWidgets.showLoader();
    try {
      final response = await DioClient()
          .put("${ApiUrls.updateRateTierData}?eventId=$eventId", data);
      if (response?.statusCode == 200) {
        CustomWidgets.successSnackBar(
            content:
                response?.data['message'] ?? 'Rate Tier updated successfully');
        onApiComplete();
        // await fetchNewRateList();
      }
    } catch (e) {
      debugPrint('Error updating Rate Tier Data: $e');
      CustomWidgets.errorSnackBar(content: e.toString());
    } finally {
      CustomWidgets.hideLoader();
    }
  }

  Future<void> addRateListData(
      Map<String, dynamic> data, Function onApiComplete) async {
    CustomWidgets.showLoader();
    try {
      final response = await DioClient().put(ApiUrls.addRateListData, data);
      if (response?.statusCode == 200) {
        CustomWidgets.successSnackBar(
            content:
                response?.data['message'] ?? 'Rate List added successfully');
        onApiComplete();
        // await fetchNewRateList();
      }
    } catch (e) {
      debugPrint('Error adding Rate List Data: $e');
      CustomWidgets.errorSnackBar(content: e.toString());
    } finally {
      CustomWidgets.hideLoader();
    }
  }

  var successMessage = ''.obs;
  Future<void> addRateListDataOnRefresh(
      Map<String, dynamic> data, Function onApiComplete) async {
    CustomWidgets.showLoader();
    try {
      final response =
          await DioClient().put(ApiUrls.addRateListDataOnRefresh, data);
      if (response?.statusCode == 200) {
        successMessage.value =
            response?.data['highlightedMessage'] ?? response?.data['message'];
        // CustomWidgets.successSnackBar(
        //     content: 'The shifts listed below will be highlighted because they were recently updated.');
        onApiComplete();
        // await fetchNewRateList();
      }
    } catch (e) {
      debugPrint('Error adding Rate List Data: $e');
      CustomWidgets.errorSnackBar(content: e.toString());
    } finally {
      CustomWidgets.hideLoader();
    }
  }
}
