import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth/error_codes.dart' as auth_error;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pointycastle/export.dart';
import 'package:pointycastle/pointycastle.dart';
import 'package:root_check_flutter/root_check_flutter.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:uuid/uuid.dart';

class BiometricService {
  static final _auth = LocalAuthentication();
  static const _storage = FlutterSecureStorage(
      aOptions: AndroidOptions(
        encryptedSharedPreferences: true,
      ),
      iOptions: IOSOptions(
        accessibility: KeychainAccessibility.first_unlock,
      ));
  static const privateKeyPrefix = 'biometric_private_key';
  static const publicKeyPrefix = 'biometric_public_key';
  static const userRolePrefix = 'biometric_user_role';
  static const fullNamePrefix = 'biometric_full_name';
  static const emailPrefix = 'biometric_email';
  static const _deviceIdKey = 'biometric_device_id';
  static const _failedAttemptsKey = 'biometric_failed_attempts';
  static const int maxFailedAttempts = 3; // Limit to 3 failed attempts
  // Check if biometrics are available
  /// Returns true if device supports biometrics and at least one biometric is enrolled.
  Future<bool> canCheckBiometrics() async {
    try {
      final isSupported = await _auth.isDeviceSupported();
      final canCheck = await _auth.canCheckBiometrics;
      final biometrics = await _auth.getAvailableBiometrics();

      // Device must support biometrics, API must be available, and at least one biometric must be enrolled
      // biometrics.isNotEmpty  -- removed biometric types check because user may have not added fingerlog/faceId.
      return isSupported && canCheck;
    } catch (e) {
      return false;
    }
  }

  // Prompt for biometric authentication

  // Get the number of failed attempts from storage
  Future<int> _getFailedAttempts() async {
    final stored = await _storage.read(key: _failedAttemptsKey);
    return stored != null ? int.parse(stored) : 0;
  }

  Future<int> get failedAttempts async {
    return await _getFailedAttempts();
  }

  Future<void> get resetAttempts async {
    await _resetFailedAttempts();
  }

  // Increment failed attempts
  Future<void> _incrementFailedAttempts() async {
    final currentAttempts = await _getFailedAttempts();
    final newAttempts = currentAttempts + 1;
    await _storage.write(
        key: _failedAttemptsKey, value: newAttempts.toString());
  }

  // Reset failed attempts
  Future<void> _resetFailedAttempts() async {
    await _storage.delete(key: _failedAttemptsKey);
  }

  // Prompt for biometric authentication with attempt limit
  Future<bool> authenticate({String reason = "Authenticate"}) async {
    try {
      // Check failed attempts
      final failedAttempts = await _getFailedAttempts();
      if (failedAttempts >= maxFailedAttempts) {
        // Optionally show an error to the user
        // CustomWidgets.errorSnackBar(
        //     content: "Too many failed attempts. Please try another authentication method.");
        return false;
      }

      // Perform authentication
      final authenticated = await _auth.authenticate(
        localizedReason: reason,
        options:
            const AuthenticationOptions(biometricOnly: true, stickyAuth: true),
      );

      if (authenticated) {
        // Reset counter on successful authentication
        await _resetFailedAttempts();
      } else {
        // Increment counter on failed authentication
        await _incrementFailedAttempts();
      }

      return authenticated;
    } catch (e) {
      debugPrint('Authentication error: $e');
      if (e is PlatformException) {
        switch (e.code) {
          case auth_error.lockedOut: // Android: Too many failed attempts
            CustomAlertDialog.showAlertError(
              title: 'Authentication Failed',
              subTitle: [
                'Biometric authentication is temporarily locked due to too many failed attempts. '
                    'Please try again after 30 seconds or use password login.'
              ],
            );
            return false;
          case auth_error.permanentlyLockedOut: // Android: Permanent lockout
            CustomAlertDialog.showAlertError(
              title: 'Authentication Failed',
              subTitle: [
                'Biometric authentication is permanently locked. Please use password login.'
              ],
            );
            return false;
          case auth_error.notAvailable: // Android/iOS: Biometric not available
            await _incrementFailedAttempts();
            return false;
          case auth_error.notEnrolled: // Android/iOS: No biometrics enrolled
            CustomAlertDialog.showAlertError(
              title: 'Authentication Failed',
              subTitle: [
                'No biometric credentials are enrolled on this device.'
              ],
            );
            return false;
          case auth_error.passcodeNotSet: // iOS: No passcode set
            CustomAlertDialog.showAlertError(
              title: 'Authentication Failed',
              subTitle: [
                'A device passcode is required for biometric authentication.'
              ],
            );
            return false;
          case "biometryLockout": // iOS: Biometric lockout
            CustomAlertDialog.showAlertError(
              title: 'Authentication Failed',
              subTitle: [
                'Biometric authentication is temporarily locked due to too many failed attempts. '
                    'Please try again after 30 seconds or use password login.'
              ],
            );
            return false;

          default:
            // log('Authentication error: ${e.message} (Code: ${e.code})');
            // CustomAlertDialog.showAlertError(
            //   title: e.message ?? 'Authentication Error',
            //   subTitle: [
            //     'Something went wrong during biometric authentication.',
            //   ],
            // );
            return false;
        }
      } else {
        CustomAlertDialog.showAlertError(
          title: 'Authentication Error',
          subTitle: ['An unexpected error occurred. Please try again.'],
        );
        return false;
      }
    }
  }

