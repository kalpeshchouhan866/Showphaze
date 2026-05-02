import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';

import 'package:showphaze/network/model/approved_events_model.dart';
import 'package:showphaze/utils/calculationInbackgroundTask.dart';
import 'package:showphaze/network/model/client_assigned_coordinator_model.dart';
import 'package:showphaze/network/model/configured_estimate_model.dart';
import 'package:showphaze/network/model/content_model.dart';

import 'package:showphaze/network/model/get_unsubmitted_model.dart';
import 'package:showphaze/network/model/get_specific_position.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/network/model/new_request_estimate_comment.dart';
import 'package:showphaze/network/model/new_request_event_model.dart';
import 'package:showphaze/network/model/resouces_model.dart';
import 'package:showphaze/network/model/session_info_model.dart';
import 'package:showphaze/network/model/submitted_estimate_model.dart'
    hide PositionData;

import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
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

import 'client_config_controller.dart';

class SubmittedEventsController extends GetxController {
  final commentTextController = TextEditingController().obs;
  var sessionIndex = (-1).obs;
  var radioOption = (-1).obs;
  RxBool isContractorPrivacyEnabled = false.obs;

  double totalEstimate = 0.0;

  // double grandTotal = 0.0;

  // double estimatedProfit = 0;

  var lat = "0.0".obs;
  var long = "0.0".obs;
  var place = const Placemark().obs;
  var isSameAddressAsEvent = true.obs;
  var isTBDEnable = false.obs;
  var isPickTimeEnable = true.obs;

  var isAllSessionEnable = false.obs;
  var newRequestList = <Events>[].obs;
  var approvedEventModel = <ApprovedEvents>[].obs;
  // var getSubmittedEstimate = <SubmittedEstimateModel>[].obs;
  var getUnSubmittedEditedPositions = GetUnSubmittedEditedPositionsModel().obs;
  var submittedEstimateId = "".obs;
  var newRequestPositionDetailsList = <PositionsDetails>[].obs;
  var sessionPositions = <String, List<PositionsDetails>>{}.obs;

  // var filterPositionName = ''.obs;
  // var filterContractorName = ''.obs;

  var submittedConfiguredEstimateModel = ConfiguredEstimate().obs;

  // var selectedConfigIndex = 0.obs;
  // Configuration? get currentConfig => submittedConfiguredEstimateModel
  //     .value.configurations?[selectedConfigIndex.value];
  var actionRequiredList = <EventsEstimate>[].obs;
  var eventsList = <EventsEstimate>[].obs;

  var allClientSearchEventModel = <EventsEstimate>[].obs;
  var actionRequiredSearchList = <EventsEstimate>[].obs;

  var allEventsOfClient = <EventsEstimate>[].obs;
  var filteredAllEventsOfClient = <EventsEstimate>[].obs;

  var actionRequiredEventLogsList = <EventLogsModel>[].obs;
  var requestLogsList = <EventLogsModel>[].obs;
  var getSessionListForSubmittedEstimate = <Session>[].obs;
  var submittedEstimateData = EstimateData().obs;

  var isSubmittedEstimateAvailable = false.obs;

  var eventName = "EventName".obs;
  var sessionName = "SessionName".obs;
  var venueState = "".obs;
  var venueCity = "".obs;
  var eventVenue = "".obs;
  var eventTimeZone = "America/Denver".obs;
  var specificPosition = <PositionData>[].obs;
  RxBool isChecked = false.obs;

  var allEventsOfClientData = EventsEstimate(eventName: "").obs;
  var selectedId = "".obs;

  var sessionsList = <SessionInfoModel>[].obs;
  var clientCoordinatorList = <ClientAssignedCoordinatorModel>[].obs;

  var eventTimezone = "America/Denver".obs;

  var eventId = "".obs;
  var sessionId = ''.obs;
  var newRequestDetailModel = NewRequestDetailModel().obs;

  var newRequestEstimateCommentModel = <EstimateChat>[].obs;
  var isLoading = false.obs;
  var isRevisedEstimateGenerated = false.obs;

