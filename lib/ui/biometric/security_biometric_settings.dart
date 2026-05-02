import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/biometric/biometric_widgets.dart';
import 'package:showphaze/widgets/custom_switch.dart';
import 'package:sizer/sizer.dart';
import 'package:showphaze/biometric_service/biometric_service.dart';
import 'package:showphaze/biometric_service/biometric_login_service.dart';
import 'package:showphaze/storage/get_storage.dart';
import '../../network/client/dio_client.dart';
import '../../network/client/api_url.dart';
import '../../widgets/colors.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/custom_widgets.dart';
import '../freelance_ec/controller/freelance_events_controller.dart';
import 'controller/security_settings_controller.dart';

class SecuritySettingsScreen extends StatefulWidget {
  const SecuritySettingsScreen({super.key});

  @override
  State<SecuritySettingsScreen> createState() => _SecuritySettingsScreenState();
}

class _SecuritySettingsScreenState extends State<SecuritySettingsScreen> {
  bool isBiometricEnabled = false;
  final biometricService = BiometricService();
  final biometricLoginService = BiometricLoginService();
  UserModel userId = UserModel();
  List<Map<String, String>> users = [];

  final securitySettingsController = Get.put(SecuritySettingsController());

  @override
  void initState() {
    super.initState();
    userId = Get.find<Storage>().restoreUserData();

    if (securitySettingsController.hasLoadedUsers.value) {
      _checkBiometricEnabled();
    } else {
      // If not loaded yet, load them now
      _loadUsers();
    }
  }

  Future<void> _loadUsers() async {
    final deviceId = await biometricService.getOrCreateDeviceId();
    final response =
        await DioClient().get('${ApiUrls.getUsersList}?deviceId=$deviceId');
    if (response != null && response.data['success'] == true) {
      final userData = response.data['data'] as List<dynamic>;
      users = userData.map((user) {
        return {
          'userId': user['userId'] as String,
          'userRole': user['userRole'] as String,
          'email': user['email'] as String,
        };
      }).toList();
      await _checkBiometricEnabled(); // Re-check biometric state after loading users
    } else {
      log("Failed to load users: ${response?.data['message']}");
    }
  }

  Future<void> _checkBiometricEnabled() async {
    final key = await biometricService.getPrivateKey(userId.id ?? "");
    log("Checking biometric enabled for user ${userId.id}: ${key != null}");
    if (mounted) {
      // Ensure widget is still mounted before calling setState
      setState(() {
        isBiometricEnabled = key != null;
      });
    }
  }

  Future<void> _enableBiometrics() async {
    try {
      // 1. Check if device supports biometrics
      final checkBiometric = await biometricService.canCheckBiometrics();
      if (!checkBiometric) {
        log("Biometrics not supported on this device");
        CustomWidgets.errorSnackBar(
            content: "Biometric login is not available on this device.");
        return;
      }

      // 2. Check if device is secure (not rooted/jailbroken)
      final isSecure = await biometricService.isDeviceSecure();
      if (!isSecure) {
        CustomWidgets.errorSnackBar(
            content:
                "Biometric login is disabled on rooted/jailbroken devices.");
        return;
      }

      // 3. Check if biometrics have changed
      await biometricService.checkBiometricEnrollmentChanged(userId.id ?? "");

      // 4. Prompt for password using showPasswordDialog
      final password = await showPasswordDialog(userId.id ?? "");
      if (password == null || password.isEmpty) {
        CustomWidgets.errorSnackBar(
            content: "Password is required to enable biometrics.");
        return;
      }

      // 5. Validate password with API
      CustomWidgets.showLoader();
      final response = await DioClient().put(
        ApiUrls.confirmPassword,
        {"password": password},
      );

      if (response != null && response.data['success'] == true) {
        // 6. Check if user already has biometric enrollment (clear stale data if needed)
        bool isBiometricEnrolled =
            await biometricService.isBiometricEnrolled(userId.id ?? "");
        if (isBiometricEnrolled) {
          log("Clearing stale biometric data for user ${userId.id}");
          await biometricService.removeKeys(userId.id ?? "");
          isBiometricEnrolled = false;
        }

        // 7. Prompt for biometric authentication and enroll
        if (!isBiometricEnrolled) {
          final user = users.firstWhere((u) => u['userId'] == userId.id,
              orElse: () => {});
          if (user.isEmpty) {
            biometricService.removeKeys(userId.id ?? "");
            // CustomWidgets.errorSnackBar(content: "User data not found.");
            // return;
          }
          final fullName = (userId.firstName != null && userId.lastName != null)
              ? "${userId.firstName} ${userId.lastName}"
              : userId.name ?? "";

          log("Showing biometric opt-in dialog for user ${userId.id}");
          bool didSetupBiometrics =
              await BiometricWidgets.showBiometricOptInDialog(
            userId.id ?? "",
            userId.userRole ?? '',
            userId.email ?? '',
            fullName,
            context, // Use widget's context instead of Get.context
          );

          if (didSetupBiometrics) {
            log("Biometric setup successful");
            CustomWidgets.successSnackBar(content: "Biometric login enabled!");

            // 8. Sync local storage with server
            final deviceId = await biometricService.getOrCreateDeviceId();
            final userListResponse = await DioClient()
                .get("${ApiUrls.getUsersList}?deviceId=$deviceId");
            if (userListResponse != null &&
                userListResponse.data['success'] == true) {
              final userData = userListResponse.data['data'] as List<dynamic>;
              final serverUsers = userData.map((user) {
                return {
                  'userId': user['userId'] as String,
                  'userRole': user['userRole'] as String,
                  'email': user['email'] as String,
                };
              }).toList();
              await biometricLoginService.syncLocalStorageWithServer(
                  serverUsers, deviceId);
            } else {
              log("Failed to sync local storage: ${userListResponse?.data['message']}");
            }

            // Re-check biometric state to ensure UI updates
            await _loadUsers();
          } else {
            log("User declined biometric setup or setup failed");
            // CustomWidgets.successSnackBar(
            //     content: "Biometric setup skipped. You can enable it later.");
          }
        }
      } else {
        CustomWidgets.errorSnackBar(
            content: response?.data['message'] ??
                "Incorrect password. Please try again.");
      }
    } catch (e) {
      log("Error enabling biometrics: $e");
      CustomWidgets.errorSnackBar(
          content: "Failed to enable biometric login: $e");
    } finally {
      CustomWidgets.hideLoader();
    }
  }

