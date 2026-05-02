import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/event_estimate_model.dart';
import 'package:showphaze/network/model/new_request_estimate_comment.dart';
import 'package:showphaze/network/model/new_request_event_model.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/submitted_estimate_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class ClientEventsController extends GetxController {
  // Scroll Controllers
  ScrollController newRequestClientScroll = ScrollController();
  ScrollController actionRequiredClientScroll = ScrollController();
  ScrollController eventClientScroll = ScrollController();

  // Pagination
  RxInt page = 1.obs;
  RxInt limit = 10.obs;
  RxInt newRequestTotalPages = 0.obs;
  RxInt estimateTotalPages = 0.obs;
  RxInt approvedEventTotalPages = 0.obs;
  RxBool isLoadingMore = false.obs;

  // Data Lists
  RxList<Events> newRequestList = <Events>[].obs;
  RxList<EventsEstimate> actionRequiredList = <EventsEstimate>[].obs;
  RxList<EventsEstimate> eventsList = <EventsEstimate>[].obs;
  RxList<EventsEstimate> allClientSearchEventModel = <EventsEstimate>[].obs;

  // Search and Filters
  var searchClientController = TextEditingController().obs;
  var isClientSearchEnable = false.obs;
  TextEditingController startDateController = TextEditingController();
  TextEditingController endDateController = TextEditingController();

  // Event Details
  var eventId = "".obs;
  var newRequestDetailModel = NewRequestDetailModel().obs;
  var isLoading = false.obs;
  var commentTextController = TextEditingController().obs;
  var newRequestEstimateCommentModel = <EstimateChat>[].obs;
  var submittedEstimateData = EstimateData().obs;

  // Loader counter to manage multiple API calls
  int _loaderCount = 0;

  void _updateLoader() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_loaderCount > 0) {
        CustomWidgets.showLoader();
      } else {
        CustomWidgets.hideLoader();
      }
    });
  }

  void _startLoading() {
    _loaderCount++;
    _updateLoader();
  }

  void _stopLoading() {
    _loaderCount--;
    if (_loaderCount < 0) _loaderCount = 0;
    _updateLoader();
  }

  // Client-specific APIs
  Future<void> hitGetNewRequestApi({String? startDate, String? endDate}) async {
    _startLoading();
    UserModel userModel = Get.find<Storage>().restoreUserData();
    try {
      final response = await DioClient().get(
        "${ApiUrls.getNewEventsForClientsV3}/${userModel.id}?page=${page.value}&limit=${limit.value}&startDate=${startDate ?? ""}&endDate=${endDate ?? ""}",
      );
      _stopLoading();
      if (response != null && response.statusCode == 200) {
        var result = SingleResponse<NewRequestEventModel>.fromJson(
          response.data,
          (json) => NewRequestEventModel.fromJson(json),
        );
        if (result.success ?? false) {
          newRequestTotalPages.value = result.data?.totalPages ?? 1;
          if (page.value == 1) {
            newRequestList.clear();
          }
          newRequestList.addAll(result.data?.events ?? []);
          update();
        } else {
          CustomWidgets.errorSnackBar(content: result.message.toString());
        }
      }
    } catch (e) {
      _stopLoading();
      CustomWidgets.errorSnackBar(content: "Error fetching new requests: $e");
    }
  }

  Future<void> hitGetClientActionRequiredApi(String id,
      {String? startDate, String? endDate, bool hideLoader = false}) async {
    if (!hideLoader) _startLoading();
    String url =
        "${ApiUrls.getEventsEstimateOfSpecificClientV3}/$id?page=${page.value}&limit=${limit.value}&startDate=${startDate ?? ""}&endDate=${endDate ?? ""}";
    try {
      final response = await DioClient().get(url);
      if (!hideLoader) _stopLoading();
      if (response != null && response.statusCode == 200) {
        var result = SingleResponse<EventEstimateModel>.fromJson(
          response.data,
          (json) => EventEstimateModel.fromJson(json),
        );
        if (result.success ?? false) {
          estimateTotalPages.value = result.data?.totalPages ?? 1;
          if (page.value == 1) {
            actionRequiredList.clear();
          }
          actionRequiredList.addAll(result.data?.events ?? []);
          update();
        } else {
          CustomWidgets.errorSnackBar(content: result.message.toString());
        }
      }
    } catch (e) {
      if (!hideLoader) _stopLoading();
      CustomWidgets.errorSnackBar(
          content: "Error fetching action required: $e");
    }
  }

  Future<void> hitGetEventsApi({String? startDate, String? endDate}) async {
    _startLoading();
    UserModel userModel = Get.find<Storage>().restoreUserData();
    try {
      final response = await DioClient().get(
        "${ApiUrls.getApprovedEventsOfSpecificClientV3}/${userModel.id}?page=${page.value}&limit=${limit.value}&startDate=${startDate ?? ""}&endDate=${endDate ?? ""}",
      );
      _stopLoading();
      if (response != null && response.statusCode == 200) {
        var result = SingleResponse<EventEstimateModel>.fromJson(
          response.data,
          (json) => EventEstimateModel.fromJson(json),
        );
        if (result.success ?? false) {
          approvedEventTotalPages.value = result.data?.totalPages ?? 1;
          if (page.value == 1) {
            eventsList.clear();
          }
          eventsList.addAll(result.data?.events ?? []);
          update();
        } else {
          CustomWidgets.errorSnackBar(content: result.message.toString());
        }
      }
    } catch (e) {
      _stopLoading();
      CustomWidgets.errorSnackBar(content: "Error fetching events: $e");
    }
  }

  Future<void> hitGetAllEventsClientApi({required String eventName}) async {
    _startLoading();
    String url =
        "${ApiUrls.getAllEventsForNewTabClient}?page=${page.value}&limit=${limit.value}&eventName=$eventName";
    try {
      final response = await DioClient().get(url);
      _stopLoading();
      if (response != null && response.statusCode == 200) {
        var result = SingleResponse<EventEstimateModel>.fromJson(
          response.data,
          (json) => EventEstimateModel.fromJson(json),
        );
        if (result.success ?? false) {
          approvedEventTotalPages.value = result.data?.totalPages ?? 1;
          if (page.value == 1) {
            allClientSearchEventModel.clear();
          }
          allClientSearchEventModel.addAll(result.data?.events ?? []);
          update();
        } else {
          CustomWidgets.errorSnackBar(content: result.message.toString());
        }
      }
    } catch (e) {
      _stopLoading();
      CustomWidgets.errorSnackBar(content: "Error fetching search events: $e");
    }
  }

  // Future<void> hitGetNewRequestDetailApi() async {
  //   _startLoading();
  //   try {
  //     final response = await DioClient().get(
  //       "${ApiUrls.getEventInformation}/${eventId.value}",
  //     );
  //     _stopLoading();
  //     if (response != null && response.statusCode == 200) {
  //       var result = SingleResponse<NewRequestDetailModel>.fromJson(
  //         response.data,
  //         (json) => NewRequestDetailModel.fromJson(json),
  //       );
  //       if (result.success ?? false) {
  //         newRequestDetailModel.value = result.data ?? NewRequestDetailModel();
  //         update();
  //       } else {
  //         CustomWidgets.errorSnackBar(content: result.message.toString());
  //       }
  //     }
  //   } catch (e) {
  //     _stopLoading();
  //     CustomWidgets.errorSnackBar(content: "Error fetching event details: $e");
  //   }
  // }

  Future<void> hitAddNewEstimateCommentApi() async {
    if (commentTextController.value.text.isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter a comment");
      return;
    }
    _startLoading();
    UserModel userModel = Get.find<Storage>().restoreUserData();
    var formData = {
      "estimateChat": [
        {
          "comment": commentTextController.value.text,
          "name": userModel.firstName,
          "clientId": userModel.id,
        }
      ]
    };
    try {
      final response = await DioClient().put(
        "${ApiUrls.addEstimateComment}/${eventId.value}",
        formData,
      );
      _stopLoading();
      if (response != null && response.statusCode == 200) {
        var result = SingleResponse<UserModel>.fromJson(
          response.data,
          (json) => UserModel.fromJson(json),
        );
        if (result.success ?? false) {
          commentTextController.value.clear();
          hitGetNewRequestEstimateCommentApi();
        } else {
          CustomWidgets.errorSnackBar(content: result.message.toString());
        }
      }
    } catch (e) {
      _stopLoading();
      CustomWidgets.errorSnackBar(content: "Error adding comment: $e");
    }
  }

  Future<void> hitGetNewRequestEstimateCommentApi() async {
    _startLoading();
    try {
      final response = await DioClient().get(
        "${ApiUrls.getEstimateComments}/${eventId.value}",
      );
      _stopLoading();
      if (response != null && response.statusCode == 200) {
        var result = SingleResponse<EstimateComment>.fromJson(
          response.data,
          (json) => EstimateComment.fromJson(json),
        );
        newRequestEstimateCommentModel.value = result.data?.estimateChat ?? [];
        update();
      }
    } catch (e) {
      _stopLoading();
      CustomWidgets.errorSnackBar(content: "Error fetching comments: $e");
    }
  }

  Future<void> hitApprovedApi() async {
    _startLoading();
    try {
      final response = await DioClient().patch(
        "${ApiUrls.clientApproveEvent}/${eventId.value}",
        {},
      );
      _stopLoading();
      if (response != null && response.statusCode == 200) {
        await hitApproveRevisedEstimateApi(id: submittedEstimateData.value.id);
      }
    } catch (e) {
      _stopLoading();
      CustomWidgets.errorSnackBar(content: "Error approving event: $e");
    }
  }

  Future<void> hitApproveRevisedEstimateApi(
      {String? id, configurationId, config, eventId}) async {
    _startLoading();
    try {
      final response = await DioClient().patch(
        "${ApiUrls.approveRevisedEstimate}?Id=$id",
        {},
      );
      _stopLoading();
      if (response != null && response.statusCode == 200) {
        UserModel userModel = Get.find<Storage>().restoreUserData();
        await DioClient().put(
          "${ApiUrls.addLog}/${submittedEstimateData.value.eventId ?? ""}",
          {
            "actionById": userModel.id,
            "description":
                "${userModel.firstName ?? ''} ${userModel.lastName ?? ''} approved the revised estimate",
          },
        );
        CustomWidgets.successSnackBar(
            content: "Estimate approved successfully");
        update();
      }
    } catch (e) {
      _stopLoading();
      CustomWidgets.errorSnackBar(
          content: "Error approving revised estimate: $e");
    }
  }

  // Pagination Handlers
  Future<void> loadMoreNewRequestsClient() async {
    if (!isLoadingMore.value && page.value < newRequestTotalPages.value) {
      isLoadingMore.value = true;
      page.value += 1;
      if (isClientSearchEnable.value) {
        await hitGetAllEventsClientApi(
            eventName: searchClientController.value.text);
      } else {
        await hitGetNewRequestApi();
      }
      isLoadingMore.value = false;
    }
  }

  Future<void> loadMoreActionRequiredClient() async {
    if (!isLoadingMore.value && page.value < estimateTotalPages.value) {
      isLoadingMore.value = true;
      page.value += 1;
      UserModel userModel = Get.find<Storage>().restoreUserData();
      if (isClientSearchEnable.value) {
        await hitGetAllEventsClientApi(
            eventName: searchClientController.value.text);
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
        await hitGetAllEventsClientApi(
            eventName: searchClientController.value.text);
      } else {
        await hitGetEventsApi();
      }
      isLoadingMore.value = false;
    }
  }

  @override
  void onInit() {
    // Add pagination listeners
    newRequestClientScroll.addListener(() {
      if (newRequestClientScroll.position.pixels >=
          newRequestClientScroll.position.maxScrollExtent - 100) {
        loadMoreNewRequestsClient();
      }
    });
    actionRequiredClientScroll.addListener(() {
      if (actionRequiredClientScroll.position.pixels >=
          actionRequiredClientScroll.position.maxScrollExtent - 100) {
        loadMoreActionRequiredClient();
      }
    });
    eventClientScroll.addListener(() {
      if (eventClientScroll.position.pixels >=
          eventClientScroll.position.maxScrollExtent - 100) {
        loadMoreEventsClient();
      }
    });
    super.onInit();
  }

  @override
  void onClose() {
    newRequestClientScroll.dispose();
    actionRequiredClientScroll.dispose();
    eventClientScroll.dispose();
    searchClientController.value.dispose();
    commentTextController.value.dispose();
    startDateController.dispose();
    endDateController.dispose();
    super.onClose();
  }
}
