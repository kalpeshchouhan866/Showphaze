// import 'dart:convert';
// import 'dart:developer';
// import 'dart:typed_data';

// import 'package:flutter/cupertino.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:geocoding/geocoding.dart';
// import 'package:get/get.dart';
// import 'package:share_plus/share_plus.dart';
// import 'package:showphaze/network/model/admin_model/admin_user.dart';
// import 'package:showphaze/network/model/admin_model/assigned_contractors.dart';
// import 'package:showphaze/network/model/admin_model/search_user_model.dart';
// import 'package:showphaze/network/model/approved_events_model.dart';
// import 'package:showphaze/network/model/approved_positions_details_model.dart';
// import 'package:showphaze/network/model/calculationInbackgroundTask.dart';
// import 'package:showphaze/network/model/client_assigned_coordinator_model.dart';
// import 'package:showphaze/network/model/configured_estimate_model.dart';
// import 'package:showphaze/network/model/content_model.dart';
// import 'package:showphaze/network/model/estimate_response_model.dart';
// import 'package:showphaze/network/model/event_info_model.dart';
// import 'package:showphaze/network/model/get_unsubmitted_model.dart';
// import 'package:showphaze/network/model/get_specific_position.dart';
// import 'package:showphaze/network/model/new_request_details_position_list.dart';
// import 'package:showphaze/network/model/new_request_estimate_comment.dart';
// import 'package:showphaze/network/model/new_request_event_model.dart';
// import 'package:showphaze/network/model/resouces_model.dart';
// import 'package:showphaze/network/model/session_info_model.dart';
// import 'package:showphaze/network/model/submitted_estimate_model.dart'
//     hide PositionData;
// import 'package:showphaze/routes/Routes.dart';
// import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_controller.dart';
// import 'package:showphaze/ui/admin/home/estimate/controller/calculator.dart';
// import 'package:showphaze/ui/admin/widget/contractor_list.dart';
// import 'package:showphaze/ui/client_side/home/controller/client_estimate_controller.dart';
// import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
// import '../../../../network/client/api_url.dart';
// import '../../../../network/client/dio_client.dart';
// import '../../../../network/model/event_estimate_model.dart';
// import '../../../../network/model/common_models/list_response.dart';
// import '../../../../network/model/common_models/single_model.dart';
// import '../../../../network/model/event_logs_model.dart';
// import '../../../../network/model/new_request_detail_model.dart';
// import '../../../../network/model/user_model.dart';
// import '../../../../storage/get_storage.dart';
// import '../../../../widgets/custom_widgets.dart';
// import 'dart:io';
// import 'package:dio/dio.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:showphaze/widgets/colors.dart';
// import 'package:showphaze/widgets/custom_button.dart';
// import 'package:showphaze/widgets/custom_storke_btn.dart';
// import 'package:showphaze/widgets/custom_text.dart';

// import 'package:sizer/sizer.dart';

// import 'client_config_controller.dart';

// enum FilterPage { newRequests, estimate, approvedEvents, searchEvents }

// class SubmittedEventsController extends GetxController {
//   final commentTextController = TextEditingController().obs;
//   var sessionIndex = (-1).obs;
//   var radioOption = (-1).obs;
//   RxBool isContractorPrivacyEnabled = false.obs;
//   var showOTDTSeparately = false.obs;

//   double totalEstimate = 0.0;
//   double totalExcOTDT = 0.0;
//   double totalIncOTDT = 0.0;
//   double totalOTDT = 0.0;
//   var estimateValue = 0.0.obs;
//   // double grandTotal = 0.0;
//   double tax = 0.0;
//   double contratctorTotal = 0;
//   // double estimatedProfit = 0;
//   double totalWithoutTax = 0;
//   var lat = "0.0".obs;
//   var long = "0.0".obs;
//   var place = const Placemark().obs;
//   var isSameAddressAsEvent = true.obs;
//   var isTBDEnable = false.obs;
//   var isPickTimeEnable = true.obs;

//   var isAllSessionEnable = false.obs;
//   var newRequestList = <Events>[].obs;
//   var approvedEventModel = <ApprovedEvents>[].obs;
//   // var getSubmittedEstimate = <SubmittedEstimateModel>[].obs;
//   var getUnSubmittedEditedPositions = GetUnSubmittedEditedPositionsModel().obs;
//   var submittedEstimateId = "".obs;
//   var newRequestPositionDetailsList = <PositionsDetails>[].obs;
//   var sessionPositions = <String, List<PositionsDetails>>{}.obs;

//   // var filterPositionName = ''.obs;
//   // var filterContractorName = ''.obs;
//   List<TextEditingController> amountControllers = [];
//   List<TextEditingController> approvedAmountConrollers = [];
//   List<TextEditingController> reimbursementCategoryConrollers = [];
//   List<bool> reImburseAddInClientInvoice = [];
//   List<TextEditingController> notesControllers = [];
//   List<TextEditingController> dropDownTextControllers = [];
//   List<TextEditingController> selectDateControllers = [];
//   List<String> selectedTypes = []; // List to store selected types for each form
//   RxList<ReImbursement> preExistingRecords = <ReImbursement>[].obs;
//   RxList<ReImbursement> allRecords = <ReImbursement>[].obs;
//   RxInt formCount = 0.obs;
//   final TextEditingController reasonController = TextEditingController();

//   var submittedConfiguredEstimateModel = ConfiguredEstimate().obs;

//   // var selectedConfigIndex = 0.obs;
//   // Configuration? get currentConfig => submittedConfiguredEstimateModel
//   //     .value.configurations?[selectedConfigIndex.value];
//   var actionRequiredList = <EventsEstimate>[].obs;
//   var eventsList = <EventsEstimate>[].obs;
//   var newRequestSearchList = <Events>[].obs;
//   var approvedSearchEventModel = <ApprovedEvents>[].obs;
//   var allSearchEventModel = <ApprovedEvents>[].obs;
//   var allClientSearchEventModel = <EventsEstimate>[].obs;
//   var actionRequiredSearchList = <EventsEstimate>[].obs;
//   var eventsSearchList = <EventsEstimate>[].obs;
//   var allEventsOfClient = <EventsEstimate>[].obs;
//   var filteredAllEventsOfClient = <EventsEstimate>[].obs;
//   var eventLogsList = <EventLogsModel>[].obs;
//   var actionRequiredEventLogsList = <EventLogsModel>[].obs;
//   var requestLogsList = <EventLogsModel>[].obs;
//   var getSessionListForSubmittedEstimate = <Session>[].obs;
//   var submittedEstimateData = EstimateData().obs;
//   var newRequestSearchEnable = false.obs;
//   var actionRequiredSearchEnable = false.obs;
//   var isSubmittedEstimateAvailable = false.obs;
//   var eventsSearchEnable = false.obs;
//   var eventName = "EventName".obs;
//   var sessionName = "SessionName".obs;
//   var eventTimeZone = "America/Denver".obs;
//   var specificPosition = <PositionData>[].obs;
//   RxBool isChecked = false.obs;

//   var allEventsOfClientData = EventsEstimate(eventName: "").obs;
//   var selectedId = "".obs;

//   var eventInfoModel = EventInfoModel().obs;
//   var sessionsList = <SessionInfoModel>[].obs;
//   var clientCoordinatorList = <ClientAssignedCoordinatorModel>[].obs;

//   var eventTimezone = "America/Denver".obs;

//   var eventId = "".obs;
//   var sessionId = ''.obs;
//   var newRequestDetailModel = NewRequestDetailModel().obs;
//   var assignedContractor = AssignedContractors().obs;
//   var assignedBy = <SearchUserModel>[].obs;
//   var newRequestEstimateCommentModel = <EstimateChat>[].obs;
//   var isLoading = false.obs;
//   var isRevisedEstimateGenerated = false.obs;

//   var searchController = TextEditingController().obs;
//   var eventSearchController = TextEditingController().obs;
//   var eventSearchClientController = TextEditingController().obs;
//   var searchClientController = TextEditingController().obs;
//   var isAdminSearchEnable = false.obs;
//   var isClientSearchEnable = false.obs;

//   var currentSessionIndex = (-1).obs;

//   void setCurrentSessionIndex(int index) {
//     currentSessionIndex.value = index;
//   }

//   var isSearchEnable = false.obs;

//   var resourcesList = <ResourcesModel>[].obs;
//   var resourcesSearchList = <ResourcesModel>[].obs;
//   var scheduleList = <ContentModel>[].obs;
//   var contentList = <ContentModel>[].obs;

//   var pptList = <ContentModel>[].obs;
//   var videoList = <ContentModel>[].obs;
//   var musicList = <ContentModel>[].obs;
//   var otherList = <ContentModel>[].obs;

//   var index = 0.obs;

//   var contentInnerList = <ContentModel>[].obs;

//   var resourcesModel = ResourcesModel().obs;

//   var downloadPercentage = 0.0.obs;

//   //Terms Text Controllers
//   final halfdayHoursController = TextEditingController().obs;
//   final fulldayHoursController = TextEditingController().obs;
//   final overTimeHoursController = TextEditingController().obs;
//   final taxNameController = TextEditingController().obs;
//   final taxController = TextEditingController().obs;

//   hitGetSubmittedConfiguredEstimateApi(eventIds,
//       [bool initialState = false]) async {
//     if (initialState) {
//       WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
//         isLoading.value = true;
//         CustomWidgets.showLoader();
//       });
//     } else {
//       //  WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
//       isLoading.value = true;
//       CustomWidgets.showLoader();
//       // });
//     }

//     // UserModel userModel = Get.find<Storage>().restoreUserData();

//     await DioClient()
//         .get(
//             "${ApiUrls.getSubmittedConfiguredEstimate}?eventId=${eventIds.toString()}")
//         .then((value) {
//       isLoading.value = false;
//       CustomWidgets.hideLoader();
//       if (value != null) {
//         var response = SingleResponse<ConfiguredEstimate>.fromJson(
//           value.data,
//           (json) => ConfiguredEstimate.fromJson(json),
//         );
//         if (response.success ?? false) {
//           submittedConfiguredEstimateModel.value =
//               response.data ?? ConfiguredEstimate();
//           // log(
//           //     "Submitted Configured Estimate: ${submittedConfiguredEstimateModel.value.configurations}");
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       }
//     });
//   }

//   void updateAppliedRate(
//       int positionIndex, double effectiveAppliedRate, String sessionId) {
//     // Get session data
//     var sessionData = sessionPositions[sessionId];

//     if (sessionData != null && sessionData.isNotEmpty) {
//       if (positionIndex >= 0 && positionIndex < sessionData.length) {
//         var position = sessionData[positionIndex];

//         // Update both original session data and filtered list
//         position.estimateAppliedRate = effectiveAppliedRate.toInt();

//         if (filteredSessionPositions.containsKey(sessionId)) {
//           var filteredList = filteredSessionPositions[sessionId];
//           var filteredPosition = filteredList?.firstWhere(
//               (p) => p.positionId == position.positionId,
//               orElse: () => position);
//           if (filteredPosition != null) {
//             filteredPosition.estimateAppliedRate = effectiveAppliedRate.toInt();
//           }
//         }

//         // Refresh data
//         updateFilteredPositions(sessionId);
//         initializeControllers(sessionId, filteredSessionPositions[sessionId]!);
//         calculateInBackground();
//         update();
//       } else {
//         log("Error: positionIndex out of bounds.");
//       }
//     } else {
//       log("Error: sessionData not found for sessionId: $sessionId");
//     }
//   }

//   hitEstimatedAppliedRateApi(
//       {estimatedAppliedRate, sessionId, documentId}) async {
//     CustomWidgets.showLoader();
//     await DioClient().put(
//       "${ApiUrls.updatePositionForAppliedRate}?sessionId=$sessionId",
//       {"id": documentId, "estimateAppliedRate": estimatedAppliedRate},
//     ).then((value) {
//       Get.back();
//     });
//   }

