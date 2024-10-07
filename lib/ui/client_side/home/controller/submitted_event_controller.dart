import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/content_model.dart';
import 'package:showphaze/network/model/event_info_model.dart';
import 'package:showphaze/network/model/get_specific_position.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/network/model/new_request_estimate_comment.dart';
import 'package:showphaze/network/model/new_request_event_model.dart';
import 'package:showphaze/network/model/resouces_model.dart';
import 'package:showphaze/network/model/session_info_model.dart';
import 'package:showphaze/routes/Routes.dart';
import '../../../../network/client/api_url.dart';
import '../../../../network/client/dio_client.dart';
import '../../../../network/model/event_estimate_model.dart';
import '../../../../network/model/common_models/list_response.dart';
import '../../../../network/model/common_models/single_model.dart';
import '../../../../network/model/event_logs_model.dart';
import '../../../../network/model/new_request_detail_model.dart';
import '../../../../network/model/user_model.dart';
import '../../../../storage/get_storage.dart';
import '../../../../widgets/custom_widgets.dart';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';

import 'package:sizer/sizer.dart';

class SubmittedEventsController extends GetxController {
  final commentTextController = TextEditingController().obs;
  var sessionIndex = 0.obs;
  var radioOption = 0.obs;

  var lat = "0.0".obs;
  var long = "0.0".obs;

  var newRequestList = <Events>[].obs;
  var newRequestPositionDetailsList = <PositionsDetails>[].obs;
  var actionRequiredList = <EventsEstimate>[].obs;
  var eventsList = <EventsEstimate>[].obs;
  var newRequestSearchList = <Events>[].obs;
  var actionRequiredSearchList = <EventsEstimate>[].obs;
  var eventsSearchList = <EventsEstimate>[].obs;
  var allEventsOfClient = <EventsEstimate>[].obs;
  var filteredAllEventsOfClient = <EventsEstimate>[].obs;
  var eventLogsList = <EventLogsModel>[].obs;
  var actionRequiredEventLogsList = <EventLogsModel>[].obs;
  var requestLogsList = <EventLogsModel>[].obs;
  var newRequestSearchEnable = false.obs;
  var actionRequiredSearchEnable = false.obs;
  var eventsSearchEnable = false.obs;
  var eventName = "EventName".obs;
  var sessionName = "SessionName".obs;
  var specificPosition = <PositionData>[].obs;

  var allEventsOfClientData = EventsEstimate(eventName: "").obs;

  var eventInfoModel = EventInfoModel().obs;
  var sessionsList = <SessionInfoModel>[].obs;

  var eventId = "".obs;
  var sessionId = ''.obs;
  var newRequestDetailModel = NewRequestDetailModel().obs;
  var newRequestEstimateCommentModel = <EstimateChat>[].obs;
  var isLoading = false.obs;

  var currentSessionIndex = (-1).obs;

  void setCurrentSessionIndex(int index) {
    currentSessionIndex.value = index;
  }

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

  var resourcesModel = ResourcesModel().obs;

  var downloadPercentage = 0.0.obs;

  hitGetResourcesApi({String search = ''}) async {
    isLoading.value = true;
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    String url = "";

    if (search.isEmpty) {
      url = ApiUrls.getContractorEvents;
    } else {
      url = "${ApiUrls.getContractorEvents}?search=$search";
    }
    resourcesSearchList.clear();
    await DioClient().get(url).then((value) {
      Get.back();
      isLoading.value = false;
      if (value != null) {
        var response = ListResponse<ResourcesModel>.fromJson(
            value.data, (json) => ResourcesModel.fromJson(json));
        if (search.isEmpty) {
          resourcesList.value = response.data ?? [];
        } else {
          resourcesSearchList.value = response.data ?? [];
        }
      }
    });
  }

  hitGetScheduleApi() async {
    scheduleList.clear();
    isLoading.value = true;
    await DioClient()
        .get("${ApiUrls.scheduleFiles}/${eventId.value}")
        .then((value) {
      isLoading.value = false;
      if (value != null) {
        var response = ListResponse<ContentModel>.fromJson(
            value.data, (json) => ContentModel.fromJson(json));
        scheduleList.value = response.data ?? [];
      }
    });
  }