  /// Gets or creates a consistent device ID using DeviceInfoPlugin, stored in FlutterSecureStorage.
  Future<String> getOrCreateDeviceId() async {
    try {
      // Try reading from secure storage
      String? id = await _storage.read(key: _deviceIdKey);
      if (id != null && id.isNotEmpty) {
        return id;
      }

      // Use DeviceInfoPlugin for device-specific ID
      final deviceInfo = DeviceInfoPlugin();
      String deviceId;
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        deviceId = androidInfo.id ?? const Uuid().v4();
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        deviceId = iosInfo.identifierForVendor ?? const Uuid().v4();
      } else {
        deviceId = const Uuid().v4();
      }

      // Store in secure storage
      await _storage.write(key: _deviceIdKey, value: deviceId);
      return deviceId;
    } catch (e, stackTrace) {
      // Fallback to UUID if all else fails
      final id = const Uuid().v4();
      // Store temporarily to maintain session consistency
      await _storage.write(key: _deviceIdKey, value: id);
      return id;
    }
  }

  // Generate key pair and store private key securely
  Future<String?> enrollBiometrics(
      String userId, String userRole, String email, String fullName) async {
    try {
      final keyPair = _generateRSAKeyPair();
      final publicKeyPem =
          _encodePublicKeyToPem(keyPair.publicKey as RSAPublicKey);
      final privateKeyPem =
          _encodePrivateKeyToPem(keyPair.privateKey as RSAPrivateKey);

      // Store private key, public key, user role, and email
      await _storage.write(
          key: '$privateKeyPrefix$userId', value: privateKeyPem);
      await _storage.write(key: '$publicKeyPrefix$userId', value: publicKeyPem);
      await _storage.write(key: '$userRolePrefix$userId', value: userRole);
      await _storage.write(key: '$emailPrefix$userId', value: email);
      await _storage.write(key: '$fullNamePrefix$userId', value: fullName);

      return publicKeyPem;
    } catch (e, stackTrace) {
      return null;
    }
  }

  // Retrieve user role for a user
  Future<String?> getUserRole(String userId) async {
    return await _storage.read(key: '$userRolePrefix$userId');
  }

  // Retrieve email for a user
  Future<String?> getEmail(String userId) async {
    return await _storage.read(key: '$emailPrefix$userId');
  }

  // Retrieve full name for a user
  Future<String?> getFullName(String userId) async {
    return await _storage.read(key: '$fullNamePrefix$userId');
  }

  /// Removes all biometric keys for a specific user.
  Future<void> removeKeys(String userId) async {
    await _storage.delete(key: '$privateKeyPrefix$userId');
    await _storage.delete(key: '$publicKeyPrefix$userId');
    await _storage.delete(key: '$userRolePrefix$userId');
    await _storage.delete(key: '$emailPrefix$userId');
    await _storage.delete(key: '$fullNamePrefix$userId');
  }

  // Updated method to delete device registration for a specific user
  Future<bool> deleteDevice(String userId) async {
    try {
      final deviceId = await getOrCreateDeviceId();
      // Include userId in the API call if required by the server
      final response = await DioClient()
          .put('${ApiUrls.deleteDevice}?deviceId=$deviceId&userId=$userId', {});
      if (response != null && response.data['success'] == true) {
        // Remove only the specific user's keys
        await removeKeys(userId);
        return true;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  /// Checks if biometric authentication is enrolled for a specific user.
  /// Returns true if the user has a stored key pair, indicating biometric enrollment.
  Future<bool> isBiometricEnrolled(String userId) async {
    try {
      bool canCheck = await canCheckBiometrics();
      // log(
      //     "Checking biometric enrollment for userId: $userId, canCheck: $canCheck");
      if (!canCheck) return false;

      String? privateKey = await _storage.read(key: '$privateKeyPrefix$userId');
      String? publicKey = await _storage.read(key: '$publicKeyPrefix$userId');
      String? userRole = await _storage.read(key: '$userRolePrefix$userId');
      String? email = await _storage.read(key: '$emailPrefix$userId');
      String? fullName = await _storage.read(key: '$fullNamePrefix$userId');

      // log("Private key exists: ${privateKey != null}");
      // log("Public key exists: ${publicKey != null}");
      // log("User role exists: ${userRole != null}");
      // log("Email exists: ${email != null}");
      if (privateKey == null ||
          publicKey == null ||
          userRole == null ||
          email == null ||
          fullName == null) {
        if (privateKey != null ||
            publicKey != null ||
            userRole != null ||
            email != null ||
            fullName != null) {
          await removeKeys(userId);
        }
        return false;
      }

      return true;
    } catch (e) {
      return false;
    }
  }

  // Retrieve private key for user
  Future<String?> getPrivateKey(String userId) async {
    return await _storage.read(key: '$privateKeyPrefix$userId');
  }

  // Remove keys for user
  // Future<void> removeKeys(String userId) async {
  //   await _storage.delete(key: '$privateKeyPrefix$userId');
  //   await _storage.delete(key: '$publicKeyPrefix$userId');
  // }

  AsymmetricKeyPair<PublicKey, PrivateKey> _generateRSAKeyPair() {
    final keyParams =
        RSAKeyGeneratorParameters(BigInt.parse('65537'), 2048, 12);
    final secureRandom = FortunaRandom();
    final random = Uint8List(32);
    final rng = Random.secure();
    for (int i = 0; i < random.length; i++) {
      random[i] = rng.nextInt(256);
    }
    secureRandom.seed(KeyParameter(random));
    final generator = RSAKeyGenerator()
      ..init(ParametersWithRandom(keyParams, secureRandom));
    return generator.generateKeyPair();
  }

  String _encodePublicKeyToPem(RSAPublicKey publicKey) {
    try {
      // Create the RSAPublicKey structure (modulus, exponent)
      final rsaPublicKey = ASN1Sequence()
        ..add(ASN1Integer(publicKey.modulus!))
        ..add(ASN1Integer(publicKey.exponent!));

      // log("Public Key Modulus: ${publicKey.modulus}");
      // log("Public Key Exponent: ${publicKey.exponent}");

      final encodedRsaPublicKey = rsaPublicKey.encode();

      // Wrap in SubjectPublicKeyInfo
      final algorithm = ASN1Sequence()
        ..add(ASN1ObjectIdentifier.fromIdentifierString(
            '1.2.840.113549.1.1.1')) // RSA OID
        ..add(ASN1Null());

      final subjectPublicKeyInfo = ASN1Sequence()
        ..add(algorithm)
        ..add(ASN1BitString(stringValues: encodedRsaPublicKey));

      final encoded = subjectPublicKeyInfo.encode();

      final dataBase64 = base64.encode(encoded);
      // log(
      //     '-----BEGIN PUBLIC KEY-----\n$dataBase64\n-----END PUBLIC KEY-----');
      return dataBase64;
    } catch (e, stackTrace) {
      throw Exception('Failed to encode RSA public key: $e');
    }
  }

  String _encodePrivateKeyToPem(RSAPrivateKey privateKey) {
    try {
      final p = privateKey.p!;
      final q = privateKey.q!;
      final privateExponent = privateKey.privateExponent!;
      final modulus = privateKey.modulus!;
      final publicExponent = privateKey.exponent!;

      final dp = privateExponent % (p - BigInt.one);
      final dq = privateExponent % (q - BigInt.one);
      final qInv = q.modInverse(p);

      // log("Private Key Modulus: $modulus");
      // log("Private Key Public Exponent: $publicExponent");
      // log("Private Key Private Exponent: $privateExponent");
      // log("Private Key p: $p");
      // log("Private Key q: $q");
      // log("Private Key dp: $dp");
      // log("Private Key dq: $dq");
      // log("Private Key qInv: $qInv");

      final version = ASN1Integer(BigInt.zero);
      final privateKeySequence = ASN1Sequence()
        ..add(version)
        ..add(ASN1Integer(modulus))
        ..add(ASN1Integer(publicExponent))
        ..add(ASN1Integer(privateExponent))
        ..add(ASN1Integer(p))
        ..add(ASN1Integer(q))
        ..add(ASN1Integer(dp))
        ..add(ASN1Integer(dq))
        ..add(ASN1Integer(qInv));

      final encodedPrivateKey = privateKeySequence.encode();

      final algorithm = ASN1Sequence()
        ..add(ASN1ObjectIdentifier.fromIdentifierString('1.2.840.113549.1.1.1'))
        ..add(ASN1Null());

      final privateKeyInfo = ASN1Sequence()
        ..add(version)
        ..add(algorithm)
        ..add(ASN1OctetString(octets: encodedPrivateKey));

      final encoded = privateKeyInfo.encode();

      final dataBase64 = base64.encode(encoded);
      // log(
      //     '-----BEGIN PRIVATE KEY-----\n$dataBase64\n-----END PRIVATE KEY-----');
      return dataBase64;
    } catch (e, stackTrace) {
      throw Exception('Failed to encode RSA private key: $e');
    }
  }

  // Future<void> clearAllBiometricKeys() async {
  //   final allKeys = await _storage.readAll();
  //   for (var key in allKeys.keys) {
  //     if (key.startsWith(BiometricService.privateKeyPrefix) ||
  //         key.startsWith(BiometricService.publicKeyPrefix)) {
  //       await _storage.delete(key: key);
  //       log('Removed biometric key: $key');
  //     }
  //   }
  // }

  /// Checks if biometric enrollment data (public key) still exists.
  /// If missing, clears all biometric keys for the specific user.
  Future<void> checkBiometricEnrollmentChanged(String userId) async {
    try {
      final publicKey = await _storage.read(key: '$publicKeyPrefix$userId');

      if (publicKey == null) {
        // Clear biometric-related keys for this user
        await removeKeys(userId);

        // Optionally notify the user with a UI alert/snackbar
        // CustomWidgets.errorSnackBar(content: "Biometric enrollment changed. Please re-enroll biometrics.");
      } else {}
    } catch (e) {}
  }

  /// Retrieves a list of user IDs that have valid biometric enrollment data stored locally.
  /// A user is considered enrolled if private key, public key, user role, and email are all present.
  Future<List<Map<String, String>>> getLocallyEnrolledUserIds() async {
    try {
      // Read all keys from secure storage
      final allKeys = await _storage.readAll();
      final enrolledUsers = <Map<String, String>>[];

      // Iterate through all keys to find those starting with privateKeyPrefix
      for (var key in allKeys.keys) {
        if (key.startsWith(privateKeyPrefix)) {
          // Extract userId from the key (remove the prefix)
          final userId = key.replaceFirst(privateKeyPrefix, '');

          // Check if all required keys exist for this userId
          final privateKey = allKeys[key];
          final publicKey = allKeys['$publicKeyPrefix$userId'];
          final userRole = allKeys['$userRolePrefix$userId'];
          final email = allKeys['$emailPrefix$userId'];
          final fullName = allKeys['$fullNamePrefix$userId'];

          // Only include userId, userRole, and fullName if all biometric enrollment data is present
          if (privateKey != null &&
              publicKey != null &&
              userRole != null &&
              email != null &&
              fullName != null) {
            enrolledUsers.add({
              'userId': userId,
              'userRole': userRole,
              'fullName': fullName,
            });
          } else {
            // Clean up partial data to maintain consistency
            if (privateKey != null ||
                publicKey != null ||
                userRole != null ||
                email != null ||
                fullName != null) {
              // await removeKeys(userId);
            }
          }
        }
      }

      return enrolledUsers;
    } catch (e) {
      return [];
    }
  }

  /// Checks if the device is rooted (Android) or jailbroken (iOS).
  Future<bool> isDeviceSecure() async {
    return !(await RootCheckFlutter.isDeviceRooted);
  }
}
