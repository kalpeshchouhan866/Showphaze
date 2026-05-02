import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/client_event_rate_list_model.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class ClientEventRateListController extends GetxController {
  var clientEventRateList = <ClientEventRateListModel>[].obs;
  var isLoading = false.obs;
  var isLoadingMore = false.obs;
  var currentPage = 1.obs;
  var totalCount = 0.obs;
  var searchQuery = ''.obs;
  final int limit = 20;

  Future<void> fetchRateListByCityForClientSide(
      {bool isLoadMore = false}) async {
    CustomWidgets.showLoader();
    if (isLoadMore) {
      isLoadingMore.value = true;
    } else {
      isLoading.value = true;
      currentPage.value = 1;
      clientEventRateList.clear();
    }

    try {
      // Replace with your actual API call
      final response = await DioClient().get(
        "${ApiUrls.fetchNewRateListClientSide}?clientId=${Get.find<Storage>().restoreUserData().id}",
      );
      final data = ListResponse<ClientEventRateListModel>.fromJson(
        response?.data,
        (json) => ClientEventRateListModel.fromJson(json),
      );
      if (data.success ?? false) {
        totalCount.value = data.totalCount ?? 0;

        if (isLoadMore) {
          clientEventRateList.addAll(data.data ?? []);
        } else {
          clientEventRateList.value = data.data ?? [];
        }
      }
    } catch (e) {
      // Handle error
      CustomWidgets.errorSnackBar(content: "Failed to load rate lists");
    } finally {
      CustomWidgets.hideLoader();
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  Future<void> loadMoreRateLists() async {
    if (!isLoadingMore.value && clientEventRateList.length < totalCount.value) {
      currentPage.value++;
      await fetchRateListByCityForClientSide(isLoadMore: true);
    }
  }

  void searchRateLists(String query) {
    searchQuery.value = query;
    fetchRateListByCityForClientSide();
  }

  @override
  void onClose() {
    clientEventRateList.clear();
    super.onClose();
  }
}