  var searchController = TextEditingController().obs;
  var eventSearchController = TextEditingController().obs;
  var eventSearchClientController = TextEditingController().obs;
  var searchClientController = TextEditingController().obs;
  // var isAdminSearchEnable = false.obs;
  var isClientSearchEnable = false.obs;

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

  var resourcesModel = ResourcesModel().obs;

  //Terms Text Controllers

// //Admin Login
//   ScrollController newRequestScroll = ScrollController();
//   ScrollController estimateScroll = ScrollController();
//   ScrollController approvedEventsScroll = ScrollController();

  // ScrollController eventSearchScroll = ScrollController();
  ScrollController clientEventSearchScroll = ScrollController();

  //Client Login
  ScrollController newRequestClientScroll = ScrollController();
  ScrollController actionRequiredClientScroll = ScrollController();
  ScrollController eventClientScroll = ScrollController();

  RxInt page = 1.obs;
  RxInt searchPage = 1.obs;
  RxInt limit = 10.obs;
  RxInt newRequestTotalPages = 0.obs;
  RxInt estimateTotalPages = 0.obs;
  RxInt approvedEventTotalPages = 0.obs;
  RxInt totalPages = 0.obs;

  RxBool isLoadingMore =
      false.obs; // For managing loading state during pagination

  TextEditingController startDateController = TextEditingController();
  TextEditingController endDateController = TextEditingController();

  // Apply filters method for a specific page, accepting Rx types

  Future<void> loadClientMoreEvent() async {
    if (!isLoadingMore.value && page.value < totalPages.value) {
      isLoadingMore.value = true;
      page.value += 1;
      hitGetAllEventsClientApi(
          eventName: eventSearchClientController.value.text);
      isLoadingMore.value = false;
    }
  }

  Future<bool> updateClientPreferredRate(String positionId, String rate) async {
    try {
      await DioClient().put(
        ApiUrls.addClientPreferredRate,
        {
          "Ids": [
            {"Id": positionId, "clientPreferredRate": rate}
          ]
        },
      );

      // Update local data
      var positions = newRequestPositionDetailsList.value;
      var position = positions.firstWhere((p) => p.sId == positionId);
      position.clientPreferredRate = double.tryParse(rate)?.toInt();

      return true;
    } catch (e) {
      print('Error updating preferred rate: $e');
      return false;
    }
  }

  Future<bool> updateClientNotes(String positionId, String notes) async {
    try {
      await DioClient().put(
        ApiUrls.addClientPreferredRate,
        {
          "Ids": [
            {"Id": positionId, "clientNotes": notes}
          ]
        },
      );

      // Update local data
      var positions = newRequestPositionDetailsList.value;
      var position = positions.firstWhere((p) => p.sId == positionId);
      position.clientNotes = notes;

      return true;
    } catch (e) {
      print('Error updating notes: $e');
      return false;
    }
  }

  Future<void> loadMoreEstimates() async {
    if (!isLoadingMore.value && page.value < estimateTotalPages.value) {
      isLoadingMore.value = true;
      page.value += 1;
      // if(isAdminSearchEnable.value){
      //   hitGetAllEventsAdminApi(eventName: searchController.value.text);
      // }else {
      await hitGetActionRequiredApi();
      // }
      isLoadingMore.value = false;
    }
  }

//Clients
  Future<void> loadMoreNewRequestsClient() async {
    if (!isLoadingMore.value && page.value < newRequestTotalPages.value) {
      isLoadingMore.value = true;
      page.value += 1;
      if (isClientSearchEnable.value) {
        hitGetAllEventsClientApi(eventName: searchClientController.value.text);
      } else {
        await hitGetNewRequestApi();
      }
      isLoadingMore.value = false;
    }
  }

  Future<void> loadMoreActionRequiredClient() async {
    final userModel = Get.find<Storage>().restoreUserData();

    if (!isLoadingMore.value && page.value < estimateTotalPages.value) {
      isLoadingMore.value = true;
      page.value += 1;
      if (isClientSearchEnable.value) {
        hitGetAllEventsClientApi(eventName: searchClientController.value.text);
      } else {
        await hitGetClientActionRequiredApi(userModel.id ?? "");
      }
      isLoadingMore.value = false;
    }
  }

