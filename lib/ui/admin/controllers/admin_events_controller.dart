import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/approved_events_model.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/utils/calculationInbackgroundTask.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/configured_estimate_model.dart';
import 'package:showphaze/network/model/event_estimate_model.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/network/model/new_request_event_model.dart';
import 'package:showphaze/network/model/session_info_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'dart:io';
import 'dart:developer';

enum FilterPage { newRequests, estimate, approvedEvents, searchEvents }

class AdminEventsController extends GetxController {
  // Scroll Controllers
  ScrollController newRequestScroll = ScrollController();
  ScrollController estimateScroll = ScrollController();
  ScrollController approvedEventsScroll = ScrollController();
  ScrollController eventSearchScroll = ScrollController();

  // Pagination
  RxInt page = 1.obs;
  RxInt searchPage = 1.obs;
  RxInt limit = 10.obs;
  RxInt newRequestTotalPages = 0.obs;
  RxInt estimateTotalPages = 0.obs;
  RxInt approvedEventTotalPages = 0.obs;
  RxBool isLoadingMore = false.obs;
  RxInt totalPages = 0.obs;
  var lat = "0.0".obs;
  var long = "0.0".obs;

  // Data Lists
  RxList<Events> newRequestList = <Events>[].obs;
  RxList<Events> newRequestSearchList = <Events>[].obs;
  RxList<ApprovedEvents> approvedEventModel = <ApprovedEvents>[].obs;
  RxList<ApprovedEvents> approvedSearchEventModel = <ApprovedEvents>[].obs;
  RxList<EventsEstimate> actionRequiredList = <EventsEstimate>[].obs;
  RxList<SessionInfoModel> sessionsList = <SessionInfoModel>[].obs;
  RxMap<String, List<PositionsDetails>> sessionPositions =
      <String, List<PositionsDetails>>{}.obs;
  var allSearchEventModel = <ApprovedEvents>[].obs;
  Rx<NewRequestDetailModel> newRequestDetailModel = NewRequestDetailModel().obs;

  // Search and Filters
  var searchController = TextEditingController().obs;
  var eventSearchController = TextEditingController().obs;
  var isAdminSearchEnable = false.obs;
  TextEditingController startDateController = TextEditingController();
  TextEditingController endDateController = TextEditingController();

  // Estimate and Configuration
  var submittedConfiguredEstimateModel = ConfiguredEstimate().obs;
  var eventId = "".obs;
  var sessionId = ''.obs;
  var isLoading = false.obs;
  Rx<CalculationResult?> result = Rx<CalculationResult?>(null);
  final bool _isCalculating = false;

  // Terms and Tax Controllers
  final halfdayHoursController = TextEditingController().obs;
  final fulldayHoursController = TextEditingController().obs;
  final overTimeHoursController = TextEditingController().obs;
  final taxNameController = TextEditingController().obs;
  final taxController = TextEditingController().obs;
  String? userRole;

  // Filters
  final Map<FilterPage, RxList<String>> _selectedFiltersMap = {
    FilterPage.newRequests: <String>[].obs,
    FilterPage.estimate: <String>[].obs,
    FilterPage.approvedEvents: <String>[].obs,
    FilterPage.searchEvents: <String>[].obs,
  };
  final Map<FilterPage, RxMap<String, String>> _filterSortMap = {
    FilterPage.newRequests: <String, String>{}.obs,
    FilterPage.estimate: <String, String>{}.obs,
    FilterPage.approvedEvents: <String, String>{}.obs,
    FilterPage.searchEvents: <String, String>{}.obs,
  };
  void clearAllFilters() {
    for (var page in _selectedFiltersMap.keys) {
      _selectedFiltersMap[page]!.clear();

      _filterSortMap[page]!.assignAll({
        'ongoing': 'asc',
        'upcoming': 'asc',
        'past': 'desc',
        'cancelled': 'asc',
        'archived': 'desc',
      });
    }
  }

  // Getter methods to access specific page's filters and sort map
  RxList<String> getSelectedFilters(FilterPage page) =>
      _selectedFiltersMap[page]!;
  RxMap<String, String> getFilterSortMap(FilterPage page) =>
      _filterSortMap[page]!;

