import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:showphaze/biometric_service/biometric_service.dart';
import 'package:showphaze/network/model/common_models/base_response.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/biometric/biometric_widgets.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import '../network/client/dio_client.dart';
import '../network/client/api_url.dart';

class BiometricLoginService {
  static const storage = FlutterSecureStorage(
      aOptions: AndroidOptions(
        encryptedSharedPreferences: true,
      ),
      iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock));
  final _biometricService = BiometricService();
  OnboardingController onboardingController = Get.put(OnboardingController());
  Future<Map<String, dynamic>?> biometricLogin(
      {String? selectedUserId, bool isFreelanceEC = false}) async {
    try {
      // 1. Check if device is secure (not rooted/jailbroken)
      final isSecure = await _biometricService.isDeviceSecure();
      if (!isSecure) {
        return null;
      }

      // 2. Get device ID
      final deviceId = await _biometricService.getOrCreateDeviceId();
      if (deviceId.isEmpty) {
        // log("Error: Unable to retrieve device ID");
        return null;
      }
      bool isFromAdminLogin = Get.arguments?["isFromAdmin"] ?? false;
      // 3. Determine the current login role
      final bool isFromClient = Get.arguments?["isFromClient"] ?? false;
      final bool isFromAdmin = isFromAdminLogin && !isFreelanceEC;
      final bool isFromFreelanceEC = isFreelanceEC ?? false;
      String targetRole = isFromFreelanceEC
          ? "FreelanceEC"
          : isFromClient
              ? "client"
              : isFromAdmin
                  ? "admin"
                  : "contractor";

      // 4. Fetch locally enrolled users
      final users = <Map<String, String>>[];
      // log("Checking locally enrolled users...");
      final locallyEnrolledUserIds =
          await _biometricService.getLocallyEnrolledUserIds();
      for (var user in locallyEnrolledUserIds) {
        String userId = user['userId']!;
        if (!(await _biometricService.isBiometricEnrolled(userId))) {
          // log(
          //     "Incomplete or invalid biometric data for user $userId, skipping...");
          continue;
        }

        final userRole = await _biometricService.getUserRole(userId);
        final email = await _biometricService.getEmail(userId);
        final fullName = await _biometricService.getFullName(userId);
        final publicKey = await storage.read(
            key: '${BiometricService.publicKeyPrefix}$userId');

        if (userRole == null ||
            email == null ||
            fullName == null ||
            publicKey == null) {
          continue;
        }

        // Check if user matches the target role
        bool roleMatches = targetRole == "admin"
            ? (userRole.toLowerCase() == "admin" ||
                userRole.toLowerCase() == "superAdmin" ||
                userRole.toLowerCase() == "coordinator")
            : userRole.toLowerCase() == targetRole;

        if (roleMatches) {
          users.add({
            'userId': userId,
            'userRole': userRole,
            'email': email,
            'fullName': fullName,
            'publicKey': publicKey,
          });
        } else {}
      }

      // 5. Fetch users from backend as fallback
      final response =
          await DioClient().get('${ApiUrls.getUsersList}?deviceId=$deviceId');
      if (response != null && response.data['success'] == true) {
        final userData = response.data['data'] as List<dynamic>;
        for (var user in userData) {
          final userId = user['userId'] as String;
          final userRole = (user['userRole'] as String?)?.toLowerCase();

          // Skip if user is already in the local users list
          if (users.any((u) => u['userId'] == userId)) continue;

          // Check if user matches the target role
          bool roleMatches = targetRole == "admin"
              ? (userRole == "admin".toLowerCase() ||
                  userRole == "superAdmin".toLowerCase() ||
                  userRole == "coordinator".toLowerCase())
              : userRole == targetRole.toLowerCase();
          if (!roleMatches) continue;

          // Check if public key exists locally for this user
          final publicKey = await storage.read(
              key: '${BiometricService.publicKeyPrefix}$userId');
          if (publicKey != null) {
            users.add({
              'userId': userId,
              'userRole': user['userRole'] as String,
              'email': user['email'] as String,
              'publicKey': publicKey,
              'fullName': user['fullName'] as String? ?? 'Unknown Name',
            });
          } else {}
        }
      } else {
        // Continue with local users instead of returning null
      }

      // 6. If no users are found, return null
      if (users.isEmpty) {
        return null;
      }

      // 7. Prompt for biometric authentication
      final authenticated = await _biometricService.authenticate(
        reason: "Authenticate to proceed with login",
      );
      if (!authenticated) {
        return null;
      }

      // 8. Handle user selection after authentication
      Map<String, String>? selectedUser;
      if (selectedUserId != null) {
        selectedUser =
            users.firstWhereOrNull((u) => u['userId'] == selectedUserId);
        if (selectedUser == null) {
          return null;
        }
      } else if (users.length > 1) {
        // Multiple users: show dialog to select account
        selectedUser = await BiometricWidgets.showAccountSelectionDialog(users);
        if (selectedUser == null) {
          return null;
        }
      } else {
        // Single user: use directly
        selectedUser = users.first;
      }

      // 9. Check biometric enrollment for the selected user
      await _biometricService
          .checkBiometricEnrollmentChanged(selectedUser['userId']!);

      // 10. Perform biometric login API call
      final loginResp = await DioClient().put(
        ApiUrls.biometricLogin,
        {
          "userId": selectedUser['userId'],
          "email": selectedUser['email'],
          "deviceId": deviceId,
          "publicKey": selectedUser['publicKey'],
        },
      );

      if (loginResp != null && loginResp.data['success'] == true) {
        // Parse response using SingleResponse<UserModel>
        final response = SingleResponse<UserModel>.fromJson(
          loginResp.data,
          (json) => UserModel.fromJson(json),
        );

        if (response.success ?? false) {
          final userModel = response.data ?? UserModel();
          return {
            'userId': selectedUser['userId'],
            'token': userModel.token ?? '',
            'refreshToken': userModel.refreshToken ?? '',
            'role': selectedUser['userRole'],
            'email': userModel.email ?? selectedUser['email'],
            'firstName': userModel.firstName ?? '',
            'lastName': userModel.lastName ?? '',
            'isTwoFactorAuthentication':
                userModel.isTwoFactorAuthentication ?? false,
            'smsPermissionStatus': userModel.smsPermissionStatus ?? false,
            'termsAcceptedAt': userModel.termsAcceptedAt ?? '',
          };
        }
      } else {
        final response = SingleResponse<BaseResponse>.fromJson(
          loginResp?.data,
          (json) => BaseResponse.fromJson(json),
        );
        if (loginResp?.statusCode == 403) {
          CustomAlertDialog.showAlertDialog(
            onTap: () {
              Get.back();
              _biometricService.removeKeys(selectedUser!['userId']!);
            },
            title: "Biometric Login Disabled",
            subTitle:
                "For your security, biometric login has been disabled because your password was changed. Please log in using your email and password. You can set up biometric login again after signing in.",
            btnText: 'Log in with Email',
          );
        } else if (loginResp?.statusCode == 404) {
          CustomAlertDialog.showAlertError(
            title: "Alert",
            subTitle: [response.message ?? "User not found."],
          );
        }
        return null;
      }

      return null; // Fallback for any other failure
    } catch (e) {
      return null;
    }
  }

