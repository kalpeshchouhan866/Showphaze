import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class NewRequestPositionsController extends GetxController {
//Data Lists
  var newRequestPositionDetailsList = <PositionsDetails>[].obs;
  var eventTimezone = "America/Denver".obs;

  // Loader counter to manage multiple API calls
  int _loaderCount = 0;

  void _updateLoader() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_loaderCount > 0) {
        // log('Showing loader: $_loaderCount active calls');
        // CustomWidgets.showLoader();
      } else {
        // log('Hiding loader: No active calls');
        CustomWidgets.hideLoader();
      }
    });
  }

  void _startLoading() {
    _loaderCount++;
    _updateLoader();
  }

  void _stopLoading() {
    _loaderCount--;
    if (_loaderCount < 0) _loaderCount = 0;
    _updateLoader();
  }

  // Sort positions by date
  void sortPositionsByDate() {
    newRequestPositionDetailsList.sort((a, b) {
      final aDate = a.startDate;
      final bDate = b.startDate;
      if (aDate == null && bDate == null) return 0;
      if (aDate == null) return 1;
      if (bDate == null) return -1;
      return aDate.compareTo(bDate);
    });
    update();
  }

  // Fetch positions for a specific session
  Future<void> hitGetSessionPositions(String sessionId,
      {bool hideLoader = false}) async {
    _startLoading();
    if (!hideLoader) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomWidgets.showLoader();
      });
    }
    try {
      final response = await DioClient()
          .get("${ApiUrls.getSessionPositionsV3}/$sessionId")
          .timeout(const Duration(seconds: 30));
      if (!hideLoader) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          CustomWidgets.hideLoader();
        });
      }
      if (response != null && response.statusCode == 200) {
        var responseData = SingleResponse<RequestPositionData>.fromJson(
          response.data,
          (json) => RequestPositionData.fromJson(json),
        );

        if (responseData.success ?? false) {
          newRequestPositionDetailsList.clear();
          eventTimezone.value = responseData.eventTimezone ?? "UTC";
          newRequestPositionDetailsList.value =
              responseData.data?.positions ?? [];
          // sortPositionsByDate();
          update();
          // log('hitGetSessionPositions: Successfully fetched positions for session $sessionId');
        } else {
          CustomWidgets.errorSnackBar(content: responseData.message.toString());
        }
      } else {}
    } catch (e) {
      CustomWidgets.errorSnackBar(
          content: "Failed to fetch session positions: $e");
    } finally {
      _stopLoading();
    }
  }
}
