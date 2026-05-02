import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/logistics_quotes_model.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class LogisticsQuotesController extends GetxController {
  var getAllLogisticsQuotesList = <LogisticsQuotesModel>[].obs;
  var getAllLogisticsQuotesSearchList = <LogisticsQuotesModel>[].obs;
  var logisticsQuotesModel = LogisticsQuotesModel().obs;
  var getAllLogisticsQuotesSearchEnable = false.obs;

  RxInt page = 1.obs;
  RxInt limit = 10.obs;
  RxInt totalPages = 0.obs;
  RxBool isLoadingMore = false.obs;

  ScrollController scrollController = ScrollController();
  void hitGetAllLogisticsQuotesApi({
    String? search,
  }) async {
    // CustomWidgets.showLoader();
    String url = ApiUrls.getQuoteRequests;

    url = search != null
        ? "$url?search=$search"
        : "$url?page=${page.value}&limit=${limit.value}";

    getAllLogisticsQuotesSearchList.clear();
    await DioClient().get(url).then((value) {
      // Get.back();
      if (value != null) {
        var response = ListResponse<LogisticsQuotesModel>.fromJson(
          value.data,
          (json) => LogisticsQuotesModel.fromJson(json),
        );
        if (response.success ?? false) {
          totalPages.value = value.data["totalPages"] ?? 0;
          if (search == null) {
            if (page.value == 1) {
              getAllLogisticsQuotesList.clear();
            }
            getAllLogisticsQuotesList.addAll(response.data ?? []);
          } else {
            if (page.value == 1) {
              getAllLogisticsQuotesSearchList.clear();
            }
            getAllLogisticsQuotesSearchList.addAll(response.data ?? []);

            update();
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  void hitSendQuoteRequestApi({
    required String quoteId,
    required Map<String, dynamic> payload,
  }) async {
    CustomWidgets.showLoader();
    String url = "${ApiUrls.replyRequestQuote}?id=$quoteId";

    await DioClient().put(url, payload).then((value) {
      Get.back();
      if (value != null) {
        if (value.data["success"] ?? false) {
          CustomWidgets.successSnackBar(
            content: value.data["message"].toString(),
          );
          logisticsQuotesModel.value = LogisticsQuotesModel();
          logisticsQuotesModel.value =
              LogisticsQuotesModel.fromJson(value.data["data"]["event"]);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            hitGetAllLogisticsQuotesApi();
            Get.back();
          });
        } else {
          CustomWidgets.errorSnackBar(
            content: value.data["message"].toString(),
          );
        }
      }
    });
  }

  Future<void> loadMoreData() async {
    if (!isLoadingMore.value) {
      isLoadingMore.value = true;
      page.value += 1;
      hitGetAllLogisticsQuotesApi();
      isLoadingMore.value = false;
    }
  }

  @override
  void onInit() {
    scrollController.addListener(() {
      if (getAllLogisticsQuotesSearchEnable.value != true) {
        if (scrollController.position.pixels ==
            scrollController.position.maxScrollExtent) {
          loadMoreData();
        }
      }
    });
    super.onInit();
  }
}
