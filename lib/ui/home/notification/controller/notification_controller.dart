import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/notification_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/network/notifications_services.dart';

import '../../../../network/client/api_url.dart';
import '../../../../network/client/dio_client.dart';
import '../../../../storage/get_storage.dart';
import '../../../../widgets/custom_widgets.dart';

class NotificationController extends GetxController {
  final dateFormat = DateFormat('MM/dd/yyyy - hh:mm a');
  final notificationList = <dynamic>[].obs;
  final unreadNotificationList = <dynamic>[].obs;
  final unreadNotificationsCount = 0.obs;

  final freelanceNotificationList = <dynamic>[].obs;
  RxInt page = 1.obs;
  RxInt limit = 25.obs;
  RxInt totalPages = 0.obs;
  RxInt totalNotifications = 0.obs;
  RxBool isLoadingMore = false.obs;

  var startDate = "".obs;
  var endDate = "".obs;

  var isLoading = false.obs;
  final NotificationServices _notificationServices = NotificationServices();

  @override
  void onInit() {
    super.onInit();
    initializeNotifications();
  }

  Future<void> initializeNotifications() async {
    await _notificationServices.initialize();
  }

  Future<void> hitGetFreelanceEcNotificationsApi(
      {bool showLoader = true}) async {
    if (showLoader && page.value == 1) {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        CustomWidgets.showLoader();
      });
    }

    isLoading.value = true;

    try {
      String url =
          "${ApiUrls.getFreelanceEcNotifications}?page=${page.value}&limit=${limit.value}";

      final value = await DioClient().get(url);

      isLoading.value = false;
      if (showLoader && page.value == 1) {
        CustomWidgets.hideLoader();
      }

      if (value != null && value.statusCode == 200) {
        final data = value.data;

        if (data['success'] == true) {
          totalPages.value = data['totalPages'] ?? 0;
          totalNotifications.value = data['totalNotifications'] ?? 0;

          List<dynamic> notifications = data['data'] ?? [];

          if (page.value == 1) {
            freelanceNotificationList.clear();
          }

          // Process notifications with date grouping
          String previousDate = '';
          for (var notification in notifications) {
            final DateTime? sentDate =
                DateTime.tryParse(notification['sentDate'] ?? '')?.toLocal();
            final currentDate = sentDate != null
                ? DateFormat('yyyy-MM-dd').format(sentDate)
                : '';

            if (currentDate != previousDate && currentDate.isNotEmpty) {
              freelanceNotificationList.add(currentDate);
              previousDate = currentDate;
            }

            freelanceNotificationList.add(notification);
          }
        } else {
          CustomWidgets.errorSnackBar(
              content: data['message'] ?? "Failed to load notifications");
        }
      }
    } catch (e) {
      isLoading.value = false;
      if (showLoader && page.value == 1) {
        CustomWidgets.hideLoader();
      }
      CustomWidgets.errorSnackBar(content: "Failed to load notifications");
    }
  }

  // Load more freelance notifications
  Future<void> loadMoreFreelanceNotifications() async {
    if (!isLoadingMore.value && page.value < totalPages.value) {
      isLoadingMore.value = true;
      page.value += 1;
      await hitGetFreelanceEcNotificationsApi(showLoader: false);
      isLoadingMore.value = false;
    }
  }

  // Refresh freelance notifications
  Future<void> refreshFreelanceNotifications() async {
    page.value = 1;
    await hitGetFreelanceEcNotificationsApi();
  }

  hitGetNotificationsApi({bool showLoader = true}) async {
    UserModel userModel = Get.find<Storage>().restoreUserData();
    if (showLoader) {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        CustomWidgets.showLoader();
      });
    }
    isLoading.value = true;
    await DioClient()
        .get(
            "${ApiUrls.getNotifications}${""}?startDate=${startDate.value}&endDate=${endDate.value}")
        .then((value) {
      isLoading.value = false;
      if (showLoader) {
        Get.back();
      }
      if (value != null) {
        notificationList.clear();
        unreadNotificationList.clear();
        var response = ListResponse<NotificationModel>.fromJson(
          value.data,
          (json) => NotificationModel.fromJson(json),
        );
        if (response.success ?? false) {
          String previousDate = '';
          for (var notification in (response.data ?? [])) {
            final DateTime? createdAtDate =
                DateTime.tryParse(notification.createdAt ?? '')?.toLocal();
            final currentDate = createdAtDate != null
                ? DateFormat('yyyy-MM-dd').format(createdAtDate)
                : '';
            if (currentDate != previousDate && currentDate.isNotEmpty) {
              notificationList.add(currentDate);
              previousDate = currentDate;
            }
            if (!(notification.read ?? false)) {
              unreadNotificationList.add(notification);
            }
            notificationList.add(notification);
          }
          // Ensure no duplicates
          unreadNotificationList
              .assignAll(unreadNotificationList.toSet().toList());
        } else {
          // CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitUpdateNotificationStatusApi() async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      isLoading.value = true;
      await DioClient()
          .patch(ApiUrls.updateNotificationStatus, {}).then((value) {
        isLoading.value = false;
        hitGetNotificationsApi(showLoader: false);
      });
    });
  }

  hitGetNotificationCountApi() async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      isLoading.value = true;
      await DioClient()
          .get(
        ApiUrls.getNotificationsCount,
      )
          .then((value) {
        isLoading.value = false;
        if (value != null && value.data['success'] == true) {
          SingleResponse<dynamic>.fromJson(value.data,
              (json) => unreadNotificationsCount.value = json['unreadCount']);
        }
      });
    });
  }

  hitGetFreelanceEcNotificationCountApi() async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      isLoading.value = true;
      await DioClient()
          .get(
        ApiUrls.getFreelanceNotificationsCount,
      )
          .then((value) {
        isLoading.value = false;
        if (value != null && value.data['success'] == true) {
          SingleResponse<dynamic>.fromJson(value.data,
              (json) => unreadNotificationsCount.value = json['unreadCount']);
        }
      });
    });
  }

  // Helper method to clear notifications
  Future<void> clearAllNotifications() async {
    // Implement your notification clearing logic here
    // This could call your backend API to mark all notifications as read
    isLoading.value = true;
    await DioClient().patch(ApiUrls.updateNotificationStatus, {}).then((value) {
      isLoading.value = false;
      hitGetNotificationsApi(showLoader: false);
    });
  }
}
