import 'dart:async';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:file_picker/file_picker.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/biometric_service/biometric_service.dart';
import 'package:showphaze/clients/socket_client.dart';
import 'package:showphaze/network/model/admin_model/airport.dart';
import 'package:showphaze/network/model/admin_model/oneOnOne_room_model.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/new_request_event_model.dart';
import 'package:showphaze/network/model/positions_model.dart';
import 'package:showphaze/network/model/reported_issue_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/network/model/agreement_document_model.dart';
import 'package:showphaze/network/notifications_services.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/services/device_registration_service.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/client_side/home/controller/submitted_event_controller.dart';
import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
import 'package:posthog_flutter/posthog_flutter.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';

import '../../../network/client/api_url.dart';
import '../../../network/client/dio_client.dart';
import '../../../network/model/admin_model/contractor.dart';
import '../../../network/model/common_models/single_model.dart';
import '../../../network/model/third_party_contractor.dart'
    show ThirdPartyContractor;
import '../../../routes/constants_keys.dart';
import '../../../widgets/custom_widgets.dart';

class OnboardingController extends GetxController {
  var pageIndex = 0.obs;
  var isLoggedOut = false.obs;
  var isThirdPartyContractor = false.obs;
  var isThirdPartyDataLoaded = false.obs;
  var radioOption = 0.obs;
  var isVendor = false.obs;
  RxList<UserModel> serverUsers = <UserModel>[].obs; // Store all fetched users
  var isBiometricAvailable = false.obs; // Track biometric availability
  var isBiometricProcessing = false.obs; // Track biometric login processing
  final BiometricService biometricService =
      BiometricService(); // Biometric service instance
  // bool isFromAdmin = Get.arguments?["isFromAdmin"] ?? false;
  // bool isFromClient = Get.arguments?["isFromClient"] ?? false;

  var thirdPartyContractors = <ThirdPartyContractor>[].obs;
  var filteredThirdPartyContractors = <ThirdPartyContractor>[].obs;
  var selectedThirdPartyContractor = Rxn<ThirdPartyContractor>();
  var isLoadingThirdParty = false.obs;

  RxList<Map<String, String>> selectedPlaces = <Map<String, String>>[].obs;

  RxList<Airport> airports = RxList(<Airport>[]);
  RxList<Airport> localAirports = RxList(<Airport>[]);
  RxList<Airport> additionalAirports = RxList(<Airport>[]);
  var lat = "0.0".obs;
  var long = "0.0".obs;

  var imageFile = File("").obs;
  var imageUrl = "".obs;
  var resumeFile = File("").obs; // Added resume file observable
  var certificateFile = File("").obs; // Added certificate file observable

  var city = "Select City".obs;
  var selectedApproveLoader = ''.obs;

  var state = "Select State".obs;

  var positionsList = <Positions>[].obs;
  final RxList<Positions> selectedPositions = <Positions>[].obs;
  final RxMap<String, List<String>> whatPreferMap =
      <String, List<String>>{}.obs;

  var filteredPositionsList = <Positions>[].obs;

  var reportedIssuesList = <ReportedIssues>[].obs;

  var isDisableEmail = false.obs;

  var userModel = UserModel().obs;
  var getContractorModel = Contractor().obs;
  var agreementDocuments = <AgreementDocumentModel>[].obs;
  var filteredAgreementDocuments = <AgreementDocumentModel>[].obs;

  var isLoading = false.obs;
  var isScreenLoading = false.obs;
  var acceptedDocs =
      <int, bool>{}.obs; // To track document acceptance reactively
  var newRequestList = <Events>[].obs;

  var isTerms = false.obs;
  var isSmsPermissionStatus = false.obs;
  static bool isDataSavedGlobal = false;

  Future<List<Positions>> getData(filter) async {
    return positionsList;
  }

  // Reactive state for preferences
  var preferences = <String, bool>{}.obs;

  // Reactive state for expansion
  var isExpandedNecessary = false.obs;
  var isExpandedOptional = false.obs;
  UserRole? mapUserRole(String? role) {
    if (role == null) return null;
    switch (role.toLowerCase()) {
      case 'superadmin':
        return UserRole.SUPER_ADMIN;
      case 'admin':
        return UserRole.ADMIN;
      case 'client':
        return UserRole.CLIENT;
      case 'contractor':
        return UserRole.CONTRACTOR;
      case 'coordinator':
        return UserRole.COORDINATOR; // Fixed
      case 'freelanceec': // Add this
        // return UserRole.FREELANCE_EC;
        return UserRole.FREELANCE_EC;
      default:
        return null;
    }
  }

  Future<void> resendSignupLink(String contractorId) async {
    try {
      CustomWidgets.showLoader();
      final response = await DioClient().put(
        "${ApiUrls.sendSignupLinkViaSms}?contractorId=$contractorId",
        {},
      );
      CustomWidgets.hideLoader();

      if (response != null && response.statusCode == 200) {
        CustomWidgets.successSnackBar(
            content: response.data['message'] ?? "Link resent successfully");
      } else {
        CustomWidgets.errorSnackBar(
            content: response?.data['message'] ?? "Failed to resend link");
      }
    } catch (e) {
      CustomWidgets.hideLoader();
      CustomWidgets.errorSnackBar(content: "An error occurred");
    }
  }

