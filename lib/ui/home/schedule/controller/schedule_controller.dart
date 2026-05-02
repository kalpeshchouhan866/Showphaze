import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart' as Dio;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:intl/intl.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/contractor_position_side_model.dart';
import 'package:showphaze/network/model/event_logs_model.dart';
import 'package:showphaze/network/model/schedule_detail_model.dart';
import 'package:showphaze/network/model/sow_detail_model.dart';

import '../../../../helper/thumbnail_preloader.dart';
import '../../../../network/client/api_url.dart';
import '../../../../network/client/dio_client.dart';
import '../../../../network/model/common_models/list_response.dart';
import '../../../../network/model/position_media_model.dart';
import '../../../../network/model/schedule_model.dart';
import '../../../../network/model/user_model.dart';
import '../../../../routes/Routes.dart';
import '../../../../storage/get_storage.dart';
import '../../../../widgets/custom_widgets.dart';

class ScheduleController extends GetxController {
  final selectedSortByFilter = 'Name A-Z'.obs;
  final TextEditingController actualStartController = TextEditingController();
  final TextEditingController firstBreakController = TextEditingController();
  final TextEditingController afterFirstBreakInController =
      TextEditingController();
  final TextEditingController secondBreakController = TextEditingController();
  final TextEditingController afterSecondBreakInController =
      TextEditingController();
  final TextEditingController actualEndController = TextEditingController();
  final TextEditingController reasonController = TextEditingController();

  List<TextEditingController> amountControllers = [];
  List<TextEditingController> amountApproveControllers = [];
  List<TextEditingController> notesControllers = [];
  List<TextEditingController> dropDownTextControllers = [];
  List<TextEditingController> selectDateControllers = [];
  List<String> selectedTypes = []; // List to store selected types for each form
  RxList<ReImbursement> preExistingRecords = <ReImbursement>[].obs;
  RxList<ReImbursement> allRecords = <ReImbursement>[].obs;
  RxBool isCaliforniaEvent = false.obs;
  RxBool isPoDeducted = false.obs;

  var selectedDate = DateTime.now().obs;
  var selectedDate2 = DateTime.now().obs;
  var weekDates = "".obs;

  var monthlyList = <EventData>[].obs;
  var weeklyList = <EventData>[].obs;
  var dailyList = <EventData>[].obs;

  var dailyList2 = <EventData>[].obs;

  var monthDates = <String>[].obs;

  var isLoading = false.obs;

  var weekDaysListWithData = <Map<String, dynamic>>[].obs;

  var positionDataList = <PositionDataModel>[].obs;
  var positionData = <PositionDataModel>[].obs;

  var isPoAccepted = false.obs;
  var isPoAutoAccepted = false.obs;
  var isPoRejected = false.obs;
  var isPORegenerated = false.obs;
  var PoRegenStatus = ''.obs;

  var eventLogsList = <EventLogsModel>[].obs;
  File? Imagefile;

  var sessionId = "".obs;
  var eventId = "".obs;
  var positionId = "".obs;
  var id = "".obs;
  var positionName = "".obs;
  var contractorType = "".obs;
  var scheduleDetailModel = ScheduleDetailModel().obs;
  var contractorSidePosition = ContractorSidePositionModel().obs;
  var sowDetailModel = SowDetailModel().obs;

  var isFromSow = false.obs;

  var positionMediaList = <PositionMediaModel>[].obs;
  var hasMediaFiles = false.obs;
  var isLoadingMedia = false.obs;
  var isLoadingMoreMedia = false.obs; // Add this
  var currentMediaPage = 1.obs; // Add this
  var hasMoreMedia = true.obs; // Add this

  final TextEditingController captionController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  final TextEditingController timeController = TextEditingController();

