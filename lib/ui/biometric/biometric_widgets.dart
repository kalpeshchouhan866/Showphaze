import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/biometric_service/biometric_service.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class BiometricWidgets {
  static Future<bool> showBiometricOptInDialog(String userId, String userRole,
      String email, String fullName, BuildContext context) async {
    bool userAccepted = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false, // Prevent dismissal by tapping outside
      enableDrag: false, // Prevent dismissal by dragging
      builder: (context) => WillPopScope(
        onWillPop: () async => false, // Prevent back button dismissal
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Enable Biometric Login?",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 12),
              const Text(
                "Sign in faster and more securely with your fingerlog/face.",
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        try {
                          final biometricService = BiometricService();
                          final authenticated =
                              await biometricService.authenticate(
                            reason:
                                "Confirm your fingerlog/face to enable Biometric Login.",
                          );
                          if (!authenticated) {
                            CustomWidgets.errorSnackBar(
                                content:
                                    "Biometric authentication failed or was canceled.");
                            return;
                          }

                          final deviceId =
                              await biometricService.getOrCreateDeviceId();
                          final publicKey =
                              await biometricService.enrollBiometrics(
                                  userId, userRole, email, fullName);
                          if (publicKey == null) {
                            CustomWidgets.errorSnackBar(
                                content:
                                    "Failed to enroll biometrics. Please try again.");
                            return;
                          }

                          // Call backend to register device
                          final response = await DioClient().put(
                            ApiUrls.registerDevice,
                            {
                              "deviceId": deviceId,
                              "publicKey": publicKey,
                              "userId": userId,
                              "userRole": userRole,
                              "email": email,
                              "fullName": fullName,
                            },
                          );

                          if (response != null &&
                              response.data['success'] == true) {
                            userAccepted = true;
                            CustomWidgets.successSnackBar(
                                content:
                                    "Success! Biometric Login is enabled on this device.");
                          } else {
                            CustomWidgets.errorSnackBar(
                                content: response?.data['message'] ??
                                    "Failed to register device with server.");
                          }
                        } catch (e) {
                          CustomWidgets.errorSnackBar(
                              content: "Failed to enable biometric login: $e");
                        } finally {
                          Navigator.pop(context);
                        }
                      },
                      child: const Text("Enable Now"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        userAccepted = false;
                        CustomWidgets.successSnackBar(
                            content:
                                "Biometric setup skipped. You can enable it later.");
                      },
                      child: const Text("Maybe Later"),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    return userAccepted;
  }

  static Future<Map<String, String>?> showAccountSelectionDialog(
      List<Map<String, String>> users) async {
    // Determine the current login role from Get.arguments
    final bool isFromClient = Get.arguments?["isFromClient"] ?? false;
    final bool isFromAdmin = Get.arguments?["isFromAdmin"] ?? false;
    String targetRole;
    if (isFromClient) {
      targetRole = "client";
    } else if (isFromAdmin) {
      targetRole =
          "admin"; // Adjust if admin roles are more specific (e.g., superAdmin, coordinator)
    } else {
      targetRole = "contractor";
    }

    // Filter users by the target role
    final filteredUsers = users.where((user) {
      final userRole = user['userRole']?.toLowerCase();
      if (targetRole == "admin") {
        // Include all admin-related roles
        return userRole == "admin".toLowerCase() ||
            userRole == "superAdmin".toLowerCase() ||
            userRole == "coordinator".toLowerCase();
      }
      return userRole == targetRole;
    }).toList();

    // If no users match the role, return null
    if (filteredUsers.isEmpty) {
      CustomWidgets.errorSnackBar(
          content: "No accounts found for the selected role.");
      return null;
    }

    // If only one user matches, return that user directly
    if (filteredUsers.length == 1) {
      return filteredUsers.first;
    }

    // Track selected user for enabling/disabling Confirm button
    Map<String, String>? selectedUser;

    // Use StatefulBuilder to update dialog UI when selection changes
    return await Get.dialog<Map<String, String>>(
      StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
          return AlertDialog(
            backgroundColor: blackColor, // Transparent to allow gradient
            shape: RoundedRectangleBorder(
              side: const BorderSide(color: pinkColor, width: 2),
              borderRadius:
                  BorderRadius.circular(12), // Slightly softer corners
            ),
            elevation: 8, // Subtle shadow for floating effect
            contentPadding: const EdgeInsets.all(
                0), // Remove default padding for custom control
            title: const CustomText(
              text: "Select Account",
              textColor: whiteColor,
              textSize: 18, // Larger title for emphasis
              fontWeight: FontWeight.bold, // Bold for hierarchy
            ),
            content: Container(
              decoration: BoxDecoration(
                // gradient: LinearGradient(
                //   colors: [
                //     Colors.black,
                // Colors.grey.shade900
                //   ], // Subtle gradient
                //   begin: Alignment.topLeft,
                //   end: Alignment.bottomRight,
                // ),
                borderRadius: BorderRadius.circular(12), // Match dialog corners
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: filteredUsers.asMap().entries.map((entry) {
                    final index = entry.key;
                    final user = entry.value;
                    final isSelected = selectedUser == user;
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 15, vertical: 5), // More spacing
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected
                              ? pinkColor.withOpacity(0.3) // Highlight selected
                              : whiteColor
                                  .withOpacity(0.1), // Softer background
                          borderRadius:
                              BorderRadius.circular(8), // Softer corners
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 4,
                              offset: const Offset(0, 2), // Subtle shadow
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent, // For ripple effect
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () {
                              setState(() {
                                selectedUser = user; // Update selection
                              });
                            },
                            child: ListTile(
                              title: CustomText(
                                text: user['email']!,
                                textSize: 14, // Slightly larger for readability
                                textColor: whiteColor,
                                fontWeight: FontWeight.w500,
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CustomText(
                                    text: user['fullName'] ?? 'Unknown Name',
                                    textSize: 12,
                                    textColor: whiteColor.withOpacity(0.8),
                                  ),
                                  CustomText(
                                    text: user['userRole']!,
                                    textSize: 12,
                                    textColor: nameColor.withOpacity(0.8),
                                  ),
                                ],
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 5,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(),
                style: TextButton.styleFrom(
                  foregroundColor: whiteColor, // Ripple color
                  backgroundColor:
                      pinkColor.withOpacity(0.2), // Subtle button background
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  minimumSize:
                      const Size(100, 48), // Fixed size for consistency
                ),
                child: const CustomText(
                  text: "Cancel",
                  textColor: whiteColor,
                  textSize: 14,
                ),
              ),
              const SizedBox(width: 12), // Spacing between buttons
              TextButton(
                onPressed: selectedUser != null
                    ? () => Get.back(result: selectedUser)
                    : null,
                style: TextButton.styleFrom(
                  foregroundColor: whiteColor,
                  backgroundColor: selectedUser != null
                      ? pinkColor
                      : pinkColor.withOpacity(0.3), // Dim when disabled
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  minimumSize: const Size(100, 48), // Same size as Cancel
                ),
                child: const CustomText(
                  text: "Confirm",
                  textColor: whiteColor,
                  textSize: 14,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
