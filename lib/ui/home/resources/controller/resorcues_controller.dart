import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/resouces_model.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../../../network/client/api_url.dart';
import '../../../../network/client/dio_client.dart';
import '../../../../network/model/content_model.dart';

import '../../../../widgets/colors.dart';
import '../../../../widgets/custom_button.dart';
import '../../../../widgets/custom_storke_btn.dart';
import '../../../../widgets/custom_text.dart';

class ResourcesController extends GetxController {
  var isLoading = false.obs;

  var isSearchEnable = false.obs;

  var resourcesList = <ResourcesModel>[].obs;
  var resourcesSearchList = <ResourcesModel>[].obs;
  var scheduleList = <ContentModel>[].obs;
  var contentList = <ContentModel>[].obs;

  var pptList = <ContentModel>[].obs;
  var videoList = <ContentModel>[].obs;
  var musicList = <ContentModel>[].obs;
  var otherList = <ContentModel>[].obs;

  var index = 0.obs;

  var contentInnerList = <ContentModel>[].obs;

  var resourcesId = "".obs;

  var resourcesModel = ResourcesModel().obs;

  var downloadPercentage = 0.0.obs;

  RxInt page = 1.obs;
  RxInt limit = 10.obs;
  RxInt totalPages = 0.obs;
  RxBool isLoadingMore = false.obs;
  ScrollController scrollController = ScrollController();

  hitGetResourcesApi({String search = ''}) async {
    isLoading.value = true;
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    String url = "";

    if (search.isEmpty) {
      url =
          "${ApiUrls.getContractorEventV2}?page=${page.value}&limit=${limit.value}";
    } else {
      url = "${ApiUrls.getContractorEventV2}?search=$search";
    }
    resourcesSearchList.clear();
    await DioClient().get(url).then((value) {
      CustomWidgets.hideLoader();

      isLoading.value = false;
      if (value != null) {
        var response = ListResponse<ResourcesModel>.fromJson(
            value.data, (json) => ResourcesModel.fromJson(json));
        if (search.isEmpty) {
          totalPages.value = value.data["totalPages"] ?? 0;
          if (page.value == 1) {
            resourcesList.clear();
          }
          resourcesList.addAll(response.data ?? []);
        } else {
          resourcesSearchList.value = response.data ?? [];
        }
      }
    });
  }

  Future<void> loadMoreResources() async {
    if (!isLoadingMore.value && page.value < totalPages.value) {
      isLoadingMore.value = true;
      page.value += 1;
      await hitGetResourcesApi();
      isLoadingMore.value = false;
    }
  }

  hitGetScheduleApi() async {
    scheduleList.clear();
    isLoading.value = true;
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });
    await DioClient()
        .get("${ApiUrls.scheduleFiles}/${resourcesId.value}")
        .then((value) {
      CustomWidgets.hideLoader();
      isLoading.value = false;
      if (value != null) {
        var response = ListResponse<ContentModel>.fromJson(
            value.data, (json) => ContentModel.fromJson(json));
        scheduleList.value = response.data ?? [];
      }
    });
  }

  hitGetContentApi() async {
    pptList.clear();
    videoList.clear();
    musicList.clear();
    otherList.clear();
    isLoading.value = true;
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });
    await DioClient()
        .get("${ApiUrls.contentFiles}/${resourcesId.value}")
        .then((value) {
      CustomWidgets.hideLoader();
      isLoading.value = false;
      if (value != null) {
        var response = ListResponse<ContentModel>.fromJson(
            value.data, (json) => ContentModel.fromJson(json));
        contentList.value = response.data ?? [];
        pptList.clear();
        videoList.clear();
        musicList.clear();
        otherList.clear();
        for (ContentModel contentModel in contentList) {
          if ((contentModel.fileName ?? "").contains(".ppt")) {
            pptList.add(contentModel);
          } else if ((contentModel.fileName ?? "").contains(".mp4")) {
            videoList.add(contentModel);
          } else if ((contentModel.fileName ?? "").contains(".mp3")) {
            musicList.add(contentModel);
          } else {
            otherList.add(contentModel);
          }
        }
      }
    });
  }

  Future<void> downloadFile(String url, String filename) async {
    try {
      // Get the application's documents directory
      var dir = await getApplicationDocumentsDirectory();

      // Define the save path
      String savePath = "${dir.path}/$filename";

      // Create Dio instance
      Dio dio = Dio();

      // Download the file
      await dio.download(url, savePath, onReceiveProgress: (received, total) {
        if (total != -1) {}
      });
    } catch (e) {}
  }

  Future<void> downloadAndSaveFile(
      String url, String fileName, Function(double) onProgress) async {
    CustomWidgets.showLoader();

    try {
      // Get the external storage directory
      var dir = await getExternalStorageDirectory();
      if (dir != null) {
        // Create the "ShowPhaze" folder if it doesn't exist
        String newPath = "${dir.path}/ShowPhaze";
        final myDir = Directory(newPath);
        if (!await myDir.exists()) {
          await myDir.create(recursive: true);
        }

        // Define the file path
        String filePath = '$newPath/$fileName';
        Dio dio = Dio();
        await dio.download(url, filePath, onReceiveProgress: (received, total) {
          if (total != -1) {
            double progress = (received / total) * 100;
            onProgress(progress);
          }
        });

        // Open the file
      }
    } catch (e) {
      debugPrint("Download error: $e");
    } finally {
      CustomWidgets.hideLoader();
    }
  }

  void showDownloadDialog(ContentModel contentModel) {
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          height: 25.h,
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              const CustomText(
                text: "Download",
                textColor: whiteColor,
              ),
              SizedBox(
                height: 2.h,
              ),
              Center(
                child: CustomText(
                  text:
                      "Please confirm to download the file ${contentModel.fileName ?? ""}.",
                  textColor: whiteColor,
                  textAlign: TextAlign.center,
                  textSize: 12,
                ),
              ),
              SizedBox(
                height: 3.h,
              ),
              Row(
                children: [
                  Expanded(
                      child: CustomButton(
                          onTap: () {
                            Get.back();
                            downloadAndSaveFile(
                              contentModel.url ?? "",
                              contentModel.fileName ?? "",
                              (progress) {
                                if (progress == 100) {
                                  Get.back();
                                  CustomWidgets.successSnackBar(
                                      content: "File download");
                                }
                              },
                            );
                          },
                          color: nameColor,
                          title: "Download")),
                  SizedBox(
                    width: 2.w,
                  ),
                  Expanded(
                      child: CustomStrokeBtn(
                          onTap: () {
                            Get.back();
                          },
                          title: "Cancel"))
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  @override
  void onInit() {
    scrollController.addListener(() {
      if (!isSearchEnable.value) {
        if (scrollController.position.pixels ==
            scrollController.position.maxScrollExtent) {
          loadMoreResources();
        }
      }
    });
    super.onInit();
  }
}