  // Future<void> hitGetPositionMediaApi() async {
  //   UserModel userModel = Get.find<Storage>().restoreUserData();
  //   isLoadingMedia.value = true;
  //   print(
  //       "${ApiUrls.getPositionFiles}?eventId=${eventId.value}&page=1&limit=3&sortField=oldFirst&userId=${userModel.id}");
  //   print(
  //       "${ApiUrls.getPositionFiles}?eventId=${eventId.value}&page=1&limit=3");
  //   await DioClient()
  //       .get(
  //           "${ApiUrls.getPositionFiles}?eventId=${eventId.value}&page=1&limit=12")
  //       .then((value) {
  //     isLoadingMedia.value = false;
  //     if (value != null) {
  //       var response = PositionMediaResponse.fromJson(value.data);
  //       positionMediaList.value = response.data ?? [];
  //       hasMediaFiles.value = (response.data?.isNotEmpty ?? false);
  //     }
  //   });
  // }

  void _preloadThumbnails() {
    final videoUrls = positionMediaList
        .where((m) =>
            m.fileName?.toLowerCase().endsWith('.mp4') == true ||
            m.fileName?.toLowerCase().endsWith('.mov') == true)
        .map((m) => m.url ?? '')
        .where((url) => url.isNotEmpty)
        .toList();

    if (videoUrls.isNotEmpty) {
      ThumbnailPreloader.preloadBatch(videoUrls, batchSize: 5);
    }
  }