//   void prettylog(Object data) {
//     try {
//       // Convert data to JSON string with indentation
//       var prettyJson = const JsonEncoder.withIndent('  ').convert(data);
//       log(prettyJson);
//     } catch (e) {
//       log("Error while pretty loging data: $e");
//     }
//   }

//   hitReviseEstimateApi(
//     List<dynamic> sessionData,
//     EventData data,
//     contactInformation,
//     configurationId,
//     Rx<ConfiguredEstimate> configuredEstimate, {
//     bool? isMasterConfig = false,
//     String? PoNumber,
//   }) async {
//     var config = configuredEstimate;
//     List<Map<String, dynamic>> estimateData = [];
//     List<Map<String, dynamic>> sessions = [];
//     List<PositionsDetails> positions = [];

//     for (SessionData session in sessionData) {
//       positions = sessionPositions[session.sId] ?? [];
//       sessions.add({
//         "_id": session.sId,
//         "eventId": data.sId,
//         "sessionName": session.sessionName,
//         "sessionStart": session.sessionStart,
//         "sessionEnd": session.sessionEnd,
//         "sessionContactPoint": session.sessionContactPoint,
//         "mobile": session.mobile,
//         "meetingLocation": session.meetingLocation,
//         "isDeleted": session.isDeleted,
//         "sameLocAsEvent": false,
//         "positions": positions,
//       });
//     }

//     for (var session in sessionData) {
//       estimateData.add({
//         "sessionId": session.sId,
//         "estimateSession": result.value?.positionEachSessionTotals?[session.sId]
//             ?['regular'],
//       });
//     }

//     var reviseEstimatedmap = {
//       "terms": {
//         "halfDayHours": int.parse(halfdayHoursController.value.text),
//         "fullDayHours": int.parse(fulldayHoursController.value.text),
//         "overTimeHours": int.parse(overTimeHoursController.value.text),
//       },
//       "tax": {
//         "taxName": taxNameController.value.text ?? "",
//         "taxValue": double.tryParse(taxController.value.text) ?? 0,
//       },
//       "estimate": estimateData,
//       "estimatedProfit": result.value?.estimatedProfit,
//       "grandTotalEstimate": result.value?.grandTotal,
//       "isEstimateGenerated": true,
//       "isEventEditedAfterEstimate": false,
//       "isNewEstimateRequest": false,
//       if (isMasterConfig ?? false) "isMasterConfig": isMasterConfig,
//       "PONumber": PoNumber ?? "",
//       "isRevisedEstimateGenerated": true,
//     };

//     CustomWidgets.showLoader();
//     await DioClient()
//         .patch(
//       "${ApiUrls.revisedEventEstimateGenerated}?id=${data.sId}&configurationId=$configurationId",
//       reviseEstimatedmap,
//     )
//         .then((value) async {
//       CustomWidgets.hideLoader();
//       if (value != null) {
//         var response = SingleResponse<EventEstimateModel>.fromJson(
//           value.data,
//           (json) => EventEstimateModel.fromJson(json),
//         );

//         if (response.success ?? false) {
//           CustomWidgets.successSnackBar(content: response.message.toString());

//           Future.delayed(const Duration(milliseconds: 700), () {});

//           // await submitEstimateAfterRevision(
//           //   data: data,
//           //   contactInformation: contactInformation,
//           //   configuredEstimate: configuredEstimate,
//           //   estimateData: estimateData,
//           //   sessions: sessions,
//           // );

//           Get.back();
//           hitGetApprovedEventsApi();
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       }
//     });
//   }

//   submitEstimateAfterRevision({
//     required EventData data,
//     required dynamic contactInformation,
//     required Rx<ConfiguredEstimate> configuredEstimate,
//     required List<dynamic> sessionData,
//     required isMasterConfig,
//     String? PoNumber,
//     String? configId,
//   }) async {
//     var config = configuredEstimate;
//     List<Map<String, dynamic>> estimateData = [];
//     List<Map<String, dynamic>> sessions = [];
//     List<PositionsDetails> positions = [];

//     for (SessionData session in sessionData) {
//       positions = sessionPositions[session.sId] ?? [];
//       sessions.add({
//         "_id": session.sId,
//         "eventId": data.sId,
//         "sessionName": session.sessionName,
//         "sessionStart": session.sessionStart,
//         "sessionEnd": session.sessionEnd,
//         "sessionContactPoint": session.sessionContactPoint,
//         "mobile": session.mobile,
//         "meetingLocation": session.meetingLocation,
//         "isDeleted": session.isDeleted,
//         "sameLocAsEvent": false,
//         "positions": positions,
//       });
//     }

//     for (var session in sessionData) {
//       estimateData.add({
//         "sessionId": session.sId,
//         "estimateSession": result.value?.positionEachSessionTotals?[session.sId]
//             ?['regular'],
//       });
//     }

//     var submittedEstimateMap = {
//       "terms": {
//         "halfDayHours": int.parse(halfdayHoursController.value.text),
//         "fullDayHours": int.parse(fulldayHoursController.value.text),
//         "overTimeHours": int.parse(overTimeHoursController.value.text),
//       },
//       "tax": {
//         "taxName": taxNameController.value.text ?? "",
//         "taxValue": double.tryParse(taxController.value.text) ?? 0,
//       },
//       "configurationIds": [
//         {"id": configId}
//       ], // Provide empty list fallback

//       "contactInformation": contactInformation,
//       "estimate": estimateData,
//       "sessions": sessions,
//       "eventId": data.sId,
//       "estimatedProfit": result.value?.estimatedProfit,
//       "grandTotalEstimate": result.value?.grandTotal,
//       "isEstimateGenerated": true,
//       "isEventEditedAfterEstimate": false,
//       "isNewEstimateRequest": false,
//       if (isMasterConfig ?? false) "isMasterConfig": isMasterConfig,
//       "PONumber": PoNumber ?? "",
//       "isRevisedEstimateGenerated": true,
//     };

//     await DioClient().post(ApiUrls.submittedEstimate, submittedEstimateMap);
//   }

//   Future<bool> editEstimatePONumber({
//     required String configurationId,
//     required String poNumber,
//     required String invoicePONumber,
//   }) async {
//     // CustomWidgets.showLoader();
//     try {
//       final response = await DioClient().patch(
//         "${ApiUrls.editEstimatePONumber}?configurationId=$configurationId",
//         {
//           "PONumber": poNumber,
//           "invoicePONumber": invoicePONumber,
//         },
//       );
//       // CustomWidgets.hideLoader();
//       if (response != null && response.data['success'] == true) {
//         // CustomWidgets.hideLoader();

//         // CustomWidgets.successSnackBar(
//         //     content:
//         //         response.data['message'] ?? "PO Number updated successfully");
//         return true;
//       } else {
//         CustomWidgets.errorSnackBar(
//             content: response?.data['message'] ?? "Failed to update PO Number");
//         return false;
//       }
//     } catch (e) {
//       CustomWidgets.hideLoader();
//       //CustomWidgets.errorSnackBar(content: "Something went wrong");
//       return false;
//     }
//   }

//   Future<void> createEstimate({
//     required String eventId,
//     required String estimateName,
//     required List<String> sessionIds,
//     required bool isMasterConfig,
//     String? poNumber,
//   }) async {
//     CustomWidgets.showLoader();

//     final response = await DioClient().put(
//       "${ApiUrls.addConfiguredEstimate}?eventId=$eventId",
//       {
//         "estimateName": estimateName,
//         "sessionIds": sessionIds,
//         if (isMasterConfig) "isMasterConfig": isMasterConfig,
//       },
//     );

//     CustomWidgets.hideLoader();

//     if (!(response?.data['success'] ?? false)) {
//       throw Exception(response?.data['message'] ?? "Failed to create estimate");
//     }

//     // Add PO numbers to corresponding estimate
//     final configurations = response?.data['data']?['configurations'];
//     if (configurations is List) {
//       for (final config in configurations) {
//         final name = config['estimateName']?.toString();
//         final configId = config['_id']?.toString();

//         if (name != null && configId != null) {
//           // For master config, match with "Event Estimate"
//           // For others, match with passed `estimateName`
//           final shouldAssignPO =
//               isMasterConfig ? name == "Event Estimate" : name == estimateName;

//           if (shouldAssignPO && poNumber != null && poNumber.isNotEmpty) {
//             await editEstimatePONumber(
//               configurationId: configId,
//               poNumber: poNumber,
//               invoicePONumber: poNumber,
//             );
//           }
//         }
//       }
//     }
//   }

// //Admin Login
//   ScrollController newRequestScroll = ScrollController();
//   ScrollController estimateScroll = ScrollController();
//   ScrollController approvedEventsScroll = ScrollController();

//   ScrollController eventSearchScroll = ScrollController();
//   ScrollController clientEventSearchScroll = ScrollController();

//   //Client Login
//   ScrollController newRequestClientScroll = ScrollController();
//   ScrollController actionRequiredClientScroll = ScrollController();
//   ScrollController eventClientScroll = ScrollController();

//   RxInt page = 1.obs;
//   RxInt searchPage = 1.obs;
//   RxInt limit = 10.obs;
//   RxInt newRequestTotalPages = 0.obs;
//   RxInt estimateTotalPages = 0.obs;
//   RxInt approvedEventTotalPages = 0.obs;
//   RxInt totalPages = 0.obs;

//   RxBool isLoadingMore =
//       false.obs; // For managing loading state during pagination

//   TextEditingController startDateController = TextEditingController();
//   TextEditingController endDateController = TextEditingController();

//   final Map<FilterPage, RxList<String>> _selectedFiltersMap = {
//     FilterPage.newRequests: <String>[].obs,
//     FilterPage.estimate: <String>[].obs,
//     FilterPage.approvedEvents: <String>[].obs,
//     FilterPage.searchEvents: <String>[].obs
//   };

//   final Map<FilterPage, RxMap<String, String>> _filterSortMap = {
//     FilterPage.newRequests: <String, String>{
//       'ongoing': 'asc',
//       'upcoming': 'asc',
//       'past': 'desc',
//       'cancelled': 'asc',
//       'archived': 'desc',
//     }.obs,
//     FilterPage.estimate: <String, String>{
//       'ongoing': 'asc',
//       'upcoming': 'asc',
//       'past': 'desc',
//       'cancelled': 'asc',
//       'archived': 'desc',
//     }.obs,
//     FilterPage.approvedEvents: <String, String>{
//       'ongoing': 'asc',
//       'upcoming': 'asc',
//       'past': 'desc',
//       'cancelled': 'asc',
//       'archived': 'desc',
//     }.obs,
//     FilterPage.searchEvents: <String, String>{
//       'ongoing': 'asc',
//       'upcoming': 'asc',
//       'past': 'desc',
//       'cancelled': 'asc',
//       'archived': 'desc',
//     }.obs,
//   };

//   void clearAllFilters() {
//     for (var page in _selectedFiltersMap.keys) {
//       _selectedFiltersMap[page]!.clear();

//       _filterSortMap[page]!.assignAll({
//         'ongoing': 'asc',
//         'upcoming': 'asc',
//         'past': 'desc',
//         'cancelled': 'asc',
//         'archived': 'desc',
//       });
//     }
//   }

//   // Getter methods to access specific page's filters and sort map
//   RxList<String> getSelectedFilters(FilterPage page) =>
//       _selectedFiltersMap[page]!;
//   RxMap<String, String> getFilterSortMap(FilterPage page) =>
//       _filterSortMap[page]!;

//   // Apply filters method for a specific page, accepting Rx types
//   void applyFilters(
//       FilterPage page, RxList<String> filters, RxMap<String, String> sortMap) {
//     _selectedFiltersMap[page]!.assignAll(filters);
//     _filterSortMap[page]!.assignAll(sortMap);

//     final subSort = filters.map((f) => sortMap[f] ?? 'asc').join(',');