  Future<void> loadMoreEventsClient() async {
    if (!isLoadingMore.value && page.value < approvedEventTotalPages.value) {
      isLoadingMore.value = true;
      page.value += 1;
      if (isClientSearchEnable.value) {
        hitGetAllEventsClientApi(eventName: searchClientController.value.text);
      } else {
        await hitGetEventsApi();
      }
      isLoadingMore.value = false;
    }
  }

  hitGetSubmittedEstimateApi({String? eventId, bool hideLoader = false}) async {
    if (!hideLoader) {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        if (WidgetsBinding.instance.framesEnabled) {
          CustomWidgets.showLoader();
        }
      });
    }
    String url = ApiUrls.getSubmittedEstimatev3;
    if (eventId != null) {
      url = "$url?eventId=$eventId";
    }

    await DioClient().get(url).then((value) {
      if (!hideLoader) {
        CustomWidgets.hideLoader();
      }
      if (value != null) {
        var response = SingleResponse<EstimateData>.fromJson(
          value.data,
          (json) => EstimateData.fromJson(json),
        );

        if (response.success ?? false) {
          isSubmittedEstimateAvailable.value = true;
          getSessionListForSubmittedEstimate.value =
              response.data!.sessions ?? [];

          submittedEstimateData.value = response.data!;
          // Access the nested `data` model from the response
          final estimateData = response.data;

          isRevisedEstimateGenerated.value =
              estimateData?.isRevisedEstimateGenerated ?? false;
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      } else {
        // //CustomWidgets.errorSnackBar(content: "Something went wrong");
        isSubmittedEstimateAvailable(false);
      }
    });
  }

