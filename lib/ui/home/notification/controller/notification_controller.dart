import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/notification_model.dart';
import 'package:showphaze/network/model/user_model.dart';

import '../../../../network/client/api_url.dart';
import '../../../../network/client/dio_client.dart';
import '../../../../storage/get_storage.dart';
import '../../../../widgets/custom_widgets.dart';

class NotificationController extends GetxController {
  final dateFormat = DateFormat('MMM dd, yyyy - hh:mm a');
  final notificationList = <dynamic>[].obs;
  final unreadNotificationList = <dynamic>[].obs;

  var startDate = "".obs;
  var endDate = "".obs;

  var isLoading = false.obs;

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
            "${ApiUrls.getNotifications}${userModel.id ?? ""}?startDate=${startDate.value}&endDate=${endDate.value}")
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
                DateTime.tryParse(notification.createdAt ?? '');
            final currentDate =
                createdAtDate != null ? dateFormat.format(createdAtDate) : '';
            if (currentDate != previousDate && currentDate.isNotEmpty) {
              if (!(notification.read ?? false)) {
                unreadNotificationList.add(currentDate);
              }
              notificationList.add(currentDate);
              previousDate = currentDate;
            }
            if (!(notification.read ?? false)) {
              unreadNotificationList.add(notification);
            }
            notificationList.add(notification);
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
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
}
