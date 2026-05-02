import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/new_opportunitie_model.dart';
import 'package:showphaze/network/model/opportunity_conflict_model.dart';
import 'package:showphaze/network/model/opportunity_detail_model.dart';
import 'package:showphaze/network/model/pre_book_contractor_model.dart';
import 'package:showphaze/network/model/schedule_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/routes/constants_keys.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class OpportunityController extends GetxController {
  RxInt page = 1.obs;
  RxInt limit = 10.obs;
  RxInt totalPages = 0.obs;
  var selectedDate = DateTime.now().obs;
  var selectedDate2 = DateTime.now().obs;
  var weekDates = "".obs;

  var monthlyList = <EventData>[].obs;
  var weeklyList = <EventData>[].obs;
  final dailyList = <Map<String, dynamic>>[].obs;

  var weekDaysListWithData = <Map<String, dynamic>>[].obs;
  var dailyList2 = <EventData>[].obs;
  // final RxBool isCalendarBuilding = false.obs;

  var newOpportunitiesList = <OpportunitiesEventDataModel>[].obs;
  var opportunitiesDetailList = <OpportunityDetailModel>[].obs;
  var specificPreBookContractorList = <Booking>[].obs;
  var scheduleList = <EventData>[].obs;
  var isAllOpportunityApplied = false.obs;
  final isProfileLoading = true.obs;
  List<Map<String, dynamic>> combinedEventsList = [];

  Future<T> _decodeInBackground<T>(Map<String, dynamic> jsonData,
      T Function(Map<String, dynamic>) fromJson) async {
    return await compute(fromJson, jsonData);
  }

  Future<void> getPendingAppliedOpportunitiesApi(
      {String? eventName, bool showLoader = true}) async {
    String url = ApiUrls.getPendingAppliedOpportunities;
    url = eventName != null
        ? "$url?eventName=$eventName"
        : "$url?page=${page.value}&limit=${limit.value}";

    try {
      final value = await DioClient().get(url);
      if (value != null && value.statusCode == 200) {
        final response = await _decodeInBackground(
          value.data,
          (json) => ListResponse<OpportunitiesEventDataModel>.fromJson(
            json,
            (innerJson) => OpportunitiesEventDataModel.fromJson(innerJson),
          ),
        );
        if (response.success ?? false) {
          if (eventName != null) {
            if (page.value == 1) {
              newOpportunitiesList.clear();
            }
            newOpportunitiesList.value = response.data ?? [];
          } else {
            if (page.value == 1) {
              newOpportunitiesList.clear();
            }
            newOpportunitiesList.addAll(response.data ?? []);
          }
          update();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    } catch (e) {
      debugPrint("Error in getPendingAppliedOpportunitiesApi: $e");
    }
  }

  final userModel = Get.find<Storage>().restoreUserData();

  Future<void> updateUserProfile() async {
    // isProfileLoading.value = true;
    // if (showLoader) CustomWidgets.showLoader();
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
    } finally {
      // isProfileLoading.value = false;
      // if (showLoader) CustomWidgets.hideLoader();
    }
  }

  Future<void> getSpecificPreBookContractorApi({bool showLoader = true}) async {
    try {
      final value = await DioClient().get(
          "${ApiUrls.getSpecificPreBookContractors}?contractorId=${userModel.id}");
      if (value != null && value.statusCode == 200) {
        final response = await _decodeInBackground(
          value.data,
          (json) => ListResponse<Booking>.fromJson(
            json,
            (innerJson) => Booking.fromJson(innerJson),
          ),
        );
        if (response.success ?? false) {
          specificPreBookContractorList.value = response.data ?? [];
          update();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    } catch (e) {
      debugPrint("Error in getSpecificPreBookContractorApi: $e");
    }
  }

  void getOpportunitiesDetailApi(
      {required String eventId, required String sessionId}) async {
    CustomWidgets.showLoader();

    await DioClient()
        .get(
            "${ApiUrls.getMulPendingAppliedOpportunities}?sessionId=$sessionId&eventId=$eventId")
        .then((value) async {
      CustomWidgets.hideLoader();
      // Get.back();
      if (value != null && value.statusCode == 200) {
        var response = ListResponse<OpportunityDetailModel>.fromJson(
          value.data,
          (json) => OpportunityDetailModel.fromJson(json),
        );
        if (response.success ?? false) {
          opportunitiesDetailList.value = response.data ?? [];
          update();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      } else {
        //CustomWidgets.errorSnackBar(content: "Something went wrong");
      }
    });
  }

  Future<void> hitOpportunitiesScheduleApi({bool showLoader = true}) async {
    try {
      final value =
          await DioClient().get(ApiUrls.getPositionsOfAssignedContractor);
      if (value != null) {
        final response = await _decodeInBackground(
            value.data,
            (json) => SingleResponse<ScheduleModel>.fromJson(
                json, (innerJson) => ScheduleModel.fromJson(innerJson)));
        if (response.data != null) {
          scheduleList.value = response.data?.eventData ?? [];
          update();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    } catch (e) {
      debugPrint("Error in hitOpportunitiesScheduleApi: $e");
    }
  }

  void fetchCombinedOpportunities() async {
    try {
      await getPendingAppliedOpportunitiesApi();
      await hitOpportunitiesScheduleApi();

      // Combine data from both lists
      combinedEventsList.clear();

      // Process new opportunities list
      // combinedEventsList.addAll(newOpportunitiesList.map((event) {
      //   return {
      //     'eventName': event.eventName ?? '',
      //     'startDates': event.positions?.map((position) => position.startDate).where((date) => date != null).toList() ?? [],
      //   };
      // }).toList());
      //
      // // Process schedule list
      // combinedEventsList.addAll(scheduleList.map((event) {
      //   return {
      //     'eventName': event.eventName ?? '',
      //     'startDates': [event.startDate], // Wrap single dates in a list for consistency
      //   };
      // }).toList());

      // log("combinedEventsList $combinedEventsList");
      update();
    } catch (e) {
      log("Error: $e");
    }
  }

  final Dio dio = Dio();

  void hitUpdateOpportunityResponseApi({
    required bool isApproved,
    required String positionId,
    required String sessionId,
    required String opportunityId,
    required String eventId,
  }) async {
    String token = Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";
    var map = {
      "response": isApproved ? "applied" : "declined",
    };

    // Show loader while the API call is in progress
    CustomWidgets.showLoader();

    try {
      final response = await dio.patch(
        "${ApiUrls.updateOpportunityResponseV3}?positionId=$positionId&sessionId=$sessionId&Id=$opportunityId",
        data: map,
        options: Options(
          headers: {'Accept': "application/json", 'Authorization': token},
        ),
      );
      CustomWidgets.hideLoader();
      // Get.back(); // Close the loader

      if (response.data["success"] ?? false) {
        WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
          CustomWidgets.successSnackBar(content: response.data["message"]);
          Get.back();
          Future.delayed(const Duration(seconds: 1));
          getOpportunitiesDetailApi(sessionId: sessionId, eventId: eventId);
        });
      } else {
        // Handle conflicts if present
        var conflictsRaw = response.data["scheduledConflictContractors"] ?? [];
        if (conflictsRaw.isNotEmpty) {
          CustomAlertDialog.showAlertDialog(
            onTap: () {
              Get.back(); // Close the dialog
              hitAcceptOpportunityAnyway(
                opportunityId: opportunityId,
                positionId: positionId,
                eventId: eventId,
                sessionId: sessionId,
                isApproved: isApproved,
              );
            },
            subTitle: "You have a schedule conflict with this opportunity!",
            title: "Conflict Alert",
            btnText: "Accept Anyway",
          );
        } else {
          CustomWidgets.errorSnackBar(
              content: response.data["message"] ?? "An error occurred.");
        }
      }
    } catch (e) {
      Get.back(); // Close the loader
      if (e is DioException) {
        if (e.response?.statusCode == 400) {
          final data = e.response?.data;
          var conflictsRaw = data["scheduledConflictContractors"] ?? [];
          if (conflictsRaw.isNotEmpty) {
            var conflicts = (conflictsRaw as List<dynamic>)
                .map((conflict) => OpportunityConflict.fromJson(conflict))
                .toList();

            // Show conflict alert dialog
            CustomAlertDialog.showAlertDialog(
              onTap: () {
                Get.back(); // Close the dialog
                hitAcceptOpportunityAnyway(
                  opportunityId: opportunityId,
                  positionId: positionId,
                  eventId: eventId,
                  sessionId: sessionId,
                  isApproved: isApproved,
                );
              },
              subTitle: "You have a schedule conflict with this opportunity!",
              title: "Conflict Alert",
              btnText: "Accept Anyway",
            );
          } else {
            CustomWidgets.errorSnackBar(
                content: data["message"] ?? "An error occurred.");
          }
        } else {
          CustomWidgets.errorSnackBar(content: "Unexpected error occurred.");
        }
      } else {
        //CustomWidgets.errorSnackBar(content: "Something went wrong.");
      }
    }
  }

  void hitUpdateMulOpportunitiesResponseAPI({
    required bool isApproved,
    required String eventId,
    required String sessionId,
  }) async {
    var map = {
      "response": isApproved ? "applied" : "declined",
    };

    // Show loader while API is processing
    CustomWidgets.showLoader();

    await DioClient()
        .patch(
      "${ApiUrls.updateMulOpportunitiesResponse}?eventId=$eventId&sessionId=$sessionId",
      map,
    )
        .then((value) {
      CustomWidgets.hideLoader();
      // Get.back(); // Remove loader
      if (value != null) {
        if (value.data["success"] ?? false) {
          var conflictsRaw = value.data["scheduledConflictContractors"] ?? [];
          if (conflictsRaw.isNotEmpty) {
            var conflicts = (conflictsRaw as List<dynamic>)
                .map((conflict) => OpportunityConflict.fromJson(conflict))
                .toList();
            CustomAlertDialog.showOpportunityAcceptConflictAlert(
              conflicts,
              () {
                Get.back(); // Close the dialog
                hitAcceptOpportunityAnywayMulPosition(
                  eventId: eventId,
                  sessionId: sessionId,
                  isApproved: isApproved,
                );
              },
            );
          } else {
            WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
              getOpportunitiesDetailApi(sessionId: sessionId, eventId: eventId);
              Get.back();
              Future.delayed(const Duration(seconds: 1));
              CustomWidgets.successSnackBar(content: value.data["message"]);
            });
          }
        } else {
          // Handle error case when success is false
          CustomWidgets.errorSnackBar(content: value.data["message"]);
        }
      }
    });
  }

  void hitAcceptOpportunityAnywayMulPosition(
      {required String eventId,
      required String sessionId,
      required bool isApproved}) async {
    CustomWidgets.showLoader();

    var map = {
      "response": isApproved ? "applied" : "declined",
    };
    String url =
        "${ApiUrls.updateMulOpportunitiesResponseAnyWay}?eventId=$eventId&sessionId=$sessionId";
    try {
      // Make the PUT request with the correctly formatted payload
      await DioClient().patch(url, map).then((value) {
        // Get.back();
        CustomWidgets.hideLoader();
        if (value != null && value.statusCode == 200) {
          var responseData = value.data;
          if (responseData['success'] == true) {
            var message = responseData['message'] ?? "";
            WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
              getOpportunitiesDetailApi(sessionId: sessionId, eventId: eventId);
              Get.back();
              Future.delayed(const Duration(seconds: 1));
              CustomWidgets.successSnackBar(content: message);
            });
          } else {
            CustomWidgets.errorSnackBar(content: responseData['message']);
          }
        }
      });
    } catch (error) {
      log("Error sending opportunity data: $error");
    }
  }

  void hitDeclineOpportunityMulPosition(
      {required String eventId,
      required String sessionId,
      required map}) async {
    CustomWidgets.showLoader();

    String url = "${ApiUrls.declineScheduleForMulDates}?eventId=$eventId";
    try {
      // Make the PUT request with the correctly formatted payload
      await DioClient().put(url, map).then((value) {
        // Get.back();
        CustomWidgets.hideLoader();
        if (value != null && value.statusCode == 200) {
          var responseData = value.data;
          if (responseData['success'] == true) {
            var message = responseData['message'] ?? "";
            WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
              getOpportunitiesDetailApi(sessionId: sessionId, eventId: eventId);
              Get.back();
              Future.delayed(const Duration(seconds: 1));
              CustomWidgets.successSnackBar(content: message);
            });
          } else {
            CustomWidgets.errorSnackBar(content: responseData['message']);
          }
        }
      });
    } catch (error) {
      log("Error sending opportunity data: $error");
    }
  }

  void hitAcceptOpportunityAnyway({
    required bool isApproved,
    required String positionId,
    required String sessionId,
    required String opportunityId,
    required String eventId,
  }) async {
    CustomWidgets.showLoader();

    var map = {
      "response": isApproved ? "applied" : "declined",
    };
    String url =
        "${ApiUrls.updateResponseAnyway}?positionId=$positionId&sessionId=$sessionId&Id=$opportunityId";
    try {
      // Make the PUT request with the correctly formatted payload
      await DioClient().patch(url, map).then((value) {
        // Get.back();
        CustomWidgets.hideLoader();
        if (value != null && value.statusCode == 200) {
          var responseData = value.data;
          if (responseData['success'] == true) {
            var message = responseData['message'] ?? "";
            WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
              getOpportunitiesDetailApi(sessionId: sessionId, eventId: eventId);
              Get.back();
              Future.delayed(const Duration(seconds: 1));
              CustomWidgets.successSnackBar(content: message);
            });
          } else {
            CustomWidgets.errorSnackBar(content: responseData['message']);
          }
        }
      });
    } catch (error) {
      log("Error sending opportunity data: $error");
    }
  }

  // List<Map<String, dynamic>> groupEventsByWeek(List<Map<String, dynamic>> events) {
  //   Map<String, Map<String, dynamic>> weeklyEvents = {};
  //
  //   for (var event in events) {
  //     List<dynamic> startDates = event['startDates'] ?? [];
  //     for (var dateStr in startDates) {
  //       DateTime date = DateTime.parse(dateStr);
  //       // Calculate the start of the week (Monday as the first day)
  //       DateTime weekStart = date.subtract(Duration(days: date.weekday - 1));
  //       DateTime weekEnd = weekStart.add(Duration(days: 6));
  //       String weekKey = "${weekStart.toIso8601String()}-${weekEnd.toIso8601String()}";
  //
  //       if (!weeklyEvents.containsKey(weekKey)) {
  //         weeklyEvents[weekKey] = {
  //           'weekStart': weekStart,
  //           'weekEnd': weekEnd,
  //           'events': [],
  //         };
  //       }
  //
  //       weeklyEvents[weekKey]?['events'].add(event);
  //     }
  //   }
  //
  //   return weeklyEvents.values.toList();
  // }
  List<Map<String, dynamic>> generateWeeklyData(
      DateTime selectedDate, List<Map<String, dynamic>> events) {
    final List<Map<String, dynamic>> weeklyData = [];

    // Start of the week
    final DateTime startOfWeek =
        selectedDate.subtract(Duration(days: selectedDate.weekday - 1));
    final DateTime endOfWeek = startOfWeek.add(const Duration(days: 6));

    for (int i = 0; i < 7; i++) {
      final DateTime currentDate = startOfWeek.add(Duration(days: i));
      final String formattedDate = DateFormat('yyyy-MM-dd').format(currentDate);
      final List<Map<String, dynamic>> eventsOnDay = events.where((event) {
        if (event['startDates'] != null && event['startDates'] is List) {
          return (event['startDates'] as List).contains(formattedDate);
        }
        return false;
      }).toList();

      weeklyData.add({
        'dayName': DateFormat('EEEE').format(currentDate),
        'startDate': formattedDate,
        'eventCount': eventsOnDay.length,
        'events': eventsOnDay,
      });
    }

    return weeklyData;
  }

  List<Map<String, dynamic>> generateDailyData(
      DateTime selectedDate, List<Map<String, dynamic>> events) {
    final List<Map<String, dynamic>> dailyData = [];

    // Format the selected date
    final String formattedDate = DateFormat('yyyy-MM-dd').format(selectedDate);

    // Filter events for the selected day
    final List<Map<String, dynamic>> eventsOnDay = events.where((event) {
      if (event['startDates'] != null && event['startDates'] is List) {
        return (event['startDates'] as List).contains(formattedDate);
      }
      return false;
    }).toList();

    // Add the data for the selected day
    dailyData.add({
      'date': formattedDate,
      'dayName': DateFormat('EEEE')
          .format(selectedDate), // Get the day name (e.g., Monday)
      'eventCount': eventsOnDay.length,
      'events': eventsOnDay,
    });

    return dailyData;
  }

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
  }

//   updateMulOpportunitiesResponse?eventId=6787fb4ba0a45e4413bc1e54&sessionId=6787fb4ea0a45e4413bc1e6a
}