  // Apply filters method for a specific page, accepting Rx types
  void applyFilters(
      FilterPage page, RxList<String> filters, RxMap<String, String> sortMap) {
    _selectedFiltersMap[page]!.assignAll(filters);
    _filterSortMap[page]!.assignAll(sortMap);

    final subSort = filters.map((f) => sortMap[f] ?? 'asc').join(',');

    switch (page) {
      case FilterPage.newRequests:
        hitNewRequestsSuperAdminApi(
            filter: filters.join(","), subSort: subSort);
        break;
      case FilterPage.estimate:
        // Add API logic
        hitGetActionRequiredApi(filter: filters.join(","), subSort: subSort);
        break;
      case FilterPage.approvedEvents:
        // Add API logic
        hitGetApprovedEventsApi(filter: filters.join(","), subSort: subSort);

      case FilterPage.searchEvents:
        if (eventSearchController.value.text.isNotEmpty) {
          hitGetAllEventsAdminApi(
              eventName: eventSearchController.value.text,
              filter: filters.join(","),
              subSort: subSort);
        }
        break;
    }
  }

  // Loader counter
  int _loaderCount = 0;

  void _updateLoader() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_loaderCount > 0) {
        // CustomWidgets.showLoader();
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

  // Admin-specific APIs
  Future<void> hitNewRequestsSuperAdminApi(
      {String? eventName,
      String? startDate,
      String? endDate,
      String? filter,
      String? subSort}) async {
    _startLoading();
    String url = eventName != null
        ? "${ApiUrls.getNewEventsForSuperAdmins}?eventName=$eventName"
        : "${ApiUrls.getNewEventsForSuperAdmins}?page=${page.value}&limit=${limit.value}&filters=$filter&subSort=$subSort&startDate=${startDate ?? ""}&endDate=${endDate ?? ""}";
    try {
      final response = await DioClient().get(url);
      _stopLoading();
      if (response != null && response.statusCode == 200) {
        var result = SingleResponse<NewRequestEventModel>.fromJson(
          response.data,
          (json) => NewRequestEventModel.fromJson(json),
        );
        if (result.success ?? false) {
          newRequestTotalPages.value = result.data?.totalPages ?? 1;
          if (eventName != null) {
            if (page.value == 1) newRequestList.clear();
            newRequestList.addAll(result.data?.events ?? []);
          } else {
            if (page.value == 1) newRequestList.clear();
            newRequestList.addAll(result.data?.events ?? []);
          }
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

  Future<void> hitGetApprovedEventsApi(
      {String? eventName,
      String? startDate,
      String? endDate,
      String? filter,
      String? subSort}) async {
    _startLoading();
    String url = eventName != null
        ? "${ApiUrls.getAllApprovedEventsV3}?eventName=$eventName"
        : "${ApiUrls.getAllApprovedEventsV3}?page=${page.value}&limit=${limit.value}&filters=$filter&subSort=$subSort&startDate=${startDate ?? ""}&endDate=${endDate ?? ""}";
    try {
      final response = await DioClient().get(url);
      _stopLoading();
      if (response != null && response.statusCode == 200) {
        var result = SingleResponse<ApprovedEventModel>.fromJson(
          response.data,
          (json) => ApprovedEventModel.fromJson(json),
        );
        if (result.success ?? false) {
          if (eventName != null) {
            if (page.value == 1) approvedSearchEventModel.clear();
            approvedSearchEventModel.addAll(result.data?.events ?? []);
          } else {
            if (page.value == 1) approvedEventModel.clear();
            approvedEventTotalPages.value = result.data?.totalPages ?? 1;
            approvedEventModel.addAll(result.data?.events ?? []);
          }
          update();
        } else {
          CustomWidgets.errorSnackBar(content: result.message.toString());
        }
      }
    } catch (e) {
      _stopLoading();
      CustomWidgets.errorSnackBar(
          content: "Error fetching approved events: $e");
    }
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
      // CustomWidgets.showLoader();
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

  Future<void> hitGetAllEventsAdminApi(
      {required String eventName,
      String? startDate,
      String? endDate,
      String? filter,
      String? subSort}) async {
    page.value = 1;
    CustomWidgets.showLoader();
    try {
      String baseUrl = ApiUrls.getAllEventsForNewTabAdmin;

      // Create a map of query parameters, only including non-null values
      Map<String, dynamic> queryParams = {
        'page': searchPage.value.toString(),
        'limit': limit.value.toString(),
      };

      // Only add parameters that are not null
      if (eventName.isNotEmpty) queryParams['eventName'] = eventName;
      if (startDate != null && startDate.isNotEmpty) {
        queryParams['startDate'] = startDate;
      }
      if (endDate != null && endDate.isNotEmpty) {
        queryParams['endDate'] = endDate;
      }

      // Add filter and subSort together or not at all
      if (filter != null && filter.isNotEmpty) {
        queryParams['filters'] = filter;
        if (subSort != null && subSort.isNotEmpty) {
          queryParams['subSort'] = subSort;
        }
      }

      // Build URL with unencoded commas
      List<String> queryParts = [];
      queryParams.forEach((key, value) {
        // Don't encode commas in the values
        String encodedValue = value.toString().replaceAll(",", ",");
        queryParts.add("$key=$encodedValue");
      });

      String url = "$baseUrl?${queryParts.join('&')}";

      await DioClient().get(url).then((value) async {
        CustomWidgets.hideLoader();
        if (value != null && value.statusCode == 200) {
          var response = SingleResponse<ApprovedEventModel>.fromJson(
            value.data,
            (json) => ApprovedEventModel.fromJson(json),
          );
          if (response.success ?? false) {
            totalPages.value = response.data?.totalPages ?? 1;
            if (searchPage.value == 1) {
              allSearchEventModel.clear();
            }
            log("Events: ${response.data?.events?.length}");
            allSearchEventModel.addAll(response.data?.events ?? []);
            update();
          } else {
            CustomWidgets.errorSnackBar(content: response.message.toString());
          }
        }
      });
    } catch (e) {
      CustomWidgets.hideLoader();
      log("Err $e");
    }
  }

  Future<void> hitGetApprovedEventsOfCoordinatorApi({
    String? coordinatorId,
    String? eventName,
    bool isShowLoader = true,
  }) async {
    final storage = Get.find<Storage>();
    final userData = storage.restoreUserData();
    if (userData?.userRole != "coordinator") {
      log("Warning: Coordinator API called for non-coordinator user");
      return;
    }
    if (isShowLoader) {
      CustomWidgets.showLoader();
    } else {
      // 🔥 ADD THIS: Set loading more flag for pagination
      isLoadingMore.value = true;
    }

    // 🔥 FIX: Add pagination to URL
    String url = ApiUrls.getAllApprovedEventsOfCoordinatorV2;
    if (eventName != null) {
      url = "$url/$coordinatorId?search=${eventName ?? ''}&page=${page.value}";
    } else {
      url = "$url/$coordinatorId?page=${page.value}";
    }

    try {
      final value = await DioClient().get(url);
      if (isShowLoader) {
        CustomWidgets.hideLoader();
      }
      if (value != null && value.statusCode == 200) {
        var response = ListResponse<ApprovedEvents>.fromJson(
          value.data,
          (json) => ApprovedEvents.fromJson(json),
        );
        if (response.success ?? false) {
          // 🔥 ADD THIS: Update total pages from API response
          if (value.data['totalPages'] != null) {
            totalPages.value = value.data['totalPages'];
          }

          if (eventName != null) {
            // Handle search results
            if (page.value == 1) {
              approvedSearchEventModel.clear(); // Only clear on first page
            }
            approvedSearchEventModel.addAll(response.data ??
                []); // 🔥 CHANGED: Use addAll instead of replacing
          } else {
            // Handle regular pagination
            if (page.value == 1) {
              approvedEventModel.clear(); // Only clear on first page
            }
            approvedEventModel.addAll(response.data ??
                []); // 🔥 CHANGED: Use addAll instead of replacing
          }

          // 🔥 ADD DEBUG LOGS:
          log("🔥 API SUCCESS - Page: ${page.value}, Total Pages: ${totalPages.value}");
          log("🔥 New Events Count: ${(response.data ?? []).length}");
          log("🔥 Total Events Now: ${approvedEventModel.length}");

          update();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      } else {
        // Handle API failure
        if (isShowLoader) {
          CustomWidgets.errorSnackBar(
              content: "Failed to load approved events");
        }
      }
    } catch (e) {
      if (isShowLoader) {
        CustomWidgets.hideLoader();
      }
      CustomWidgets.errorSnackBar(content: "Error loading approved events: $e");
      log("🔥 API ERROR: $e");
    } finally {
      // 🔥 ADD THIS: Always reset loading flags
      isLoadingMore.value = false;
    }
  }

  Future<void> hitGetNewEventsOfCoordinatorApi(
      {String? eventName,
      String? startDate,
      String? endDate,
      bool isShowLoader = true}) async {
    if (isShowLoader) {
      CustomWidgets.showLoader();
    }
    String url = ApiUrls.getNewEventsOfCoordinator;

    url = eventName != null
        ? "$url?eventName=$eventName"
        : "$url?page=${page.value}&limit=${limit.value}&startDate=${startDate ?? ""}&endDate=${endDate ?? ""}";

    try {
      final value = await DioClient().get(url);
      if (isShowLoader) {
        CustomWidgets.hideLoader();
      }
      if (value != null && value.statusCode == 200) {
        var response = SingleResponse<NewRequestEventModel>.fromJson(
          value.data,
          (json) => NewRequestEventModel.fromJson(json),
        );
        if (response.success ?? false) {
          totalPages.value = response.data?.totalPages ?? 1;
          if (eventName != null) {
            if (page.value == 1) {
              newRequestSearchList.clear();
            }
            newRequestSearchList.addAll(response.data?.events ?? []);
          } else {
            if (page.value == 1) {
              newRequestList.clear();
            }
            newRequestList.addAll(response.data?.events ?? []);
          }
          update();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      } else {
        // Handle API failure
        if (isShowLoader) {
          CustomWidgets.errorSnackBar(content: "Failed to load new events");
        }
      }
    } catch (e) {
      if (isShowLoader) {
        CustomWidgets.hideLoader();
      }
      CustomWidgets.errorSnackBar(content: "Error loading new events: $e");
    }
  }

  // Future<void> hitGetSubmittedConfiguredEstimateApi(String eventIds,
  //     {bool initialState = false}) async {
  //   if (initialState) _startLoading();
  //   try {
  //     final response = await DioClient().get(
  //       "${ApiUrls.getSubmittedConfiguredEstimate}?eventId=$eventIds",
  //     );
  //     if (initialState) _stopLoading();
  //     if (response != null && response.statusCode == 200) {
  //       var result = SingleResponse<ConfiguredEstimate>.fromJson(
  //         response.data,
  //         (json) => ConfiguredEstimate.fromJson(json),
  //       );
  //       if (result.success ?? false) {
  //         submittedConfiguredEstimateModel.value =
  //             result.data ?? ConfiguredEstimate();
  //         update();
  //       } else {
  //         CustomWidgets.errorSnackBar(content: result.message.toString());
  //       }
  //     }
  //   } catch (e) {
  //     if (initialState) _stopLoading();
  //     CustomWidgets.errorSnackBar(
  //         content: "Error fetching configured estimate: $e");
  //   }
  // }

  // Future<void> calculateInBackground() async {
  //   if (_isCalculating) return;
  //   _isCalculating = true;
  //   try {
  //     _startLoading();
  //     final primitiveMap = sessionPositions
  //         .map((k, v) => MapEntry(k, v.map((p) => p.toJson()).toList()));
  //     // final params = CalculationParams(
  //     //   sessionsList: sessionsList
  //     //       .map((s) => SessionInfoModel.fromJson(s.toJson()))
  //     //       .toList(),
  //     //   sessionPositions: primitiveMap,
  //     //   estimate: newRequestDetailModel.value.eventData?.toJson(),
  //     //   vatPercentage:
  //     //       newRequestDetailModel.value.eventData?.tax?.taxValue?.toDouble() ??
  //     //           0,
  //     // );
  //     // final jsonResult = await compute(performHeavyCalculation, params);
  //     // result.value = CalculationResult.fromJson(jsonResult.toJson());
  //     _stopLoading();
  //   } catch (e) {
  //     _stopLoading();
  //     CustomWidgets.errorSnackBar(content: "Error in calculation: $e");
  //   } finally {
  //     _isCalculating = false;
  //   }
  // }

  Future<void> hitReviseEstimateApi(
      List<dynamic> sessionData,
      EventData data,
      dynamic contactInformation,
      String configurationId,
      Rx<ConfiguredEstimate> configuredEstimate,
      {bool? isMasterConfig = false,
      String? poNumber,
      Map<String, dynamic>? additionalData}) async {
    _startLoading();
    try {
      List<Map<String, dynamic>> estimateData = [];
      List<Map<String, dynamic>> sessions = [];
      List<PositionsDetails> positions = [];

      for (SessionData session in sessionData) {
        positions = sessionPositions[session.sId] ?? [];
        sessions.add({
          "_id": session.sId,
          "eventId": data.sId,
          "sessionName": session.sessionName,
          "sessionStart": session.sessionStart,
          "sessionEnd": session.sessionEnd,
          "sessionContactPoint": session.sessionContactPoint,
          "mobile": (session.mobile ?? "").replaceAll("-", "").trim(),
          "meetingLocation": session.meetingLocation,
          "isDeleted": session.isDeleted,
          "sameLocAsEvent": false,
          "positions": positions,
        });
        estimateData.add({
          "sessionId": session.sId,
          "estimateSession":
              result.value?.positionEachSessionTotals?[session.sId]?['regular'],
        });
      }

      var reviseEstimatedMap = {
        "terms": {
          "halfDayHours": int.parse(halfdayHoursController.value.text),
          "fullDayHours": int.parse(fulldayHoursController.value.text),
          "overTimeHours": int.parse(overTimeHoursController.value.text),
        },
        "tax": {
          "taxName": taxNameController.value.text ?? "",
          "taxValue": double.tryParse(taxController.value.text) ?? 0,
        },
        "estimate": estimateData,
        "estimatedProfit": result.value?.estimatedProfit,
        "grandTotalEstimate": result.value?.grandTotal,
        "isEstimateGenerated": true,
        "isEventEditedAfterEstimate": false,
        "isNewEstimateRequest": false,
        if (isMasterConfig ?? false) "isMasterConfig": isMasterConfig,
        "PONumber": poNumber ?? "",
        "isRevisedEstimateGenerated": true,
        "clientEmails":
            CustomWidgets.sanitizeEmail(additionalData?["clientEmails"]),
        "clientIds": additionalData?["clientIds"],
        "estimateEmails":
            CustomWidgets.sanitizeEmail(additionalData?["estimateEmails"]),
      };

      final response = await DioClient().patch(
        "${ApiUrls.revisedEventEstimateGenerated}?id=${data.sId}&configurationId=$configurationId",
        reviseEstimatedMap,
      );
      _stopLoading();
      if (response != null && response.statusCode == 200) {
        var result = SingleResponse<EventEstimateModel>.fromJson(
          response.data,
          (json) => EventEstimateModel.fromJson(json),
        );
        if (result.success ?? false) {
          CustomWidgets.successSnackBar(content: result.message.toString());
          hitGetApprovedEventsApi();
        } else {
          CustomWidgets.errorSnackBar(content: result.message.toString());
        }
      }
    } catch (e) {
      _stopLoading();
      CustomWidgets.errorSnackBar(content: "Error revising estimate: $e");
    }
  }

  Future<void> hitExportExcelSheetSessionApi({required String eventId}) async {
    _startLoading();
    try {
      final response = await DioClient().post(
        ApiUrls.exportExcelSheetWithData,
        {"eventId": eventId},
        option: ResponseType.bytes,
      );
      _stopLoading();
      if (response?.statusCode == 200) {
        Directory? dir = Platform.isAndroid
            ? Directory('/storage/emulated/0/Download')
            : await getApplicationDocumentsDirectory();

        String newPath = "${dir.path}/ShowPhaze";
        final myDir = Directory(newPath);
        if (!await myDir.exists()) await myDir.create(recursive: true);

        String fileName = "session_sheet.xlsx";
        String contentDisposition =
            response?.headers['content-disposition']?.first ?? "";
        RegExp regExp =
            RegExp("filename\\*?=(?:UTF-8''|UTF-8')?[\"']?([^\"']+)[\"']?");
        Match? match = regExp.firstMatch(contentDisposition);
        if (match != null) fileName = Uri.decodeFull(match.group(1)!);

        String filePath = '$newPath/$fileName';
        int fileIndex = 1;
        String baseName = fileName.split('.').first;
        String extension = fileName.split('.').last;
        while (File(filePath).existsSync()) {
          filePath = '$newPath/$baseName($fileIndex).$extension';
          fileIndex++;
        }

        final file = File(filePath);
        await file.writeAsBytes(response?.data as Uint8List);
        CustomWidgets.successSnackBar(
            content: "File downloaded successfully: $fileName");
        Share.shareXFiles([XFile(filePath)],
            text: "Here is the exported session sheet.");
      }
    } catch (e) {
      _stopLoading();
      CustomWidgets.errorSnackBar(content: "Error exporting Excel sheet: $e");
    }
  }

  // Pagination Handlers
  Future<void> loadMoreNewRequests() async {
    if (!isLoadingMore.value && page.value < newRequestTotalPages.value) {
      isLoadingMore.value = true;
      page.value += 1;
      await hitNewRequestsSuperAdminApi();
      isLoadingMore.value = false;
    }
  }

  Future<void> loadMoreApprovedEventsBasedOnRole() async {
    if (isLoadingMore.value) return;

    // Get user role from storage
    final storage = Get.find<Storage>();
    final userData = storage.restoreUserData();
    userRole = userData?.userRole;

    if (userRole == "coordinator") {
      // Coordinator pagination
      if (page.value < totalPages.value) {
        isLoadingMore.value = true;
        page.value += 1;

        String? searchText = searchController.value.text.isNotEmpty
            ? searchController.value.text.trim()
            : null;

        await hitGetApprovedEventsOfCoordinatorApi(
          coordinatorId: userData?.id,
          eventName: searchText,
          isShowLoader: false,
        );
        isLoadingMore.value = false;
      }
    } else {
      // Super Admin pagination
      if (page.value < approvedEventTotalPages.value) {
        isLoadingMore.value = true;
        page.value += 1;
        await hitGetApprovedEventsApi();
        isLoadingMore.value = false;
      }
    }
  }

  Future<void> loadMoreEstimates() async {
    if (!isLoadingMore.value && page.value < estimateTotalPages.value) {
      isLoadingMore.value = true;
      page.value += 1;
      await hitGetActionRequiredApi();
      isLoadingMore.value = false;
    }
  }

  Future<void> loadMoreApprovedEvents() async {
    if (!isLoadingMore.value && page.value < approvedEventTotalPages.value) {
      isLoadingMore.value = true;
      page.value += 1;
      await hitGetApprovedEventsApi();
      isLoadingMore.value = false;
    }
  }

  Future<void> loadMoreEvent() async {
    if (!isLoadingMore.value && page.value < approvedEventTotalPages.value) {
      isLoadingMore.value = true;
      searchPage.value += 1;
      await hitGetAllEventsAdminApi(
          eventName: eventSearchController.value.text);
      isLoadingMore.value = false;
    }
  }

  @override
  void onInit() {
    newRequestScroll.addListener(() {
      if (newRequestScroll.position.pixels >=
          newRequestScroll.position.maxScrollExtent - 100) {
        loadMoreNewRequests();
      }
    });
    estimateScroll.addListener(() {
      if (estimateScroll.position.pixels >=
          estimateScroll.position.maxScrollExtent - 100) {
        loadMoreEstimates();
      }
    });
    approvedEventsScroll.addListener(() {
      if (approvedEventsScroll.position.pixels >=
          approvedEventsScroll.position.maxScrollExtent - 100) {
        loadMoreApprovedEventsBasedOnRole(); // Use the new role-aware method
      }
    });
    eventSearchScroll.addListener(() {
      if (eventSearchScroll.position.pixels >=
          eventSearchScroll.position.maxScrollExtent - 100) {
        loadMoreEvent();
      }
    });
    super.onInit();
  }

  @override
  void onClose() {
    newRequestScroll.dispose();
    estimateScroll.dispose();
    approvedEventsScroll.dispose();
    eventSearchScroll.dispose();
    searchController.value.dispose();
    eventSearchController.value.dispose();
    halfdayHoursController.value.dispose();
    fulldayHoursController.value.dispose();
    overTimeHoursController.value.dispose();
    taxNameController.value.dispose();
    taxController.value.dispose();
    startDateController.dispose();
    endDateController.dispose();
    super.onClose();
  }
}
