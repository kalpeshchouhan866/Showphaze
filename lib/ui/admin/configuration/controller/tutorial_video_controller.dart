import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart' as Dio;
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/tutorial_video_model.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class TutorialVideoController extends GetxController {
  var getAllTutorialVideoList = <TutorialVideoModel>[].obs;
  var getTutorialVideoStatusList = <TutorialVideoModel>[].obs;
  var getAllTutorialVideoSearchList = <TutorialVideoModel>[].obs;
  var getAllTutorialVideoSearchEnable = false.obs;
  var selectedAccessUser = ["Super Admin", "Admin"].obs;
  var selectedVideo = File("").obs;

  RxInt page = 1.obs;
  RxInt limit = 10.obs;
  RxInt totalPages = 0.obs;
  RxBool isLoadingMore = false.obs;

  ScrollController videoStatusContractorsScroll = ScrollController();
  void hitGetAllTutorialVideoApi({
    String? search,
  }) async {
    CustomWidgets.showLoader();
    String url = ApiUrls.getDemoVideos;

    url = search != null
        ? "$url?search=$search"
        : "$url?page=${page.value}&limit=${limit.value}";

    getAllTutorialVideoSearchList.clear();
    await DioClient().get(url).then((value) {
      Get.back();
      if (value != null) {
        var response = ListResponse<TutorialVideoModel>.fromJson(
          value.data,
          (json) => TutorialVideoModel.fromJson(json),
        );
        if (response.success ?? false) {
          totalPages.value = value.data["totalPages"] ?? 0;
          if (search == null) {
            if (page.value == 1) {
              getAllTutorialVideoList.clear();
            }
            getAllTutorialVideoList.addAll(response.data ?? []);
          } else {
            if (page.value == 1) {
              getAllTutorialVideoSearchList.clear();
            }
            getAllTutorialVideoSearchList.addAll(response.data ?? []);

            update();
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  void hitUploadTutorialVideo({
    required String name,
    required String desc,
    List<String>? userType,
    File? files,
    String? youtubeLink,
  }) async {
    try {
      CustomWidgets.showLoader();
      Dio.FormData formData = Dio.FormData.fromMap({
        "videoTitle": name,
        "userType": userType,
        "description": desc,
        "files": files != null
            ? await Dio.MultipartFile.fromFile(files.path,
                filename: files.path.split('/').last)
            : null,
      });

      await DioClient()
          .postMultipartApi(ApiUrls.uploadDemoTutorialVideo, formData)
          .then((value) {
        Get.back();
        if (value != null) {
          if (value.data["success"] ?? false) {
            WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
              hitGetAllTutorialVideoApi();
              Get.back();
              Future.delayed(const Duration(seconds: 1));
              CustomWidgets.successSnackBar(content: value.data['message']);
            });
          } else {
            CustomWidgets.errorSnackBar(content: value.data['message']);
          }
        }
      });
    } catch (e) {
      log("error $e");
      // //CustomWidgets.errorSnackBar(content: "Something went wrong");
    }
  }

  void hitUpdateTutorialVideo({
    required String name,
    required String desc,
    required String videoId,
    List<String>? userType,
  }) async {
    try {
      CustomWidgets.showLoader();
      Dio.FormData formData = Dio.FormData.fromMap({
        "videoTitle": name,
        "userType": userType,
        "description": desc,
      });

      await DioClient()
          .putMultipart("${ApiUrls.updateDemoVideo}?videoId=$videoId", formData)
          .then((value) {
        Get.back();
        if (value != null) {
          if (value.data["success"] ?? false) {
            WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
              hitGetAllTutorialVideoApi();
              Get.back();
              Future.delayed(const Duration(seconds: 1));
              CustomWidgets.successSnackBar(content: value.data['message']);
            });
          } else {
            CustomWidgets.errorSnackBar(content: value.data['message']);
          }
        }
      });
    } catch (e) {
      log("error $e");
      // //CustomWidgets.errorSnackBar(content: "Something went wrong");
    }
  }

  void hitDeleteTutorialVideo(String videoId) async {
    CustomWidgets.showLoader();
    await DioClient()
        .patch("${ApiUrls.deleteDemoVideo}?videoId=$videoId", {}).then((value) {
      Get.back();
      if (value != null) {
        if (value.data["success"] ?? false) {
          WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
            hitGetAllTutorialVideoApi();
            Get.back();
            Future.delayed(const Duration(seconds: 1));
            CustomWidgets.successSnackBar(content: value.data['message']);
          });
        } else {
          CustomWidgets.errorSnackBar(content: value.data['message']);
        }
      }
    });
  }

  Future<void> loadMoreTemplates() async {
    if (!isLoadingMore.value) {
      isLoadingMore.value = true;
      page.value += 1;
      hitGetAllTutorialVideoApi();
      isLoadingMore.value = false;
    }
  }

  @override
  void onInit() {
    videoStatusContractorsScroll.addListener(() {
      if (getAllTutorialVideoSearchEnable.value != true) {
        if (videoStatusContractorsScroll.position.pixels ==
            videoStatusContractorsScroll.position.maxScrollExtent) {
          loadMoreTemplates();
        }
      }
    });
    super.onInit();
  }
}
