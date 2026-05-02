// Create a new file: text_messages_history_controller.dart
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

import '../../../../network/model/sms_history_model.dart';
import '../../../../network/model/assigned_user_model.dart';

class TextMessagesHistoryController extends GetxController {
  // Observable lists
  // final RxList<Map<String, dynamic>> smsHistory = <Map<String, dynamic>>[].obs;
  final RxList<AssignedUserModel> allUsers = <AssignedUserModel>[].obs;

  final RxList<SmsHistoryModel> smsHistory = <SmsHistoryModel>[].obs;

  // Loading states
  final RxBool isLoadingSmsHistory = true.obs;
  final RxBool isLoadingUsers = true.obs;

  // Computed property to check if all API calls are completed
  bool get isLoadingComplete =>
      !isLoadingSmsHistory.value && !isLoadingUsers.value;

  // Initialize data fetching
  void initializeData(String eventId) {
    fetchSmsHistory(eventId);
    fetchUsers(eventId);
  }

  Future<void> fetchUsers(String eventId) async {
    try {
      isLoadingUsers.value = true;

      final response = await DioClient()
          .get("${ApiUrls.getAllAssignedUsersOfEvent}?eventId=$eventId");

      if (response != null && response.statusCode == 200) {
        final data = response.data['data'] as List;
        allUsers.value =
            data.map((user) => AssignedUserModel.fromJson(user)).toList();
      }
    } catch (e) {
      CustomWidgets.errorSnackBar(content: "Failed to load users");
    } finally {
      isLoadingUsers.value = false;
    }
  }

  Future<void> fetchSmsHistory(String eventId) async {
    try {
      isLoadingSmsHistory.value = true;

      final response =
          await DioClient().get("${ApiUrls.fetchSentSmsData}?eventId=$eventId");

      if (response != null && response.statusCode == 200) {
        final data = response.data['data'] as List;
        smsHistory.value =
            data.map((item) => SmsHistoryModel.fromJson(item)).toList();
      }
    } catch (e) {
      CustomWidgets.errorSnackBar(content: "Failed to load SMS history");
    } finally {
      isLoadingSmsHistory.value = false;
    }
  }

  // Refresh data
  Future<void> refreshData(String eventId) async {
    await Future.wait([
      fetchSmsHistory(eventId),
      fetchUsers(eventId),
    ]);
  }

  // Clear data when controller is disposed
  @override
  void onClose() {
    smsHistory.clear();
    allUsers.clear();
    super.onClose();
  }
}
