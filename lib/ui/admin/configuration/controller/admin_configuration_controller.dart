import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_text_templates_model.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class AdminConfigurationController extends GetxController {
  var getAllMessageTemplatesList = <AdminTextTemplatesModel>[].obs;
  var getAllMessageTemplatesSearchList = <AdminTextTemplatesModel>[].obs;
  var getAllMessageTemplatesListForOpp = <AdminTextTemplatesModel>[].obs;
  var getAllMessageTemplatesSearchListForOpp = <AdminTextTemplatesModel>[].obs;
  var getAllMessageTemplateSearchEnable = false.obs;
  var getAllMessageTemplateSearchEnableForOpp = false.obs;
  RxBool isLoadingMore = false.obs;

  RxInt page = 1.obs;
  RxInt limit = 10.obs;
  RxInt totalPages = 0.obs;
  ScrollController contractorsScroll = ScrollController();

  void hitGetAllMessageTemplateApi(
      {String? search, bool? isFromSendOpp}) async {
    CustomWidgets.showLoader();

    String url = ApiUrls.getTextMessages;
    if (isFromSendOpp == true) {
      url = search != null ? "$url?search=$search" : url;
    } else {
      url = search != null
          ? "$url?search=$search"
          : "$url?page=${page.value}&limit=${limit.value}";
    }

    getAllMessageTemplatesSearchList.clear();
    await DioClient().get(url).then((value) {
      CustomWidgets.hideLoader();

      if (value != null) {
        var response = ListResponse<AdminTextTemplatesModel>.fromJson(
          value.data,
          (json) => AdminTextTemplatesModel.fromJson(json),
        );
        if (response.success ?? false) {
          if (search == null) {
            if (isFromSendOpp == true) {
              if (page.value == 1) {
                getAllMessageTemplatesListForOpp.clear();
              }
              getAllMessageTemplatesListForOpp.addAll(response.data ?? []);
            } else {
              if (page.value == 1) {
                getAllMessageTemplatesList.clear();
              }
              getAllMessageTemplatesList.addAll(response.data ?? []);
            }
          } else {
            if (isFromSendOpp == true) {
              getAllMessageTemplatesSearchListForOpp.clear();
              getAllMessageTemplatesSearchListForOpp
                  .addAll(response.data ?? []);
            } else {
              if (page.value == 1) {
                getAllMessageTemplatesSearchList.clear();
              }
              getAllMessageTemplatesSearchList.addAll(response.data ?? []);
            }

            update();
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  void hitAddAndUpdateMessageApi(
      {required bool isFromEdit,
      required String textMessage,
      String? messageId}) async {
    CustomWidgets.showLoader();
    try {
      final url = isFromEdit
          ? "${ApiUrls.updateTextMessage}?messageId=$messageId"
          : ApiUrls.addTextMessage;
      final data = {"textMessage": textMessage};
      final response = isFromEdit
          ? await DioClient().put(url, data)
          : await DioClient().post(url, data);
      Get.back();
      if (response?.data != null) {
        if (response?.data["success"] == true) {
          CustomWidgets.successSnackBar(content: response?.data['message']);
          await Future.delayed(const Duration(milliseconds: 700));
          WidgetsBinding.instance.addPostFrameCallback((_) {
            hitGetAllMessageTemplateApi();
            Get.back();
          });
        } else {
          CustomWidgets.errorSnackBar(content: response?.data["message"]);
        }
      }
    } catch (e) {
      Get.back();
      CustomWidgets.errorSnackBar(content: "Error: ${e.toString()}");
    }
  }

  void hitDeleteMessageTemplateApi({required String messageId}) async {
    CustomWidgets.showLoader();
    try {
      final response = await DioClient()
          .patch("${ApiUrls.deleteTextMessage}?messageId=$messageId", {});
      Get.back();
      if (response?.data != null) {
        if (response?.data["success"] == true) {
          CustomWidgets.successSnackBar(content: response?.data['message']);
          await Future.delayed(const Duration(milliseconds: 700));
          WidgetsBinding.instance.addPostFrameCallback((_) {
            hitGetAllMessageTemplateApi();
            Get.back();
          });
        } else {
          CustomWidgets.errorSnackBar(content: response?.data["message"]);
        }
      }
    } catch (e) {
      Get.back();
      CustomWidgets.errorSnackBar(content: "Error: ${e.toString()}");
    }
  }

  Future<void> loadMoreTemplates() async {
    if (!isLoadingMore.value) {
      isLoadingMore.value = true;
      page.value += 1;
      hitGetAllMessageTemplateApi();
      isLoadingMore.value = false;
    }
  }

  @override
  void onInit() {
    contractorsScroll.addListener(() {
      if (getAllMessageTemplateSearchEnable.value != true) {
        if (contractorsScroll.position.pixels ==
            contractorsScroll.position.maxScrollExtent) {
          loadMoreTemplates();
        }
      }
    });
    super.onInit();
  }
}
