import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import '../../../network/model/admin_model/admin_user.dart';
import '../../../network/model/client_assigned_coordinator_model.dart';
import '../model/freelance_event_model.dart';
import '../model/freelance_events_response_model.dart';
import '../model/session_positions_response_model.dart';

class FreelanceEventsController extends GetxController {
  // Event detail data
  var eventDetailModel = NewRequestDetailModel().obs;

  var californiaContractorPO_SOW = false.obs;

  var clientCoordinatorList = <UserData>[].obs;

  // Loading states
  var isLoading = false.obs;
  var isLoadingContractors = false.obs;

  // Event ID
  var eventId = ''.obs;

  // Session data from API 1
  var sessionsList = <SessionData>[].obs;

  RxMap<String, int> sessionPositionCounts = <String, int>{}.obs;
  RxMap<String, int> sessionShiftCounts = <String, int>{}.obs;

  // Session positions map - sessionId -> List of positions from sessions API
  RxMap<String, List<dynamic>> sessionPositions = <String, List<dynamic>>{}.obs;

  // Position details map - sessionId -> detailed position data from positions API
  RxMap<String, List<SessionPosition>> sessionPositionDetails =
      <String, List<SessionPosition>>{}.obs;
  // Approved events list
  var approvedEventsList = <FreelanceEventModel>[].obs;

  // Pagination
  RxInt page = 1.obs;
  RxInt limit = 25.obs;
  RxInt totalPages = 0.obs;
  RxBool isLoadingMore = false.obs;

  // Search and Sort
  var searchController = TextEditingController().obs;
  var sortOrder = ''.obs;
  var sortField = ''.obs;

  // Scroll Controller for pagination
  ScrollController approvedEventsScroll = ScrollController();

  // Date filters
  TextEditingController startDateController = TextEditingController();
  TextEditingController endDateController = TextEditingController();

  @override
  void onInit() {
    super.onInit();

    // Add scroll listener for pagination
    approvedEventsScroll.addListener(() {
      if (approvedEventsScroll.position.pixels >=
          approvedEventsScroll.position.maxScrollExtent - 100) {
        loadMoreApprovedEvents();
      }
    });

    // Initial data load
    hitGetApprovedEventsApi();
  }

  Future<void> hitGetAssignedCoordinatorsApi(
      List<String> coordinatorIds) async {
    try {
      clientCoordinatorList.clear();

      // Skip empty or null IDs
      final validIds =
          coordinatorIds.where((id) => id != null && id.isNotEmpty).toList();

      if (validIds.isEmpty) return;

      // Parallelize API calls
      final List<Future<dynamic>> fetchFutures = validIds
          .map((id) => DioClient().get("${ApiUrls.getCoordinator}/$id"))
          .toList();

      final responses = await Future.wait(fetchFutures);

      for (var response in responses) {
        if (response != null && response.data != null) {
          final data = response.data;

          if (data['success'] == true && data['data'] != null) {
            final coordinator = UserData.fromJson(data['data']);
            clientCoordinatorList.add(coordinator);
          }
        }
      }

      log("Coordinators loaded: ${clientCoordinatorList.length}");
    } catch (e) {
      log("Error fetching coordinators: $e");
    }
  }

  /// Get Event Information
  /// Get Event Information
  Future<void> getEventInformation(String eventId) async {
    try {
      final response = await DioClient().get(
        "${ApiUrls.getEventInformation}/$eventId",
      );

      if (response != null && response.statusCode == 200) {
        if (response.data['success'] == true && response.data['data'] != null) {
          var eventInfo = response.data['data'];
          var eventData = eventInfo['eventData']; // ADD THIS LINE

          // Store californiaContractorPO_SOW value
          if (eventData != null &&
              eventData['terms'] != null &&
              eventData['terms']['californiaContractorPO_SOW'] != null) {
            californiaContractorPO_SOW.value =
                eventData['terms']['californiaContractorPO_SOW'];
          }
        }
      }
    } catch (e, stackTrace) {
      log("Error in getEventInformation: $e\n$stackTrace");
    }
  }