//     switch (page) {
//       case FilterPage.newRequests:
//         hitNewRequestsSuperAdminApi(
//             filter: filters.join(","), subSort: subSort);
//         break;
//       case FilterPage.estimate:
//         // Add API logic
//         hitGetActionRequiredApi(filter: filters.join(","), subSort: subSort);
//         break;
//       case FilterPage.approvedEvents:
//         // Add API logic
//         hitGetApprovedEventsApi(filter: filters.join(","), subSort: subSort);

//       case FilterPage.searchEvents:
//         hitGetAllEventsAdminApi(
//             eventName: eventSearchController.value.text,
//             filter: filters.join(","),
//             subSort: subSort);
//         break;
//     }
//   }

//   Future<void> hitNewRequestsSuperAdminApi(
//       {String? eventName,
//       String? startDate,
//       String? endDate,
//       String? filter,
//       String? subSort}) async {
//     CustomWidgets.showLoader();
//     try {
//       String url = ApiUrls.getNewEventsForSuperAdmins;
//       url = eventName != null
//           ? "$url?eventName=$eventName"
//           : "$url?page=${page.value}&limit=${limit.value}&filters=$filter&subSort=$subSort&startDate=${startDate ?? ""}&endDate=${endDate ?? ""}";

//       await DioClient().get(url).then((value) async {
//         CustomWidgets.hideLoader();
//         log("data ${value?.data}");
//         if (value != null && value.statusCode == 200) {
//           var response = SingleResponse<NewRequestEventModel>.fromJson(
//             value.data,
//             (json) => NewRequestEventModel.fromJson(json),
//           );
//           if (response.success ?? false) {
//             newRequestTotalPages.value = response.data?.totalPages ?? 1;
//             log(response.data?.events);
//             if (eventName != null) {
//               if (page.value == 1) {
//                 newRequestSearchList.clear();
//               }
//               newRequestSearchList.addAll(response.data?.events ?? []);
//             } else {
//               if (page.value == 1) {
//                 newRequestList.clear();
//               }
//               newRequestList.addAll(response.data?.events ?? []);
//             }
//             update();
//           } else {
//             CustomWidgets.errorSnackBar(content: response.message.toString());
//           }
//         } else {
//           //CustomWidgets.errorSnackBar(content: "Something went wrong");
//         }
//       });
//     } catch (e) {
//       log("Err $e");
//     }
//   }

//   Future<void> hitGetAllEventsAdminApi(
//       {required String eventName,
//       String? startDate,
//       String? endDate,
//       String? filter,
//       String? subSort}) async {
//     CustomWidgets.showLoader();
//     try {
//       String url = ApiUrls.getAllEventsForNewTabAdmin;
//       url =
//           "$url?page=${page.value}&limit=${limit.value}&eventName=$eventName&startDate=$startDate&endDate=$endDate&filters=$filter&subSort=$subSort";

//       await DioClient().get(url).then((value) async {
//         // Get.back();
//         CustomWidgets.hideLoader();
//         log("data ${value?.data}");
//         if (value != null && value.statusCode == 200) {
//           var response = SingleResponse<ApprovedEventModel>.fromJson(
//             value.data,
//             (json) => ApprovedEventModel.fromJson(json),
//           );
//           if (response.success ?? false) {
//             totalPages.value = response.data?.totalPages ?? 1;
//             if (searchPage.value == 1) {
//               allSearchEventModel.clear();
//             }
//             log("Events: ${response.data?.events?.length}");
//             allSearchEventModel.addAll(response.data?.events ?? []);
//             update();
//           } else {
//             CustomWidgets.errorSnackBar(content: response.message.toString());
//           }
//         } else {
//           //CustomWidgets.errorSnackBar(content: "Something went wrong");
//         }
//       });
//     } catch (e) {
//       log("Err $e");
//     }
//   }

//   Future<void> loadMoreNewRequests() async {
//     final UserModel userModel = Get.find<Storage>().restoreUserData();

//     if (!isLoadingMore.value && page.value < newRequestTotalPages.value) {
//       isLoadingMore.value = true;
//       page.value += 1;

//       // if(isAdminSearchEnable.value){
//       //   hitGetAllEventsAdminApi(eventName: searchController.value.text);
//       // }else{
//       if (userModel.userRole == "coordinator") {
//         hitGetNewEventsOfCoordinatorApi();
//       } else {
//         await hitNewRequestsSuperAdminApi();
//       }
//       // }
//       isLoadingMore.value = false;
//     }
//   }

//   Future<void> loadMoreEvent() async {
//     if (!isLoadingMore.value && page.value < totalPages.value) {
//       isLoadingMore.value = true;
//       searchPage.value += 1;
//       hitGetAllEventsAdminApi(eventName: eventSearchController.value.text);
//       isLoadingMore.value = false;
//     }
//   }

//   Future<void> loadClientMoreEvent() async {
//     if (!isLoadingMore.value && page.value < totalPages.value) {
//       isLoadingMore.value = true;
//       page.value += 1;
//       hitGetAllEventsClientApi(
//           eventName: eventSearchClientController.value.text);
//       isLoadingMore.value = false;
//     }
//   }

//   Future<void> loadMoreEstimates() async {
//     if (!isLoadingMore.value && page.value < estimateTotalPages.value) {
//       isLoadingMore.value = true;
//       page.value += 1;
//       // if(isAdminSearchEnable.value){
//       //   hitGetAllEventsAdminApi(eventName: searchController.value.text);
//       // }else {
//       await hitGetActionRequiredApi();
//       // }
//       isLoadingMore.value = false;
//     }
//   }

//   Future<void> loadMoreApprovedEvents() async {
//     final UserModel userModel = Get.find<Storage>().restoreUserData();

//     if (!isLoadingMore.value && page.value < approvedEventTotalPages.value) {
//       isLoadingMore.value = true;
//       page.value += 1;
//       // if(isAdminSearchEnable.value){
//       //   hitGetAllEventsAdminApi(eventName: searchController.value.text);
//       // }else{
//       if (userModel.userRole == "coordinator") {
//         hitGetApprovedEventsOfCoordinatorApi(coordinatorId: userModel.id);
//       } else {
//         await hitGetApprovedEventsApi();
//       }
//       // }

//       isLoadingMore.value = false;
//     }
//   }

// //Clients
//   Future<void> loadMoreNewRequestsClient() async {
//     if (!isLoadingMore.value && page.value < newRequestTotalPages.value) {
//       isLoadingMore.value = true;
//       page.value += 1;
//       if (isClientSearchEnable.value) {
//         hitGetAllEventsClientApi(eventName: searchClientController.value.text);
//       } else {
//         await hitGetNewRequestApi();
//       }
//       isLoadingMore.value = false;
//     }
//   }

//   Future<void> loadMoreActionRequiredClient() async {
//     final userModel = Get.find<Storage>().restoreUserData();

//     if (!isLoadingMore.value && page.value < estimateTotalPages.value) {
//       isLoadingMore.value = true;
//       page.value += 1;
//       if (isClientSearchEnable.value) {
//         hitGetAllEventsClientApi(eventName: searchClientController.value.text);
//       } else {
//         await hitGetClientActionRequiredApi(userModel.id ?? "");
//       }
//       isLoadingMore.value = false;
//     }
//   }

//   Future<void> loadMoreEventsClient() async {
//     if (!isLoadingMore.value && page.value < approvedEventTotalPages.value) {
//       isLoadingMore.value = true;
//       page.value += 1;
//       if (isClientSearchEnable.value) {
//         hitGetAllEventsClientApi(eventName: searchClientController.value.text);
//       } else {
//         await hitGetEventsApi();
//       }
//       isLoadingMore.value = false;
//     }
//   }

//   Future<void> hitGetApprovedEventsApi(
//       {String? eventName,
//       String? startDate,
//       String? endDate,
//       String? filter,
//       String? subSort}) async {
//     CustomWidgets.showLoader();
//     String url = ApiUrls.getAllApprovedEventsV3;
//     // if (eventName != null) {
//     //   url = "$url?eventName=$eventName";
//     // }

//     url = eventName != null
//         ? "$url?eventName=$eventName"
//         : "$url?page=${page.value}&limit=${limit.value}&filters=$filter&subSort=$subSort&startDate=${startDate ?? ""}&endDate=${endDate ?? ""}";
//     log("URL: $url");

//     await DioClient().get(url).then((value) async {
//       Get.back();
//       if (value != null && value.statusCode == 200) {
//         var response = SingleResponse<ApprovedEventModel>.fromJson(
//           value.data,
//           (json) => ApprovedEventModel.fromJson(json),
//         );
//         if (response.success ?? false) {
//           if (eventName != null) {
//             if (page.value == 1) {
//               approvedSearchEventModel.clear();
//             }
//             approvedSearchEventModel.addAll(response.data?.events ?? []);
//             update();
//           } else {
//             if (page.value == 1) {
//               approvedEventModel.clear();
//             }
//             approvedEventTotalPages.value = response.data?.totalPages ?? 1;