  Future<void> _disableBiometrics() async {
    CustomAlertDialog.showAlertDialog(
      onTap: () async {
        try {
          final deviceId = await biometricService.getOrCreateDeviceId();
          await DioClient()
              .put('${ApiUrls.deleteDevice}?deviceId=$deviceId', {}).then(
                  (value) async {
            Get.back(); // Close the dialog after successful execution

            if (value != null && value.statusCode == 200) {
              await biometricService.removeKeys(userId.id ?? "");
              CustomWidgets.successSnackBar(
                  content: "Biometric Login disabled.");
              await _checkBiometricEnabled(); // Re-check biometric state
            }
          });
        } catch (e) {
          log("Error disabling biometrics: $e");
          CustomWidgets.errorSnackBar(
              content: "Failed to disable biometric login: $e");
          Get.back(); // Close the dialog on error
        }
      },
      title: "Alert",
      subTitle: "Are you sure you want to remove biometric from this profile?",
      btnText: "Okay",
      color: pinkColor,
    );
  }

  Future<String?> showPasswordDialog(String userId) async {
    final passwordController = TextEditingController();
    var isPasswordOn = false.obs;
    String? password;

    await showDialog(
      context: context, // Use widget's context instead of Get.context
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: SingleChildScrollView(
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1),
            ),
            padding: const EdgeInsets.all(15),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CustomText(
                  text: "Please enter the password to confirm",
                  textColor: whiteColor,
                  textAlign: TextAlign.center,
                  textSize: 12,
                ),
                SizedBox(height: 2.5.h),
                Obx(() {
                  return CustomTextField(
                    controller: passwordController,
                    heading: "Password",
                    hintText: "Enter password here",
                    password: !isPasswordOn.value,
                    maxLines: 1,
                    textInputAction: TextInputAction.done,
                    surfixIconColor: whiteColor,
                    onTapSurfix: () {
                      isPasswordOn.value = !isPasswordOn.value;
                    },
                    suffixIcon: isPasswordOn.value
                        ? "assets/images/ic_password_off.png"
                        : "assets/images/ic_password_on.png",
                    prefixIcon: "assets/images/ic_password.png",
                  );
                }),
                SizedBox(height: 2.5.h),
                CustomButton(
                  onTap: () {
                    password = passwordController.text.trim();
                    Get.back();
                  },
                  color: pinkColor,
                  title: "Submit",
                ),
              ],
            ),
          ),
        ),
      ),
    ).timeout(const Duration(seconds: 30), onTimeout: () {
      log("Password dialog timed out");
      return null;
    });

    return password;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 15, top: 3, bottom: 3, right: 5),
      decoration: BoxDecoration(
        color: whiteColor.withAlpha(25),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          const Expanded(
            child: CustomText(
              text: "Biometric Login",
              textColor: whiteColor,
              textSize: 10,
              fontWeight: FontWeight.w400,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: CustomSwitch(
              isActive: isBiometricEnabled,
              onChanged: (enabled) async {
                log("Switch toggled to: $enabled");
                if (enabled) {
                  await _enableBiometrics();
                } else {
                  await _disableBiometrics();
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
