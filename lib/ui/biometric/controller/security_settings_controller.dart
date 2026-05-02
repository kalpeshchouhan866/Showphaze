import 'dart:developer';
import 'package:get/get.dart';
import 'package:showphaze/biometric_service/biometric_service.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';

class SecuritySettingsController extends GetxController {
  final biometricService = BiometricService();
  
  var users = <Map<String, String>>[].obs;
  var isLoading = false.obs;
  var hasLoadedUsers = false.obs;

  /// Preload users list
  Future<void> loadUsers() async {
    if (hasLoadedUsers.value) {
      return; // Already loaded, skip
    }

    try {
      isLoading.value = true;
      
      final deviceId = await biometricService.getOrCreateDeviceId();
      final response = await DioClient().get('${ApiUrls.getUsersList}?deviceId=$deviceId');
      
      if (response != null && response.data['success'] == true) {
        final userData = response.data['data'] as List<dynamic>;
        users.value = userData.map((user) {
          return {
            'userId': user['userId'] as String,
            'userRole': user['userRole'] as String,
            'email': user['email'] as String,
          };
        }).toList();
        
        hasLoadedUsers.value = true;
        log("Users loaded successfully: ${users.length} users");
      } else {
        log("Failed to load users: ${response?.data['message']}");
      }
    } catch (e) {
      log("Error loading users: $e");
    } finally {
      isLoading.value = false;
    }
  }

  /// Force reload users
  Future<void> reloadUsers() async {
    hasLoadedUsers.value = false;
    await loadUsers();
  }
}