//             approvedEventModel.addAll(response.data?.events ?? []);
//             update();
//           }
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       } else {
//         //CustomWidgets.errorSnackBar(content: "Something went wrong");
//       }
//     });
//   }

//   Future<void> hitGetApprovedEventsOfCoordinatorApi(
//       {String? coordinatorId, String? eventName}) async {
//     CustomWidgets.showLoader();
//     String url = ApiUrls.getAllApprovedEventsOfCoordinatorV2;
//     if (eventName != null) {
//       url = "$url/$coordinatorId?search=${eventName ?? ''}";
//     } else {
//       url = "$url/$coordinatorId";
//     }

//     await DioClient().get(url).then((value) async {
//       Get.back();
//       if (value != null && value.statusCode == 200) {
//         var response = ListResponse<ApprovedEvents>.fromJson(
//           value.data,
//           (json) => ApprovedEvents.fromJson(json),
//         );
//         if (response.success ?? false) {
//           if (eventName != null) {
//             approvedSearchEventModel.clear();
//             approvedSearchEventModel.value = response.data ?? [];
//             update();
//           } else {
//             approvedEventModel.clear();
//             approvedEventModel.value = response.data ?? [];
//             update();
//           }
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       } else {
//         //CustomWidgets.errorSnackBar(content: "Something went wrong");
//       }
//     });
//   }

//   Future<void> hitGetNewEventsOfCoordinatorApi(
//       {String? eventName, String? startDate, String? endDate}) async {
//     CustomWidgets.showLoader();
//     String url = ApiUrls.getNewEventsOfCoordinator;

//     url = eventName != null
//         ? "$url?eventName=$eventName"
//         : "$url?page=${page.value}&limit=${limit.value}&startDate=${startDate ?? ""}&endDate=${endDate ?? ""}";

//     await DioClient().get(url).then((value) async {
//       Get.back();
//       if (value != null && value.statusCode == 200) {
//         var response = SingleResponse<NewRequestEventModel>.fromJson(
//           value.data,
//           (json) => NewRequestEventModel.fromJson(json),
//         );
//         if (response.success ?? false) {
//           totalPages.value = response.data?.totalPages ?? 1;
//           log(response.data?.events);
//           if (eventName != null) {
//             if (page.value == 1) {
//               newRequestSearchList.clear();
//             }
//             newRequestSearchList.addAll(response.data?.events ?? []);
//           } else {
//             if (page.value == 1) {
//               newRequestList.clear();
//             }
//             newRequestList.addAll(response.data?.events ?? []);
//           }
//           update();
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       } else {
//         //CustomWidgets.errorSnackBar(content: "Something went wrong");
//       }
//     });
//   }

//   hitGetSubmittedEstimateApi({String? eventId, bool hideLoader = false}) async {
//     if (!hideLoader) {
//       WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
//         if (WidgetsBinding.instance.framesEnabled) {
//           CustomWidgets.showLoader();
//         }
//       });
//     }
//     String url = ApiUrls.getSubmittedEstimatev3;
//     if (eventId != null) {
//       url = "$url?eventId=$eventId";
//     }

//     await DioClient().get(url).then((value) {
//       if (!hideLoader) {
//         CustomWidgets.hideLoader();
//       }
//       if (value != null) {
//         var response = SingleResponse<EstimateData>.fromJson(
//           value.data,
//           (json) => EstimateData.fromJson(json),
//         );

//         if (response.success ?? false) {
//           isSubmittedEstimateAvailable.value = true;
//           getSessionListForSubmittedEstimate.value =
//               response.data!.sessions ?? [];

//           submittedEstimateData.value = response.data!;
//           // Access the nested `data` model from the response
//           final estimateData = response.data;

//           isRevisedEstimateGenerated.value =
//               estimateData?.isRevisedEstimateGenerated ?? false;
//           final estimateId = estimateData?.id ?? '';
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       } else {
//         // //CustomWidgets.errorSnackBar(content: "Something went wrong");
//         isSubmittedEstimateAvailable(false);
//       }
//     });
//   }

//   hitGetUnsubmittedEditedPositionsApi({String? eventId}) async {
//     // CustomWidgets.showLoader();
//     String url = ApiUrls.getUnSubmittedEditedPositions;
//     if (eventId != null) {
//       url = "$url?eventId=$eventId";
//     }

//     await DioClient().get(url).then((value) async {
//       // Get.back();
//       if (value != null && value.statusCode == 200) {
//         var response =
//             SingleResponse<GetUnSubmittedEditedPositionsModel>.fromJson(
//           value.data,
//           (json) => GetUnSubmittedEditedPositionsModel.fromJson(value.data),
//         );

//         if (response.success ?? false) {
//           getUnSubmittedEditedPositions.value = response.data!;

//           // await DioClient().patch(
//           //   "${ApiUrls.approveSubmittedEstimate}?Id=${estimateId ?? ""}",
//           //   {},
//           // );
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       } else {
//         // //CustomWidgets.errorSnackBar(content: "Something went wrong");
//       }
//     });
//   }

// // calculationInBackgroundThread
//   late Rx<CalculationResult?> result = Rx<CalculationResult?>(null);
//   late Rx<CalculationResult?> pdfresult = Rx<CalculationResult?>(null);
//   bool _isCalculating = false;

//   Future<void> recalculate() async {
//     // Clear previous value and show loading
//     result.value = null;

//     // Start fresh calculation
//     await calculateInBackground();
//   }

//   Future<void> calculateInBackground() async {
//     if (_isCalculating) return;
//     _isCalculating = true;

//     try {
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         CustomWidgets.showLoader();
//       });

//       // Convert data fresh each time
//       final primitiveMap = sessionPositions
//           .map((k, v) => MapEntry(k, v.map((p) => p.toJson()).toList()));

//       final params = CalculationParams(
//         sessionsList: sessionsList
//             .map((s) => SessionInfoModel.fromJson(s.toJson()))
//             .toList(),
//         sessionPositions: primitiveMap,
//         estimate: newRequestDetailModel.value.eventData?.toJson(),
//         vatPercentage:
//             newRequestDetailModel.value.eventData?.tax?.taxValue?.toDouble() ??
//                 0,
//       );

//       final jsonResult = await compute(performHeavyCalculation, params);

//       // Create new instance with fresh data
//       final newResult = CalculationResult.fromJson(jsonResult.toJson());

//       // Clear previous and assign new value
//       result.value = null;
//       result.value = newResult;

//       if (result.value != null) {
//         CustomWidgets.hideLoader();
//       }
//     } finally {
//       _isCalculating = false;
//     }
//   }

//   Future<void> calculatePdfTotalInBackground(
//       {required Map<String, List<PositionsDetails>> sessionPositions}) async {
//     // pdfresult.value = null;

//     if (_isCalculating) return;
//     _isCalculating = true;

//     try {
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         CustomWidgets.showLoader();
//       });

//       // Convert data fresh each time
//       final primitiveMap = sessionPositions
//           .map((k, v) => MapEntry(k, v.map((p) => p.toJson()).toList()));

//       final params = CalculationParams(
//         sessionsList: sessionsList
//             .map((s) => SessionInfoModel.fromJson(s.toJson()))
//             .toList(),
//         sessionPositions: primitiveMap,
//         estimate: newRequestDetailModel.value.eventData?.toJson(),
//         vatPercentage:
//             newRequestDetailModel.value.eventData?.tax?.taxValue?.toDouble() ??
//                 0,
//       );

//       final jsonResult = await compute(performHeavyCalculation, params);

//       // Create new instance with fresh data
//       final newResult = CalculationResult.fromJson(jsonResult.toJson());

//       // Clear previous and assign new value
//       pdfresult.value = null;
//       pdfresult.value = newResult;

//       if (pdfresult.value != null) {
//         CustomWidgets.hideLoader();
//       }
//     } finally {
//       _isCalculating = false;
//     }
//   }

//   hitGetResourcesApi({String search = ''}) async {
//     isLoading.value = true;
//     WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
//       CustomWidgets.showLoader();
//     });

//     String url = "";

//     if (search.isEmpty) {
//       url = ApiUrls.getContractorEvents;
//     } else {
//       url = "${ApiUrls.getContractorEvents}?search=$search";
//     }
//     resourcesSearchList.clear();
//     await DioClient().get(url).then((value) {
//       Get.back();
//       isLoading.value = false;
//       if (value != null) {
//         var response = ListResponse<ResourcesModel>.fromJson(
//             value.data, (json) => ResourcesModel.fromJson(json));
//         if (search.isEmpty) {
//           resourcesList.value = response.data ?? [];
//         } else {
//           resourcesSearchList.value = response.data ?? [];
//         }
//       }
//     });
//   }

//   hitGetScheduleApi() async {
//     scheduleList.clear();
//     isLoading.value = true;
//     if (isLoading.value) {
//       // CustomWidgets.showLoader();
//     }
//     await DioClient()
//         .get("${ApiUrls.scheduleFiles}/${eventId.value}")
//         .then((value) {
//       isLoading.value = false;
//       // Get.back();
//       if (value != null) {
//         var response = ListResponse<ContentModel>.fromJson(
//             value.data, (json) => ContentModel.fromJson(json));
//         scheduleList.value = response.data ?? [];
//       }
//     });
//   }

//   Future<void> hitExportExcelSheetSessionApi({
//     required String eventId,
//   }) async {
//     WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
//       CustomWidgets.showLoader();
//     });

//     try {
//       final response = await DioClient().post(
//         ApiUrls.exportExcelSheetWithData,
//         {
//           "eventId": eventId,
//         },
//         option: ResponseType.bytes,
//       );

//       Get.back();

//       if (response?.statusCode == 200) {
//         Directory? dir;
//         if (Platform.isAndroid) {
//           dir = Directory('/storage/emulated/0/Download');
//         } else if (Platform.isIOS) {
//           dir = await getApplicationDocumentsDirectory();
//         }

//         if (dir != null) {
//           String newPath = "${dir.path}/ShowPhaze";
//           final myDir = Directory(newPath);
//           if (!await myDir.exists()) {
//             await myDir.create(recursive: true);
//           }

//           // Extract filename from headers
//           String? contentDisposition =
//               response?.headers['content-disposition']?.first;
//           String fileName = "session_sheet.xlsx"; // Default file name

//           if (contentDisposition != null) {
//             RegExp regExp =
//                 RegExp("filename\\*?=(?:UTF-8''|UTF-8')?[\"']?([^\"']+)[\"']?");
//             Match? match = regExp.firstMatch(contentDisposition);
//             if (match != null) {
//               fileName = Uri.decodeFull(match.group(1)!);
//             }
//           }

//           String filePath = '${myDir.path}/$fileName';

//           // Check for duplicate filenames
//           int fileIndex = 1;
//           String baseName = fileName.split('.').first;
//           String extension = fileName.split('.').last;

//           while (File(filePath).existsSync()) {
//             filePath = '${myDir.path}/$baseName($fileIndex).$extension';
//             fileIndex++;
//           }

//           final file = File(filePath);
//           await file.writeAsBytes(response?.data as Uint8List);

//           CustomWidgets.successSnackBar(
//               content: "File downloaded successfully: $fileName");
//           _shareFile(filePath);
//         } else {
//           CustomWidgets.errorSnackBar(content: "Error downloading file");
//         }
//       } else {
//         CustomWidgets.errorSnackBar(content: "Error downloading file");
//       }
//     } catch (e) {
//       log(e);
//       Get.back();
//       CustomWidgets.errorSnackBar(content: "An error occurred: $e");
//     }
//   }

//   void _shareFile(String filePath) {
//     Share.shareXFiles([XFile(filePath)],
//         text: "Here is the exported session sheet.");
//   }

//   hitGetScheduleDeleteApi({contentId}) async {
//     CustomWidgets.showLoader();
//     var map = {"eventId": eventId.value, "Id": contentId};
//     await DioClient()
//         .patch(
//       "${ApiUrls.deleteScheduleFile}?eventId=${eventId.value}&Id=$contentId",
//       map,
//     )
//         .then((value) {
//       Get.back();
//       hitGetScheduleApi();
//     });
//   }

//   hitGetContentApi() async {
//     pptList.clear();
//     videoList.clear();
//     musicList.clear();
//     otherList.clear();
//     isLoading.value = true;
//     // if (isLoading.value) {
//     //   CustomWidgets.showLoader();
//     // }
//     await DioClient()
//         .get("${ApiUrls.contentFiles}/${eventId.value}")
//         .then((value) {
//       isLoading.value = false;
//       // Get.back();
//       if (value != null) {
//         var response = ListResponse<ContentModel>.fromJson(
//             value.data, (json) => ContentModel.fromJson(json));
//         contentList.value = response.data ?? [];

//         pptList.clear();
//         videoList.clear();
//         musicList.clear();
//         otherList.clear();
//         for (ContentModel contentModel in contentList) {
//           if ((contentModel.fileName ?? "").contains(".ppt")) {
//             pptList.add(contentModel);
//           } else if ((contentModel.fileName ?? "").contains(".mp4")) {
//             videoList.add(contentModel);
//           } else if ((contentModel.fileName ?? "").contains(".mp3")) {
//             musicList.add(contentModel);
//           } else {
//             otherList.add(contentModel);
//           }
//         }
//         contentList.refresh();
//       }
//     });
//   }

//   hitContentDeleteApi({contentId}) async {
//     CustomWidgets.showLoader();
//     var map = {"eventId": eventId.value, "Id": contentId};
//     await DioClient()
//         .patch(
//       "${ApiUrls.deleteContentFile}?eventId=${eventId.value}&Id=$contentId",
//       map,
//     )
//         .then((value) {
//       Get.back();
//       hitGetContentApi();
//     });
//   }

//   Future<void> downloadFile(String url, String filename) async {
//     try {
//       // Get the application's documents directory
//       var dir = await getApplicationDocumentsDirectory();

//       // Define the save path
//       String savePath = "${dir.path}/$filename";

//       // Create Dio instance
//       Dio dio = Dio();

//       // Download the file
//       await dio.download(url, savePath, onReceiveProgress: (received, total) {
//         if (total != -1) {
//           log("${(received / total * 100).toStringAsFixed(0)}%");
//         }
//       });

//       log("File downloaded to: $savePath");
//     } catch (e) {
//       log("Error downloading file: $e");
//     }
//   }

//   Future<void> downloadAndSaveFile(
//       String url, String fileName, Function(double) onProgress) async {
//     try {
//       Directory? dir;

//       // Check platform and get the appropriate directory
//       if (Platform.isAndroid) {
//         dir = Directory(
//             '/storage/emulated/0/Download'); // Use common Downloads directory
//       } else if (Platform.isIOS) {
//         dir =
//             await getApplicationDocumentsDirectory(); // Documents directory for iOS
//       }

//       if (dir != null) {
//         // Create a folder inside the directory
//         String newPath = "${dir.path}/ShowPhaze";
//         final myDir = Directory(newPath);
//         if (!await myDir.exists()) {
//           await myDir.create(
//               recursive: true); // Create folder if it doesn't exist
//         }

//         // Define file path
//         String filePath = '$newPath/$fileName';
//         Dio dio = Dio();

//         // Download file and track progress
//         await dio.download(url, filePath, onReceiveProgress: (received, total) {
//           if (total != -1) {
//             double progress = (received / total) * 100;
//             onProgress(progress); // Call the progress callback
//           }
//         });

//         log('File downloaded to: $filePath');
//       } else {
//         log('Directory not found');
//       }
//     } catch (e) {
//       log('Error downloading or saving file: $e');
//     }
//   }

//   void showDownloadDialog(ContentModel contentModel) {
//     showDialog(
//       context: Get.context!,
//       builder: (_) => AlertDialog(
//         contentPadding: EdgeInsets.zero,
//         insetPadding: EdgeInsets.zero,
//         backgroundColor: Colors.black,
//         content: Container(
//           width: double.infinity,
//           height: 25.h,
//           margin: EdgeInsets.all(15),
//           decoration: BoxDecoration(
//               color: blackColor,
//               borderRadius: BorderRadius.circular(6),
//               border: Border.all(color: pinkColor, width: 1)),
//           padding: EdgeInsets.all(15),
//           child: Column(
//             children: [
//               CustomText(
//                 text: "Download",
//                 textColor: whiteColor,
//               ),
//               SizedBox(
//                 height: 2.h,
//               ),
//               Center(
//                 child: CustomText(
//                   text:
//                       "Please confirm to download the file ${contentModel.fileName ?? ""}.",
//                   textColor: whiteColor,
//                   textAlign: TextAlign.center,
//                   textSize: 12,
//                 ),
//               ),
//               SizedBox(
//                 height: 3.h,
//               ),
//               Row(
//                 children: [
//                   Expanded(
//                       child: CustomButton(
//                           onTap: () {
//                             Get.back();
//                             CustomWidgets.showLoader();
//                             downloadAndSaveFile(
//                               contentModel.url ?? "",
//                               contentModel.fileName ?? "",
//                               (progress) {
//                                 if (progress == 100) {
//                                   Get.back();
//                                   CustomWidgets.successSnackBar(
//                                       content: "File download");
//                                 }
//                               },
//                             );
//                           },
//                           color: nameColor,
//                           title: "Download")),
//                   SizedBox(
//                     width: 2.w,
//                   ),
//                   Expanded(
//                       child: CustomStrokeBtn(
//                           onTap: () {
//                             Get.back();
//                           },
//                           title: "Cancel"))
//                 ],
//               )
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Future<void> hitGetAllEventsClientApi({required String eventName}) async {
//     CustomWidgets.showLoader();
//     try {
//       String url = ApiUrls.getAllEventsForNewTabClient;
//       url = "$url?page=${page.value}&limit=${limit.value}&eventName=$eventName";

//       await DioClient().get(url).then((value) async {
//         Get.back();
//         log("data ${value?.data}");
//         if (value != null && value.statusCode == 200) {
//           var response = SingleResponse<EventEstimateModel>.fromJson(
//             value.data,
//             (json) => EventEstimateModel.fromJson(json),
//           );
//           if (response.success ?? false) {
//             totalPages.value = response.data?.totalPages ?? 1;
//             log(response.data?.events);
//             if (page.value == 1) {
//               allClientSearchEventModel.clear();
//             }
//             allClientSearchEventModel.addAll(response.data?.events ?? []);
//             update();
//           } else {
//             CustomWidgets.errorSnackBar(content: response.message.toString());
//           }
//         } else {
//           //CustomWidgets.errorSnackBar(content: "Something went wrong");
//         }
//       });
//     } catch (e) {
//       log("Err $e");
//     }
//   }

//   Future<void> updateUserProfile() async {
//     try {
//       final value = await DioClient().get(ApiUrls.getUserProfile);
//       if (value != null && value.statusCode == 200) {
//         // Get existing user data
//         final storage = Get.find<Storage>();
//         final existingUser = storage.restoreUserData();

//         // New data from server
//         final newUser = UserModel.fromJson(value.data['data']);

//         // Merge: update fields from newUser, keep others from existingUser
//         final mergedUser = existingUser.copyWithNonNull(newUser);

//         // Store merged user data
//         storage.storeUserData(mergedUser);
//       }
//     } catch (e) {
//       log("Error updating user profile: $e");
//     }
//   }

//   hitGetNewRequestApi({String? startDate, String? endDate}) async {
//     WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
//       CustomWidgets.showLoader();
//     });

//     UserModel userModel = Get.find<Storage>().restoreUserData();

//     await DioClient()
//         .get(
//             "${ApiUrls.getNewEventsForClientsV3}/${userModel.id}?page=${page.value}&limit=${limit.value}&startDate=${startDate ?? ""}&endDate=${endDate ?? ""}")
//         .then((value) {
//       Get.back();
//       if (value != null) {
//         var response = SingleResponse<NewRequestEventModel>.fromJson(
//           value.data,
//           (json) => NewRequestEventModel.fromJson(json),
//         );
//         if (response.success ?? false) {
//           NewRequestEventModel model = response.data ?? NewRequestEventModel();
//           newRequestTotalPages.value = model.totalPages!;
//           if (page.value == 1) {
//             newRequestList.clear();
//           }
//           newRequestList.addAll(response.data?.events ?? []);
//           update();
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       }
//     });
//   }

//   hitGetActionRequiredApi(
//       {String? startDate,
//       String? endDate,
//       String? filter,
//       String? subSort}) async {
//     String url = ApiUrls.getAllEventsEstimateV3;
//     url =
//         "$url?page=${page.value}&limit=${limit.value}&filters=$filter&subSort=$subSort&startDate=${startDate ?? ""}&endDate=${endDate ?? ""}";

//     WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
//       CustomWidgets.showLoader();
//     });

//     Get.find<Storage>().restoreUserData();
//     try {
//       await DioClient().get(url).then((value) {
//         CustomWidgets.hideLoader();
//         if (value != null) {
//           var response = SingleResponse<EventEstimateModel>.fromJson(
//             value.data,
//             (json) => EventEstimateModel.fromJson(json),
//           );
//           if (response.success ?? false) {
//             EventEstimateModel model = response.data ?? EventEstimateModel();
//             estimateTotalPages.value = model.totalPages ?? 1;

//             if (page.value == 1) {
//               actionRequiredList.clear();
//               actionRequiredList.addAll(model.events ?? []);
//             } else {
//               actionRequiredList.addAll(model.events ?? []);
//             }
//           } else {
//             CustomWidgets.errorSnackBar(content: response.message.toString());
//           }
//         }
//       });
//     } catch (e) {
//       log("Errorsa $e");
//     }
//   }

//   hitGetClientActionRequiredApi(String id,
//       {String? startDate, String? endDate, bool hideLoader = false}) async {
//     String url = ApiUrls.getEventsEstimateOfSpecificClientV3;
//     url =
//         "$url/$id?page=${page.value}&limit=${limit.value}&startDate=${startDate ?? ""}&endDate=${endDate ?? ""}";
//     if (!hideLoader) {
//       WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
//         if (WidgetsBinding.instance.framesEnabled) {
//           CustomWidgets.showLoader();
//         }
//       });
//     }

//     Get.find<Storage>().restoreUserData();

//     await DioClient().get(url).then((value) {
//       if (!hideLoader) {
//         CustomWidgets.hideLoader();
//       }
//       if (value != null) {
//         var response = SingleResponse<EventEstimateModel>.fromJson(
//           value.data,
//           (json) => EventEstimateModel.fromJson(json),
//         );
//         if (response.success ?? false) {
//           EventEstimateModel model = response.data ?? EventEstimateModel();
//           estimateTotalPages.value = model.totalPages ?? 1;

//           // actionRequiredList.value = model.events ?? [];
//           if (page.value == 1) {
//             actionRequiredList.value = model.events ?? [];
//           } else {
//             actionRequiredList.addAll(model.events ?? []);
//           }
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       }
//     });
//   }