  hitGetScheduleDeleteApi({contentId}) async {
    var map = {"eventId": eventId.value, "Id": contentId};
    await DioClient()
        .patch(
      "${ApiUrls.deleteScheduleFile}?eventId=${eventId.value}&Id=$contentId",
      map,
    )
        .then((value) {
      Get.back();
      hitGetScheduleApi();
    });
  }

  hitGetContentApi() async {
    pptList.clear();
    videoList.clear();
    musicList.clear();
    otherList.clear();
    isLoading.value = true;
    await DioClient()
        .get("${ApiUrls.contentFiles}/${eventId.value}")
        .then((value) {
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

  hitContentDeleteApi({contentId}) async {
    var map = {"eventId": eventId.value, "Id": contentId};
    await DioClient()
        .patch(
      "${ApiUrls.deleteContentFile}?eventId=${eventId.value}&Id=$contentId",
      map,
    )
        .then((value) {
      Get.back();
      hitGetContentApi();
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
        if (total != -1) {
          print("${(received / total * 100).toStringAsFixed(0)}%");
        }
      });

      print("File downloaded to: $savePath");
    } catch (e) {
      print("Error downloading file: $e");
    }
  }

  Future<void> downloadAndSaveFile(
      String url, String fileName, Function(double) onProgress) async {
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
      print('Error downloading or saving file: $e');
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
          margin: EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: EdgeInsets.all(15),
          child: Column(
            children: [
              CustomText(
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

  hitGetNewRequestApi() async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    UserModel userModel = Get.find<Storage>().restoreUserData();

    await DioClient()
        .get("${ApiUrls.getNewEventsForClients}/${userModel.id}")
        .then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<NewRequestEventModel>.fromJson(
          value.data,
          (json) => NewRequestEventModel.fromJson(json),
        );
        if (response.success ?? false) {
          NewRequestEventModel model = response.data ?? NewRequestEventModel();
          newRequestList.value = model.events ?? [];
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitGetActionRequiredApi() async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    Get.find<Storage>().restoreUserData();

    await DioClient().get(ApiUrls.getAllEventsEstimate).then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<EventEstimateModel>.fromJson(
          value.data,
          (json) => EventEstimateModel.fromJson(json),
        );
        if (response.success ?? false) {
          EventEstimateModel model = response.data ?? EventEstimateModel();
          actionRequiredList.value = model.events ?? [];
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  Future hitGetSessionsApi({hideLoader = false}) async {
    await DioClient()
        .get("${ApiUrls.getSessionsOfSpecificEvent}/${eventId.value}")
        .then((value) {
      if (value != null) {
        var response = ListResponse<SessionInfoModel>.fromJson(
          value.data,
          (json) => SessionInfoModel.fromJson(json),
        );
        if (response.success ?? false) {
          sessionId.value = response.data?.first.sId ?? "";
          sessionsList.value = response.data ?? [];
          hitGetSpecificEventApi2(
              hideLoader: true, sessionList: sessionId.value);
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitGetEventsApi() async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    UserModel userModel = Get.find<Storage>().restoreUserData();

    await DioClient()
        .get("${ApiUrls.getApprovedEventsOfSpecificClient}/${userModel.id}")
        .then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<EventEstimateModel>.fromJson(
          value.data,
          (json) => EventEstimateModel.fromJson(json),
        );
        if (response.success ?? false) {
          EventEstimateModel model = response.data ?? EventEstimateModel();
          eventsList.value = model.events ?? [];
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitGetNewRequestSearchApi(String search) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    UserModel userModel = Get.find<Storage>().restoreUserData();

    await DioClient()
        .get(
            "${ApiUrls.getNewEventsForClients}/${userModel.id}?eventName=$search")
        .then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<NewRequestEventModel>.fromJson(
          value.data,
          (json) => NewRequestEventModel.fromJson(json),
        );
        if (response.success ?? false) {
          NewRequestEventModel model = response.data ?? NewRequestEventModel();
          newRequestSearchList.value = model.events ?? [];
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitGetActionRequiredSearchApi(String search) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    UserModel userModel = Get.find<Storage>().restoreUserData();

    await DioClient()
        .get("${ApiUrls.getAllEventsEstimate}?eventName=$search")
        .then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<EventEstimateModel>.fromJson(
          value.data,
          (json) => EventEstimateModel.fromJson(json),
        );
        if (response.success ?? false) {
          EventEstimateModel model = response.data ?? EventEstimateModel();
          actionRequiredSearchList.value = model.events ?? [];
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitGetEventsSearchApi(String search) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    UserModel userModel = Get.find<Storage>().restoreUserData();

    await DioClient()
        .get(
            "${ApiUrls.getApprovedEventsOfSpecificClient}/${userModel.id}?eventName=$search")
        .then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<EventEstimateModel>.fromJson(
          value.data,
          (json) => EventEstimateModel.fromJson(json),
        );
        if (response.success ?? false) {
          EventEstimateModel model = response.data ?? EventEstimateModel();
          eventsSearchList.value = model.events ?? [];
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitGetNewRequestDetailApi() async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      isLoading.value = true;
    });

    UserModel userModel = Get.find<Storage>().restoreUserData();

    await DioClient()
        .get("${ApiUrls.getEventInformation}/${eventId.value}")
        .then((value) {
      isLoading.value = false;
      if (value != null) {
        var response = SingleResponse<NewRequestDetailModel>.fromJson(
          value.data,
          (json) => NewRequestDetailModel.fromJson(json),
        );
        if (response.success ?? false) {
          newRequestDetailModel.value =
              response.data ?? NewRequestDetailModel();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitGetActionRequiredDetailApi(eventIds) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      isLoading.value = true;
      CustomWidgets.showLoader();
    });

    UserModel userModel = Get.find<Storage>().restoreUserData();

    await DioClient()
        .get("${ApiUrls.getEventInformation}/${eventIds.toString()}")
        .then((value) {
      isLoading.value = false;
      Get.back();
      if (value != null) {
        var response = SingleResponse<NewRequestDetailModel>.fromJson(
          value.data,
          (json) => NewRequestDetailModel.fromJson(json),
        );
        if (response.success ?? false) {
          newRequestDetailModel.value =
              response.data ?? NewRequestDetailModel();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitGetNewRequestEstimateCommentApi() async {
    await DioClient()
        .get("${ApiUrls.getEstimateComments}/${eventId.value}")
        .then((value) {
      if (value != null) {
        var response = SingleResponse<EstimateComment>.fromJson(
          value.data,
          (json) => EstimateComment.fromJson(json),
        );
        newRequestEstimateCommentModel.value =
            response.data?.estimateChat ?? [];
      }
    });
  }

  hitAddNewEstimateCommentApi() async {
    if (commentTextController.value.text.isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter comment");
      return;
    }

    UserModel userModel = Get.find<Storage>().restoreUserData();

    var formData = {
      "estimateChat": [
        {
          "comment": commentTextController.value.text,
          "name": userModel.firstName,
          "adminId": "",
          "clientId": userModel.id
        }
      ]
    };

    await DioClient()
        .put("${ApiUrls.addEstimateComment}/${eventId.value}", formData)
        .then((value) {
      if (value != null) {
        var response = SingleResponse<UserModel>.fromJson(
          value.data,
          (json) => UserModel.fromJson(json),
        );
        if (response.success ?? false) {
          commentTextController.value.clear();
          hitGetNewRequestEstimateCommentApi();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitGetEventDetailApi() async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      isLoading.value = true;
    });

    UserModel userModel = Get.find<Storage>().restoreUserData();

    await DioClient()
        .get(
            "${ApiUrls.getEventInformation}/${int.parse(eventId.value.toString())}")
        .then((value) {
      isLoading.value = false;
      if (value != null) {
        var response = SingleResponse<NewRequestDetailModel>.fromJson(
          value.data,
          (json) => NewRequestDetailModel.fromJson(json),
        );
        if (response.success ?? false) {
          newRequestDetailModel.value =
              response.data ?? NewRequestDetailModel();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitGetEventLogsApi() async {
    await DioClient()
        .get("${ApiUrls.getTenLogsOfSpecificUser}?eventId=${eventId.value}")
        .then((value) {
      if (value != null) {
        var response = ListResponse<EventLogsModel>.fromJson(
            value.data, (json) => EventLogsModel.fromJson(json));
        eventLogsList.value = response.data ?? [];
        // sort the list by activity time
        eventLogsList.sort((a, b) {
          return b.activityTime?.compareTo(a.activityTime ?? '') ?? 0;
        });
      }
    });
  }

  hitGetActionRequiredEventLogsApi() async {
    await DioClient()
        .get("${ApiUrls.getLogsOfSpecificEvent}/${eventId.value}")
        .then((value) {
      if (value != null) {
        var response = SingleResponse<EventLogsData>.fromJson(
            value.data, (json) => EventLogsData.fromJson(json));
        actionRequiredEventLogsList.value = response.data?.logsData ?? [];
      }
    });
  }

  hitGetEventDropDownLogsApi() async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });
    await DioClient().get(ApiUrls.getAllEventsOfClient).then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<EventEstimateModel>.fromJson(
          value.data,
          (json) => EventEstimateModel.fromJson(json),
        );
        if (response.success ?? false) {
          allEventsOfClient.value = response.data?.events ?? [];
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitGetRequestLogsApi(eventValue) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });
    await DioClient()
        .get("${ApiUrls.getLatestLogsOfEvent}/$eventValue")
        .then((value) {
      Get.back();
      if (value != null) {
        var response = ListResponse<EventLogsModel>.fromJson(
            value.data, (json) => EventLogsModel.fromJson(json));
        if (response.success ?? false) {
          requestLogsList.value = response.data ?? [];
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  /// Get Specific Session event data
  hitGetSpecificEventApi() async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    UserModel userModel = Get.find<Storage>().restoreUserData();

    await DioClient()
        .get("${ApiUrls.getSpecificSessionPositions}/${sessionId.toString()}")
        .then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<SpecificPosition>.fromJson(
          value.data,
          (json) => SpecificPosition.fromJson(json),
        );
        if (response.success ?? false) {
          eventName.value = response.data?.eventName ?? "";
          sessionName.value = response.data?.sessionName ?? "";
          sessionId.value = response.data?.sessionId ?? "";
          specificPosition.value = response.data?.positionData ?? [];
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitGetSpecificEventApi2({hideLoader = false, sessionList}) async {
    if (!hideLoader) {
      CustomWidgets.showLoader();
    }
    UserModel userModel = Get.find<Storage>().restoreUserData();
    await DioClient()
        .get(
            "${ApiUrls.getSpecificSessionPositions}/${sessionList ?? sessionId.value}")
        .then((value) {
      if (!hideLoader) {
        Get.back();
      }
      if (value != null) {
        var response = SingleResponse<SpecificPosition>.fromJson(
          value.data,
          (json) => SpecificPosition.fromJson(json),
        );
        if (response.success ?? false) {
          specificPosition.value = response.data?.positionData ?? [];
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  Future<void> hitApprovedApi() async {
    CustomWidgets.showLoader();
    await DioClient().patch(
      "${ApiUrls.clientApproveEvent}/${eventId.value}",
      {},
    ).then((value) async {
      Get.back();
      if (value != null && value.statusCode == 200) {
        Get.offAllNamed(Routes.clientMainScreen, arguments: {"tabIndex": 2});
      }
    });
  }

  Future<void> hitNewRequestsSuperAdminApi({String? eventName}) async {
    CustomWidgets.showLoader();
    String url = ApiUrls.getNewEventsForSuperAdmins;
    if (eventName != null) {
      url = "$url?eventName=$eventName";
    }
    await DioClient()
        .get(
      url,
    )
        .then((value) async {
      Get.back();
      if (value != null && value.statusCode == 200) {
        var response = SingleResponse<NewRequestEventModel>.fromJson(
          value.data,
          (json) => NewRequestEventModel.fromJson(json),
        );
        if (response.success ?? false) {
          if (eventName != null) {
            newRequestSearchList.value = response.data?.events ?? [];
          } else {
            newRequestList.value = response.data?.events ?? [];
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      } else {
        CustomWidgets.errorSnackBar(content: "Something went wrong");
      }
    });
  }

  Future<void> hitGetSessionPositions(String sessionId) async {
    CustomWidgets.showLoader();
    await DioClient()
        .get(
      "${ApiUrls.getSessionPositions}/$sessionId",
    )
        .then((value) async {
      Get.back();
      if (value != null && value.statusCode == 200) {
        var response = SingleResponse<RequestPositionData>.fromJson(
          value.data,
          (json) => RequestPositionData.fromJson(json),
        );
        if (response.success ?? false) {
          newRequestPositionDetailsList.value = response.data?.positions ?? [];
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      } else {
        CustomWidgets.errorSnackBar(content: "Something went wrong");
      }
    });
  }
}