// Helper method to determine if the API error requires re-authentication
  bool _isReauthenticationError(String errorMessage) {
    final lowerMessage = errorMessage.toLowerCase();
    return lowerMessage.contains('invalid device') ||
        lowerMessage.contains('user not found') ||
        lowerMessage.contains('device not registered') ||
        lowerMessage.contains('unauthorized');
  }

  // Synchronize local storage with server data
  Future<void> syncLocalStorageWithServer(
      List<Map<String, String>> serverUsers, String deviceId) async {
    final allKeys = await storage.readAll();
    final serverUserIds = serverUsers.map((u) => u['userId']!).toSet();

    for (var key in allKeys.keys
        .where((k) => k.startsWith(BiometricService.privateKeyPrefix))) {
      final userId = key.replaceFirst(BiometricService.privateKeyPrefix, '');
      if (!serverUserIds.contains(userId)) {
        // Only delete keys if server explicitly indicates user is invalid
        final response =
            await DioClient().get('${ApiUrls.getUsersList}?deviceId=$deviceId');
        if (response != null &&
            response.data['success'] == true &&
            response.data['data'] == null) {
          await _biometricService.removeKeys(userId);
        }
      }
    }
  }

  // String signChallenge(String challenge, String privateKeyPem) {
  //   // Remove PEM headers and decode base64
  //   final keyContent = privateKeyPem
  //       .replaceAll('-----BEGIN PRIVATE KEY-----', '')
  //       .replaceAll('-----END PRIVATE KEY-----', '')
  //       .replaceAll('\n', '');
  //   final keyBytes = base64.decode(keyContent);

  //   // Parse private key
  //   final parser = ASN1Parser(keyBytes);
  //   final seq = parser.nextObject() as ASN1Sequence;
  //   final modulus = (seq.elements?[0] as ASN1Integer).integer;
  //   final exponent = (seq.elements?[1] as ASN1Integer).integer;
  //   final p = (seq.elements?[2] as ASN1Integer).integer;
  //   final q = (seq.elements?[3] as ASN1Integer).integer;

  //   final privateKey = RSAPrivateKey(modulus!, exponent!, p, q);

  //   // Sign the challenge
  //   final signer = RSASigner(SHA256Digest(), '0609608648016503040201')
  //     ..init(true, PrivateKeyParameter<RSAPrivateKey>(privateKey));
  //   final signature = signer.generateSignature(utf8.encode(challenge));
  //   return base64.encode(signature.bytes);
  // }
}