//   Future hitGetSessionsApi({hideLoader = false}) async {
//     await DioClient()
//         .get("${ApiUrls.getSessionsOfSpecificEvent}/${eventId.value}")
//         .then((value) {
//       if (value != null) {
//         var response = ListResponse<SessionInfoModel>.fromJson(
//           value.data,
//           (json) => SessionInfoModel.fromJson(json),
//         );
//         if (response.success ?? false) {
//           sessionId.value = response.data?.first.sId ?? "";
//           sessionsList.value = response.data ?? [];

//           hitGetSpecificEventApi2(
//               hideLoader: true, sessionList: sessionId.value);
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       }
//     });
//   }

//   Future<void> hitGetAssignedCoordinatorApi() async {
//     try {
//       final response = await DioClient().get(
//         "${ApiUrls.getAssignedContractorsOfEventClient}?eventId=${eventId.value}",
//       );

//       if (response != null && response.data != null) {
//         final data = response.data;

//         final List<dynamic>? coordinatorJsonList = data['coordinators'];
//         if (coordinatorJsonList != null) {
//           clientCoordinatorList.value = coordinatorJsonList
//               .map((e) => ClientAssignedCoordinatorModel.fromJson(e))
//               .toList();
//           log("data $clientCoordinatorList");
//         } else {
//           clientCoordinatorList.value = [];
//         }
//       }
//     } catch (e) {
//       log("Error fetching coordinators: $e");
//     }
//   }

//   Future hitGetAdminSessionsApi({hideLoader = false}) async {
//     await DioClient()
//         .get("${ApiUrls.getSessionsOfSpecificEvent}/${eventId.value}")
//         .then((value) {
//       if (value != null) {
//         var response = ListResponse<SessionData>.fromJson(
//           value.data,
//           (json) => SessionData.fromJson(json),
//         );
//         if (response.success ?? false) {
//           if (response.data!.isEmpty) {
//             newRequestDetailModel.value.sessionData = response.data ?? [];
//           } else {
//             sessionId.value = response.data?.first.sId.toString() ?? "";
//             newRequestDetailModel.value.sessionData = response.data ?? [];
//             // hitGetSpecificEventApi2(
//             //   hideLoader: true, sessionList: sessionId.value);
//           }
//           // sessionId.value = response.data?.first.sId.toString() ?? "";
//           // newRequestDetailModel.value.sessionData = response.data ?? [];
//           update();
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       }
//     });
//   }

//   hitGetEventsApi({String? startDate, String? endDate}) async {
//     WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
//       CustomWidgets.showLoader();
//     });

//     UserModel userModel = Get.find<Storage>().restoreUserData();

//     await DioClient()
//         .get(
//             "${ApiUrls.getApprovedEventsOfSpecificClientV3}/${userModel.id}?page=${page.value}&limit=${limit.value}&startDate=${startDate ?? ""}&endDate=${endDate ?? ""}")
//         .then((value) {
//       CustomWidgets.hideLoader();

//       if (value != null) {
//         var response = SingleResponse<EventEstimateModel>.fromJson(
//           value.data,
//           (json) => EventEstimateModel.fromJson(json),
//         );
//         if (response.success ?? false) {
//           EventEstimateModel model = response.data ?? EventEstimateModel();
//           totalPages.value = model.totalPages!;

//           if (page.value == 1) {
//             eventsList.value = model.events ?? [];
//           } else {
//             eventsList.addAll(model.events ?? []);
//           }
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       }
//     });
//   }

//   hitGetNewRequestSearchApi(String search) async {
//     WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
//       CustomWidgets.showLoader();
//     });

//     UserModel userModel = Get.find<Storage>().restoreUserData();