  Future<void> pickResumeFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null) {
      resumeFile.value = File(result.files.single.path!);
    } else {
      // User canceled the picker
    }
  }

  Future<void> pickCertificateFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null) {
      certificateFile.value = File(result.files.single.path!);
    } else {
      // User canceled the picker
    }
  }

  // Fetch email link data from Redis with expiry validation
  Future<Map<String, dynamic>?> fetchEmailLinkData(String redisId) async {
    try {
      debugPrint('🔄 Fetching data from Redis for ID: $redisId');

      final response = await DioClient().get(
        '${ApiUrls.getEmailLinkData}?dataId=$redisId',
      );

      if (response != null && response.statusCode == 200) {
        debugPrint('✅ Successfully fetched data from Redis');

        // Check if response has data
        if (response.data != null && response.data['data'] != null) {
          final data = response.data['data'] as Map<String, dynamic>;

          // Check if the link has expired
          if (data['expiryTimestamp'] != null) {
            final expiryTimestamp = data['expiryTimestamp'] as int;
            final currentUtcTime =
                DateTime.now().toUtc().millisecondsSinceEpoch;

            debugPrint('🕐 Expiry timestamp: $expiryTimestamp');
            debugPrint('🕐 Current UTC time: $currentUtcTime');

            // If expiryTimestamp is before current time, the link has expired
            if (currentUtcTime > expiryTimestamp) {
              debugPrint('❌ Link has expired');

              // Show expired link dialog
              Get.dialog(
                AlertDialog(
                  backgroundColor: blackColor,
                  shape: RoundedRectangleBorder(
                    side: const BorderSide(color: pinkColor, width: 2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  title: const CustomText(
                    text: "Expired Link",
                    textColor: whiteColor,
                    textSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                  content: const CustomText(
                    text: "Signup Link Expired!",
                    textColor: whiteColor,
                    textSize: 12,
                  ),
                  actions: [
                    TextButton(
                      onPressed: () =>
                          Get.offAllNamed(Routes.loginOptionScreen),
                      style: TextButton.styleFrom(
                        backgroundColor: pinkColor,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const CustomText(
                        text: "Back to Login",
                        textColor: whiteColor,
                        textSize: 12,
                      ),
                    ),
                  ],
                ),
                barrierDismissible: false,
              );

              return null;
            }
          }

          return data;
        } else {
          debugPrint('⚠️ No data found in Redis response');
          return null;
        }
      } else {
        // Show error snackbar when status code is not 200
        debugPrint(
            '❌ Failed to fetch data: Status code ${response?.statusCode}');
        CustomWidgets.errorSnackBar(
          content: "${response?.data['message']}",
        );
        return null;
      }
    } catch (e) {
      debugPrint('❌ Error fetching email link data: $e');
      CustomWidgets.errorSnackBar(
        content: 'An error occurred while fetching data. Please try again.',
      );
      return null;
    }
  }

  Future<void> fetchThirdPartyContractors({String search = ""}) async {
    try {
      isLoadingThirdParty.value = true;

      final response = await DioClient()
          .get("${ApiUrls.getThirdPartyContractors}?search=$search");

      if (response != null && response.statusCode == 200) {
        var data = response.data['data'] as List;
        // Filter out contractors with empty or null company names
        thirdPartyContractors.value = data
            .map((json) => ThirdPartyContractor.fromJson(json))
            .where((contractor) =>
                contractor.companyName != null &&
                contractor.companyName!.trim().isNotEmpty)
            .toList();
        filteredThirdPartyContractors.value = thirdPartyContractors;
        isThirdPartyDataLoaded.value = true;
      }
    } catch (e) {
    } finally {
      isLoadingThirdParty.value = false;
    }
  }

  void filterThirdPartyContractors(String query) {
    if (query.isEmpty) {
      // Filter out contractors with empty or null company names
      filteredThirdPartyContractors.value = thirdPartyContractors
          .where((contractor) =>
              contractor.companyName != null &&
              contractor.companyName!.trim().isNotEmpty)
          .toList();
    } else {
      // Filter by query and exclude empty company names
      filteredThirdPartyContractors.value = thirdPartyContractors
          .where((contractor) =>
              contractor.companyName != null &&
              contractor.companyName!.trim().isNotEmpty &&
              contractor.companyName!
                  .toLowerCase()
                  .contains(query.toLowerCase()))
          .toList();
    }
  }

  Future<void> updateUserProfile({bool showLoader = false}) async {
    if (showLoader) {
      isScreenLoading.value = true;
    }
    try {
      final value = await DioClient().get(ApiUrls.getUserProfile);
      if (value != null && value.statusCode == 200) {
        // Get existing user data
        final storage = Get.find<Storage>();
        final existingUser = storage.restoreUserData();

        // New data from server
        final newUser = UserModel.fromJson(value.data['data']);
        // Merge: update fields from newUser, keep others from existingUser
        final mergedUser = existingUser.copyWithNonNull(newUser);

        userModel.value = mergedUser;

        // Store merged user data
        storage.storeUserData(mergedUser);
      }
    } catch (e) {
    } finally {
      if (showLoader) {
        isScreenLoading.value = false;
      }
    }
  }

  Future<T> _decodeInBackground<T>(Map<String, dynamic> jsonData,
      T Function(Map<String, dynamic>) fromJson) async {
    return await compute(fromJson, jsonData);
  }

  hitGetPositionsApi({bool showLoader = true}) async {
    try {
      if (showLoader) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          CustomWidgets.showLoader();
        });
      }
      await DioClient().get(ApiUrls.fetchPositions).then((value) async {
        if (value != null) {
          if (showLoader) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              CustomWidgets.hideLoader();
            });
          }
          // CustomWidgets.hideLoader();
          final decodedData = await _decodeInBackground(
              value.data,
              (json) => SingleResponse<PositionsModel>.fromJson(
                    json,
                    (innerJson) => PositionsModel.fromJson(innerJson),
                  ));
          // var response = SingleResponse<PositionsModel>.fromJson(
          //   value.data,
          //   (json) => PositionsModel.fromJson(json),
          // );
          if (decodedData.success ?? false) {
            positionsList.value = decodedData.data?.positions ?? [];
          } else {
            CustomWidgets.errorSnackBar(
                content: decodedData.message.toString());
          }
        }
      });
    } catch (e) {
      if (showLoader) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          CustomWidgets.hideLoader();
        });
      }
      debugPrint("Error fetching positions: $e");
    }
  }

  hitGetContractorByIdV5({contractorId}) async {
    isLoading.value = true;
    try {
      final response = await DioClient().get(
        "${ApiUrls.getContractorByIdV5}?contractorId=$contractorId",
      );
      isLoading.value = false;
      if (response != null && response.data != null) {
        // print("response.data['message']");
        if (response.data['message'] ==
            "The signup process associated with this link has already been completed.") {
          String message =
              response.data['message'] ?? "This link is no longer valid.";
          Get.dialog(
            AlertDialog(
              backgroundColor: blackColor,
              shape: RoundedRectangleBorder(
                side: const BorderSide(color: pinkColor, width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
              title: const CustomText(
                text: "Expired Link",
                textColor: whiteColor,
                textSize: 14,
                fontWeight: FontWeight.bold,
              ),
              content: CustomText(
                text: message,
                textColor: whiteColor,
                textSize: 12,
              ),
              actions: [
                TextButton(
                  onPressed: () => Get.offAllNamed(Routes.loginOptionScreen),
                  style: TextButton.styleFrom(
                    backgroundColor: pinkColor,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const CustomText(
                    text: "Back to Login",
                    textColor: whiteColor,
                    textSize: 12,
                  ),
                ),
              ],
            ),
            barrierDismissible: false,
          );
          return null;
        }
        var result = SingleResponse<Contractor>.fromJson(
          response.data,
          (json) => Contractor.fromJson(json),
        );
        if (result.success ?? false) {
          getContractorModel.value = result.data ?? Contractor();
          return getContractorModel.value;
        } else {
          CustomWidgets.errorSnackBar(content: result.message.toString());
        }
      }
    } catch (e) {
      isLoading.value = false;
      debugPrint("Error fetching contractor details: $e");
    }
    return null;
  }

  hitGetReportedIssuesApi() async {
    isLoading.value = true;
    UserModel userModel = Get.find<Storage>().restoreUserData();
    await DioClient()
        .get(
            "${ApiUrls.getAllReportedIssueOfContractor}?contractorId=${userModel.id ?? ""}")
        .then((value) {
      isLoading.value = false;
      if (value != null) {
        // Check if response contains an error field
        if (value.data != null && value.data['error'] != null) {
          reportedIssuesList.value = []; // Clear the list to show empty state
          return;
        }

        var response = SingleResponse<ReportedIssueModel>.fromJson(
          value.data,
          (json) => ReportedIssueModel.fromJson(json),
        );
        if (response.success ?? false) {
          reportedIssuesList.value = response.data?.reportedIssues ?? [];
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  // Add a flag and completer to prevent recursive refreshing and sync concurrent calls
  bool _isRefreshing = false;
  Completer<String>? _refreshCompleter;

  Future<String> checkLoginTimeStamp() async {
    // If a refresh is already in progress, wait for it
    if (_isRefreshing && _refreshCompleter != null) {
      await _refreshCompleter!.future;
      return "";
    }

    String timeStamp =
        Get.find<Storage>().getValue(ConstantKeys.loginTimeStamps) ?? "";
    if (timeStamp.isNotEmpty) {
      DateTime currentTime = DateTime.now();
      Duration timeDifference =
          currentTime.difference(DateTime.parse(timeStamp));
      if (timeDifference.inSeconds >= 29) {
        await hitRefreshTokenContractor();
      }
    }
    return "";
  }

  Future<String> hitRefreshTokenContractor() async {
    if (_isRefreshing && _refreshCompleter != null) {
      return _refreshCompleter!.future;
    }

    _isRefreshing = true;
    _refreshCompleter = Completer<String>();

    try {
      String refreshToken =
          Get.find<Storage>().getValue(ConstantKeys.refreshToken) ?? "";
      if (refreshToken.isNotEmpty) {
        var params = {"refreshToken": refreshToken};

        try {
          var result = await DioClient().post(
              ApiUrls.refreshTokenContractor, params,
              isFromRefreshToken: true);

          // Check if result is not null before proceeding
          if (result != null) {
            if (result.statusCode == 200) {
              Get.find<Storage>().storeValue(
                  ConstantKeys.userToken, result.data["token"] ?? "");
              Get.find<Storage>().storeValue(
                  ConstantKeys.loginTimeStamps, DateTime.now().toString());
            } else if (result.statusCode == 501) {
              // Token invalid or expired, log out user
              // Get.find<Storage>().storeValue(ConstantKeys.loginTimeStamps, "");
              // await logOutApi();
              // Get.offAllNamed(Routes.loginOptionScreen);
            } else if (result.data != null &&
                (result.data['message']?.toString()) ==
                    "Refresh token has expired") {
              // Handle custom backend error messages
              Get.find<Storage>().storeValue(ConstantKeys.loginTimeStamps, "");
              await logOutApi();
              // Get.offAllNamed(Routes.loginOptionScreen);
            } else {
              // Handle other response statuses
            }
          } else {
            // If result is null, treat as a server connectivity issue
          }
        } catch (e) {
          // Handle network or server errors gracefully
          // Don't log out the user immediately on network errors
          // Instead, let them continue with potentially expired token
          // The next API call will handle authentication failure if needed
        }
      }
    } finally {
      _isRefreshing = false;
      if (_refreshCompleter != null && !_refreshCompleter!.isCompleted) {
        _refreshCompleter!.complete("");
      }
      _refreshCompleter = null;
    }
    return "";
  }

  logOutApi({bool showConfirm = false}) async {
    if (showConfirm) {
      CustomAlertDialog.showAlertDialog(
        onTap: () {
          Get.back(); // close dialog
          _performLogout();
        },
        title: "Logout",
        subTitle: "Are you sure you want to logout?",
        btnText: "Logout",
      );
    } else {
      _performLogout();
    }
  }

  _performLogout() async {
    // Set logout flag immediately and cancel pending requests to prevent token errors
    Get.find<Storage>().storeValue(ConstantKeys.userLogOut, true);
    DioClient().cancelAllRequests();

    UserModel userModel = Get.find<Storage>().restoreUserData();
    String deviceToken = await NotificationServices().getDeviceToken();

    if (deviceToken.isNotEmpty && (userModel.email?.isNotEmpty ?? false)) {
      var formData = {"email": userModel.email, "deviceToken": deviceToken};
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        CustomWidgets.showLoader();
      });
      String url;
      if (userModel.userRole == "FreelanceEC") {
        url = ApiUrls.logOutFreelanceEc;
      } else {
        url = ApiUrls.logout;
      }
      await DioClient().post(url, formData).then((value) {
        newRequestList.clear();
        Get.put(BuildYourEventController()).clearData();
        WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
          CustomWidgets.hideLoader();
        });
        // Get.back();
        if (value != null) {
          // Stop device registration service before clearing storage
          DeviceRegistrationService.instance.stopPeriodicRegistration();

          Get.find<Storage>().box.write("model", null);
          Get.find<Storage>().clearData();

          // Reset the socket client singleton instance to ensure fresh connection on next login
          SocketClient.reset();

          userModel = UserModel();
          this.userModel.value = userModel;

          Get.find<Storage>().storeValue(
              ConstantKeys.userLogOut, true); // Explicitly clear userToken

          DioClient().cancelAllRequests(); // Cancel all pending requests

          try {
            Posthog()
                .reset(); // fire-and-forget: no await needed in .then() callback
          } catch (e) {
            // Ignore PostHog errors
          }

          Get.offAllNamed(Routes.loginOptionScreen);

          if (value.data["status"] == 200) {
            // Get.find<Storage>().box.remove("model");
          }
        }
      });
    }
  }

  Future<void> hitGetAgreementDocumentsApi() async {
    try {
      isLoading.value = true;
      final response =
          await DioClient().get(ApiUrls.getAgreementDocumentsForMobile);
      isLoading.value = false;

      if (response != null && response.statusCode == 200) {
        var data = response.data['result'] as List;
        agreementDocuments.value =
            data.map((json) => AgreementDocumentModel.fromJson(json)).toList();

        // Filter based on user model contractortype
        filterAgreementDocuments();
      }
    } catch (e) {
      isLoading.value = false;
      debugPrint("Error fetching agreement documents: $e");
    }
  }

  void filterAgreementDocuments() {
    // Prefer controller's userModel; fall back to storage if not yet populated
    String? type = userModel.value.contractorType;
    if (type == null || type.isEmpty) {
      type = Get.find<Storage>().restoreUserData().contractorType;
    }
    if (type == null || type.isEmpty) {
      filteredAgreementDocuments.value = agreementDocuments;
    } else {
      filteredAgreementDocuments.value = agreementDocuments
          .where(
              (doc) => doc.contractorType?.toLowerCase() == type!.toLowerCase())
          .toList();
    }
  }

  /// Builds a dynamic payload from the fetched documents and calls updateSmsStatus.
  /// For each document, uses doc.type to build:
  ///   - {type}Consent: true
  ///   - {type}Url: doc.url
  Future<bool> hitUpdateAgreementStatusApi() async {
    try {
      isLoading.value = true;

      // Build dynamic payload from the filtered documents
      final Map<String, dynamic> payload = {};
      for (final doc in filteredAgreementDocuments) {
        final String? docType = doc.type;
        if (docType != null && docType.isNotEmpty) {
          payload['${docType}Consent'] = true;
          payload['${docType}Url'] = doc.url ?? '';
        }
      }
      print(payload);
      final String userId = Get.find<Storage>().restoreUserData().id ?? '';
      final response = await DioClient().put(
          '${ApiUrls.updateContractorAgreementStatus}?userId=$userId', payload);
      isLoading.value = false;

      if (response != null && response.statusCode == 200) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      isLoading.value = false;
      debugPrint("Error updating SMS status: $e");
      return false;
    }
  }

  Future<void> checkLocalBiometricAvailability({
    required bool isFromAdmin,
    required bool isFromClient,
    required bool isFromFreelanceEC,
  }) async {
    try {
      bool canCheckBiometrics = await biometricService.canCheckBiometrics();
      if (!canCheckBiometrics) {
        isBiometricAvailable.value = false;
        return;
      }

      String targetRole = isFromFreelanceEC
          ? 'FreelanceEC'
          : isFromClient
              ? 'client'
              : isFromAdmin
                  ? 'admin'
                  : 'contractor';

      // Check locally enrolled users first
      List<Map<String, String>> locallyEnrolledUsers =
          await biometricService.getLocallyEnrolledUserIds();

      // Filter locally enrolled users by role
      for (var user in locallyEnrolledUsers) {
        String userId = user['userId']!;
        String userRole = user['userRole']!;
        bool isRoleValid = targetRole.toLowerCase() == 'admin'
            ? ['superadmin', 'admin', 'coordinator']
                .contains(userRole.toLowerCase())
            : userRole.toLowerCase() == targetRole.toLowerCase();

        if (isRoleValid) {
          bool isEnrolled = await biometricService.isBiometricEnrolled(userId);
          if (isEnrolled) {
            isBiometricAvailable.value = true;
            return; // Exit after finding the first valid user
          }
        } else {}
      }

      // Fallback to server users (optional, for completeness)
      String deviceId = await biometricService.getOrCreateDeviceId();
      if (deviceId.isEmpty) {
        isBiometricAvailable.value = false;
        return;
      }

      final response =
          await DioClient().get("${ApiUrls.getUsersList}?deviceId=$deviceId");
      if (response != null && response.data != null) {
        var userListResponse = ListResponse<UserModel>.fromJson(
          response.data,
          (json) => UserModel.fromJson(json),
        );
        if ((userListResponse.success ?? false) &&
            userListResponse.data != null) {
          serverUsers.assignAll(userListResponse.data!);
          List<UserModel> filteredUsers = userListResponse.data!.where((user) {
            if (targetRole.toLowerCase() == 'admin') {
              return ['superAdmin', 'admin', 'coordinator']
                  .contains(user.userRole?.toLowerCase());
            }
            return user.userRole?.toLowerCase() == targetRole.toLowerCase();
          }).toList();

          for (var user in filteredUsers) {
            bool isEnrolled =
                await biometricService.isBiometricEnrolled(user.userId ?? '');
            if (isEnrolled) {
              isBiometricAvailable.value = true;
              return;
            }
          }
        } else {}
      } else {}

      isBiometricAvailable.value = false;
    } catch (e) {
      isBiometricAvailable.value = false;
    }
  }

  Future<void> checkBiometricAvailability({
    required bool isFromAdmin,
    required bool isFromClient,
    required bool isFromFreelanceEC,
  }) async {
    try {
      isBiometricAvailable.value = false;
      bool canCheckBiometrics = await biometricService.canCheckBiometrics();
      if (!canCheckBiometrics) {
        return;
      }

      String targetRole = isFromFreelanceEC
          ? 'FreelanceEC'
          : isFromClient
              ? 'client'
              : isFromAdmin
                  ? 'admin'
                  : 'contractor';

      // Check locally enrolled users first
      List<Map<String, String>> locallyEnrolledUsers =
          await biometricService.getLocallyEnrolledUserIds();

      // Filter locally enrolled users by role
      for (var user in locallyEnrolledUsers) {
        String userId = user['userId']!;
        String userRole = user['userRole']!;
        bool isRoleValid = targetRole.toLowerCase() == 'admin'
            ? ['superadmin', 'admin', 'coordinator']
                .contains(userRole.toLowerCase())
            : userRole.toLowerCase() == targetRole.toLowerCase();

        if (isRoleValid) {
          bool isEnrolled = await biometricService.isBiometricEnrolled(userId);
          if (isEnrolled) {
            isBiometricAvailable.value = true;
            return; // Exit after finding the first valid user
          }
        } else {}
      }

      // Fallback to server users (optional, for completeness)
      String deviceId = await biometricService.getOrCreateDeviceId();
      if (deviceId.isEmpty) {
        return;
      }

      final response =
          await DioClient().get("${ApiUrls.getUsersList}?deviceId=$deviceId");

      if (response != null && response.data != null) {
        var userListResponse = ListResponse<UserModel>.fromJson(
          response.data,
          (json) => UserModel.fromJson(json),
        );

        if ((userListResponse.success ?? false) &&
            userListResponse.data != null) {
          serverUsers.assignAll(userListResponse.data!); // Store all users
          List<UserModel> filteredUsers = userListResponse.data!.where((user) {
            if (targetRole.toLowerCase() == 'admin') {
              return ['superAdmin', 'admin', 'coordinator']
                  .contains(user.userRole?.toLowerCase());
            }
            return user.userRole?.toLowerCase() == targetRole.toLowerCase();
          }).toList();

          for (var user in filteredUsers) {
            bool isEnrolled =
                await biometricService.isBiometricEnrolled(user.userId ?? '');
            if (isEnrolled) {
              isBiometricAvailable.value = true;
              return; // Exit after finding the first enrolled user
            }
          }
        } else {}
      } else {}
    } catch (e) {}
  }

  onApproveButtonClick(String id, String sessionId) async {
    // selectedApproveLoader.value = id; // Set the loader ID
    try {
      CustomWidgets.showLoader();
      final response = await DioClient().patch(
        "${ApiUrls.clientApprovedTimeChange}?sessionId=$sessionId&id=$id",
        {},
      );

      if (response != null && response.statusCode == 200) {
        CustomWidgets.successSnackBar(content: "Approved hours Successfully");
        Get.find<SubmittedEventsController>().hitGetSessionPositions(sessionId);
        Get.back();
      }
      CustomWidgets.hideLoader();
    } catch (error) {
      CustomWidgets.hideLoader();
      CustomWidgets.errorSnackBar(content: "Failed to update hours.");
    }
    update(); // Update the UI
  }

  final RxList<Airport> searchResults = <Airport>[].obs;
  final RxInt currentSearchIndex = (-1).obs;
  Timer? _searchDebounce;

  Future<void> searchAirports(String query, int index) async {
    // Cancel previous debounce
    _searchDebounce?.cancel();

    // Start new debounce
    _searchDebounce = Timer(const Duration(milliseconds: 500), () async {
      try {
        isLoading.value = true;
        currentSearchIndex.value = index;

        // if (query.isEmpty) {
        //   searchResults.clear();
        //   return;
        // }

        final response = await DioClient().get(
          '${ApiUrls.getAirportsBySearch}?search=$query',
        );

        if (response?.statusCode == 200) {
          final data = ListResponse<Airport>.fromJson(
            response?.data,
            (json) => Airport.fromJson(json),
          );
          searchResults.assignAll(data.data ?? []);
          isLoading.value = false;
        } else {
          searchResults.clear();
        }
      } catch (e) {
        searchResults.clear();
        Get.snackbar('Error', 'Failed to search airports');
      } finally {
        isLoading.value = false;
      }
    });
  }

  void clearSearch() {
    _searchDebounce?.cancel();
    searchResults.clear();
    isLoading.value = false;
  }

  void initializePreferences() {
    final role = mapUserRole(userModel.value.userRole);
    if (role == null) {
      preferences.clear();
      return;
    }

    final pref = userModel.value.userModelEmailNotificationPreference;
    preferences.clear(); // Clear existing preferences to avoid duplication

    switch (role) {
      case UserRole.CLIENT:
        preferences.assignAll({
          'isEventSubmission': pref?.clientEmailNotificationNecessaryPreference
                  ?.isEventSubmission ??
              false,
          'isNewEventAdded': pref?.clientEmailNotificationNecessaryPreference
                  ?.isNewEventAdded ??
              false,
          'isEstimateReceived': pref?.clientEmailNotificationNecessaryPreference
                  ?.isEstimateReceived ??
              false,
          'isEstimateApproved': pref?.clientEmailNotificationNecessaryPreference
                  ?.isEstimateApproved ??
              false,
          'isInvoiceReceived': pref?.clientEmailNotificationNecessaryPreference
                  ?.isInvoiceReceived ??
              false,
          'isEventDetailsUpdated': pref
                  ?.clientEmailNotificationOptionalPreference
                  ?.isEventDetailsUpdated ??
              false,
          'isWorkHoursUpdated': pref?.clientEmailNotificationOptionalPreference
                  ?.isWorkHoursUpdated ??
              false,
          'isPositionChanges': pref?.clientEmailNotificationOptionalPreference
                  ?.isPositionChanges ??
              false,
          'isSessionChanges': pref?.clientEmailNotificationOptionalPreference
                  ?.isSessionChanges ??
              false,
          'isNewNoteAdded':
              pref?.clientEmailNotificationOptionalPreference?.isNewNoteAdded ??
                  false,
          'passwordUpdated': pref?.clientEmailNotificationOptionalPreference
                  ?.isPasswordUpdated ??
              false,
          'blockAllEmails':
              pref?.blockAllEmails ?? false, // Add block all emails
        });
        break;
      case UserRole.CONTRACTOR:
        preferences.assignAll({
          // Necessary Preferences
          'gustoApproved': pref?.contractorEmailNotificationNecessaryPreference
                  ?.gustoApproved ??
              false,
          'opportunities': pref?.contractorEmailNotificationNecessaryPreference
                  ?.opportunities ??
              false,
          'poApproval': pref?.contractorEmailNotificationNecessaryPreference
                  ?.poApproval ??
              false, // Moved here
          'sowGenerated': pref?.contractorEmailNotificationNecessaryPreference
                  ?.sowGenerated ??
              false,
          'poGenerated': pref?.contractorEmailNotificationNecessaryPreference
                  ?.poGenerated ??
              false,
          'poAutoAccept': pref?.contractorEmailNotificationNecessaryPreference
                  ?.poAutoAccept ??
              false,
          // Optional Preferences
          'isWorkHoursUpdated': pref
                  ?.contractorEmailNotificationOptionalPreference
                  ?.isWorkHoursUpdated ??
              false,
          'isPositionChanges': pref
                  ?.contractorEmailNotificationOptionalPreference
                  ?.isPositionChanges ??
              false,
          'isNewNoteAdded': pref?.contractorEmailNotificationOptionalPreference
                  ?.isNewNoteAdded ??
              false,
          'profileApproval': pref?.contractorEmailNotificationOptionalPreference
                  ?.profileApproval ??
              false,
          'preBooking':
              pref?.contractorEmailNotificationOptionalPreference?.preBooking ??
                  false,
          'gustoApprovalRemainders': pref
                  ?.contractorEmailNotificationOptionalPreference
                  ?.gustoApprovalRemainders ??
              false,
          'issueReported': pref?.contractorEmailNotificationOptionalPreference
                  ?.issueReported ??
              false,
          'passwordUpdated': pref?.contractorEmailNotificationOptionalPreference
                  ?.passwordUpdated ??
              false,
          // Moved to optional
          'newPositionAssigned': pref
                  ?.contractorEmailNotificationOptionalPreference
                  ?.newPositionAssigned ??
              false,
          'reimbursements': pref?.contractorEmailNotificationOptionalPreference
                  ?.reimbursements ??
              false,
          // Mandatory
          'blockAllEmails': pref?.blockAllEmails ?? false,
        });
        break;
      case UserRole.COORDINATOR:
        preferences.assignAll({
          'isNewEventAdded': pref
                  ?.coordinatorEmailNotificationNecessaryPreference
                  ?.isNewEventAdded ??
              false,
          'poAutoAccept': pref?.coordinatorEmailNotificationNecessaryPreference
                  ?.poAutoAccept ??
              false,
          'poGenerated': pref?.coordinatorEmailNotificationNecessaryPreference
                  ?.poGenerated ??
              false,

          'isEventDetailsUpdated': pref
                  ?.coordinatorEmailNotificationOptionalPreference
                  ?.isEventDetailsUpdated ??
              false,
          'isWorkHoursUpdated': pref
                  ?.coordinatorEmailNotificationOptionalPreference
                  ?.isWorkHoursUpdated ??
              false,
          'isPositionChanges': pref
                  ?.coordinatorEmailNotificationOptionalPreference
                  ?.isPositionChanges ??
              false,
          'isSessionChanges': pref
                  ?.coordinatorEmailNotificationOptionalPreference
                  ?.isSessionChanges ??
              false,
          'isNewNoteAdded': pref?.coordinatorEmailNotificationOptionalPreference
                  ?.isNewNoteAdded ??
              false,
          'poApproval': pref?.coordinatorEmailNotificationOptionalPreference
                  ?.poApproval ??
              false,
          'gustoApprovalRemainders': pref
                  ?.coordinatorEmailNotificationOptionalPreference
                  ?.gustoApprovalRemainders ??
              false,
          'issueReported': pref?.coordinatorEmailNotificationOptionalPreference
                  ?.issueReported ??
              false, // Added
          'passwordUpdated': pref
                  ?.coordinatorEmailNotificationOptionalPreference
                  ?.passwordUpdated ??
              false,
          'blockAllEmails':
              pref?.blockAllEmails ?? false, // Add block all emails
        });
        break;
      case UserRole.ADMIN:
      case UserRole.SUPER_ADMIN:
        preferences.assignAll({
          'isEventSubmission': pref?.adminEmailNotificationNecessaryPreference
                  ?.isEventSubmission ??
              false,
          'isEstimateReceived': pref?.adminEmailNotificationNecessaryPreference
                  ?.isEstimateReceived ??
              false,

          'isEstimateApproved': pref?.adminEmailNotificationNecessaryPreference
                  ?.isEstimateApproved ??
              false,
          'isInvoiceReceived': pref?.adminEmailNotificationNecessaryPreference
                  ?.isInvoiceReceived ??
              false,
          'poAutoAccept':
              pref?.adminEmailNotificationNecessaryPreference?.poAutoAccept ??
                  false,
          'reimbursements':
              pref?.adminEmailNotificationNecessaryPreference?.reimbursements ??
                  false,
          'poGenerated':
              pref?.adminEmailNotificationNecessaryPreference?.poGenerated ??
                  false,
          'isEventDetailsUpdated': pref
                  ?.adminEmailNotificationOptionalPreference
                  ?.isEventDetailsUpdated ??
              false,
          'isWorkHoursUpdated': pref?.adminEmailNotificationOptionalPreference
                  ?.isWorkHoursUpdated ??
              false,
          'isPositionChanges': pref?.adminEmailNotificationOptionalPreference
                  ?.isPositionChanges ??
              false,
          'isSessionChanges': pref?.adminEmailNotificationOptionalPreference
                  ?.isSessionChanges ??
              false, // Added
          'isNewNoteAdded':
              pref?.adminEmailNotificationOptionalPreference?.isNewNoteAdded ??
                  false,
          'poApproval':
              pref?.adminEmailNotificationOptionalPreference?.poApproval ??
                  false,
          'gustoApprovalRemainders': pref
                  ?.adminEmailNotificationOptionalPreference
                  ?.gustoApprovalRemainders ??
              false,
          'issueReported':
              pref?.adminEmailNotificationOptionalPreference?.issueReported ??
                  false,
          'passwordUpdated':
              pref?.adminEmailNotificationOptionalPreference?.passwordUpdated ??
                  false,
          'contractorSignUp': pref?.adminEmailNotificationOptionalPreference
                  ?.contractorSignUp ??
              false,
          'blockAllEmails':
              pref?.blockAllEmails ?? false, // Add block all emails
        });
        break;
      default:
        preferences.clear();
    }
    preferences.refresh(); // Ensure UI updates
  }

  String getCount([EmailType? type = EmailType.necessary]) {
    int total = 0;
    int enabled = 0;

    final role = mapUserRole(userModel.value.userRole);
    List<String> preferenceKeys = [];

    // Define preference keys based on role and email type
    switch (role) {
      case UserRole.CLIENT:
        if (type == EmailType.necessary) {
          preferenceKeys = [
            'isEventSubmission',
            'isNewEventAdded',
            'isEstimateReceived',
            'isEstimateApproved',
            'isInvoiceReceived',
          ];
        } else if (type == EmailType.optional) {
          preferenceKeys = [
            'isEventDetailsUpdated',
            'isWorkHoursUpdated',
            'isPositionChanges',
            'isSessionChanges',
            'isNewNoteAdded',
            'passwordUpdated', // Added
          ];
        }
        break;
      case UserRole.COORDINATOR:
        if (type == EmailType.necessary) {
          preferenceKeys = [
            'isNewEventAdded',
            'poAutoAccept',
            'poGenerated',
          ];
        } else if (type == EmailType.optional) {
          preferenceKeys = [
            'isEventDetailsUpdated',
            'isWorkHoursUpdated',
            'isPositionChanges',
            'isSessionChanges',
            'isNewNoteAdded',
            'poApproval',
            'gustoApprovalRemainders',
            'issueReported',
            'passwordUpdated',
          ];
        }
        break;
      case UserRole.CONTRACTOR:
        if (type == EmailType.necessary) {
          preferenceKeys = [
            'gustoApproved',
            'opportunities',
            'poApproval', // Moved here
            'sowGenerated',
            'poGenerated',
            'poAutoAccept',
          ];
        } else if (type == EmailType.optional) {
          preferenceKeys = [
            'isWorkHoursUpdated',
            'isPositionChanges',
            'isNewNoteAdded',
            'profileApproval',
            'preBooking',
            'gustoApprovalRemainders',
            'issueReported',
            'passwordUpdated',
            'newPositionAssigned', // Moved here
            'reimbursements', // Moved here
          ];
        }
        break;
      case UserRole.ADMIN:
      case UserRole.SUPER_ADMIN:
        if (type == EmailType.necessary) {
          preferenceKeys = [
            'isEventSubmission',
            'isEstimateReceived',
            'isEstimateApproved',
            'isInvoiceReceived',
            'poAutoAccept',
            'reimbursements',
            'poGenerated',
          ];
        } else if (type == EmailType.optional) {
          preferenceKeys = [
            'isEventDetailsUpdated',
            'isWorkHoursUpdated',
            'isPositionChanges',
            'isSessionChanges', // Added
            'isNewNoteAdded',
            'poApproval',
            'gustoApprovalRemainders',
            'issueReported',
            'passwordUpdated',
            // 'contractorSignUp',
          ];
        }
        break;
      default:
        preferenceKeys = [];
    }

    total = preferenceKeys.length;
    for (var key in preferenceKeys) {
      if (preferences[key] == true) {
        enabled++;
      }
    }

    return '$enabled/$total';
  }

  // Get preference key dynamically
  String getPreferenceKey([EmailType? type = EmailType.necessary]) {
    final role = mapUserRole(userModel.value.userRole);
    if (role == null) {
      return '';
    }

    // Handle admin and super admin roles
    if (role == UserRole.SUPER_ADMIN || role == UserRole.ADMIN) {
      switch (type) {
        case EmailType.necessary:
          return 'adminEmailNotificationNecessaryPreference';
        case EmailType.optional:
          return 'adminEmailNotificationOptionalPreference';
        case EmailType.mandatory:
          return 'blockAllEmails';
        default:
          return 'adminEmailNotificationNecessaryPreference';
      }
    }

    // For other roles, build key dynamically
    final rolePrefix = role.toString().split('.').last.toLowerCase();
    String typeSuffix;
    switch (type) {
      case EmailType.necessary:
        typeSuffix = 'Necessary';
        break;
      case EmailType.optional:
        typeSuffix = 'Optional';
        break;
      case EmailType.mandatory:
        typeSuffix = 'Mandatory';
        break;
      default:
        typeSuffix = 'Necessary'; // Default to necessary
    }
    return '${rolePrefix}EmailNotification${typeSuffix[0].toUpperCase()}${typeSuffix.substring(1)}Preference';
  }

  // Update preference and sync with API
  Future<void> updatePreference(String preferenceKey, bool value) async {
    try {
      final role = mapUserRole(userModel.value.userRole);
      if (role == null) {
        throw Exception('Invalid role for updating preferences');
      }

      // Define preference keys based on role
      final Map<EmailType, List<String>> preferenceKeys = {
        EmailType.necessary: [],
        EmailType.optional: [],
        EmailType.mandatory: ['blockAllEmails'],
      };

      switch (role) {
        case UserRole.FREELANCE_EC:
          preferenceKeys[EmailType.mandatory];
        case UserRole.CLIENT:
          preferenceKeys[EmailType.necessary] = [
            'isEventSubmission',
            'isNewEventAdded',
            'isEstimateReceived',
            'isEstimateApproved',
            'isInvoiceReceived',
          ];
          preferenceKeys[EmailType.optional] = [
            'isEventDetailsUpdated',
            'isWorkHoursUpdated',
            'isPositionChanges',
            'isSessionChanges',
            'isNewNoteAdded',
            'passwordUpdated', // Added
          ];
          break;
        case UserRole.COORDINATOR:
          preferenceKeys[EmailType.necessary] = [
            'isNewEventAdded',
            'poAutoAccept',
            'poGenerated',
          ];
          preferenceKeys[EmailType.optional] = [
            'isEventDetailsUpdated',
            'isWorkHoursUpdated',
            'isPositionChanges',
            'isSessionChanges',
            'isNewNoteAdded',
            'poApproval',
            'gustoApprovalRemainders',
            'issueReported',
            'passwordUpdated',
          ];
          break;
        case UserRole.CONTRACTOR:
          preferenceKeys[EmailType.necessary] = [
            'gustoApproved',
            'opportunities',
            'poApproval', // Moved here
            'sowGenerated',
            'poGenerated',
            'poAutoAccept',
          ];
          preferenceKeys[EmailType.optional] = [
            'isWorkHoursUpdated',
            'isPositionChanges',
            'isNewNoteAdded',
            'profileApproval',
            'preBooking',
            'gustoApprovalRemainders',
            'issueReported',
            'passwordUpdated',
            'newPositionAssigned', // Moved here
            'reimbursements', // Moved here
          ];
          break;
        case UserRole.ADMIN:
        case UserRole.SUPER_ADMIN:
          preferenceKeys[EmailType.necessary] = [
            'isEventSubmission',
            'isEstimateReceived',
            'isEstimateApproved',
            'isInvoiceReceived',
            'poAutoAccept',
            'reimbursements',
            'poGenerated',
          ];
          preferenceKeys[EmailType.optional] = [
            'isEventDetailsUpdated',
            'isWorkHoursUpdated',
            'isPositionChanges',
            'isSessionChanges', // Added
            'isNewNoteAdded',
            'poApproval',
            'gustoApprovalRemainders',
            'issueReported',
            'passwordUpdated',
            // 'contractorSignUp',
          ];
          break;
        default:
          throw Exception('Unsupported role for preferences');
      }

      // Determine the preference type
      EmailType preferenceType;
      if (preferenceKeys[EmailType.mandatory]!.contains(preferenceKey)) {
        preferenceType = EmailType.mandatory;
      } else if (preferenceKeys[EmailType.necessary]!.contains(preferenceKey)) {
        preferenceType = EmailType.necessary;
      } else if (preferenceKeys[EmailType.optional]!.contains(preferenceKey)) {
        preferenceType = EmailType.optional;
      } else {
        throw Exception('Invalid preference key: $preferenceKey');
      }

      // Update local state
      preferences[preferenceKey] = value;

      // Get the appropriate preference key for the API
      String apiPreferenceKey = getPreferenceKey(preferenceType);

      // Prepare the payload
      final payload = {
        if (preferenceType == EmailType.mandatory)
          'blockAllEmails': value
        else
          apiPreferenceKey: {
            preferenceKey: value,
          },
      };
//url
      String apiUrl;
      if (role == UserRole.CONTRACTOR) {
        apiUrl = ApiUrls.updateContractorEmailPreference;
      } else if (role == UserRole.COORDINATOR) {
        apiUrl = ApiUrls.updateCoordinatorEmailPreference;
      } else if (role == UserRole.ADMIN || role == UserRole.SUPER_ADMIN) {
        apiUrl = ApiUrls.updateAdminEmailPreference;
      } else if (role == UserRole.FREELANCE_EC) {
        // Add this condition
        apiUrl = ApiUrls.updateFreelanceEcEmailPreference;
      } else {
        apiUrl = ApiUrls.updateEmailPreference;
      }
      // API call using DioClient
      CustomWidgets.showLoader();
      final result = await DioClient().put(
        apiUrl,
        payload,
      );

      if (result != null && result.statusCode == 200) {
        CustomWidgets.hideLoader();

        // Retrieve the current UserModel from storage
        UserModel storedUserModel = Get.find<Storage>().restoreUserData();

        // Update only the email notification preferences
        storedUserModel.userModelEmailNotificationPreference =
            EmailNotificationPreferenceClass.fromJson(result.data['data']);

        // Save the updated UserModel to storage
        Get.find<Storage>().storeUserData(storedUserModel);

        // Update the controller's userModel to keep it in sync
        userModel.value = storedUserModel;

        // Re-initialize preferences to reflect updated values
        initializePreferences();

        CustomWidgets.successSnackBar(content: 'Preference updated');
      } else if (result?.statusCode == 400) {
        CustomWidgets.errorSnackBar(
            content: result?.data['message'] ?? 'Failed to update preference');
        preferences[preferenceKey] = false;
      } else {
        throw Exception(
            'Failed to update email preference: ${result?.statusCode}');
      }
    } catch (e) {
      preferences[preferenceKey] = !value; // Revert on error
      CustomWidgets.errorSnackBar(content: 'Failed to update preference: $e');
    }
  }

  // Toggle expansion
  void toggleExpansion() {
    isExpandedNecessary.value = !isExpandedNecessary.value;
  }

  void toggleOptionalExpansion() {
    isExpandedOptional.value = !isExpandedOptional.value;
  }

  // Getter for emailType (fixed for Necessary Emails in this case)
  EmailType get emailType => EmailType.necessary;

  @override
  void onInit() {
    super.onInit();
    // Initialize the notification system
    initializeNotifications();
  }

  @override
  void onClose() {
    // Dispose of the PageController to prevent memory leaks and multiple attachments
    // pageController.value.dispose();
    super.onClose();
  }

  Future<void> initializeNotifications() async {
    // Initialize the notification system
    await NotificationServices().initialize();
  }
}
