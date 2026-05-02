import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart' as Dio;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/content_model.dart';
import 'package:showphaze/network/model/resouces_model.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../../network/model/position_media_model.dart';

class AdminEventResourceController extends GetxController {
  final TextEditingController captionController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  final TextEditingController timeController = TextEditingController();

  var contractorsList = <ContractorModel>[].obs;
  var eventsList = <EventModel>[].obs;

  var selectedContractorFilter = 'All Contractors'.obs;
  var selectedEventFilter = 'All Events'.obs;
  var selectedSortByFilter = 'Name A-Z'.obs;
  var searchTextFilter = ''.obs;
  var fromDateFilter = Rx<DateTime?>(null);
  var toDateFilter = Rx<DateTime?>(null);
  // Data Lists
  var resourcesList = <ResourcesModel>[].obs;
  var resourcesSearchList = <ResourcesModel>[].obs;
  var scheduleList = <ContentModel>[].obs;
  var contentList = <ContentModel>[].obs;

  var allMediaList = <PositionMediaModel>[].obs;
  var currentAllMediaPage = 1.obs;
  var totalAllMediaPages = 1.obs;
  var hasMoreAllMedia = true.obs;
  var isLoadingAllMedia = false.obs;
  var isLoadingMoreAllMedia = false.obs;

  var pptList = <ContentModel>[].obs;
  var videoList = <ContentModel>[].obs;
  var musicList = <ContentModel>[].obs;
  var otherList = <ContentModel>[].obs;
// observables
  var isLoading = false.obs;
  var index = 0.obs;

  var eventMediaList = <PositionMediaModel>[].obs;
  var isLoadingEventMedia = false.obs;
  var isLoadingMoreEventMedia = false.obs;
  var currentEventMediaPage = 1.obs;
  var limit = 15.obs;
  var hasMoreEventMedia = true.obs;
  var hasEventMediaFiles = false.obs;

  void clearAllFilters() {
    selectedContractorFilter.value = 'All Contractors';
    selectedEventFilter.value = 'All Events';
    selectedSortByFilter.value = 'Name A-Z';
    searchTextFilter.value = '';
    fromDateFilter.value = null;
    toDateFilter.value = null;
  }

  Future<void> hitGetEventMediaApi({
    required String eventId,
    bool loadMore = false,
    String? search,
    String? fromDate,
    String? toDate,
    String? sortField,
    String? userId, // Changed from contractorId to userId
  }) async {
    if (loadMore) {
      if (!hasMoreEventMedia.value || isLoadingMoreEventMedia.value) return;
      isLoadingMoreEventMedia.value = true;
      currentEventMediaPage.value++;
    } else {
      isLoadingEventMedia.value = true;
      currentEventMediaPage.value = 1;
      eventMediaList.clear();
    }

    try {
      // Build query parameters
      String url =
          "${ApiUrls.getPositionFiles}?eventId=$eventId&page=${currentEventMediaPage.value}&limit=12";

      if (search != null && search.isNotEmpty) {
        url += "&search=$search";
      }
      if (fromDate != null && fromDate.isNotEmpty) {
        url += "&fromDate=$fromDate";
      }
      if (toDate != null && toDate.isNotEmpty) {
        url += "&toDate=$toDate";
      }
      if (sortField != null && sortField.isNotEmpty) {
        url += "&sortField=$sortField";
      }
      if (userId != null && userId.isNotEmpty) {
        url += "&userId=$userId"; // Changed to userId
      }

      await DioClient().get(url).then((value) {
        if (loadMore) {
          isLoadingMoreEventMedia.value = false;
        } else {
          isLoadingEventMedia.value = false;
        }

        if (value != null) {
          var response = PositionMediaResponse.fromJson(value.data);

          if (loadMore) {
            eventMediaList.addAll(response.data ?? []);
          } else {
            eventMediaList.value = response.data ?? [];
            // Update contractors list on initial load
            if (response.contractors != null) {
              contractorsList.value = response.contractors!;
            }
          }

          hasEventMediaFiles.value = eventMediaList.isNotEmpty;
          hasMoreEventMedia.value = (response.data?.length ?? 0) >= 12;
        }
      });
    } catch (e) {
      if (loadMore) {
        isLoadingMoreEventMedia.value = false;
        currentEventMediaPage.value--;
      } else {
        isLoadingEventMedia.value = false;
      }
      CustomWidgets.errorSnackBar(content: "Failed to load media");
    }
  }