//     await DioClient()
//         .get(
//             "${ApiUrls.getNewEventsForClients}/${userModel.id}?eventName=$search")
//         .then((value) {
//       Get.back();
//       if (value != null) {
//         var response = SingleResponse<NewRequestEventModel>.fromJson(
//           value.data,
//           (json) => NewRequestEventModel.fromJson(json),
//         );
//         if (response.success ?? false) {
//           NewRequestEventModel model = response.data ?? NewRequestEventModel();
//           newRequestSearchList.value = model.events ?? [];
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       }
//     });
//   }

//   hitGetActionRequiredSearchApi(String search) async {
//     WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
//       CustomWidgets.showLoader();
//     });

//     UserModel userModel = Get.find<Storage>().restoreUserData();

//     await DioClient()
//         .get("${ApiUrls.getAllEventsEstimate}?eventName=$search")
//         .then((value) {
//       Get.back();
//       if (value != null) {
//         var response = SingleResponse<EventEstimateModel>.fromJson(
//           value.data,
//           (json) => EventEstimateModel.fromJson(json),
//         );
//         if (response.success ?? false) {
//           EventEstimateModel model = response.data ?? EventEstimateModel();
//           actionRequiredSearchList.value = model.events ?? [];
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       }
//     });
//   }

//   hitGetEventsSearchApi(String search) async {
//     WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
//       CustomWidgets.showLoader();
//     });

//     UserModel userModel = Get.find<Storage>().restoreUserData();

//     await DioClient()
//         .get(
//             "${ApiUrls.getApprovedEventsOfSpecificClient}/${userModel.id}?eventName=$search")
//         .then((value) {
//       CustomWidgets.hideLoader();

//       if (value != null) {
//         var response = SingleResponse<EventEstimateModel>.fromJson(
//           value.data,
//           (json) => EventEstimateModel.fromJson(json),
//         );
//         if (response.success ?? false) {
//           EventEstimateModel model = response.data ?? EventEstimateModel();
//           eventsSearchList.value = model.events ?? [];
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       }
//     });
//   }

//   hitGetNewRequestDetailApi() async {
//     WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
//       isLoading.value = true;
//     });

//     UserModel userModel = Get.find<Storage>().restoreUserData();

//     await DioClient()
//         .get("${ApiUrls.getEventInformation}/${eventId.value}")
//         .then((value) {
//       isLoading.value = false;
//       if (value != null) {
//         var response = SingleResponse<NewRequestDetailModel>.fromJson(
//           value.data,
//           (json) => NewRequestDetailModel.fromJson(json),
//         );
//         if (response.success ?? false) {
//           newRequestDetailModel.value =
//               response.data ?? NewRequestDetailModel();
//           for (var session in newRequestDetailModel.value.sessionData!) {
//             buildYourEventController.addSessionPointOfContact(
//                 session.sessionContactPoint ?? "", session.mobile ?? "");
//           }
//           buildYourEventController.addSessionPointOfContact(
//               "${newRequestDetailModel.value.contactInformationData?.firstName ?? ""} ${newRequestDetailModel.value.contactInformationData?.lastName ?? ""}",
//               newRequestDetailModel.value.contactInformationData?.mobile ?? "");
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       }
//     });
//   }

//   final buildYourEventController = Get.put(BuildYourEventController());

//   hitGetActionRequiredDetailApi(eventIds,
//       {dynamic hideLoader = false, dynamic isEventsTab = false}) async {
//     WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
//       if (WidgetsBinding.instance.framesEnabled) {
//         sessionPositions.clear();
//         if (!hideLoader) CustomWidgets.showLoader();
//       }
//     });
//     UserModel userModel = Get.find<Storage>().restoreUserData();

//     await DioClient()
//         .get("${ApiUrls.getEventInformation}/${eventIds.toString()}")
//         .timeout(Duration(seconds: 30))
//         .then((value) async {
//       isLoading.value = false;
//       CustomWidgets.hideLoader();
//       if (value != null) {
//         var response = SingleResponse<NewRequestDetailModel>.fromJson(
//           value.data,
//           (json) => NewRequestDetailModel.fromJson(json),
//         );
//         // log("Response: ${response.data}");
//         if (response.success ?? false) {
//           newRequestDetailModel.value =
//               response.data ?? NewRequestDetailModel();
//           isContractorPrivacyEnabled.value =
//               response.data!.eventData!.showContractorInitials!;
//           for (var session in newRequestDetailModel.value.sessionData!) {
//             buildYourEventController.addSessionPointOfContact(
//                 session.sessionContactPoint ?? "", session.mobile ?? "");
//           }
//           buildYourEventController.addSessionPointOfContact(
//               "${newRequestDetailModel.value.contactInformationData?.firstName ?? ""} ${newRequestDetailModel.value.contactInformationData?.lastName ?? ""}",
//               newRequestDetailModel.value.contactInformationData?.mobile ?? "");
//           // Create a list of futures to handle each session concurrently
//           if (isEventsTab) {
//             result(null);
//             sessionsList.clear();
//             // List<Future> futures = [];
//             var sessionData = newRequestDetailModel.value.sessionData;
//             if (sessionData != null) {
//               sessionsList.addAll(sessionData
//                   .map((data) => SessionInfoModel.fromJson(data.toJson())));
//             }
//             // Fetch positions for each session
//             fetchSessionPositions(eventIds, hideLoader: hideLoader);
//           }
//         } else {
//           // Get.back();
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       }
//     }).catchError((e) {
//       log('hitGetActionRequiredDetailApi: Error fetching details: $e'); // Debug log
//       // CustomWidgets.errorSnackBar(content: "Failed to fetch event details");
//       if (!hideLoader) CustomWidgets.hideLoader();
//     });
//   }

//   fetchSessionPositions(
//     String eventId, {
//     bool hideLoader = false,
//   }) async {
//     // Show loader if not hidden
//     if (!hideLoader) {
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         if (WidgetsBinding.instance.framesEnabled) {
//           CustomWidgets.showLoader();
//         }
//       });
//     }

//     try {
//       // Make API call to get all session positions
//       final response = await DioClient()
//           .get("${ApiUrls.getSessionsOfSpecificEventV3}/$eventId");

//       // Process response
//       if (response != null && response.statusCode == 200) {
//         var singleResponse = ListResponse<RequestApprovedPositionData>.fromJson(
//           response.data,
//           (json) => RequestApprovedPositionData.fromJson(json),
//         );

//         if (singleResponse.success ?? false) {
//           sessionPositions.clear();
//           // Extract session data
//           var sessionData = singleResponse.data;
//           if (sessionData != null) {
//             // Process positions for each session
//             for (var session in sessionData) {
//               addPositionsToSession(
//                 sessionId: session.sId!,
//                 positions: session.positions ?? [],
//               );
//             }
//             // Update timezone if provided
//             // eventTimezone.value = singleResponse.data?.eventTimezone ?? "UTC";
//             // Refresh UI

//             log('fetchSessionPositions: Successfully fetched positions for event $eventId');
//           } else {
//             CustomWidgets.errorSnackBar(
//                 content: singleResponse.message.toString());
//           }
//         } else {
//           //CustomWidgets.errorSnackBar(content: "Something went wrong");
//         }
//       } else {
//         //CustomWidgets.errorSnackBar(content: "Something went wrong");
//       }
//     } catch (e) {
//       log('fetchSessionPositions: Error fetching positions for event $eventId: $e');
//       CustomWidgets.errorSnackBar(content: "Failed to fetch session positions");
//     } finally {
//       // sessionPositions.refresh();
//       recalculate();
//       update();
//       if (!hideLoader) CustomWidgets.hideLoader();
//     }
//   }

//   hitGetAssignedContractorsForEventApi(eventIds) async {
//     await DioClient()
//         .get(
//             "${ApiUrls.getAssignedContractorsForEvent}?eventId=${eventIds.toString()}")
//         .then((value) async {
//       isLoading.value = false;
//       if (value != null) {
//         var response = SingleResponse<AssignedContractors>.fromJson(
//           value.data,
//           (json) => AssignedContractors.fromJson(json),
//         );
//         if (response.success ?? false) {
//           assignedContractor.value = response.data!;
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       }
//     });
//   }

//   hitGetAssignedByApi() async {
//     try {
//       await DioClient().get(ApiUrls.getAllUsers).then((value) async {
//         isLoading.value = false;
//         if (value != null) {
//           if (value.data is List) {
//             // Ensure the response is a List
//             assignedBy.value = (value.data as List)
//                 .map((json) => SearchUserModel.fromJson(json))
//                 .toList();
//             log("Assigned Users: ${assignedBy.value}");
//           } else {
//             log("Unexpected response format: ${value.data}");
//             CustomWidgets.errorSnackBar(content: "Invalid response format");
//           }
//         }
//       });
//     } catch (e) {
//       log("Error $e");
//     }
//   }

//   hitGetNewRequestEstimateCommentApi() async {
//     await DioClient()
//         .get("${ApiUrls.getEstimateComments}/${eventId.value}")
//         .then((value) {
//       if (value != null) {
//         var response = SingleResponse<EstimateComment>.fromJson(
//           value.data,
//           (json) => EstimateComment.fromJson(json),
//         );
//         newRequestEstimateCommentModel.value =
//             response.data?.estimateChat ?? [];
//       }
//     });
//   }

//   hitAddNewEstimateCommentApi() async {
//     if (commentTextController.value.text.isEmpty) {
//       CustomWidgets.errorSnackBar(content: "Please enter comment");
//       return;
//     }

//     UserModel userModel = Get.find<Storage>().restoreUserData();

//     var formData = {
//       "estimateChat": [
//         {
//           "comment": commentTextController.value.text,
//           "name": userModel.firstName,
//           "adminId": "",
//           "clientId": userModel.id
//         }
//       ]
//     };

//     await DioClient()
//         .put("${ApiUrls.addEstimateComment}/${eventId.value}", formData)
//         .then((value) {
//       if (value != null) {
//         var response = SingleResponse<UserModel>.fromJson(
//           value.data,
//           (json) => UserModel.fromJson(json),
//         );
//         if (response.success ?? false) {
//           commentTextController.value.clear();
//           hitGetNewRequestEstimateCommentApi();
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       }
//     });
//   }

//   hitGetEventDetailApi() async {
//     WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
//       isLoading.value = true;
//     });

//     UserModel userModel = Get.find<Storage>().restoreUserData();

//     await DioClient()
//         .get(
//             "${ApiUrls.getEventInformation}/${int.parse(eventId.value.toString())}")
//         .then((value) {
//       isLoading.value = false;
//       if (value != null) {
//         var response = SingleResponse<NewRequestDetailModel>.fromJson(
//           value.data,
//           (json) => NewRequestDetailModel.fromJson(json),
//         );
//         if (response.success ?? false) {
//           newRequestDetailModel.value =
//               response.data ?? NewRequestDetailModel();
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       }
//     });
//   }

//   hitGetEventLogsApi() async {
//     await DioClient()
//         .get("${ApiUrls.getTenLogsOfSpecificUser}?eventId=${eventId.value}")
//         .then((value) {
//       if (value != null) {
//         var response = ListResponse<EventLogsModel>.fromJson(
//             value.data, (json) => EventLogsModel.fromJson(json));
//         eventLogsList.value = response.data ?? [];
//         // sort the list by activity time
//         eventLogsList.sort((a, b) {
//           return b.activityTime?.compareTo(a.activityTime ?? '') ?? 0;
//         });
//       }
//     });
//   }

//   hitGetActionRequiredEventLogsApi() async {
//     WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
//       actionRequiredEventLogsList.clear();

//       CustomWidgets.showLoader();
//     });
//     await DioClient()
//         .get("${ApiUrls.getLogsOfSpecificEvent}/${eventId.value}")
//         .then((value) {
//       CustomWidgets.hideLoader();
//       if (value != null) {
//         var response = SingleResponse<EventLogsData>.fromJson(
//             value.data, (json) => EventLogsData.fromJson(json));
//         actionRequiredEventLogsList.value = response.data?.logsData ?? [];
//         actionRequiredEventLogsList.sort((a, b) {
//           return b.activityTime?.compareTo(a.activityTime ?? '') ?? 0;
//         });
//         // requestLogsList.value = response.data?.logsData ?? [];
//       }
//     });
//   }