  Future<void> hitGetPositionMediaApi({
    bool loadMore = false,
    String? sortField, // ADD this parameter
  }) async {
    UserModel userModel = Get.find<Storage>().restoreUserData();

    if (loadMore) {
      if (!hasMoreMedia.value || isLoadingMoreMedia.value) return;
      isLoadingMoreMedia.value = true;
      currentMediaPage.value++;
    } else {
      isLoadingMedia.value = true;
      currentMediaPage.value = 1;
      positionMediaList.clear();
    }

    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    // Build URL with sortField parameter
    String url =
        "${ApiUrls.getPositionFiles}?eventId=${eventId.value}&page=${currentMediaPage.value}&limit=12&userId=${userModel.id}";

    if (sortField != null && sortField.isNotEmpty) {
      url += "&sortField=$sortField";
    } else {
      url += "&sortField=oldFirst"; // Default sort
    }

    await DioClient().get(url).then((value) {
      if (loadMore) {
        isLoadingMoreMedia.value = false;
      } else {
        isLoadingMedia.value = false;
      }
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        CustomWidgets.hideLoader();
      });
      if (value != null) {
        var response = PositionMediaResponse.fromJson(value.data);

        if (loadMore) {
          positionMediaList.addAll(response.data ?? []);
        } else {
          positionMediaList.value = response.data ?? [];
        }

        hasMediaFiles.value = positionMediaList.isNotEmpty;
        hasMoreMedia.value = (response.data?.length ?? 0) >= 12;
      }
      _preloadThumbnails();
    });
  }

  Future<void> uploadPositionMedia({
    required List<File> files,
    required String caption,
    required String date,
    required String time,
  }) async {
    UserModel userModel = Get.find<Storage>().restoreUserData();

    // Convert time to ISO format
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

    CustomWidgets.showLoader();
    await DioClient()
        .putMultipart(
            "${ApiUrls.uploadPositionFiles}?eventId=${eventId.value}&positionId=${positionId.value}&userId=${userModel.id}",
            formData)
        .then((value) async {
      Get.back();
      if (value != null && value.statusCode == 200) {
        CustomWidgets.successSnackBar(content: "Media uploaded successfully");
        captionController.clear();
        dateController.clear();
        timeController.clear();
        await hitGetPositionMediaApi();
        _preloadThumbnails();
        Get.back();
      }
    });
  }

  // Future<void> deletePositionMedia(String mediaId) async {
  //   CustomWidgets.showLoader();
  //   print("${ApiUrls.deletePositionFile}?fileId=$mediaId");
  //   await DioClient()
  //       .put("${ApiUrls.deletePositionFile}?fileId=$mediaId", {}).then(
  //           (value) async {
  //     Get.back();
  //     if (value != null && value.statusCode == 200) {
  //       CustomWidgets.successSnackBar(content: "Media deleted successfully");
  //       await hitGetPositionMediaApi();
  //     }
  //   });
  // }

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

  hitGetScheduleApi(int isFrom) async {
    monthDates.clear();
    bool isMonthly = false;
    bool isWeekly = false;
    bool isDaily = false;
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    if (isFrom == 0) {
      isMonthly = true;
    }
    if (isFrom == 1) {
      isWeekly = true;
    }
    if (isFrom == 2) {
      isDaily = true;
    }

    String apiUrl = "";

    if (isMonthly) {
      String date = DateFormat('MM-yyyy').format(selectedDate.value);

      apiUrl = "${ApiUrls.getPositionsOfAssignedContractor}?month=$date";
    }
    if (isWeekly) {
      String date = DateFormat('MM-yyyy').format(selectedDate.value);
      apiUrl =
          "${ApiUrls.getPositionsOfAssignedContractor}?month=$date&week=${weekDates.value}";
    }
    if (isDaily) {
      String date = DateFormat('yyyy-MM-dd').format(selectedDate.value);
      apiUrl = "${ApiUrls.getPositionsOfAssignedContractor}?daily=$date";
    }

    isLoading.value = true;
    await DioClient().get(apiUrl).then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<ScheduleModel>.fromJson(
            value.data, (json) => ScheduleModel.fromJson(json));
        if (isMonthly) {
          monthlyList.value = response.data?.eventData ?? [];
          for (EventData data in monthlyList) {
            monthDates.add(CustomWidgets.formattedStringDateTimeWithFormatIOS(
                data.startDate ?? "", "dd"));
          }
          Set<String> uniqueStringsSet = monthDates.toSet();
          monthDates.value = uniqueStringsSet.toList();
        }
        if (isWeekly) {
          weeklyList.value = response.data?.eventData ?? [];
          List<Map<String, dynamic>> summary =
              generateEventSummary(response.data?.eventData ?? []);
          weekDaysListWithData.value = summary;
        }
        if (isDaily) {
          dailyList.value = _sortEvents(response.data?.eventData ?? []);
        }
        isLoading.value = false;
      }
    });
  }

  List<Map<String, dynamic>> generateEventSummary(List<EventData> events) {
    Map<String, Map<String, dynamic>> dayEventCount = {
      'Monday': {'dayName': 'Monday', 'eventCount': 0, 'startDate': ''},
      'Tuesday': {'dayName': 'Tuesday', 'eventCount': 0, 'startDate': ''},
      'Wednesday': {'dayName': 'Wednesday', 'eventCount': 0, 'startDate': ''},
      'Thursday': {'dayName': 'Thursday', 'eventCount': 0, 'startDate': ''},
      'Friday': {'dayName': 'Friday', 'eventCount': 0, 'startDate': ''},
      'Saturday': {'dayName': 'Saturday', 'eventCount': 0, 'startDate': ''},
      'Sunday': {'dayName': 'Sunday', 'eventCount': 0, 'startDate': ''}
    };

    for (var event in events) {
      DateTime startDate = DateTime.parse(event.startDate ?? "");
      String dayName = DateFormat('EEEE').format(startDate); // Get the day name

      if (dayEventCount.containsKey(dayName)) {
        dayEventCount[dayName]!['eventCount'] += 1;
        dayEventCount[dayName]!['startDate'] =
            DateFormat('yyyy-MM-dd').format(startDate);
      }
    }

    // Convert the map to a list of maps
    return dayEventCount.values.toList();
  }

  hitGetScheduleApiForList() async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    String date = DateFormat('yyyy-MM-dd').format(selectedDate2.value);
    String apiUrl = "${ApiUrls.getPositionsOfAssignedContractor}?daily=$date";
    isLoading.value = true;
    await DioClient().get(apiUrl).then((value) {
      isLoading.value = false;
      Get.back();
      if (value != null) {
        var response = SingleResponse<ScheduleModel>.fromJson(
            value.data, (json) => ScheduleModel.fromJson(json));
        dailyList2.value = _sortEvents(response.data?.eventData ?? []);
      }
    });
  }

  List<EventData> _sortEvents(List<EventData> events) {
    // Sort positions within the list
    events.sort((a, b) {
      int nameComp = (a.positionName ?? '').compareTo(b.positionName ?? '');
      if (nameComp != 0) return nameComp;

      return (a.positionOrder ?? 0).compareTo(b.positionOrder ?? 0);
    });
    return events;
  }

  List<PositionDataModel> _sortPositionData(List<PositionDataModel> items) {
    items.sort((a, b) {
      int nameComp = (a.positionName ?? '').compareTo(b.positionName ?? '');
      if (nameComp != 0) return nameComp;

      return (a.positionOrder ?? 0).compareTo(b.positionOrder ?? 0);
    });
    return items;
  }

  RxInt formCount = 0.obs;

  hitGetScheduleDetailApi({bool? hideLoader = false}) async {
    if (!hideLoader!) {
      isLoading.value = true;
    }

    await DioClient()
        .get(
            "${ApiUrls.getSinglePositionData}?sessionId=${sessionId.value}&id=${positionId.value}")
        .then((value) {
      if (!hideLoader) {
        isLoading.value = false;
      }
      if (value != null) {
        var response = SingleResponse<ScheduleDetailModel>.fromJson(
            value.data, (json) => ScheduleDetailModel.fromJson(json));
        scheduleDetailModel.value = response.data ?? ScheduleDetailModel();
        preExistingRecords.value = response.data?.reImbursement ?? [];
        allRecords.refresh();
      }
    });
  }

  hitGetPositionContractorSideApi({bool? hideLoader = false}) async {
    if (!hideLoader!) {
      isLoading.value = true;
    }
    await DioClient()
        .get(
            "${ApiUrls.getPositionContractorSide}?sessionId=${sessionId.value}&id=${positionId.value}")
        .then((value) {
      if (!hideLoader) {
        isLoading.value = false;
      }
      if (value != null) {
        contractorType.value = value.data['contractorType'] ?? "";
        var response = SingleResponse<ContractorSidePositionModel>.fromJson(
            value.data, (json) => ContractorSidePositionModel.fromJson(json));
        contractorSidePosition.value =
            response.data ?? ContractorSidePositionModel();
        update();
      }
    });
  }

  hitGetEventLogsApi() async {
    await DioClient()
        .get("${ApiUrls.getTenLatestLogsContractor}?eventId=${eventId.value}")
        .then((value) {
      isLoading.value = false;
      if (value != null) {
        var response = ListResponse<EventLogsModel>.fromJson(
            value.data, (json) => EventLogsModel.fromJson(json));
        eventLogsList.value = response.data ?? [];
      }
    });
  }

  hitSowDetailApi() async {
    isFromSow.value = true;
    UserModel userModel = Get.find<Storage>().restoreUserData();
    CustomWidgets.showLoader();
    await DioClient()
        .get(
            "${ApiUrls.getEventContractorDetailsForSowV6}?eventId=${eventId.value}&contractorId=${userModel.id ?? ""}")
        .then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<SowDetailModel>.fromJson(
            value.data, (json) => SowDetailModel.fromJson(json));
        sowDetailModel.value = response.data ?? SowDetailModel();

        // Set California event flag based on event state
        isCaliforniaEvent.value = sowDetailModel
                .value.eventDetails?.terms?.californiaContractorPO_SOW ??
            false;

        positionDataList.value =
            _sortPositionData(sowDetailModel.value.positionData ?? []);

        Get.toNamed(Routes.scheduleSowScreen);
      }
    });
  }

  void updateContractorRate(String positionId, double newRate) {
    final index = positionDataList.indexWhere((p) => p.sId == positionId);
    if (index != -1) {
      positionDataList[index].updatedContractorRate = newRate;
      positionDataList.refresh();
    }
  }

  Future<void> updateCaliforniaPositionDailyRate(
      {required Map<String, dynamic> payload}) async {
    try {
      CustomWidgets.showLoader();

      final response = await DioClient().put(
        ApiUrls.updateCaliforniaPositionDailyRate,
        payload,
      );

      Get.back();

      if (response != null && response.statusCode == 200) {
        // Refresh the SOW detail after updating
        await hitSowDetailApi();
      }
    } catch (error) {
      Get.back();
      log("Error updating California rates: $error");
    }
  }

  hitPoDetailApi() async {
    isFromSow.value = false;
    UserModel userModel = Get.find<Storage>().restoreUserData();
    CustomWidgets.showLoader();
    await DioClient()
        .get(
            "${ApiUrls.getLatestSavedPOForContractorSide}?eventId=${eventId.value}&contractorId=${userModel.id ?? ""}")
        .then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<SowDetailModel>.fromJson(
            value.data, (json) => SowDetailModel.fromJson(json));
        sowDetailModel.value = response.data ?? SowDetailModel();
        isCaliforniaEvent.value = sowDetailModel
                .value.eventDetails?.terms?.californiaContractorPO_SOW ??
            false;
        positionData.clear();

        // Sort and assign position data
        List<PositionDataModel> sortedItems =
            _sortPositionData(sowDetailModel.value.positionData ?? []);
        positionData.value = sortedItems;

        // Initialize flags based on sorted data
        if (sortedItems.isNotEmpty) {
          isPoAccepted.value = sortedItems.first.isPoAccepted ?? false;
          isPORegenerated.value = sortedItems.first.isPORegenerated ?? false;
          isPoAutoAccepted.value = sortedItems.first.isPoAutoAccepted ?? false;
          isPoRejected.value = sortedItems.first.isPoRejected ?? false;
          PoRegenStatus.value = sortedItems.first.PoReGenStatus ?? "";
        }

        // Set the isPoDeducted value
        bool hasPoDeduct =
            sortedItems.any((position) => position.isPoDeduct == true);
        isPoDeducted.value = hasPoDeduct;

        Get.toNamed(Routes.scheduleSowScreen);
      }
    });
  }

  RxList<File> selectedImages = <File>[].obs; // Reactive list

  Future<void> selectImage() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowMultiple: false,
      allowedExtensions: ["png", "jpg", "jpeg"],
    );

    if (result != null && result.files.single.path != null) {
      File imageFile = File(result.files.single.path!);
      int fileSize = await imageFile.length(); // Get file size
      String fileName = imageFile.path.split('/').last; // Get file name

      // Check for duplicates based on file size and name
      if (selectedImages.any((file) =>
          file.lengthSync() == fileSize &&
          file.path.split('/').last == fileName)) {
        CustomWidgets.errorSnackBar(content: "This image is already added.");
        return;
      }

      selectedImages.add(imageFile);
    }
  }

  hitaddReimbursement(
      int index, String eventId, String contractorId, String positionId) async {
    Dio.FormData formData = Dio.FormData.fromMap({
      if (selectedImages.isNotEmpty)
        "files": [
          ...selectedImages.map(
            (image) => Dio.MultipartFile.fromFileSync(
              image.path,
              filename: image.path.split('/').last,
            ),
          )
        ],
      'reImbursementType': selectedTypes[index],
      'expanseDate': selectDateControllers[index].text,
      'claimAmount': amountControllers[index].text,
      if (selectedTypes[index] == "Other")
        'explanation': dropDownTextControllers[index].text,
      if (selectedTypes[index] == "Equipment")
        'gearDescription': dropDownTextControllers[index].text,
      'reImburseAddInClientInvoice': false, //check this value
      'reImbursementCategoryType':
          '', // Add appropriate value if needed Admin need
      'notes': notesControllers[index].text,
      'type': 'reimbursement', //check this value
      'positionId': positionId,
      'reImbursementStatus': 'Pending',
    });

    CustomWidgets.showLoader();
    await DioClient()
        .putMultipart(
            "${ApiUrls.reimbursementAddedByContractor}?eventId=$eventId&contractorId=$contractorId",
            formData)
        .then((value) async {
      // Get.back();
      CustomWidgets.hideLoader();

      if (value != null) {
        formCount.value--;
        // Get.back();
        await hitGetScheduleDetailApi();
        update();

        // var response =
        //     SingleResponse<ContentModel>.fromJson(
        //   value.data,
        //   (json) => ContentModel.fromJson(json),
        // );
        // if (response.success ?? false) {
        //   submittedEventsController.hitGetContentApi();
        // } else {
        //   CustomWidgets.errorSnackBar(
        //       content: response.message.toString());
        // }
      }
    });
  }

  Future<void> hitAcceptPOApi({
    required String eventID,
    required String contractorId,
  }) async {
    CustomWidgets.showLoader();

    try {
      final response = await DioClient().patch(
        "${ApiUrls.acceptPO}?eventId=$eventID&contractorId=$contractorId",
        {},
      );

      Get.back();

      if (response != null && response.statusCode == 200) {
        await _updateSavedPOStatus(
            eventID: eventID, contractorId: contractorId, status: "Approved");
        sowDetailModel.update((val) {
          if (val != null) val.poStatus = "approved";
        });
        update();
        hitPoDetailApi();
      }
    } catch (error) {
      CustomWidgets.errorSnackBar(content: "Failed to update PO.");
    }
  }

  Future<void> hitRejectPOApi({
    required String eventID,
    required String contractorId,
  }) async {
    CustomWidgets.showLoader();

    try {
      final response = await DioClient().patch(
        "${ApiUrls.rejectPO}?eventId=$eventID&contractorId=$contractorId",
        {"reason": reasonController.text},
      );

      Get.back();

      if (response != null && response.statusCode == 200) {
        await _updateSavedPOStatus(
            eventID: eventID, contractorId: contractorId, status: "Rejected");
        final data = response.data;

        sowDetailModel.update((val) {
          if (val != null) val.poStatus = "rejected";
        });
        update();
        hitPoDetailApi();
      }
    } catch (error) {
      CustomWidgets.errorSnackBar(content: "Failed to update PO.");
    }
  }

  Future<void> hitReGenStatusPOApi(
      {required String eventID,
      required String contractorId,
      required bool isFromReject}) async {
    CustomWidgets.showLoader();

    try {
      final response = await DioClient().patch(
        "${ApiUrls.POReGenStatus}?eventId=$eventID&contractorId=$contractorId",
        isFromReject == true
            ? {"PoReGenStatus": "Rejected"}
            : {"PoReGenStatus": "Accepted"},
      );

      Get.back();

      if (response != null && response.statusCode == 200) {
        final data = response.data;

        // Check if `isPoAccepted` is true for any position
        final updatedPositions = data['updatedPositions'] as List;
        if (updatedPositions.isNotEmpty) {
          // bool poRejected = updatedPositions.first['isPoRejected'];
          bool poRegenerated = updatedPositions.first['isPORegenerated'];
          if (poRegenerated) {
            // isPoRejected.value = poRejected;
            isPORegenerated.value = poRegenerated;
            // log('PO accepted for all positions.');
            update();
          }
        }
        update();
        hitPoDetailApi();
      }
    } catch (error) {
      Get.back();
      CustomWidgets.errorSnackBar(content: "Failed to update PO.");
    }
  }

  Future<void> _updateSavedPOStatus({
    required String eventID,
    required String contractorId,
    required String status,
  }) async {
    try {
      await DioClient().patch(
        "${ApiUrls.updateSavedPOStatus}?eventId=$eventID&contractorId=$contractorId",
        {"platform": "app", "status": status},
      );
    } catch (e) {
      log("Error updating saved PO status: $e");
    }
  }
}
