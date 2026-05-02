// Create a new file: text_message_dialog_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/assigned_user_model.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class TextMessageDialogController extends GetxController {
  // Text controllers
  final TextEditingController messageController = TextEditingController();
  final TextEditingController searchController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();

  final FocusNode messageFocusNode = FocusNode();

  // Observable lists and states
  final RxList<AssignedUserModel> allUsers = <AssignedUserModel>[].obs;
  final RxList<AssignedUserModel> filteredUsers = <AssignedUserModel>[].obs;
  final RxList<AssignedUserModel> selectedUsers = <AssignedUserModel>[].obs;

  final RxList<Map<String, dynamic>> previousMessages =
      <Map<String, dynamic>>[].obs;

  final RxMap<String, bool> selectedUserTypes = <String, bool>{
    'Client': false,
    'Contractor': false,
    'Coordinator': false,
    'Admin': false,
    'Not HR Approved': false,
    'Not Payroll Approved': false,
    'All': false,
  }.obs;

  final RxBool isLoading = true.obs;
  final RxBool showUserList = false.obs;

  final RxBool showMessageList = false.obs;
  final RxBool isLoadingMessages = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Add listeners
    searchController.addListener(_filterUsers);
    searchFocusNode.addListener(_onSearchFocusChange);
    messageFocusNode.addListener(_onMessageFocusChange);
  }

  @override
  void onClose() {
    // Dispose controllers and focus nodes
    messageController.dispose();
    searchController.dispose();
    searchFocusNode.dispose();
    messageFocusNode.dispose();
    super.onClose();
  }

  void _onMessageFocusChange() {
    if (messageFocusNode.hasFocus) {
      showMessageList.value = true;
      if (previousMessages.isEmpty) {
        fetchPreviousMessages();
      }
    }
  }

  Future<void> fetchPreviousMessages() async {
    try {
      isLoadingMessages.value = true;

      final response = await DioClient().get(ApiUrls.getTextMessages);

      if (response != null && response.statusCode == 200) {
        final data = response.data['data'] as List;
        previousMessages.value = data
            .map((msg) => {
                  '_id': msg['_id'],
                  'message': msg['message'],
                  'createdAt': msg['createdAt'],
                })
            .toList();
      }
    } catch (e) {
      CustomWidgets.errorSnackBar(content: "Failed to load previous messages");
    } finally {
      isLoadingMessages.value = false;
    }
  }

  void selectMessage(String message) {
    messageController.text = message;
    showMessageList.value = false;
    messageFocusNode.unfocus();
  }

  // ADD THIS: Method to toggle message list
  void toggleMessageList() {
    showMessageList.value = !showMessageList.value;
    if (showMessageList.value && previousMessages.isEmpty) {
      fetchPreviousMessages();
    }
  }

  // Initialize with existing users or fetch from API
  void initializeUsers(String eventId,
      {List<AssignedUserModel>? existingUsers}) {
    if (existingUsers != null) {
      allUsers.value = existingUsers;
      filteredUsers.value = List.from(allUsers);
      isLoading.value = false;
    } else if (eventId.isNotEmpty) {
      fetchUsers(eventId);
    }
  }

  void initializeContractorUsers(String eventId,
      {List<AssignedUserModel>? existingUsers}) {
    // If existing users are provided, add them to selected users
    if (existingUsers != null && existingUsers.isNotEmpty) {
      for (var user in existingUsers) {
        if (!selectedUsers.any((u) => u.id == user.id)) {
          selectedUsers.add(user);

          // Update user type selection based on the user's role
          String role = user.userRole ?? 'Contractor';
          if (selectedUserTypes.containsKey(role)) {
            selectedUserTypes[role] = true;
          }
        }
      }
    }

    // Fetch all users from API
    if (eventId.isNotEmpty) {
      fetchUsers(eventId);
    } else {
      // If no eventId, just set the existing users as allUsers
      if (existingUsers != null) {
        allUsers.value = existingUsers;
        filteredUsers.value = List.from(allUsers);
      }
      isLoading.value = false;
    }
  }

  void _onSearchFocusChange() {
    showUserList.value = searchFocusNode.hasFocus;
  }

  Future<Map<String, dynamic>> sendConsentEmail({
    required String userId,
    required String userName,
    required String userEmail,
  }) async {
    try {
      CustomWidgets.showLoader();

      final payload = {
        "emails": [
          {
            "id": userId,
            "name": userName,
            "email": userEmail,
          }
        ]
      };

      final response = await DioClient().post(
        ApiUrls.sendDirectEmails,
        payload,
      );

      CustomWidgets.hideLoader();

      if (response != null && response.statusCode == 200) {
        final responseData = response.data;
        if (responseData['success'] == true) {
          return {
            'success': true,
            'message': responseData['message'] ?? "Email sent successfully"
          };
        } else {
          CustomWidgets.errorSnackBar(
              content: responseData['message'] ?? "Failed to send email");
          return {
            'success': false,
            'message': responseData['message'] ?? "Failed to send email"
          };
        }
      } else {
        CustomWidgets.errorSnackBar(content: "Failed to send email");
        return {'success': false, 'message': 'Failed to send email'};
      }
    } catch (e) {
      CustomWidgets.hideLoader();
      CustomWidgets.errorSnackBar(content: "Failed to send email");
      return {'success': false, 'message': 'Failed to send email: $e'};
    }
  }

  Future<Map<String, dynamic>> sendConsentSms(String userId) async {
    try {
      CustomWidgets.showLoader();

      final payload = {
        "userIds": [
          {"id": userId}
        ]
      };

      final response = await DioClient().put(
        ApiUrls.sendConsentSms,
        payload,
      );

      CustomWidgets.hideLoader();

      if (response != null && response.statusCode == 200) {
        final responseData = response.data;
        if (responseData['success'] == true) {
          return {
            'success': true,
            'message': responseData['message'] ??
                "SMS consent request sent successfully."
          };
        } else {
          CustomWidgets.errorSnackBar(
              content: responseData['message'] ?? "Failed to send SMS consent");
          return {
            'success': false,
            'message': responseData['message'] ?? "Failed to send SMS consent"
          };
        }
      } else {
        CustomWidgets.errorSnackBar(content: "Failed to send SMS consent");
        return {'success': false, 'message': 'Failed to send SMS consent'};
      }
    } catch (e) {
      CustomWidgets.hideLoader();
      CustomWidgets.errorSnackBar(content: "Failed to send SMS consent");
      return {'success': false, 'message': 'Failed to send SMS consent: $e'};
    }
  }

  Future<void> fetchUsers(String eventId) async {
    try {
      isLoading.value = true;

      final response = await DioClient()
          .get("${ApiUrls.getAllAssignedUsersOfEvent}?eventId=$eventId");

      if (response != null && response.statusCode == 200) {
        final data = response.data['data'] as List;
        allUsers.value =
            data.map((user) => AssignedUserModel.fromJson(user)).toList();
        filteredUsers.value = List.from(allUsers);
      }
    } catch (e) {
      CustomWidgets.errorSnackBar(content: "Failed to load users");
    } finally {
      isLoading.value = false;
    }
  }

  void _filterUsers() {
    final query = searchController.text.toLowerCase();
    filteredUsers.value = allUsers.where((user) {
      final name = user.name?.toLowerCase() ?? '';
      final email = user.email?.toLowerCase() ?? '';
      return name.contains(query) || email.contains(query);
    }).toList();
  }

  void toggleUserType(String userType) {
    if (userType == 'All') {
      final selectAll = !selectedUserTypes['All']!;
      selectedUserTypes.updateAll((key, value) => selectAll);
      if (selectAll) {
        selectedUsers.value = List.from(allUsers);
      } else {
        selectedUsers.clear();
      }
    } else {
      final newValue = !selectedUserTypes[userType]!;
      selectedUserTypes[userType] = newValue;

      // Update selected users based on types
      final List<AssignedUserModel> usersOfType = allUsers
          .where((user) => _checkIfUserMatchesType(user, userType))
          .toList();

      if (newValue) {
        for (var user in usersOfType) {
          if (!selectedUsers.any((u) => u.id == user.id)) {
            selectedUsers.add(user);
          }
        }
      } else {
        // Smart Deselect: Only remove if they don't match any OTHER active filters
        final activeTypes = selectedUserTypes.entries
            .where((e) => e.value && e.key != 'All')
            .map((e) => e.key)
            .toList();

        selectedUsers.removeWhere((user) {
          // Check if this user is in the category we're turning off
          if (!_checkIfUserMatchesType(user, userType)) return false;

          // Check if they match any REMAINING and EXPLICITLY selected chips
          final matchesOtherActive =
              activeTypes.any((type) => _checkIfUserMatchesType(user, type));

          return !matchesOtherActive;
        });
      }

      // Update 'All' status based on other chips being selected
      selectedUserTypes['All'] = selectedUserTypes.entries
          .where((e) => e.key != 'All')
          .every((e) => e.value);
    }
  }

  bool selectUser(AssignedUserModel user) {
    // Check if user is already selected
    if (selectedUsers.any((u) => u.id == user.id)) {
      return false; // Return false to indicate user already exists
    }

    selectedUsers.add(user);

    // Close the user list and clear search
    showUserList.value = false;
    searchController.clear();
    searchFocusNode.unfocus();

    return true; // Return true to indicate success
  }

  void removeUser(String userId) {
    selectedUsers.removeWhere((user) => user.id == userId);
  }

  void removeAllUsers() {
    selectedUsers.clear();
    selectedUserTypes.updateAll((key, value) => false);
  }

  // Get count of users by type
  int getUserCountByType(String userType) {
    if (userType == 'All') {
      return allUsers.length;
    }
    return allUsers
        .where((user) => _checkIfUserMatchesType(user, userType))
        .length;
  }

  // Get selected users by role
  List<AssignedUserModel> getSelectedUsersByRole(String role) {
    return selectedUsers
        .where((user) => _checkIfUserMatchesType(user, role))
        .toList();
  }

  // Centralized helper for matching users to categories
  bool _checkIfUserMatchesType(AssignedUserModel user, String type) {
    if (type == 'Admin') {
      final role = user.userRole.toString().toLowerCase();
      return role == 'admin' || role == 'superadmin';
    } else if (type == 'Not HR Approved') {
      return user.isGustoApproved != true &&
          user.userRole?.toLowerCase() == 'contractor';
    } else if (type == 'Not Payroll Approved') {
      return user.isADPCompleted != true &&
          user.userRole?.toLowerCase() == 'contractor';
    } else {
      return user.userRole.toString().toLowerCase() == type.toLowerCase();
    }
  }

  Future<Map<String, dynamic>> sendMessage(String eventId) async {
    if (messageController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter a message");
      return {'success': false, 'message': 'Please enter a message'};
    }

    if (selectedUsers.isEmpty) {
      CustomWidgets.errorSnackBar(
          content: "Please select at least one recipient");
      return {
        'success': false,
        'message': 'Please select at least one recipient'
      };
    }

    try {
      CustomWidgets.showLoader();

      // Prepare payload according to API structure
      final payload = {
        "userIds": selectedUsers
            .map((user) => {
                  "eventId": eventId,
                  "id": user.id,
                })
            .toList(),
        "content": messageController.text.trim(),
      };

      final response = await DioClient().put(
        ApiUrls.sendSms,
        payload,
      );

      CustomWidgets.hideLoader();

      if (response != null && response.statusCode == 200) {
        final responseData = response.data;
        if (responseData['success'] == true) {
          // Don't show snackbar here anymore, return the data for dialog
          return {
            'success': true,
            'message': responseData['message'] ??
                "SMS triggered successfully to ${selectedUsers.length} recipients."
          };
        } else {
          CustomWidgets.errorSnackBar(
              content: responseData['message'] ?? "Failed to send message");
          return {
            'success': false,
            'message': responseData['message'] ?? "Failed to send message"
          };
        }
      } else {
        CustomWidgets.errorSnackBar(content: "Failed to send message");
        return {'success': false, 'message': 'Failed to send message'};
      }
    } catch (e) {
      CustomWidgets.hideLoader();
      CustomWidgets.errorSnackBar(content: "Failed to send message");
      return {'success': false, 'message': 'Failed to send message'};
    }
  }
}