//   hitGetEventDropDownLogsApi() async {
//     WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
//       CustomWidgets.showLoader();
//     });
//     await DioClient().get(ApiUrls.getAllEventsOfClient).then((value) {
//       Get.back();
//       if (value != null) {
//         var response = SingleResponse<EventEstimateModel>.fromJson(
//           value.data,
//           (json) => EventEstimateModel.fromJson(json),
//         );
//         if (response.success ?? false) {
//           allEventsOfClient.value = response.data?.events ?? [];
//         } else {
//           // CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       }
//     });
//   }

//   hitGetRequestLogsApi(eventValue) async {
//     WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
//       CustomWidgets.showLoader();
//     });
//     //ApiUrls.getLatestLogsOfEvent
//     await DioClient()
//         .get("${ApiUrls.getLogsOfSpecificEvent}/$eventValue")
//         .then((value) {
//       CustomWidgets.hideLoader();
//       if (value != null) {
//         var response = SingleResponse<EventLogsData>.fromJson(
//             value.data, (json) => EventLogsData.fromJson(json));
//         if (response.success ?? false) {
//           requestLogsList.value = response.data?.logsData ?? [];
//         } else {
//           // CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       }
//     });
//   }

//   /// Get Specific Session event data
//   hitGetSpecificEventApi() async {
//     WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
//       CustomWidgets.showLoader();
//     });

//     UserModel userModel = Get.find<Storage>().restoreUserData();

//     await DioClient()
//         .get("${ApiUrls.getSpecificSessionPositions}/${sessionId.toString()}")
//         .then((value) {
//       CustomWidgets.hideLoader();
//       if (value != null) {
//         var response = SingleResponse<SpecificPosition>.fromJson(
//           value.data,
//           (json) => SpecificPosition.fromJson(json),
//         );
//         if (response.success ?? false) {
//           eventName.value = response.data?.eventName ?? "";
//           sessionName.value = response.data?.sessionName ?? "";
//           eventTimeZone.value = response.data?.eventTimeZone ?? "";
//           sessionId.value = response.data?.sessionId ?? "";
//           specificPosition.value = response.data?.positionData ?? [];
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       }
//     });
//   }

//   hitGetSpecificEventApi2({hideLoader = false, sessionList}) async {
//     if (!hideLoader) {
//       CustomWidgets.showLoader();
//     }
//     UserModel userModel = Get.find<Storage>().restoreUserData();
//     await DioClient()
//         .get(
//             "${ApiUrls.getSpecificSessionPositions}/${sessionList ?? sessionId.value}")
//         .then((value) {
//       if (!hideLoader) {
//         CustomWidgets.hideLoader();
//       }
//       if (value != null) {
//         var response = SingleResponse<SpecificPosition>.fromJson(
//           value.data,
//           (json) => SpecificPosition.fromJson(json),
//         );
//         if (response.success ?? false) {
//           specificPosition.value = response.data?.positionData ?? [];
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       }
//     });
//   }

//   hitGetClientsUser({dynamic Id = ''}) async {
//     WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
//       CustomWidgets.showLoader();
//     });
//     await DioClient().get("${ApiUrls.getClient}/${Id}").then((value) {
//       Get.back();
//       if (value != null) {
//         var response = SingleResponse<UserData>.fromJson(
//           value.data,
//           (json) => UserData.fromJson(json),
//         );
//         if (response.success ?? false) {
//           getAllClientsModel.value = response.data ?? UserData();
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       }
//     });
//   }

//   Future<void> hitApprovedApi() async {
//     WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
//       if (WidgetsBinding.instance.framesEnabled) {
//         CustomWidgets.showLoader();
//       }
//     });
//     await DioClient().patch(
//       "${ApiUrls.clientApproveEvent}/${eventId.value}",
//       {},
//     ).then((value) async {
//       CustomWidgets.hideLoader();
//       if (value != null && value.statusCode == 200) {
//         await hitApproveRevisedEstimateApi(id: submittedEstimateData.value.id);

//         // Get.offAllNamed(Routes.clientMainScreen, arguments: {"tabIndex": 2});
//       }
//     });
//   }

//   Future<void> hitRevisedAPi(
//       {String? id, configurationId, config, eventId}) async {
//     await hitClientApprovedApi();
//     await hitApproveRevisedEstimateApi(
//         id: id,
//         configurationId: configurationId,
//         config: config,
//         eventId: eventId);
//   }

//   Future<void> hitApproveRevisedEstimateApi(
//       {String? id, configurationId, config, eventId, actionTab = false}) async {
//     WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
//       if (WidgetsBinding.instance.framesEnabled) {
//         CustomWidgets.showLoader();
//       }
//     });
//     await DioClient().patch(
//       "${ApiUrls.approveRevisedEstimate}?Id=$id",
//       {},
//     ).then((value) async {
//       CustomWidgets.hideLoader();

//       if (value != null && value.statusCode == 200) {
//         UserModel userModel = Get.find<Storage>().restoreUserData();
//         if (actionTab != true) {
//           await Get.find<ClientConfigController>()
//               .updateConfiguredEstimateSubmission(
//             config: config,
//             eventId: eventId,
//             configurationId: configurationId,
//           );
//         }

//         await hitGetSubmittedEstimateApi(
//             eventId: submittedEstimateData.value.eventId ?? "",
//             hideLoader: true);
//         await hitGetClientActionRequiredApi(userModel?.id ?? "",
//             hideLoader: true);

//         await DioClient().put(
//             "${ApiUrls.addLog}/${submittedEstimateData.value.eventId ?? ""}", {
//           "actionById": userModel.id,
//           "description": ((userModel.firstName != null &&
//                       userModel.firstName!.isNotEmpty) ||
//                   (userModel.lastName != null &&
//                       userModel.lastName!.isNotEmpty))
//               ? "${userModel.firstName ?? ''} ${userModel.lastName ?? ''} approved the revised estimate"
//               : "${userModel.name ?? ''} approved the revised estimate",
//         }).then((value) {
//           // Handle log creation response if needed
//           CustomWidgets.hideLoader();
//         });
//         // hitGetEventsApi();
//         CustomWidgets.hideLoader();
//       }
//     });
//   }

//   Future<void> hitClientApprovedApi() async {
//     // CustomWidgets.showLoader();
//     await DioClient().patch(
//       "${ApiUrls.clientApproveEvent}/${submittedEstimateData.value.eventId ?? ""}",
//       {},
//     ).then((value) async {
//       // CustomWidgets.hideLoader();
//       // if (value != null && value.statusCode == 200) {
//       //   Get.offAllNamed(Routes.clientMainScreen, arguments: {"tabIndex": 2});
//       // }
//     });
//   }

//   RxInt totalPositions = 0.obs;
//   // Global loader counter to track active API calls
//   int _loaderCount = 0;

// // Helper to manage loader visibility
//   void _updateLoader() {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (_loaderCount > 0) {
//         log('Showing loader: $_loaderCount active calls');
//         CustomWidgets.showLoader();
//       } else {
//         log('Hiding loader: No active calls');
//         CustomWidgets.hideLoader();
//       }
//     });
//   }

// // Increment loader counter
//   void _startLoading() {
//     _loaderCount++;
//     _updateLoader();
//   }

// // Decrement loader counter
//   void _stopLoading() {
//     _loaderCount--;
//     if (_loaderCount < 0) _loaderCount = 0; // Prevent negative count
//     _updateLoader();
//   }

//   Future<void> hitGetSessionApprovedEstimatePositions(String sessionId,
//       {bool hideLoader = false}) async {
//     if (!hideLoader) _startLoading();
//     await DioClient()
//         .get("${ApiUrls.getSessionPositionsV3}/$sessionId")
//         .timeout(Duration(seconds: 30))
//         .then((value) async {
//       log('hitGetSessionApprovedEstimatePositions: API response received for session $sessionId'); // Debug log
//       if (!hideLoader) _stopLoading();

//       if (value != null && value.statusCode == 200) {
//         var response = SingleResponse<RequestPositionData>.fromJson(
//           value.data,
//           (json) => RequestPositionData.fromJson(json),
//         );