  /// API 1: Get all sessions of a specific event
  /// URL: /api/v1/getSessionsOfSpecificEvent/{eventId}
  Future<void> getSessionsOfEvent(String eventId,
      {bool hideLoader = false}) async {
    try {
      if (!hideLoader) {
        isLoading.value = true;
        // Wrap in postFrameCallback to avoid setState during build
        WidgetsBinding.instance.addPostFrameCallback((_) {
          CustomWidgets.showLoader();
        });
      }

      final response = await DioClient().get(
        "${ApiUrls.getSessionsOfSpecificEvent}/$eventId",
      );

      if (!hideLoader) {
        isLoading.value = false;
        // Wrap in postFrameCallback
        WidgetsBinding.instance.addPostFrameCallback((_) {
          CustomWidgets.hideLoader();
        });
      }

      if (response != null && response.statusCode == 200) {
        if (response.data['success'] == true) {
          // Parse sessions data
          List<dynamic> sessionsData = response.data['data'] ?? [];
          sessionsList.clear();
          sessionPositions.clear();

          for (var sessionJson in sessionsData) {
            SessionData session = SessionData(
              sId: sessionJson['_id'],
              sessionName: sessionJson['sessionName'],
              sessionStart: sessionJson['sessionStart'],
              sessionEnd: sessionJson['sessionEnd'],
              sessionContactPoint: sessionJson['sessionContactPoint'],
              mobile: sessionJson['mobile'],
              venue: sessionJson['venue'],
              venueAddressLine1: sessionJson['venueAddressLine1'],
              venueAddressLine2: sessionJson['venueAddressLine2'],
              venueCity: sessionJson['venueCity'],
              venueState: sessionJson['venueState'],
              venueZipCode: sessionJson['venueZipCode'],
              poNumber: sessionJson['poNumber'],
              sameLocAsEvent: sessionJson['sameLocAsEvent'],
              positionsCount: sessionJson['positionCount'],
              shiftCount: sessionJson['shiftCount'],
            );

            sessionsList.add(session);

            List<SessionPosition> positions = [];
            if (sessionJson['position'] != null) {
              for (var positionGroup in sessionJson['position']) {
                if (positionGroup['positionData'] != null) {
                  for (var posJson in positionGroup['positionData']) {
                    positions.add(SessionPosition.fromJson(posJson));
                  }
                }
              }
            }

            if (session.sId != null) {
              sessionPositionDetails[session.sId!] = positions;
              sessionPositionCounts[session.sId!] =
                  sessionJson['positionCount'] ?? 0;
              sessionShiftCounts[session.sId!] = sessionJson['shiftCount'] ?? 0;
            }
          }

          log("Sessions loaded: ${sessionsList.length}");
          log("Session positions mapped: ${sessionPositionDetails.length} sessions");
        } else {
          // Wrap in postFrameCallback
          WidgetsBinding.instance.addPostFrameCallback((_) {
            CustomWidgets.errorSnackBar(
                content: response.data['message'] ?? "Failed to load sessions");
          });
        }
      }
    } catch (e, stackTrace) {
      if (!hideLoader) {
        isLoading.value = false;
        // Wrap in postFrameCallback
        WidgetsBinding.instance.addPostFrameCallback((_) {
          CustomWidgets.hideLoader();
        });
      }
      log("Error in getSessionsOfEvent: $e\n$stackTrace");
      // Wrap in postFrameCallback
      WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomWidgets.errorSnackBar(content: "Failed to load sessions");
      });
    }
  }

  /// API 2: Get session positions with contractor details
  /// URL: /api/v4/getSessionPositions/{sessionId}
  Future<void> getSessionPositionDetails(String sessionId,
      {bool hideLoader = false}) async {
    try {
      if (!hideLoader) {
        isLoadingContractors.value = true;
        CustomWidgets.showLoader();
      }

      final response = await DioClient().get(
        "${ApiUrls.getSessionPositionsV4}/$sessionId",
      );

      if (!hideLoader) {
        isLoadingContractors.value = false;
        CustomWidgets.hideLoader();
      }

      if (response != null && response.statusCode == 200) {
        SessionPositionsResponse sessionResponse =
            SessionPositionsResponse.fromJson(response.data);

        if (sessionResponse.success == true && sessionResponse.data != null) {
          // Store as typed SessionPosition list
          if (sessionResponse.data!.positions != null) {
            sessionPositionDetails[sessionId] =
                sessionResponse.data!.positions!;

            log("Position details loaded for session $sessionId: ${sessionResponse.data!.positions!.length} positions");
          }

          // Store counts
          if (sessionResponse.data!.totalPositionsCount != null) {
            sessionPositionCounts[sessionId] =
                sessionResponse.data!.totalPositionsCount!;
          }

          if (sessionResponse.data!.shiftCount != null) {
            sessionShiftCounts[sessionId] = sessionResponse.data!.shiftCount!;
          }
        }
      }
    } catch (e, stackTrace) {
      if (!hideLoader) {
        isLoadingContractors.value = false;
      }
      log("Error in getSessionPositionDetails: $e\n$stackTrace");
    }
  }

  /// Load positions for all sessions
  Future<void> getAllSessionPositionDetails(String eventId,
      {bool hideLoader = false}) async {
    try {
      // First get all sessions
      await getSessionsOfEvent(eventId, hideLoader: hideLoader);

      // CREATE SNAPSHOT to prevent ConcurrentModificationError
      final sessionsSnapshot = List<SessionData>.from(sessionsList);

      // Then get detailed position info for each session
      for (var session in sessionsSnapshot) {
        if (session.sId != null) {
          await getSessionPositionDetails(session.sId!, hideLoader: true);
        }
      }
    } catch (e, stackTrace) {
      log("Error in getAllSessionPositionDetails: $e\n$stackTrace");
    }
  }

  /// Refresh event detail data
  Future<void> refreshEventData(String eventId) async {
    await getAllSessionPositionDetails(eventId);
  }

  /// Load more events for pagination
  Future<void> loadMoreApprovedEvents() async {
    if (!isLoadingMore.value && page.value < totalPages.value) {
      isLoadingMore.value = true;
      page.value += 1;
      await hitGetApprovedEventsApi(showLoader: false);
      isLoadingMore.value = false;
    }
  }

  /// Main API call to get approved events
  Future<void> hitGetApprovedEventsApi({
    String? search,
    String? startDate,
    String? endDate,
    bool showLoader = true,
  }) async {
    try {
      if (showLoader && page.value == 1) {
        isLoading.value = true;
        WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
          CustomWidgets.showLoader();
        });
      }

      // Build URL with query parameters
      String url = ApiUrls.getAllApprovedEventsOfFreelance;
      url = "$url?page=${page.value}"
          "&limit=${limit.value}"
          "&search=${search ?? searchController.value.text}"
          "&sortOrder=${sortOrder.value}"
          "&sortField=${sortField.value}";

      // Add date filters if provided
      if (startDate != null && startDate.isNotEmpty) {
        url += "&startDate=$startDate";
      }
      if (endDate != null && endDate.isNotEmpty) {
        url += "&endDate=$endDate";
      }

      log("Fetching approved events: $url");

      final value = await DioClient().get(url);

      if (showLoader && page.value == 1) {
        isLoading.value = false;
        CustomWidgets.hideLoader();
      }

      if (value != null && value.statusCode == 200) {
        var response = FreelanceEventsResponse.fromJson(value.data);

        if (response.success ?? false) {
          totalPages.value = response.totalPages ?? 0;

          if (page.value == 1) {
            approvedEventsList.clear();
          }

          approvedEventsList.addAll(response.data ?? []);
          update();

          log("Loaded ${response.data?.length ?? 0} events. Total pages: ${totalPages.value}, Total events: ${response.totalEvents}");
        } else {
          if (page.value == 1 && (response.data?.isEmpty ?? true)) {
            log("API message: ${response.message}");
            approvedEventsList.clear();
          } else {
            CustomWidgets.errorSnackBar(
                content: response.message ?? "Failed to load events");
          }
        }
      } else {
        CustomWidgets.errorSnackBar(content: "Something went wrong");
      }
    } catch (e) {
      log("Error in hitGetApprovedEventsApi: $e");
      if (showLoader && page.value == 1) {
        isLoading.value = false;
        CustomWidgets.hideLoader();
      }
      CustomWidgets.errorSnackBar(content: "Failed to load events");
    }
  }

  /// Refresh data (pull to refresh)
  Future<void> refreshData() async {
    page.value = 1;
    await hitGetApprovedEventsApi();
  }

  /// Search events
  void searchEvents(String query) {
    page.value = 1;
    searchController.value.text = query;
    hitGetApprovedEventsApi(search: query);
  }

  /// Apply date filter
  void applyDateFilter({String? startDate, String? endDate}) {
    page.value = 1;
    hitGetApprovedEventsApi(startDate: startDate, endDate: endDate);
  }

  /// Clear filters
  void clearFilters() {
    page.value = 1;
    searchController.value.clear();
    startDateController.clear();
    endDateController.clear();
    sortOrder.value = '';
    sortField.value = '';
    hitGetApprovedEventsApi();
  }

  /// Apply sorting
  void applySorting({required String field, required String order}) {
    page.value = 1;
    sortField.value = field;
    sortOrder.value = order;
    hitGetApprovedEventsApi();
  }

  @override
  void onClose() {
    sessionPositions.clear();
    sessionsList.clear();
    sessionPositionDetails.clear();
    sessionPositionCounts.clear(); // Clear counts
    sessionShiftCounts.clear(); // Clear counts
    approvedEventsScroll.dispose();
    searchController.value.dispose();
    startDateController.dispose();
    endDateController.dispose();
    super.onClose();
  }
}