  Future<void> hitGetAllMediaApi({
    bool loadMore = false,
    String? search,
    String? fromDate,
    String? toDate,
    String? sortField,
    String? eventId,
  }) async {
    if (loadMore) {
      if (!hasMoreAllMedia.value || isLoadingMoreAllMedia.value) return;
      isLoadingMoreAllMedia.value = true;
      currentAllMediaPage.value++;
    } else {
      isLoadingAllMedia.value = true;
      currentAllMediaPage.value = 1;
      allMediaList.clear();
      CustomWidgets.showLoader();
    }

    try {
      // Build query parameters
      String url =
          "${ApiUrls.getAllMedialFiles}?page=${currentAllMediaPage.value}&limit=40";

      if (search != null && search.isNotEmpty) {
        url += "&search=$search";
      }
      if (fromDate != null && fromDate.isNotEmpty) {
        url += "&fromDate=$fromDate";
      }
      if (toDate != null && toDate.isNotEmpty) {
        url += "&toDate=$toDate";
      }
      if (sortField != null && sortField.isNotEmpty) {
        url += "&sortField=$sortField";
      }
      if (eventId != null && eventId.isNotEmpty) {
        url += "&eventId=$eventId";
      }

      await DioClient().get(url).then((value) {
        if (loadMore) {
          isLoadingMoreAllMedia.value = false;
        } else {
          isLoadingAllMedia.value = false;
          CustomWidgets.hideLoader();
        }

        if (value != null) {
          var response = PositionMediaResponse.fromJson(value.data);

          if (loadMore) {
            allMediaList.addAll(response.data ?? []);
          } else {
            allMediaList.value = response.data ?? [];
            // Update events list on initial load
            if (response.eventsData != null) {
              eventsList.value = response.eventsData!;
            }
          }

          // Update pagination state
          totalAllMediaPages.value =
              response.total != null && response.limit != null
                  ? (response.total! / response.limit!).ceil()
                  : 1;
          hasMoreAllMedia.value =
              currentAllMediaPage.value < totalAllMediaPages.value;
          hasEventMediaFiles.value = allMediaList.isNotEmpty;
        }
      });
    } catch (e) {
      if (loadMore) {
        isLoadingMoreAllMedia.value = false;
        currentAllMediaPage.value--;
      } else {
        isLoadingAllMedia.value = false;
        CustomWidgets.hideLoader();
      }
      CustomWidgets.errorSnackBar(content: "Failed to load media");
    }
  }

  Future<void> deletePositionMedia(String mediaId, {String? eventId}) async {
    CustomWidgets.showLoader();
    print("${ApiUrls.deletePositionFile}?fileId=$mediaId");
    await DioClient()
        .put("${ApiUrls.deletePositionFile}?fileId=$mediaId", {}).then(
            (value) async {
      Get.back();
      if (value != null && value.statusCode == 200) {
        CustomWidgets.successSnackBar(content: "Media deleted successfully");
        if (eventId != null) {
          await hitGetEventMediaApi(
              eventId: eventId, loadMore: false, sortField: 'aToz');
        } else {
          await hitGetAllMediaApi(loadMore: false, sortField: 'aToz');
        }
      }
    });
  }

