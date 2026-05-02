import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_saved_draft_model.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class AdminSaveDraftController extends GetxController {
  var savedDraftSearchList = <SavedDraftModel>[].obs;
  var savedDraftList = <SavedDraftModel>[].obs;

  TextEditingController startDateController = TextEditingController();
  TextEditingController endDateController = TextEditingController();

  RxInt page = 1.obs;
  RxBool isFromClient = false.obs;
  RxInt limit = 10.obs;
  RxInt totalPages = 0.obs;
  var savedDraftSearchEnable = false.obs;

  ScrollController saveDraftScroll = ScrollController();
  RxBool isLoadingMore = false.obs;
  Future<void> hitAdminSavedDraftApi(
      {String? eventName, String? startDate, String? endDate}) async {
    CustomWidgets.showLoader();
    String url = isFromClient.value
        ? ApiUrls.getDraftClientEvents
        : ApiUrls.getDraftAdminEvents;
    url = eventName != null
        ? "$url?eventName=$eventName"
        : "$url?page=${page.value}&limit=${limit.value}&startDate=${startDate ?? ""}&endDate=${endDate ?? ""}";

    await DioClient().get(url).then((value) async {
      Get.back();
      if (value != null && value.statusCode == 200) {
        var response = SingleResponse<AdminSavedDraftModel>.fromJson(
          value.data,
          (json) => AdminSavedDraftModel.fromJson(json),
        );
        if (response.success ?? false) {
          totalPages.value = response.data?.totalPages ?? 1;

          if (eventName != null) {
            if (page.value == 1) {
              savedDraftSearchList.clear();
            }
            savedDraftSearchList.addAll(response.data?.savedDraft ?? []);
          } else {
            if (page.value == 1) {
              savedDraftList.clear();
            }
            savedDraftList.addAll(response.data?.savedDraft ?? []);
          }
          update();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      } else {
        //CustomWidgets.errorSnackBar(content: "Something went wrong");
      }
    });
  }

  Future<void> loadMoreSaveDraft() async {
    if (!isLoadingMore.value && page.value < totalPages.value) {
      isLoadingMore.value = true;
      page.value += 1;
      await hitAdminSavedDraftApi();
      isLoadingMore.value = false;
    }
  }

  @override
  void onInit() {
    saveDraftScroll.addListener(() {
      if (saveDraftScroll.position.pixels ==
          saveDraftScroll.position.maxScrollExtent) {
        loadMoreSaveDraft();
      }
    });
    super.onInit();
  }
}