// calculationInBackgroundThread
  late Rx<CalculationResult?> result = Rx<CalculationResult?>(null);
  late Rx<CalculationResult?> pdfresult = Rx<CalculationResult?>(null);
  final bool _isCalculating = false;

  hitGetScheduleApi() async {
    scheduleList.clear();
    isLoading.value = true;
    if (isLoading.value) {
      // CustomWidgets.showLoader();
    }
    await DioClient()
        .get("${ApiUrls.scheduleFiles}/${eventId.value}")
        .then((value) {
      isLoading.value = false;
      // Get.back();
      if (value != null) {
        var response = ListResponse<ContentModel>.fromJson(
            value.data, (json) => ContentModel.fromJson(json));
        scheduleList.value = response.data ?? [];
      }
    });
  }

  hitGetScheduleDeleteApi({contentId}) async {
    CustomWidgets.showLoader();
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
    // if (isLoading.value) {
    //   CustomWidgets.showLoader();
    // }
    await DioClient()
        .get("${ApiUrls.contentFiles}/${eventId.value}")
        .then((value) {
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

  hitContentDeleteApi({contentId}) async {
    CustomWidgets.showLoader();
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

  Future<void> downloadAndSaveFile(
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
        Dio dio = Dio();

        // Download file and track progress
        await dio.download(url, filePath, onReceiveProgress: (received, total) {
          if (total != -1) {
            double progress = (received / total) * 100;
            onProgress(progress); // Call the progress callback
          }
        });

        log('File downloaded to: $filePath');
      } else {
        log('Directory not found');
      }
    } catch (e) {
      log('Error downloading or saving file: $e');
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

  Future<void> hitGetAllEventsClientApi({required String eventName}) async {
    CustomWidgets.showLoader();
    try {
      String url = ApiUrls.getAllEventsForNewTabClient;
      url = "$url?page=${page.value}&limit=${limit.value}&eventName=$eventName";

      await DioClient().get(url).then((value) async {
        // Get.back();
        CustomWidgets.hideLoader();
        // log("data ${value?.data}");
        if (value != null && value.statusCode == 200) {
          var response = SingleResponse<EventEstimateModel>.fromJson(
            value.data,
            (json) => EventEstimateModel.fromJson(json),
          );
          if (response.success ?? false) {
            totalPages.value = response.data?.totalPages ?? 1;

            if (page.value == 1) {
              allClientSearchEventModel.clear();
            }
            allClientSearchEventModel.addAll(response.data?.events ?? []);
            update();
          } else {
            CustomWidgets.errorSnackBar(content: response.message.toString());
          }
        } else {
          //CustomWidgets.errorSnackBar(content: "Something went wrong");
        }
      });
    } catch (e) {
      log("Err $e");
    }
  }

  Future<void> updateUserProfile() async {
    try {
      final value = await DioClient().get(ApiUrls.getUserProfile);
      if (value != null && value.statusCode == 200) {
        // Get existing user data
        final storage = Get.find<Storage>();
        final existingUser = storage.restoreUserData();

        // New data from server
        final newUser = UserModel.fromJson(value.data['data']);

        // Merge: update fields from newUser, keep others from existingUser
        final mergedUser = existingUser.copyWithNonNull(newUser);

        // Store merged user data
        storage.storeUserData(mergedUser);
      }
    } catch (e) {
      log("Error updating user profile: $e");
    }
  }

  hitGetNewRequestApi({String? startDate, String? endDate}) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      // CustomWidgets.showLoader();
    });

    UserModel userModel = Get.find<Storage>().restoreUserData();

    await DioClient()
        .get(
            "${ApiUrls.getNewEventsForClientsV3}/${userModel.id}?page=${page.value}&limit=${limit.value}&startDate=${startDate ?? ""}&endDate=${endDate ?? ""}")
        .then((value) {
      // Get.back();
      if (value != null) {
        var response = SingleResponse<NewRequestEventModel>.fromJson(
          value.data,
          (json) => NewRequestEventModel.fromJson(json),
        );
        if (response.success ?? false) {
          NewRequestEventModel model = response.data ?? NewRequestEventModel();
          newRequestTotalPages.value = model.totalPages!;
          if (page.value == 1) {
            newRequestList.clear();
          }
          newRequestList.addAll(response.data?.events ?? []);
          update();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitGetActionRequiredApi(
      {String? startDate,
      String? endDate,
      String? filter,
      String? subSort}) async {
    String url = ApiUrls.getAllEventsEstimateV3;
    url =
        "$url?page=${page.value}&limit=${limit.value}&filters=$filter&subSort=$subSort&startDate=${startDate ?? ""}&endDate=${endDate ?? ""}";

    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    Get.find<Storage>().restoreUserData();
    try {
      await DioClient().get(url).then((value) {
        CustomWidgets.hideLoader();
        if (value != null) {
          var response = SingleResponse<EventEstimateModel>.fromJson(
            value.data,
            (json) => EventEstimateModel.fromJson(json),
          );
          if (response.success ?? false) {
            EventEstimateModel model = response.data ?? EventEstimateModel();
            estimateTotalPages.value = model.totalPages ?? 1;

            if (page.value == 1) {
              actionRequiredList.clear();
              actionRequiredList.addAll(model.events ?? []);
            } else {
              actionRequiredList.addAll(model.events ?? []);
            }
          } else {
            CustomWidgets.errorSnackBar(content: response.message.toString());
          }
        }
      });
    } catch (e) {
      log("Errorsa $e");
    }
  }

  hitGetClientActionRequiredApi(String id,
      {String? startDate, String? endDate, bool hideLoader = false}) async {
    String url = ApiUrls.getEventsEstimateOfSpecificClientV3;
    url =
        "$url/$id?page=${page.value}&limit=${limit.value}&startDate=${startDate ?? ""}&endDate=${endDate ?? ""}";
    if (!hideLoader) {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        if (WidgetsBinding.instance.framesEnabled) {
          // CustomWidgets.showLoader();
        }
      });
    }

    Get.find<Storage>().restoreUserData();

    await DioClient().get(url).then((value) {
      if (!hideLoader) {
        CustomWidgets.hideLoader();
      }
      if (value != null) {
        var response = SingleResponse<EventEstimateModel>.fromJson(
          value.data,
          (json) => EventEstimateModel.fromJson(json),
        );
        if (response.success ?? false) {
          EventEstimateModel model = response.data ?? EventEstimateModel();
          estimateTotalPages.value = model.totalPages ?? 1;

          // actionRequiredList.value = model.events ?? [];
          if (page.value == 1) {
            actionRequiredList.value = model.events ?? [];
          } else {
            actionRequiredList.addAll(model.events ?? []);
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitGetSessionsApi({hideLoader = false}) async {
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

          // hitGetSpecificEventApi2(
          //     hideLoader: true, sessionList: sessionId.value);
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  Future<void> hitGetAssignedCoordinatorApi() async {
    try {
      final response = await DioClient().get(
        "${ApiUrls.getAssignedContractorsOfEventClient}?eventId=${eventId.value}",
      );

      if (response != null && response.data != null) {
        final data = response.data;

        final List<dynamic>? coordinatorJsonList = data['coordinators'];
        if (coordinatorJsonList != null) {
          clientCoordinatorList.value = coordinatorJsonList
              .map((e) => ClientAssignedCoordinatorModel.fromJson(e))
              .toList();
          log("data $clientCoordinatorList");
        } else {
          clientCoordinatorList.value = [];
        }
      }
    } catch (e) {
      log("Error fetching coordinators: $e");
    }
  }

  hitGetEventsApi({String? startDate, String? endDate}) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      // CustomWidgets.showLoader();
    });

    UserModel userModel = Get.find<Storage>().restoreUserData();

    await DioClient()
        .get(
            "${ApiUrls.getApprovedEventsOfSpecificClientV3}/${userModel.id}?page=${page.value}&limit=${limit.value}&startDate=${startDate ?? ""}&endDate=${endDate ?? ""}")
        .then((value) {
      CustomWidgets.hideLoader();

      if (value != null) {
        var response = SingleResponse<EventEstimateModel>.fromJson(
          value.data,
          (json) => EventEstimateModel.fromJson(json),
        );
        if (response.success ?? false) {
          EventEstimateModel model = response.data ?? EventEstimateModel();
          totalPages.value = model.totalPages!;

          if (page.value == 1) {
            eventsList.value = model.events ?? [];
          } else {
            eventsList.addAll(model.events ?? []);
          }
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
          for (var session in newRequestDetailModel.value.sessionData!) {
            buildYourEventController.addSessionPointOfContact(
                session.sessionContactPoint ?? "", session.mobile ?? "");
          }
          buildYourEventController.addSessionPointOfContact(
              "${newRequestDetailModel.value.contactInformationData?.firstName ?? ""} ${newRequestDetailModel.value.contactInformationData?.lastName ?? ""}",
              newRequestDetailModel.value.contactInformationData?.mobile ?? "");
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  final buildYourEventController = Get.put(BuildYourEventController());

  hitGetActionRequiredDetailApi(eventIds,
      {dynamic hideLoader = false, dynamic isEventsTab = false}) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      if (WidgetsBinding.instance.framesEnabled) {
        sessionPositions.clear();
        if (!hideLoader) CustomWidgets.showLoader();
      }
    });
    UserModel userModel = Get.find<Storage>().restoreUserData();

    await DioClient()
        .get("${ApiUrls.getEventInformation}/${eventIds.toString()}")
        .timeout(const Duration(seconds: 30))
        .then((value) async {
      isLoading.value = false;
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = SingleResponse<NewRequestDetailModel>.fromJson(
          value.data,
          (json) => NewRequestDetailModel.fromJson(json),
        );
        // log("Response: ${response.data}");
        if (response.success ?? false) {
          newRequestDetailModel.value =
              response.data ?? NewRequestDetailModel();
          isContractorPrivacyEnabled.value =
              response.data!.eventData!.showContractorInitials!;
          for (var session in newRequestDetailModel.value.sessionData!) {
            buildYourEventController.addSessionPointOfContact(
                session.sessionContactPoint ?? "", session.mobile ?? "");
          }
          buildYourEventController.addSessionPointOfContact(
              "${newRequestDetailModel.value.contactInformationData?.firstName ?? ""} ${newRequestDetailModel.value.contactInformationData?.lastName ?? ""}",
              newRequestDetailModel.value.contactInformationData?.mobile ?? "");
          // Create a list of futures to handle each session concurrently
          if (isEventsTab) {
            result(null);
            // sessionsList.clear();
            // // List<Future> futures = [];
            // var sessionData = newRequestDetailModel.value.sessionData;
            // if (sessionData != null) {
            //   sessionsList.addAll(sessionData
            //       .map((data) => SessionInfoModel.fromJson(data.toJson())));
            // }
          }
        } else {
          // Get.back();
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    }).catchError((e) {
      log('hitGetActionRequiredDetailApi: Error fetching details: $e'); // Debug log
      // CustomWidgets.errorSnackBar(content: "Failed to fetch event details");
      if (!hideLoader) CustomWidgets.hideLoader();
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

  hitGetActionRequiredEventLogsApi() async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      actionRequiredEventLogsList.clear();

      CustomWidgets.showLoader();
    });
    await DioClient()
        .get("${ApiUrls.getLogsOfSpecificEvent}/${eventId.value}")
        .then((value) {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = SingleResponse<EventLogsData>.fromJson(
            value.data, (json) => EventLogsData.fromJson(json));
        actionRequiredEventLogsList.value = response.data?.logsData ?? [];
        actionRequiredEventLogsList.sort((a, b) {
          return b.activityTime?.compareTo(a.activityTime ?? '') ?? 0;
        });
        // requestLogsList.value = response.data?.logsData ?? [];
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
          // CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitGetRequestLogsApi(eventValue) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });
    //ApiUrls.getLatestLogsOfEvent
    await DioClient()
        .get("${ApiUrls.getLogsOfSpecificEvent}/$eventValue")
        .then((value) {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = SingleResponse<EventLogsData>.fromJson(
            value.data, (json) => EventLogsData.fromJson(json));
        if (response.success ?? false) {
          requestLogsList.value = response.data?.logsData ?? [];
        } else {
          // CustomWidgets.errorSnackBar(content: response.message.toString());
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
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = SingleResponse<SpecificPosition>.fromJson(
          value.data,
          (json) => SpecificPosition.fromJson(json),
        );
        if (response.success ?? false) {
          eventName.value = response.data?.eventName ?? "";
          sessionName.value = response.data?.sessionName ?? "";
          eventVenue.value = response.data?.eventVenue ?? "";
          venueCity.value = response.data?.venueCity ?? "";
          venueState.value = response.data?.venueState ?? "";
          eventTimeZone.value = response.data?.eventTimeZone ?? "";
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
        CustomWidgets.hideLoader();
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
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      if (WidgetsBinding.instance.framesEnabled) {
        CustomWidgets.showLoader();
      }
    });
    await DioClient().patch(
      "${ApiUrls.clientApproveEvent}/${eventId.value}",
      {},
    ).then((value) async {
      CustomWidgets.hideLoader();
      if (value != null && value.statusCode == 200) {
        await hitApproveRevisedEstimateApi(id: submittedEstimateData.value.id);

        // Get.offAllNamed(Routes.clientMainScreen, arguments: {"tabIndex": 2});
      }
    });
  }

  Future<void> hitRevisedAPi(
      {String? id, configurationId, config, eventId}) async {
    await hitClientApprovedApi();
    await hitApproveRevisedEstimateApi(
        id: id,
        configurationId: configurationId,
        config: config,
        eventId: eventId);
  }

  Future<void> hitApproveRevisedEstimateApi(
      {String? id, configurationId, config, eventId, actionTab = false}) async {
    try {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        if (WidgetsBinding.instance.framesEnabled) {
          CustomWidgets.showLoader();
        }
      });
      await DioClient().patch(
        "${ApiUrls.approveRevisedEstimate}?Id=$id",
        {},
      ).then((value) async {
        CustomWidgets.hideLoader();

        if (value != null && value.statusCode == 200) {
          UserModel userModel = Get.find<Storage>().restoreUserData();
          if (actionTab != true) {
            await Get.find<ClientConfigController>()
                .updateConfiguredEstimateSubmission(
              config: config,
              eventId: eventId,
              configurationId: configurationId,
              isInvoiceGenerated: config.isInvoiceGenerated ?? false,
            );
          }

          await hitGetSubmittedEstimateApi(
              eventId: submittedEstimateData.value.eventId ?? "",
              hideLoader: true);
          await hitGetClientActionRequiredApi(userModel.id ?? "",
              hideLoader: true);

          await DioClient().put(
              "${ApiUrls.addLog}/${submittedEstimateData.value.eventId ?? ""}",
              {
                "actionById": userModel.id,
                "description": ((userModel.firstName != null &&
                            userModel.firstName!.isNotEmpty) ||
                        (userModel.lastName != null &&
                            userModel.lastName!.isNotEmpty))
                    ? "${userModel.firstName ?? ''} ${userModel.lastName ?? ''} approved the revised estimate"
                    : "${userModel.name ?? ''} approved the revised estimate",
              }).then((value) {
            // Handle log creation response if needed
            CustomWidgets.hideLoader();
          });
          // hitGetEventsApi();
          CustomWidgets.hideLoader();
        }
      });
    } catch (e) {
      CustomWidgets.hideLoader();
      log("Err $e");
    }
  }

  Future<void> hitClientApprovedApi() async {
    // CustomWidgets.showLoader();
    await DioClient().patch(
      "${ApiUrls.clientApproveEvent}/${submittedEstimateData.value.eventId ?? ""}",
      {},
    ).then((value) async {
      // CustomWidgets.hideLoader();
      // if (value != null && value.statusCode == 200) {
      //   Get.offAllNamed(Routes.clientMainScreen, arguments: {"tabIndex": 2});
      // }
    });
  }

  RxInt totalPositions = 0.obs;
  // Global loader counter to track active API calls
  int _loaderCount = 0;

// Helper to manage loader visibility
  void _updateLoader() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_loaderCount > 0) {
        log('Showing loader: $_loaderCount active calls');
        CustomWidgets.showLoader();
      } else {
        log('Hiding loader: No active calls');
        CustomWidgets.hideLoader();
      }
    });
  }

// Increment loader counter
  void _startLoading() {
    _loaderCount++;
    _updateLoader();
  }

// Decrement loader counter
  void _stopLoading() {
    _loaderCount--;
    if (_loaderCount < 0) _loaderCount = 0; // Prevent negative count
    _updateLoader();
  }

  Future<void> hitGetSessionApprovedEstimatePositions(String sessionId,
      {bool hideLoader = false}) async {
    if (!hideLoader) _startLoading();
    await DioClient()
        .get("${ApiUrls.getSessionPositionsV3}/$sessionId")
        .timeout(const Duration(seconds: 30))
        .then((value) async {
      log('hitGetSessionApprovedEstimatePositions: API response received for session $sessionId'); // Debug log
      if (!hideLoader) _stopLoading();

      if (value != null && value.statusCode == 200) {
        var response = SingleResponse<RequestPositionData>.fromJson(
          value.data,
          (json) => RequestPositionData.fromJson(json),
        );

        if (response.success ?? false) {
          log('hitGetSessionApprovedEstimatePositions: Positions fetched for session $sessionId'); // Debug log
          addPositionsToSession(
              sessionId: sessionId, positions: response.data?.positions!);
          sessionPositions.refresh();
          eventTimezone.value = response.eventTimezone ?? "UTC";
          update();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      } else {
        //CustomWidgets.errorSnackBar(content: "Something went wrong");
      }
    }).catchError((e) {
      log('hitGetSessionApprovedEstimatePositions: Error for session $sessionId: $e'); // Debug log
      if (!hideLoader) _stopLoading();
    });
  }

  void addPositionsToSession(
      {required String sessionId, List<PositionsDetails>? positions}) {
    // log('Adding positions for session: $sessionId, Positions: $positions');

    if (positions != null && positions.isNotEmpty) {
      // If this sessionId does not exist in the map, initialize it
      if (!sessionPositions.containsKey(sessionId)) {
        sessionPositions[sessionId] = [];
      }

      // Check if positions already exist and update them or add new ones
      for (var newPosition in positions) {
        final existingPositionIndex = sessionPositions[sessionId]!
            .indexWhere((p) => p.sId == newPosition.sId);

        if (existingPositionIndex != -1) {
          // Update existing position
          sessionPositions[sessionId]![existingPositionIndex] = newPosition;
        } else {
          // Add new position
          sessionPositions[sessionId]!.add(newPosition);
        }
      }

      // Refresh the map to trigger UI updates
      sessionPositions.refresh();
    }
  }

  Future<void> hitGetSessionPositions(String sessionId,
      {bool showLoader = true}) async {
    newRequestPositionDetailsList.clear();

    if (showLoader) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomWidgets.showLoader();
      });
    }

    await DioClient()
        .get("${ApiUrls.getSessionPositionsV3}/$sessionId")
        .then((value) async {
      if (showLoader) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          CustomWidgets.hideLoader();
        });
      }
      CustomWidgets.hideLoader();
      if (value != null && value.statusCode == 200) {
        var response = SingleResponse<RequestPositionData>.fromJson(
          value.data,
          (json) => RequestPositionData.fromJson(json),
        );

        if (response.success ?? false) {
          eventTimezone.value = response.eventTimezone ?? "UTC";
          newRequestPositionDetailsList.value = response.data?.positions ?? [];
          newRequestPositionDetailsList.refresh();
          // sortPositionsByDate();
        } else {
          if (showLoader) {
            CustomWidgets.errorSnackBar(content: response.message.toString());
          }
        }
      }
      update();
    });
  }

  void sortPositionsByDate() {
    newRequestPositionDetailsList.sort((a, b) {
      final aDate = a.startDate;
      final bDate = b.startDate;
      if (aDate == null && bDate == null) return 0;
      if (aDate == null) return 1; // Nulls come after non-nulls
      if (bDate == null) return -1; // Non-nulls come first
      return aDate.compareTo(bDate); // CHANGED: Descending order (latest first)
    });
  }

  Future<void> hitGetAllSessionPositions(String eventId) async {
    CustomWidgets.showLoader();
    await DioClient()
        .get("${ApiUrls.getAllPositionOfEvent}?eventId=$eventId")
        .then((value) async {
      CustomWidgets.hideLoader();
      if (value != null && value.statusCode == 200) {
        var response = ListResponse<PositionsDetails>.fromJson(
          value.data,
          (json) => PositionsDetails.fromJson(json),
        );
        if (response.success ?? false) {
          newRequestPositionDetailsList.clear();
          newRequestPositionDetailsList.value = response.data ?? [];
          sortPositionsByDate();
          // Get.back();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      } else {
        //CustomWidgets.errorSnackBar(content: "Something went wrong");
      }
    });
  }

  @override
  void onInit() {
    clientEventSearchScroll.addListener(() {
      if (clientEventSearchScroll.position.pixels >=
          clientEventSearchScroll.position.maxScrollExtent - 100) {
        // Trigger pagination when reaching the end
        loadClientMoreEvent();
      }
    });

    newRequestClientScroll.addListener(() {
      if (newRequestClientScroll.position.pixels >=
          newRequestClientScroll.position.maxScrollExtent - 100) {
        // Trigger pagination when reaching the end
        loadMoreNewRequestsClient();
      }
    });
    actionRequiredClientScroll.addListener(() {
      if (actionRequiredClientScroll.position.pixels >=
          actionRequiredClientScroll.position.maxScrollExtent - 100) {
        // Trigger pagination when reaching the end
        loadMoreActionRequiredClient();
      }
    });
    eventClientScroll.addListener(() {
      if (eventClientScroll.position.pixels >=
          eventClientScroll.position.maxScrollExtent - 100) {
        // Trigger pagination when reaching the end
        loadMoreEventsClient();
      }
    });
    super.onInit();
  }

  @override
  void onClose() {
    clientEventSearchScroll.dispose();
    newRequestClientScroll.dispose();
    actionRequiredClientScroll.dispose();
    eventClientScroll.dispose();
    commentTextController.value.dispose();
    startDateController.dispose();
    endDateController.dispose();
    super.onClose();
  }
}