  Future<void> uploadMedia({
    required List<File> files,
    required String caption,
    required String date,
    required String time,
    required String eventId,
  }) async {
    String isoTime = CustomWidgets.convertToIsoDateTime(date, time);

    Dio.FormData formData = Dio.FormData.fromMap({
      "files": [
        ...files.map(
          (file) => Dio.MultipartFile.fromFileSync(
            file.path,
            filename: file.path.split('/').last,
          ),
        )
      ],
      'caption': caption,
      'date': date,
      'time': isoTime,
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      CustomWidgets.showLoader();
    });

    await DioClient()
        .putMultipart(
            "${ApiUrls.uploadPositionFiles}?eventId=$eventId", formData)
        .then((value) async {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomWidgets.hideLoader();
      });
      if (value != null && value.statusCode == 200) {
        CustomWidgets.successSnackBar(content: "Media uploaded successfully");
        captionController.clear();
        dateController.clear();
        timeController.clear();
        await hitGetEventMediaApi(
          eventId: eventId,
          loadMore: false,
        );
      }
    });
  }

  hitGetScheduleApi({required String eventId}) async {
    scheduleList.clear();
    isLoading.value = true;
    if (isLoading.value) {
      // CustomWidgets.showLoader();
    }
    await DioClient().get("${ApiUrls.scheduleFiles}/$eventId").then((value) {
      isLoading.value = false;
      // Get.back();
      if (value != null) {
        var response = ListResponse<ContentModel>.fromJson(
            value.data, (json) => ContentModel.fromJson(json));
        scheduleList.value = response.data ?? [];
      }
    });
  }

  hitGetContentApi({required String eventId}) async {
    pptList.clear();
    videoList.clear();
    musicList.clear();
    otherList.clear();
    isLoading.value = true;
    // if (isLoading.value) {
    //   CustomWidgets.showLoader();
    // }
    await DioClient().get("${ApiUrls.contentFiles}/$eventId").then((value) {
      isLoading.value = false;
      // Get.back();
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
        contentList.refresh();
      }
    });
  }

  hitContentDeleteApi({contentId, eventId}) async {
    CustomWidgets.showLoader();
    var map = {"eventId": eventId, "Id": contentId};
    await DioClient()
        .patch(
      "${ApiUrls.deleteContentFile}?eventId=$eventId&Id=$contentId",
      map,
    )
        .then((value) {
      CustomWidgets.hideLoader();
      hitGetContentApi(eventId: eventId);
    });
  }

  Future<bool> downloadAndSaveFile(
      String url, String fileName, Function(double) onProgress) async {
    try {
      Directory? dir;

      // Check platform and get the appropriate directory
      if (Platform.isAndroid) {
        dir = Directory(
            '/storage/emulated/0/Download'); // Use common Downloads directory
      } else if (Platform.isIOS) {
        dir =
            await getApplicationDocumentsDirectory(); // Documents directory for iOS
      }

      if (dir != null) {
        // Create a folder inside the directory
        String newPath = "${dir.path}/ShowPhaze";
        final myDir = Directory(newPath);
        if (!await myDir.exists()) {
          await myDir.create(
              recursive: true); // Create folder if it doesn't exist
        }

        // Define file path
        String filePath = '$newPath/$fileName';
        Dio.Dio dio = Dio.Dio();

        // Download file and track progress
        await dio.download(url, filePath, onReceiveProgress: (received, total) {
          if (total != -1) {
            double progress = (received / total) * 100;
            onProgress(progress); // Call the progress callback
          }
        });
        return true;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  hitGetScheduleDeleteApi({contentId, eventId}) async {
    CustomWidgets.showLoader();
    var map = {"eventId": eventId, "Id": contentId};
    await DioClient()
        .patch(
      "${ApiUrls.deleteScheduleFile}?eventId=$eventId&Id=$contentId",
      map,
    )
        .then((value) {
      Get.back();
      hitGetScheduleApi(eventId: eventId);
    });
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
                            CustomWidgets.showLoader();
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
}
