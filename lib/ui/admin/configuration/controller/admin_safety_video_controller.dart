import 'dart:io';

import 'package:dio/dio.dart' as Dio;

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/non_harassment_video_model.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class AdminSafetyVideoController extends GetxController {
  var getAllHarassmentVideoList = <NonHarassmentVideoModel>[].obs;
  var getHarassmentVideoStatusList = <NonHarassmentVideoModel>[].obs;
  var getAllHarassmentVideoSearchList = <NonHarassmentVideoModel>[].obs;
  var getAllHarassmentVideoSearchEnable = false.obs;
  var selectedVideo = File("").obs;

  RxString selectedContractorType = "".obs;
  RxString contractorId = "".obs;
  RxBool isLoadingMore = false.obs;
  RxBool uploadYotubeLink = false.obs;

  RxInt page = 1.obs;
  RxInt limit = 10.obs;
  RxInt totalPages = 0.obs;
  ScrollController contractorsScroll = ScrollController();
  ScrollController videoStatusContractorsScroll = ScrollController();

  @override
  void onInit() {
    super.onInit();
    contractorsScroll.addListener(() {
      if (getAllHarassmentVideoSearchEnable.value != true) {
        if (contractorsScroll.position.pixels ==
            contractorsScroll.position.maxScrollExtent) {
          loadMoreContractors();
        }
      }
    });
    videoStatusContractorsScroll.addListener(() {
      if (videoStatusContractorsScroll.position.pixels ==
          videoStatusContractorsScroll.position.maxScrollExtent) {
        loadMoreVideoStatus();
      }
    });
  }

  Future<void> loadMoreContractors() async {
    if (!isLoadingMore.value && page.value < totalPages.value) {
      isLoadingMore.value = true;
      page.value += 1;
      hitGetAllHarassmentVideoApi();
      isLoadingMore.value = false;
    }
  }

  Future<void> loadMoreVideoStatus() async {
    if (!isLoadingMore.value && page.value < totalPages.value) {
      isLoadingMore.value = true;
      page.value += 1;
      hitGetHarassmentVideoStatusApi(contractrId: contractorId.value);
      isLoadingMore.value = false;
    }
  }

  void hitGetAllHarassmentVideoApi({
    String? search,
  }) async {
    CustomWidgets.showLoader();
    String url = ApiUrls.getNonHarassmentVideo;

    url = search != null
        ? "$url?search=$search"
        : "$url?page=${page.value}&limit=${limit.value}";

    getAllHarassmentVideoSearchList.clear();
    await DioClient().get(url).then((value) {
      Get.back();
      if (value != null) {
        var response = ListResponse<NonHarassmentVideoModel>.fromJson(
          value.data,
          (json) => NonHarassmentVideoModel.fromJson(json),
        );
        if (response.success ?? false) {
          totalPages.value = value.data["totalPages"] ?? 0;
          if (search == null) {
            if (page.value == 1) {
              getAllHarassmentVideoList.clear();
            }
            getAllHarassmentVideoList.addAll(response.data ?? []);
          } else {
            if (page.value == 1) {
              getAllHarassmentVideoSearchList.clear();
            }
            getAllHarassmentVideoSearchList.addAll(response.data ?? []);

            update();
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  void hitGetHarassmentVideoStatusApi({
    required String contractrId,
  }) async {
    CustomWidgets.showLoader();
    String url = ApiUrls.getNonHarassmentVideoAdminSide;

    url = "$url?Id=$contractrId&page=${page.value}&limit=${limit.value}";

    await DioClient().get(url).then((value) {
      Get.back();
      if (value != null) {
        var response = ListResponse<NonHarassmentVideoModel>.fromJson(
          value.data,
          (json) => NonHarassmentVideoModel.fromJson(json),
        );
        if (response.success ?? false) {
          totalPages.value = value.data["totalPages"] ?? 0;

          if (page.value == 1) {
            getHarassmentVideoStatusList.clear();
          }
          getHarassmentVideoStatusList.addAll(response.data ?? []);
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  void hitUploadNonHarassmentVideo({
    required String name,
    required String desc,
    String? contractorType,
    File? files,
    int? videoDuration,
    String? youtubeLink,
  }) async {
    try {
      CustomWidgets.showLoader();
      Dio.FormData formData = Dio.FormData.fromMap({
        "name": name,
        "contractorType": contractorType,
        "description": desc,
        "videoDuration": videoDuration,
        if (uploadYotubeLink.value)
          "youTubeLink": youtubeLink
        else
          "files": files != null
              ? await Dio.MultipartFile.fromFile(files.path,
                  filename: files.path.split('/').last)
              : null,
      });

      await DioClient()
          .postMultipartApi(ApiUrls.uploadNonHarassmentVideo, formData)
          .then((value) {
        Get.back();
        if (value != null) {
          if (value.data["success"] ?? false) {
            WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
              hitGetAllHarassmentVideoApi();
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
      // //CustomWidgets.errorSnackBar(content: "Something went wrong");
    }
  }

  void hitUpdateNonHarassmentVideo({
    required String name,
    required String desc,
    required String videoId,
    String? contractorType,
    File? files,
    bool? isFromEdit,
    String? youtubeLink,
  }) async {
    try {
      CustomWidgets.showLoader();
      Dio.FormData formData = Dio.FormData.fromMap({
        "name": name,
        "contractorType": contractorType,
        "description": desc,
        if (isFromEdit == false)
          if (uploadYotubeLink.value)
            "youTubeLink": youtubeLink
          else
            "files": files != null
                ? await Dio.MultipartFile.fromFile(files.path,
                    filename: files.path.split('/').last)
                : null,
      });

      await DioClient()
          .put("${ApiUrls.updateNonHarassmentVideo}?videoId=$videoId", formData)
          .then((value) {
        Get.back();
        if (value != null) {
          if (value.data["success"] ?? false) {
            WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
              hitGetAllHarassmentVideoApi();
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
      // //CustomWidgets.errorSnackBar(content: "Something went wrong");
    }
  }

  void hitDeleteNonHarassmentVideo({
    required String videoId,
  }) async {
    try {
      CustomWidgets.showLoader();

      await DioClient().patch(
          "${ApiUrls.deleteNonHarassmentVideo}?videoId=$videoId",
          {}).then((value) {
        Get.back();
        if (value != null) {
          if (value.data["success"] ?? false) {
            WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
              hitGetAllHarassmentVideoApi();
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
      // //CustomWidgets.errorSnackBar(content: "Something went wrong");
    }
  }

  void hitUpdateVideoStatus({
    required String videoId,
    required String status,
  }) async {
    try {
      CustomWidgets.showLoader();

      await DioClient().patch("${ApiUrls.updateVideoStatus}?videoId=$videoId",
          {"status": status}).then((value) {
        Get.back();
        if (value != null) {
          if (value.data["success"] ?? false) {
            WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
              hitGetAllHarassmentVideoApi();
              Get.back();
            });
          } else {
            CustomWidgets.errorSnackBar(content: value.data['message']);
          }
        }
      });
    } catch (e) {
      // //CustomWidgets.errorSnackBar(content: "Something went wrong");
    }
  }
}