//         if (response.success ?? false) {
//           log('hitGetSessionApprovedEstimatePositions: Positions fetched for session $sessionId'); // Debug log
//           addPositionsToSession(
//               sessionId: sessionId, positions: response.data?.positions!);
//           sessionPositions.refresh();
//           eventTimezone.value = response.eventTimezone ?? "UTC";
//           update();
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       } else {
//         //CustomWidgets.errorSnackBar(content: "Something went wrong");
//       }
//     }).catchError((e) {
//       log('hitGetSessionApprovedEstimatePositions: Error for session $sessionId: $e'); // Debug log
//       if (!hideLoader) _stopLoading();
//     });
//   }

//   void addPositionsToSession(
//       {required String sessionId, List<PositionsDetails>? positions}) {
//     // log('Adding positions for session: $sessionId, Positions: $positions');

//     if (positions != null && positions.isNotEmpty) {
//       // If this sessionId does not exist in the map, initialize it
//       if (!sessionPositions.containsKey(sessionId)) {
//         sessionPositions[sessionId] = [];
//       }

//       // Get the existing positions for the session
//       List<PositionsDetails> existingPositions = sessionPositions[sessionId]!;

//       // Add new positions to the existing list without duplicates
//       for (var position in positions) {
//         // Check if the position already exists based on a unique identifier
//         if (!existingPositions
//             .any((existingPosition) => existingPosition.sId == position.sId)) {
//           existingPositions.add(position);
//         }
//       }

//       // log(
//       //     'Current positions for session $sessionId: ${sessionPositions[sessionId]}');
//     }
//   }

//   Future<void> hitGetSessionPositions(String sessionId) async {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       CustomWidgets.showLoader();
//     });
//     await DioClient()
//         .get("${ApiUrls.getSessionPositionsV3}/$sessionId")
//         .then((value) async {
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         CustomWidgets.hideLoader();
//       });
//       if (value != null && value.statusCode == 200) {
//         var response = SingleResponse<RequestPositionData>.fromJson(
//           value.data,
//           (json) => RequestPositionData.fromJson(json),
//         );

//         if (response.success ?? false) {
//           newRequestPositionDetailsList.clear();
//           eventTimezone.value = response.eventTimezone ?? "UTC";
//           newRequestPositionDetailsList.value = response.data?.positions ?? [];
//           sortPositionsByDate();
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       } else {
//         //CustomWidgets.errorSnackBar(content: "Something went wrong");
//       }
//     });
//   }

//   void sortPositionsByDate() {
//     newRequestPositionDetailsList.sort((a, b) {
//       final aDate = a.startDate;
//       final bDate = b.startDate;
//       if (aDate == null && bDate == null) return 0;
//       if (aDate == null) return 1; // Nulls come after non-nulls
//       if (bDate == null) return -1; // Non-nulls come first
//       return aDate.compareTo(bDate);
//     });
//   }

//   Future<void> hitGetAllSessionPositions(String eventId) async {
//     CustomWidgets.showLoader();
//     await DioClient()
//         .get("${ApiUrls.getAllPositionOfEvent}?eventId=$eventId")
//         .then((value) async {
//       CustomWidgets.hideLoader();
//       if (value != null && value.statusCode == 200) {
//         var response = ListResponse<PositionsDetails>.fromJson(
//           value.data,
//           (json) => PositionsDetails.fromJson(json),
//         );
//         if (response.success ?? false) {
//           newRequestPositionDetailsList.clear();
//           newRequestPositionDetailsList.value = response.data ?? [];
//           sortPositionsByDate();
//           // Get.back();
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       } else {
//         //CustomWidgets.errorSnackBar(content: "Something went wrong");
//       }
//     });
//   }

//   hitsendGenerateSowForEventApi({eventId}) async {
//     CustomWidgets.showLoader();

//     final eventDetails = newRequestDetailModel.value.eventData!;
//     final terms = eventDetails.terms!;
//     final eventTimeZone = eventDetails.eventTimeZone!;
//     final sessionData = newRequestDetailModel.value.sessionData;

//     List<Map<String, dynamic>> payloadPositions = [];
//     payloadPositions.clear();
//     for (var session in sessionData!) {
//       if (sessionPositions[session.sId!] != null) {
//         final sessionId = session.sId!;
//         final positions = sessionPositions[sessionId] ?? [];

//         for (var model in positions) {
//           // Check if the model has an assigned contractor
//           var contractorId = model.assignedContractor ?? "";
//           if (contractorId.isNotEmpty) {
//             // Calculate rate from model
//             num rate = model.updatedContractorRate ??
//                 model.positionData?.contractorRate ??
//                 0.0;
//             double hours = 0;
//             double overT = 0;
//             double overF = 0;
//             bool afterFullTime = true;
//             double totalBreakHours = 0;

//             // Calculate Break 1 duration
//             DateTime? break1 = DateTime.tryParse(model.firstBreak ?? "");
//             DateTime? break1In =
//                 DateTime.tryParse(model.afterFirstBreakIn ?? "");
//             if (break1 != null && break1In != null) {
//               final difference =
//                   break1In.difference(break1).inMilliseconds.abs();
//               totalBreakHours += difference / (1000 * 60 * 60);
//             }

//             // Calculate Break 2 duration
//             DateTime? break2 = DateTime.tryParse(model.secondBreak ?? "");
//             DateTime? break2In =
//                 DateTime.tryParse(model.afterSecondBreakIn ?? "");
//             if (break2 != null && break2In != null) {
//               final difference =
//                   break2In.difference(break2).inMilliseconds.abs();
//               totalBreakHours += difference / (1000 * 60 * 60);
//             }

//             // Calculate hours from timeIn and timeOut
//             if (model.timeIn == "TBD" && model.timeOut == "TBD") {
//               hours = model.numberOfHours?.toDouble() ?? 0;
//             } else {
//               String localTimeIn = CustomWidgets.utcToTimezoneDateAndTime(
//                   model.timeIn!, eventTimeZone);
//               String localTimeOut = CustomWidgets.utcToTimezoneDateAndTime(
//                   model.timeOut!, eventTimeZone);

//               final timeDiffData = Calculator.calculateTimeDiffNew(
//                 localTimeIn,
//                 localTimeOut,
//                 model.selectOption ?? "",
//                 terms: terms,
//               );

//               hours = (timeDiffData['timeDiff'] ?? 0) - totalBreakHours;
//               overT = timeDiffData['overtime'] ?? 0;
//               overF = timeDiffData['overtimeHalfDay'] ?? 0;
//               afterFullTime = timeDiffData['afterFullTime'] ?? true;
//             }

//             // Calculate totalSowAmount
//             double estimate = Calculator.calcEstimate(
//               terms,
//               rate.toDouble(),
//               hours,
//               afterFullTime: afterFullTime,
//               overT: overT,
//               overtimeForHalfDay: overF,
//               position: model,
//             );

//             var contractorId = model.assignedContractor ?? "";
//             if (contractorId.isNotEmpty) {
//               payloadPositions.add({
//                 "contractorId": model.assignedContractor,
//                 "id": model.sId,
//                 "totalSowAmount": estimate.toStringAsFixed(2),
//               });
//             }
//           }
//         }
//       }
//     }
//     log("Payload Positions: $payloadPositions");

//     await DioClient().put(
//       "${ApiUrls.sendGenerateSowForEvent}?eventId=$eventId",
//       {"positions": payloadPositions},
//     ).then((value) async {
//       Get.back();
//       if (value != null) {
//         if (value.data['success'] == true) {
//           CustomWidgets.successSnackBar(content: "Sow Generated successfully.");
//           // WidgetsBinding.instance.addPostFrameCallback((_) {
//           // hitGetActionRequiredDetailApi(eventId, isEventsTab: true);
//           // Get.back();
//           // });
//           // hitGetActionRequiredDetailApi(eventId).then((value) {
//           //   Get.back();
//           // });
//         }
//       }
//     });
//   }

//   var getAllAdminClientList = <UserData>[].obs;
//   var getAllAdminClientSearchList = <UserData>[].obs;
//   var getAllAdminClientListSearchEnable = false.obs;
//   var getAllClientsModel = UserData().obs;

//   // Add these variables
//   RxMap<String, List<PositionsDetails>> filteredSessionPositions =
//       <String, List<PositionsDetails>>{}.obs;
//   RxMap<String, List<TextEditingController>> appliedRateControllers =
//       <String, List<TextEditingController>>{}.obs;
//   RxMap<String, List<bool>> expandedList = <String, List<bool>>{}.obs;

//   // Initialize controllers and expanded list
//   void initializeControllers(
//       String sessionId, List<PositionsDetails> positions) {
//     appliedRateControllers[sessionId] = positions.map((position) {
//       return TextEditingController(
//         text: position.estimateAppliedRate != 0 &&
//                 position.estimateAppliedRate != null
//             ? position.estimateAppliedRate?.toString()
//             : position.positionData?.defaultRate?.toString(),
//       );
//     }).toList();
//     expandedList[sessionId] = List.filled(positions.length, false);
//   }

//   void updateFilteredPositions(String sessionId) {
//     List<PositionsDetails> positions = sessionPositions[sessionId] ?? [];
//     bool isCrewLeadIncluded = false; // Track if Crew Lead has been included

//     // Filter positions
//     filteredSessionPositions[sessionId] = positions.where((position) {
//       // Include Crew Lead only once across all sessions
//       // if (position.positionName == "Crew Lead" ||
//       //     position.positionName == "Crew Steward") {
//       //   if (isCrewLeadIncluded) {
//       //     return false; // Skip if Crew Lead has already been included
//       //   } else {
//       //     isCrewLeadIncluded = true; // Mark Crew Lead as included
//       //     return true;
//       //   }
//       // }

//       // // Include all positions for the first session if isAutoAddedCrew is true
//       // if (position.isAutoAddedCrew ?? false) {
//       //   return sessionId ==
//       //       newRequestDetailModel.value.sessionData?.reversed.first.sId;
//       // }

//       // // Include all other positions
//       return true;
//     }).toList()
//       ..sort((a, b) {
//         // Sort by start date
//         int dateComparison = (a.startDate ?? '').compareTo(b.startDate ?? '');
//         if (dateComparison != 0) return dateComparison;

//         // Priority positions
//         List<String> priorityPositions = ["Crew Lead", "Crew Steward"];
//         bool aIsPriority = priorityPositions.contains(a.positionName);
//         bool bIsPriority = priorityPositions.contains(b.positionName);

//         // Prioritize Crew Lead and Crew Steward
//         if (aIsPriority && !bIsPriority) return -1; // a comes first
//         if (!aIsPriority && bIsPriority) return 1; // b comes first

//         // If both are priority or neither, sort by position name
//         return (a.positionName ?? '').compareTo(b.positionName ?? '');
//       });

//     // Debugging: log filtered positions
//     // log("Filtered Positions for Session $sessionId:");
//     // filteredSessionPositions[sessionId]?.forEach((position) {
//     //   log("Position: ${position.positionName}, isAutoAddedCrew: ${position.isAutoAddedCrew}, startDate: ${position.startDate}");
//     // });
//   }

//   // Dispose controllers for a session
//   void disposeControllers(String sessionId) {
//     appliedRateControllers[sessionId]
//         ?.forEach((controller) => controller.dispose());
//     appliedRateControllers.remove(sessionId);
//     expandedList.remove(sessionId);
//   }

//   // Initialize controllers and expanded list lazily
//   void ensureControllersInitialized(
//       String sessionId, List<PositionsDetails> positions) {
//     if (!appliedRateControllers.containsKey(sessionId)) {
//       appliedRateControllers[sessionId] = positions.map((position) {
//         return TextEditingController(
//           text: position.estimateAppliedRate?.toString() ??
//               position.positionData?.defaultRate?.toString(),
//         );
//       }).toList();
//     }

//     if (!expandedList.containsKey(sessionId)) {
//       expandedList[sessionId] = List.filled(positions.length, false);
//     }
//   }

//   void updateAppliedRateControllers(
//       String sessionId, List<PositionsDetails> updatedPositions) {
//     if (!appliedRateControllers.containsKey(sessionId)) return;

//     final controllers = appliedRateControllers[sessionId];

//     for (int i = 0; i < updatedPositions.length; i++) {
//       final position = updatedPositions[i];
//       if (i < controllers!.length) {
//         final updatedRate = position.estimateAppliedRate != null &&
//                 position.estimateAppliedRate != 0
//             ? position.estimateAppliedRate.toString()
//             : position.positionData?.defaultRate?.toString();

//         if (controllers[i].text != updatedRate) {
//           controllers[i].text = updatedRate ?? '';
//         }
//       }
//     }
//   }

//   @override
//   void onInit() {
//     newRequestScroll.addListener(() {
//       if (newRequestScroll.position.pixels >=
//           newRequestScroll.position.maxScrollExtent - 100) {
//         // Trigger pagination when reaching the end

//         loadMoreNewRequests();
//       }
//     });
//     estimateScroll.addListener(() {
//       if (estimateScroll.position.pixels >=
//           estimateScroll.position.maxScrollExtent - 100) {
//         // Trigger pagination when reaching the end
//         loadMoreEstimates();
//       }
//     });
//     approvedEventsScroll.addListener(() {
//       if (approvedEventsScroll.position.pixels >=
//           approvedEventsScroll.position.maxScrollExtent - 100) {
//         loadMoreApprovedEvents();
//       }
//     });
//     eventSearchScroll.addListener(() {
//       if (eventSearchScroll.position.pixels >=
//           eventSearchScroll.position.maxScrollExtent - 100) {
//         // Trigger pagination when reaching the end
//         loadMoreEvent();
//       }
//     });
//     clientEventSearchScroll.addListener(() {
//       if (clientEventSearchScroll.position.pixels >=
//           clientEventSearchScroll.position.maxScrollExtent - 100) {
//         // Trigger pagination when reaching the end
//         loadClientMoreEvent();
//       }
//     });

//     newRequestClientScroll.addListener(() {
//       if (newRequestClientScroll.position.pixels >=
//           newRequestClientScroll.position.maxScrollExtent - 100) {
//         // Trigger pagination when reaching the end
//         loadMoreNewRequestsClient();
//       }
//     });
//     actionRequiredClientScroll.addListener(() {
//       if (actionRequiredClientScroll.position.pixels >=
//           actionRequiredClientScroll.position.maxScrollExtent - 100) {
//         // Trigger pagination when reaching the end
//         loadMoreActionRequiredClient();
//       }
//     });
//     eventClientScroll.addListener(() {
//       if (eventClientScroll.position.pixels >=
//           eventClientScroll.position.maxScrollExtent - 100) {
//         // Trigger pagination when reaching the end
//         loadMoreEventsClient();
//       }
//     });
//     super.onInit();
//   }

//   @override
//   void onClose() {
//     newRequestScroll.dispose();
//     estimateScroll.dispose();
//     approvedEventsScroll.dispose();
//     eventSearchScroll.dispose();
//     clientEventSearchScroll.dispose();
//     newRequestClientScroll.dispose();
//     actionRequiredClientScroll.dispose();
//     eventClientScroll.dispose();
//     appliedRateControllers
//         .forEach((_, controllers) => controllers.forEach((c) => c.dispose()));
//     commentTextController.value.dispose();
//     halfdayHoursController.value.dispose();
//     fulldayHoursController.value.dispose();
//     overTimeHoursController.value.dispose();
//     taxNameController.value.dispose();
//     taxController.value.dispose();
//     startDateController.dispose();
//     endDateController.dispose();
//     super.onClose();
//   }
// }
