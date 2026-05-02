import 'dart:collection';
import 'dart:developer';

import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/model/admin_model/admin_user.dart';
import 'package:showphaze/network/model/admin_saved_draft_model.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/network/model/positions_model.dart';
import 'package:showphaze/storage/get_storage.dart';

import '../../../network/client/api_url.dart';
import '../../../network/client/dio_client.dart';
import '../../../network/model/event_info_model.dart';
import '../../../network/model/position_info_data_model.dart';
import '../../../network/model/session_info_model.dart';
import '../../../widgets/custom_widgets.dart';

class BuildYourEventController extends GetxController {
  var pageIndex = 0.obs;

  var sessionIndex = 0.obs;
  var isOverNightShift = false.obs;
  RxBool isCalendarVisible = false.obs;

  var radioOption = (-1).obs;
  var radioOptionEdit = (-1).obs;

  var complexity = "None".obs;
  var complexityEdit = "None".obs;
  var isOverNight = false.obs;
  var addAllDatesofSession = false.obs;

  var isSameAddressAsEvent = true.obs;

  var attire = "".obs;
  var attireEdit = "".obs;

  var isAllSessionEnable = false.obs;
  var isAllPositionEnable = false.obs;
  var isPositionSelected = false.obs;
  var isPreviewEventEnable = false.obs;

  var testingValue = false.obs;

  var positionsSelection = <PositionsDetails>[].obs;
  RxList positionsSelectionCreatEvent = <PositionInfoDataModel>[].obs;

  var eventId = "".obs;
  var contactInfoModel = ContactInformationId().obs;

  var eventInfoModel = EventInfoModel().obs;
  var savedEventInfoModel = SavedDraftModel().obs;

  var sessionInfoModel = SessionInfoModel().obs;

  var sessionsList = <SessionInfoModel>[].obs;

  var positionDataList = <PositionInfoDataModel>[].obs;

  var sessionPointOfContactList = <Map<String, dynamic>>[].obs;

  void addSessionPointOfContact(String? name, String? phone) {
    if (name == null || name.trim().isEmpty) {
      log('Invalid input: Name or phone is empty/null');
      return;
    }

    bool exists =
        sessionPointOfContactList.any((contact) => contact['name'] == name);

    if (!exists) {
      sessionPointOfContactList.add({
        'name': name,
        'phone': phone,
      });
    }
  }

  void sortPositionsByDate() {
    positionDataList.sort((a, b) {
      final aDate = a.startDate;
      final bDate = b.startDate;
      if (aDate == null && bDate == null) return 0;
      if (aDate == null) return 1; // Nulls come after non-nulls
      if (bDate == null) return -1; // Non-nulls come first
      return aDate.compareTo(bDate);
    });
  }

  Map<String, List<PositionInfoDataModel>> groupByDate(
      List<PositionInfoDataModel> positionDataList) {
    final Map<String, List<PositionInfoDataModel>> groupedMap = {};

    // First, group by date (same as before)
    for (var model in positionDataList) {
      String startDate = model.startDate ?? "";

      if (!groupedMap.containsKey(startDate)) {
        groupedMap[startDate] = [];
      }

      groupedMap[startDate]?.add(model);
    }

    // Sort each date group by name
    groupedMap.forEach((date, models) {
      models.sort((a, b) {
        // Handle null names by treating them as empty strings
        String nameA = a.positionName?.toLowerCase() ?? "";
        String nameB = b.positionName?.toLowerCase() ?? "";
        return nameA.compareTo(nameB);
      });
    });

    // If you also want to sort the map keys (dates) chronologically
    // Note: This depends on your date format - you might need to parse dates first
    final sortedMap = SplayTreeMap<String, List<PositionInfoDataModel>>.from(
      groupedMap,
      (a, b) => a.compareTo(b), // Simple string comparison - adjust if needed
    );

    return sortedMap;
  }

  var lat = "0.0".obs;
  var long = "0.0".obs;
  var place = const Placemark().obs;

  var getAllAdminClientSearchList = <UserData>[].obs;
  var getAllAdminClientList = <UserData>[].obs;

  var positionData = Positions(positionName: "").obs;
  final RxList<Positions> selectedPositions =
      <Positions>[].obs; // Store selected positions

  var isTBDEnable = false.obs;
  var isPickTimeEnable = true.obs;
  var isTBDEnables1 = <bool>[].obs;
  var isPickTimeEnables1 = <bool>[].obs;
  var isAdditionalTBDEnables1 = <bool>[].obs;
  var isAdditionalPickTimeEnables1 = <bool>[].obs;
  var isTBDEnables = <bool>[].obs;
  var isPickTimeEnables = <bool>[].obs;
  // void initializeFields(int length) {
  //   isTBDEnables1.assignAll(List.generate(length, (index) => false));
  //   isPickTimeEnables1.assignAll(List.generate(length, (index) => true));
  // }

  var selectedDates = <DateTime>[].obs;
  bool showRange = false;
  DateTime? rangeStart;
  DateTime? rangeEnd;

  void addDate(DateTime date) {
    if (!selectedDates.contains(date)) {
      selectedDates.add(date);
    }
  }

