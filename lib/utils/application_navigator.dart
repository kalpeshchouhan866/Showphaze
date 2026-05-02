import 'package:get/get.dart';
import 'package:showphaze/routes/Routes.dart';

class ApplicationNavigator {
  static void navigateToChat(String? chatId, String? senderId) {
    if (chatId == null) return;

    // Navigate to the appropriate chat screen based on your app's structure
    // You may need to adapt this based on your app's routing system
    Get.toNamed(
      Routes.adminChatScreen, // or contractorAdminChatScreen, etc.
      arguments: {
        'chatId': chatId,
        'senderId': senderId,
      },
    );
  }

  static void navigateToNotifications() {
    // Navigate to notifications screen
    Get.toNamed(Routes.notificationScreen);
  }

  static void handleNotificationNavigation(Map<String, dynamic>? payload) {
    if (payload == null) return;

    final type = payload['type'];

    if (type == 'chat') {
      navigateToChat(payload['chatId'], payload['senderId']);
    } else {
      navigateToNotifications();
    }
  }
}
