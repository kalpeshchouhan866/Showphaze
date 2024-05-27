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

  String previousDate = '';

  var isLoading = false.obs;

  hitGetNotificationsApi() async {
    UserModel userModel = Get.find<Storage>().restoreUserData();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });
    isLoading.value = true;
    await DioClient()
        .get(ApiUrls.getNotifications + (userModel.id ?? ""))
        .then((value) {
      isLoading.value = false;
      Get.back();
      if (value != null) {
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
              notificationList.add(currentDate);
              previousDate = currentDate;
            }
            notificationList.add(notification);
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }
}