  bool areAllSessionDatesSelected(String sessionStart, String sessionEnd) {
    // final sessionStart = sessionInfoModel.value.sessionStart;
    // final sessionEnd = sessionInfoModel.value.sessionEnd;

    DateTime startDate = DateTime.parse(sessionStart);
    DateTime endDate = DateTime.parse(sessionEnd);

    List<DateTime> allSessionDates = [];
    DateTime currentDate = startDate;
    while (currentDate.isBefore(endDate) ||
        currentDate.isAtSameMomentAs(endDate)) {
      allSessionDates.add(currentDate);
      currentDate = currentDate.add(const Duration(days: 1));
    }

    for (DateTime date in allSessionDates) {
      bool isDateSelected = selectedDates.any((selectedDate) =>
          selectedDate.year == date.year &&
          selectedDate.month == date.month &&
          selectedDate.day == date.day);
      if (!isDateSelected) return false;
    }
    return true;
  }

  void removeDate(DateTime date, {required sessionStart, required sessionEnd}) {
    selectedDates.remove(date);
    if (addAllDatesofSession.value == true) {
      if (!areAllSessionDatesSelected(sessionStart, sessionEnd)) {
        addAllDatesofSession.value = false;
      }
    }
    selectedDates.refresh();
  }

  String getFormattedDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  void clearData() {
    eventInfoModel.value = EventInfoModel();
    contactInfoModel.value = ContactInformationId();
    sessionInfoModel.value = SessionInfoModel();
    savedEventInfoModel.value = SavedDraftModel();
    sessionsList.value = [];
    positionDataList.value = [];
  }

  Future<void> hitGetSessionsApi({hideLoader = false, String? eventsId}) async {
    if (!hideLoader) {
      CustomWidgets.showLoader();
    }
    final eventInfo = Get.find<Storage>().restoreEventInfo();
    await DioClient()
        .get(
            "${ApiUrls.getSessionsOfSpecificEvent}/${eventsId ?? eventInfoModel.value.sId ?? eventInfo?.sId ?? eventId.value ?? ""}")
        .then((value) {
      if (!hideLoader) {
        CustomWidgets.hideLoader();
      }
      if (value != null) {
        var response = ListResponse<SessionInfoModel>.fromJson(
          value.data,
          (json) => SessionInfoModel.fromJson(json),
        );
        if (response.success ?? false) {
          sessionsList.value = response.data ?? [];
          // positionDataList.clear();

          // for (Position positionData
          //     in (response.data?.session?.position ?? [])) {
          //   buildYourEventController.positionDataList
          //       .addAll(positionData.positionData ?? []);
          //   // Store data in GetStorage
          //   Get.find<Storage>().storePositionInfo(positionData);
          // }
          int index = sessionsList.indexWhere(
              (element) => element.sId == sessionInfoModel.value.sId);
          sessionsList.refresh();
          if (index != -1) {
            sessionInfoModel(sessionsList[index]);
            loadPositionDataFromSession();
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  void loadPositionDataFromSession() {
    positionDataList.clear();
    for (SessionPosition position in sessionInfoModel.value.position ?? []) {
      // Filter out deleted positions
      final validPositions = (position.positionData)
          .where((item) => item.isDeleted != true)
          .toList();
      positionDataList.addAll(validPositions);
    }
    sortPositionsByDate();
    positionDataList.refresh();
  }

  RxBool isLoadingClientSearch = false.obs;

  hitGetAllClientApi({String search = '', bool loadAll = false}) async {
    getAllAdminClientSearchList.clear();

    isLoadingClientSearch.value = true;

    String url = "";

    if (search.isEmpty) {
      url = ApiUrls.getAllClients;
    } else {
      url = "${ApiUrls.getAllClients}?search=$search";
    }
    await DioClient().get(url).then((value) {
      // Get.back();
      if (value != null) {
        var response = ListResponse<UserData>.fromJson(
          value.data,
          (json) => UserData.fromJson(json),
        );
        log("API Response ${response}");
        if (response.success ?? false) {
          if (search.isEmpty) {
            getAllAdminClientList.value = response.data ?? [];
          } else {
            getAllAdminClientSearchList.value = response.data ?? [];
          }

          if (loadAll) {
            getAllAdminClientSearchList.assignAll(getAllAdminClientList);
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    }).whenComplete(() {
      isLoadingClientSearch.value = false;
    });
  }

  void filterClients(String query) {
    if (query.isEmpty) {
      getAllAdminClientSearchList.assignAll(getAllAdminClientList);
    } else {
      getAllAdminClientSearchList.assignAll(
        getAllAdminClientList.where((client) {
          final fullName =
              "${client.firstName} ${client.lastName}".toLowerCase();
          final companyName = client.companyName?.toLowerCase() ?? '';
          final email = client.email?.toLowerCase() ?? '';
          return fullName.contains(query.toLowerCase()) ||
              companyName.contains(query.toLowerCase()) ||
              email.contains(query.toLowerCase());
        }).toList(),
      );
    }
  }

  // @override
  // void dispose() {
  //   eventInfoModel.close();
  //   contactInfoModel.close();
  //   sessionInfoModel.close();
  //   savedEventInfoModel.close();
  //   super.dispose();
  // }
}
